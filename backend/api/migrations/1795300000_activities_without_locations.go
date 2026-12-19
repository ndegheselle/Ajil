package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// An activity no longer lists the detailed places it suits: inside and outside say where it
// happens, and the catalogue filters on those two. A user's default places go with them, since
// they only ever filtered on an activity's.
//
// Forward only: undoing it is a new migration.
func init() {
	m.Register(func(app core.App) error {
		activities, err := app.FindCollectionByNameOrId("activities")
		if err != nil {
			return err
		}
		activities.Fields.RemoveByName("locations")
		if err := app.Save(activities); err != nil {
			return err
		}

		users, err := app.FindCollectionByNameOrId("users")
		if err != nil {
			return err
		}
		users.Fields.RemoveByName("defaultLocations")
		return app.Save(users)
	}, nil)
}
