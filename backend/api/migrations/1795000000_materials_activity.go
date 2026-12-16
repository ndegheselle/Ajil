package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// A catalogue material may belong to one activity: the editor then offers it to that activity
// only, so the names one fiche needs do not crowd every other one's picker. Empty, it is common
// to every activity, as every material written before is.
//
// Not cascading: deleting the activity leaves the material, common from then on, rather than
// taking it from any other activity that links it.
//
// The name stays unique across the whole catalogue, whatever activity a material belongs to.
// Forward only: undoing it is a new migration.
func init() {
	m.Register(func(app core.App) error {
		activities, err := app.FindCollectionByNameOrId("activities")
		if err != nil {
			return err
		}
		materials, err := app.FindCollectionByNameOrId("catalog_materials")
		if err != nil {
			return err
		}
		materials.Fields.Add(&core.RelationField{Name: "activity", CollectionId: activities.Id, MaxSelect: 1})
		return app.Save(materials)
	}, nil)
}
