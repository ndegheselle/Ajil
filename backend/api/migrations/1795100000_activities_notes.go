package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// An activity's free text beyond its description is one field, `notes`, in place of three that the
// app never showed — the variants by age, the supervision notes and the place's requirements.
// Notes start empty: what the three held is not carried over.
//
// The leader effort and the cross supervision go too: the number of leaders is what the sheet
// needs, and anything finer is written in the notes.
//
// Forward only: undoing it is a new migration.
func init() {
	m.Register(func(app core.App) error {
		activities, err := app.FindCollectionByNameOrId("activities")
		if err != nil {
			return err
		}
		for _, field := range []string{"age_variants", "supervision_notes", "conditions", "host_effort", "cross_supervision"} {
			activities.Fields.RemoveByName(field)
		}
		activities.Fields.Add(&core.EditorField{Name: "notes"})
		return app.Save(activities)
	}, nil)
}
