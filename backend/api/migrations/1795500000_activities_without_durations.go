package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// An activity's durations are its steps': both apps add them up, and nothing reads the sum kept
// on the activity. The time to gather the material goes too: the steps that prepare the game
// say how long preparing takes.
//
// Forward only: undoing it is a new migration.
func init() {
	m.Register(func(app core.App) error {
		activities, err := app.FindCollectionByNameOrId("activities")
		if err != nil {
			return err
		}
		activities.Fields.RemoveByName("duration")
		activities.Fields.RemoveByName("gather_duration")
		return app.Save(activities)
	}, nil)
}
