package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// What an activity is made of is read as the activity is: a draft's steps, stations, materials and
// files by admins only, whether asked for on their own or expanded from the activity. PocketBase
// inherits no rule, so each follows its `activity` relation and repeats that of
// `1793900000_drafts_for_admins_only`: change the two together.
//
// The records only: a file stays served to whoever holds its url.
func init() {
	parts := []string{"activities_steps", "activities_workshops", "activities_materials", "activities_files"}

	setParts := func(app core.App, rule string) error {
		for _, name := range parts {
			if err := setReadRules(app, name, rule); err != nil {
				return err
			}
		}
		return nil
	}

	m.Register(func(app core.App) error {
		return setParts(app, `activity.state = "PUBLISHED" || `+adminWriteRule)
	}, func(app core.App) error {
		return setParts(app, "")
	})
}
