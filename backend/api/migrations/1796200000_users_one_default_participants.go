package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// The profile holds one number of children, as the catalogue's filter takes one. Whoever had a
// range keeps its upper end, or else the lower one. A 0 is unset.
//
// Forward only: a single number does not give the range back.
func init() {
	m.Register(func(app core.App) error {
		users, err := app.FindCollectionByNameOrId("_pb_users_auth_")
		if err != nil {
			return err
		}
		users.Fields.Add(&core.NumberField{Name: "defaultParticipants", OnlyInt: true})
		if err := app.Save(users); err != nil {
			return err
		}

		if _, err := app.DB().NewQuery(
			"UPDATE users SET defaultParticipants = CASE WHEN COALESCE(defaultParticipantsMax, 0) > 0 " +
				"THEN defaultParticipantsMax ELSE COALESCE(defaultParticipantsMin, 0) END",
		).Execute(); err != nil {
			return err
		}

		users.Fields.RemoveByName("defaultParticipantsMin")
		users.Fields.RemoveByName("defaultParticipantsMax")
		return app.Save(users)
	}, nil)
}
