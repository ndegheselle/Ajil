package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// A step gets back `actions`, which `1792400000_steps_without_actions.go` took away: what the
// leader does in it, in order, as a JSON list of strings. The guided mode shows it as a list to
// tick, and the ticks are kept nowhere.
//
// Steps imported meanwhile carry their actions as a numbered list at the end of their
// description. They are left there: an author's own list cannot be told apart from it, and
// importing the fiche again writes them here.
func init() {
	m.Register(func(app core.App) error {
		steps, err := app.FindCollectionByNameOrId("activities_steps")
		if err != nil {
			return err
		}
		steps.Fields.Add(&core.JSONField{Name: "actions"})
		return app.Save(steps)
	}, func(app core.App) error {
		steps, err := app.FindCollectionByNameOrId("activities_steps")
		if err != nil {
			return err
		}
		steps.Fields.RemoveByName("actions")
		return app.Save(steps)
	})
}
