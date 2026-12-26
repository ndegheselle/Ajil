package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// `activities.play_duration`: the minutes of play, as the sum of the steps preparing nothing. The
// catalogue filters on it (ADR 0044). A hook keeps it in step from then on
// (`hooks/activity_duration.go`); this fills it for the activities already there.
func init() {
	m.Register(func(app core.App) error {
		activities, err := app.FindCollectionByNameOrId("activities")
		if err != nil {
			return err
		}
		activities.Fields.Add(&core.NumberField{Name: "play_duration", OnlyInt: true})
		if err := app.Save(activities); err != nil {
			return err
		}

		_, err = app.DB().NewQuery(
			"UPDATE activities SET play_duration = (SELECT COALESCE(SUM(duration), 0) " +
				"FROM activities_steps WHERE activity = activities.id AND kind != 'PREPARE')",
		).Execute()
		return err
	}, func(app core.App) error {
		activities, err := app.FindCollectionByNameOrId("activities")
		if err != nil {
			return err
		}
		activities.Fields.RemoveByName("play_duration")
		return app.Save(activities)
	})
}
