package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// A step's description is no longer required: a step that is its actions alone left the author
// writing a filler, or the import copying the title. And only a free step (`CUSTOM`) has a title:
// the set-up and the conclusion are named after their kind, which their title only repeated, so
// theirs are cleared.
//
// Forward only: undoing it is a new migration.
const clearKindTitlesQuery = `UPDATE activities_steps SET title = '' WHERE kind != 'CUSTOM'`

func init() {
	m.Register(func(app core.App) error {
		if _, err := app.DB().NewQuery(clearKindTitlesQuery).Execute(); err != nil {
			return err
		}
		steps, err := app.FindCollectionByNameOrId("activities_steps")
		if err != nil {
			return err
		}
		steps.Fields.GetByName("description").(*core.EditorField).Required = false
		return app.Save(steps)
	}, nil)
}
