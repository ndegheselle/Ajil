package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// A step names the stations it runs at, as it names its resources: any number, each station in
// as many steps as it likes. The guided mode shows a step's stations, so each animator can open
// theirs without leaving it.
//
// Not cascading: deleting a station takes it off the steps naming it, and leaves the steps. A
// cascading relation would delete a step once its last station went.
//
// Forward only: undoing it is a new migration.
func init() {
	m.Register(func(app core.App) error {
		workshops, err := app.FindCollectionByNameOrId("activities_workshops")
		if err != nil {
			return err
		}
		steps, err := app.FindCollectionByNameOrId("activities_steps")
		if err != nil {
			return err
		}
		steps.Fields.Add(&core.RelationField{Name: "workshops", CollectionId: workshops.Id, MaxSelect: 999})
		return app.Save(steps)
	}, nil)
}
