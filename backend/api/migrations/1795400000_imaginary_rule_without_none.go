package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// An activity with no imaginary world is one with no universe: `NONE` said it a second time. The
// rule is left for whether the universe may change (`ADAPTABLE`) or not (`REQUIRED`), and an
// activity that said `NONE` has no rule.
//
// Forward only: undoing it is a new migration.
const imaginaryRuleNoneQuery = `UPDATE activities SET imaginary_rule = '' WHERE imaginary_rule = 'NONE'`

func init() {
	m.Register(func(app core.App) error {
		if _, err := app.DB().NewQuery(imaginaryRuleNoneQuery).Execute(); err != nil {
			return err
		}
		activities, err := app.FindCollectionByNameOrId("activities")
		if err != nil {
			return err
		}
		activities.Fields.GetByName("imaginary_rule").(*core.SelectField).Values = []string{"ADAPTABLE", "REQUIRED"}
		return app.Save(activities)
	}, nil)
}
