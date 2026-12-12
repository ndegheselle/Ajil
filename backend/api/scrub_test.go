package main

import (
	"strings"
	"testing"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

const stagingURL = "https://api.staging.weareajil.com"

func newScrubApp(t *testing.T) *tests.TestApp {
	app, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(app.Cleanup)
	return app
}

func createUser(t *testing.T, app core.App, email string, role string) *core.Record {
	users, err := app.FindCollectionByNameOrId("users")
	if err != nil {
		t.Fatal(err)
	}
	user := core.NewRecord(users)
	user.SetEmail(email)
	user.SetRandomPassword()
	user.SetVerified(true)
	user.Set("name", "Real Name")
	user.Set("role", role)
	if err := app.SaveNoValidate(user); err != nil {
		t.Fatal(err)
	}
	return user
}

func TestScrubForStaging(t *testing.T) {
	app := newScrubApp(t)
	client := createUser(t, app, "client@example.com", "USER")
	tester := createUser(t, app, "tester@example.com", "USER")
	admin := createUser(t, app, "admin@example.com", "ADMIN")
	clientKey := client.TokenKey()

	otp := core.NewOTP(app)
	otp.SetCollectionRef(client.Collection().Id)
	otp.SetRecordRef(client.Id)
	otp.SetPassword("123456")
	if err := app.Save(otp); err != nil {
		t.Fatal(err)
	}

	settings := app.Settings()
	settings.Meta.AppName = "Aventurette"
	settings.Meta.AppURL = "https://api.weareajil.com"
	settings.Backups.S3 = core.S3Config{Enabled: true, Bucket: "production", Region: "r", Endpoint: "https://s3.test", AccessKey: "k", Secret: "s"}
	if err := app.Save(settings); err != nil {
		t.Fatal(err)
	}

	if _, err := scrubForStaging(app, scrubOptions{appURL: stagingURL, keepEmails: []string{"TESTER@example.com"}}); err != nil {
		t.Fatal(err)
	}

	reload := func(record *core.Record) *core.Record {
		fresh, err := app.FindRecordById("users", record.Id)
		if err != nil {
			t.Fatal(err)
		}
		return fresh
	}

	t.Run("anonymises a user who is neither an admin nor kept", func(t *testing.T) {
		got := reload(client)
		if got.Email() != client.Id+"@"+anonymisedDomain || got.GetString("name") != "User "+client.Id {
			t.Fatalf("got email %q, name %q", got.Email(), got.GetString("name"))
		}
	})

	t.Run("keeps the admins and the --keep-email users, whatever the case", func(t *testing.T) {
		for _, user := range []*core.Record{admin, tester} {
			if got := reload(user); got.Email() != user.Email() || got.GetString("name") != "Real Name" {
				t.Fatalf("got email %q, name %q", got.Email(), got.GetString("name"))
			}
		}
	})

	t.Run("ends production's sessions and drops the codes in flight", func(t *testing.T) {
		if reload(client).TokenKey() == clientKey {
			t.Fatal("the token key was not refreshed")
		}
		otps, err := app.FindAllRecords(core.CollectionNameOTPs)
		if err != nil {
			t.Fatal(err)
		}
		if len(otps) != 0 {
			t.Fatalf("%d codes left", len(otps))
		}
	})

	t.Run("points the settings at staging, off production's bucket", func(t *testing.T) {
		got := app.Settings()
		if got.Meta.AppURL != stagingURL || got.Meta.AppName != "Aventurette (staging)" || got.Backups.S3.Enabled {
			t.Fatalf("got url %q, name %q, backups on S3 %v", got.Meta.AppURL, got.Meta.AppName, got.Backups.S3.Enabled)
		}
	})

	t.Run("a second run leaves the name alone", func(t *testing.T) {
		if _, err := scrubForStaging(app, scrubOptions{appURL: stagingURL}); err != nil {
			t.Fatal(err)
		}
		if name := app.Settings().Meta.AppName; name != "Aventurette (staging)" {
			t.Fatalf("got %q", name)
		}
	})
}

func TestScrubForStagingRefusesFilesOnS3(t *testing.T) {
	app := newScrubApp(t)
	user := createUser(t, app, "client@example.com", "USER")

	settings := app.Settings()
	settings.S3 = core.S3Config{Enabled: true, Bucket: "production", Region: "r", Endpoint: "https://s3.test", AccessKey: "k", Secret: "s"}
	if err := app.Save(settings); err != nil {
		t.Fatal(err)
	}

	_, err := scrubForStaging(app, scrubOptions{appURL: stagingURL})
	if err == nil || !strings.Contains(err.Error(), "S3") {
		t.Fatalf("expected a refusal naming S3, got %v", err)
	}

	got, err := app.FindRecordById("users", user.Id)
	if err != nil {
		t.Fatal(err)
	}
	if got.Email() != "client@example.com" {
		t.Fatalf("the refusal still changed the user: %q", got.Email())
	}
}
