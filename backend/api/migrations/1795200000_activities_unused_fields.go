package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// The fields no app reads go, with what they held: an activity's six development axes, and a
// step's end criteria.
//
// The development axes were tags of their own kinds, linked through `development_tags`. With
// the relation gone nothing can link them, so the tags of those kinds go too, and the kinds with
// them.
//
// Forward only: undoing it is a new migration.
const developmentTagsQuery = `DELETE FROM catalog_tags WHERE type LIKE 'DEVELOP\_%' ESCAPE '\'`

func init() {
	m.Register(func(app core.App) error {
		activities, err := app.FindCollectionByNameOrId("activities")
		if err != nil {
			return err
		}
		activities.Fields.RemoveByName("development_tags")
		if err := app.Save(activities); err != nil {
			return err
		}

		if _, err := app.DB().NewQuery(developmentTagsQuery).Execute(); err != nil {
			return err
		}
		tags, err := app.FindCollectionByNameOrId("catalog_tags")
		if err != nil {
			return err
		}
		tags.Fields.GetByName("type").(*core.SelectField).Values = []string{"THEME", "IMAGINARY", "GOAL", "IDEAL_FOR"}
		if err := app.Save(tags); err != nil {
			return err
		}

		steps, err := app.FindCollectionByNameOrId("activities_steps")
		if err != nil {
			return err
		}
		steps.Fields.RemoveByName("end_criteria")
		steps.Fields.RemoveByName("end_criteria_other")
		return app.Save(steps)
	}, nil)
}
