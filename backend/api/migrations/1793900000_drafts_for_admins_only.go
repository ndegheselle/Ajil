package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// A draft activity is read by admins only: everyone else lists and views published ones. An
// import writes drafts, so a fiche reaches the app only once an admin publishes it.
//
// The rollback restores the snapshot's open rules.
func init() {
	m.Register(func(app core.App) error {
		return setReadRules(app, "activities", `state = "PUBLISHED" || `+adminWriteRule)
	}, func(app core.App) error {
		return setReadRules(app, "activities", "")
	})
}

func setReadRules(app core.App, name string, rule string) error {
	collection, err := app.FindCollectionByNameOrId(name)
	if err != nil {
		return err
	}

	collection.ListRule, collection.ViewRule = &rule, &rule
	return app.Save(collection)
}
