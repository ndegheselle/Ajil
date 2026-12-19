package migrations

import (
	"github.com/pocketbase/dbx"
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// A relation is held on one side only: the child names its parent, and the parent no longer lists
// its children. `activities.steps`, `materials`, `workshops` and `documents` go, and so does
// `activities_steps.resources`: each said again what the child's `activity` or `step` says, and
// the two could disagree. A list kept the steps in order, so a step gets an `order`, filled from
// its place in the list. Materials, workshops and files are read by name.
//
// A step its activity did not list comes after the listed ones.
//
// Forward only: undoing it is a new migration.
func init() {
	m.Register(func(app core.App) error {
		steps, err := app.FindCollectionByNameOrId("activities_steps")
		if err != nil {
			return err
		}
		steps.Fields.Add(&core.NumberField{Name: "order", OnlyInt: true})
		if err := app.Save(steps); err != nil {
			return err
		}

		if err := orderStepsAsListed(app); err != nil {
			return err
		}

		steps.Fields.RemoveByName("resources")
		if err := app.Save(steps); err != nil {
			return err
		}

		activities, err := app.FindCollectionByNameOrId("activities")
		if err != nil {
			return err
		}
		for _, field := range []string{"steps", "materials", "workshops", "documents"} {
			activities.Fields.RemoveByName(field)
		}
		return app.Save(activities)
	}, nil)
}

// orderStepsAsListed gives each step its place in its activity's list, and a step left out a
// place after all of them.
func orderStepsAsListed(app core.App) error {
	const unlisted = 1_000_000
	if _, err := app.DB().Update("activities_steps", dbx.Params{"order": unlisted}, nil).Execute(); err != nil {
		return err
	}

	var activities []struct {
		Id    string `db:"id"`
		Steps string `db:"steps"`
	}
	if err := app.DB().NewQuery("SELECT id, steps FROM activities").All(&activities); err != nil {
		return err
	}
	for _, activity := range activities {
		for order, step := range jsonList(activity.Steps) {
			_, err := app.DB().Update(
				"activities_steps",
				dbx.Params{"order": order},
				dbx.HashExp{"id": step, "activity": activity.Id},
			).Execute()
			if err != nil {
				return err
			}
		}
	}
	return nil
}
