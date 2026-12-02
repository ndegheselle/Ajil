package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
	"github.com/pocketbase/pocketbase/tools/types"
)

// A run of `user_activity_history` keeps `step`, where it was left, 1-based, so it can be resumed
// there; 0 for none.
func init() {
	m.Register(func(app core.App) error {
		history, err := app.FindCollectionByNameOrId("user_activity_history")
		if err != nil {
			return err
		}

		history.Fields.Add(&core.NumberField{Name: "step", OnlyInt: true, Min: types.Pointer(0.0)})
		return app.Save(history)
	}, func(app core.App) error {
		history, err := app.FindCollectionByNameOrId("user_activity_history")
		if err != nil {
			return err
		}

		history.Fields.RemoveByName("step")
		return app.Save(history)
	})
}
