package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// A catalogue material gets a `management`: what becomes of it once the activity is over,
// whatever its category. It is used up (CONSUMABLE), kept for the next time (REUSABLE), gathered
// for recycling (RECOVERABLE), or borrowed and given back (BORROWED). One per material, or none
// until an admin sets it.
//
// Forward only, as the standards ask: undoing it is a new migration.
func init() {
	m.Register(func(app core.App) error {
		materials, err := app.FindCollectionByNameOrId("catalog_materials")
		if err != nil {
			return err
		}
		materials.Fields.Add(&core.SelectField{
			Name:      "management",
			MaxSelect: 1,
			Values:    []string{"CONSUMABLE", "REUSABLE", "RECOVERABLE", "BORROWED"},
		})
		return app.Save(materials)
	}, nil)
}
