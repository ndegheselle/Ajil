package main

import (
	"errors"
	"fmt"
	"slices"
	"strings"
	"time"

	"github.com/pocketbase/pocketbase"
	"github.com/pocketbase/pocketbase/core"
	"github.com/spf13/cobra"
)

// The domain an anonymised user's email is moved to. `.invalid` is reserved (RFC 2606): no mail
// to it is ever delivered, so a code requested for one goes nowhere.
const anonymisedDomain = "anonymised.invalid"

// The auth bookkeeping of the copied instance: codes in flight, MFA attempts, the devices users
// signed in from and their OAuth2 links. None of it belongs on staging.
var authBookkeeping = []string{
	core.CollectionNameOTPs,
	core.CollectionNameMFAs,
	core.CollectionNameAuthOrigins,
	core.CollectionNameExternalAuths,
}

type scrubOptions struct {
	// The staging API's own URL, `{APP_URL}` in the email templates.
	appURL string
	// Emails of users who keep theirs on top of the admins, to sign in to staging with a code.
	keepEmails []string
}

// registerScrubCommand adds `scrub-for-staging` to the CLI. It turns a copy of production's
// pb_data into one fit for staging, and is run by scripts/production-to-staging.sh in a stopped
// staging, between the restore of production's archive and the start:
//
//	./pocketbase scrub-for-staging --app-url https://api.staging.weareajil.com
//
// Never run it on production: it rewrites every user who is not an admin.
func registerScrubCommand(app *pocketbase.PocketBase) {
	var options scrubOptions

	command := &cobra.Command{
		Use:   "scrub-for-staging",
		Short: "Anonymise a copy of production's data and point its settings at staging",
		RunE: func(cmd *cobra.Command, args []string) error {
			if options.appURL == "" {
				return errors.New("--app-url is required: the staging API's URL, as https://api.staging.weareajil.com")
			}
			if err := app.Bootstrap(); err != nil {
				return err
			}
			report, err := scrubForStaging(app, options)
			if err != nil {
				return err
			}
			fmt.Println(report)
			return nil
		},
	}
	command.Flags().StringVar(&options.appURL, "app-url", "", "the staging API's URL, written to Settings > Application")
	command.Flags().StringSliceVar(&options.keepEmails, "keep-email", nil, "an email to leave as it is on top of the admins' (repeatable)")

	app.RootCmd.AddCommand(command)
}

// scrubForStaging anonymises every user but the admins and the kept emails, ends every session
// production issued, and rewrites the settings that would reach production or real people. All of
// it is one transaction: a failure leaves the copy as it was, which the script then refuses to start.
func scrubForStaging(app core.App, options scrubOptions) (string, error) {
	var anonymised, kept int

	err := app.RunInTransaction(func(tx core.App) error {
		if err := scrubSettings(tx, options.appURL); err != nil {
			return err
		}

		users, err := tx.FindAllRecords("users")
		if err != nil {
			return err
		}
		for _, user := range users {
			if keepsIdentity(user, options.keepEmails) {
				kept++
			} else {
				anonymise(user)
				anonymised++
			}
			// A token is signed with its record's key: a new key ends the sessions production issued.
			user.RefreshTokenKey()
			if err := tx.SaveNoValidate(user); err != nil {
				return fmt.Errorf("user %s: %w", user.Id, err)
			}
		}

		superusers, err := tx.FindAllRecords(core.CollectionNameSuperusers)
		if err != nil {
			return err
		}
		for _, superuser := range superusers {
			superuser.RefreshTokenKey()
			if err := tx.SaveNoValidate(superuser); err != nil {
				return fmt.Errorf("superuser %s: %w", superuser.Id, err)
			}
		}

		for _, collection := range authBookkeeping {
			if err := tx.TruncateCollection(mustFindCollection(tx, collection)); err != nil {
				return fmt.Errorf("%s: %w", collection, err)
			}
		}
		return nil
	})
	if err != nil {
		return "", err
	}

	// The request logs hold production's IP addresses and user ids. They are in their own
	// database, outside the transaction; losing them changes nothing else.
	if err := app.DeleteOldLogs(time.Now().Add(time.Minute)); err != nil {
		return "", fmt.Errorf("logs: %w", err)
	}

	return fmt.Sprintf("anonymised %d users, kept %d (admins and --keep-email), app URL %s", anonymised, kept, options.appURL), nil
}

// scrubSettings points the copied settings at staging. It refuses a copy whose files are on S3:
// staging would then read and delete production's files.
func scrubSettings(app core.App, appURL string) error {
	settings := app.Settings()
	if settings.S3.Enabled {
		return errors.New("production stores its files on S3, which staging would share: turn S3 off in staging by hand first, or copy the bucket")
	}

	settings.Meta.AppURL = appURL
	if !strings.HasSuffix(settings.Meta.AppName, " (staging)") {
		settings.Meta.AppName += " (staging)"
	}
	// Staging's backups stay on staging: production's bucket is not theirs to write.
	settings.Backups.S3.Enabled = false

	return app.Save(settings)
}

// keepsIdentity says whether a user keeps their email and name: the admins, who test staging,
// and whoever --keep-email names. Emails compare without case, as PocketBase's do.
func keepsIdentity(user *core.Record, keepEmails []string) bool {
	if user.GetString("role") == "ADMIN" {
		return true
	}
	return slices.ContainsFunc(keepEmails, func(email string) bool {
		return strings.EqualFold(email, user.Email())
	})
}

// anonymise replaces what identifies a user with what is derived from their id, which stays
// unique and keeps every relation pointing at them. The avatar is cleared, and its file deleted
// on save.
func anonymise(user *core.Record) {
	user.SetEmail(user.Id + "@" + anonymisedDomain)
	user.Set("name", "User "+user.Id)
	user.Set("avatar", nil)
}

func mustFindCollection(app core.App, name string) *core.Collection {
	collection, err := app.FindCollectionByNameOrId(name)
	if err != nil {
		panic(fmt.Sprintf("system collection %s is missing: %v", name, err))
	}
	return collection
}
