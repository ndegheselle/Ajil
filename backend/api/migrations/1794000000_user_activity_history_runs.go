package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// `user_activity_history` holds one record per run of an activity: created `STARTED` when the
// guided mode opens, set to `FINISHED` by its *Terminer*. A run left halfway stays `STARTED`.
//
// It held one record per user and activity: the unique index goes, so every run is its own
// record. The records already there were runs, and read as finished.
//
// The rollback keeps each user's latest record per activity, since the unique index comes back.
const finishExistingRunsQuery = `UPDATE user_activity_history SET state = 'FINISHED' WHERE state = ''`

const keepLatestRunQuery = `DELETE FROM user_activity_history WHERE id NOT IN (
SELECT id FROM (SELECT id, ROW_NUMBER() OVER (PARTITION BY "user", activity ORDER BY created DESC) AS rank FROM user_activity_history)
WHERE rank = 1)`

func init() {
	m.Register(func(app core.App) error {
		history, err := app.FindCollectionByNameOrId("user_activity_history")
		if err != nil {
			return err
		}

		ownRule := "user = @request.auth.id"
		createRule := "@request.body.user = @request.auth.id"
		updateRule := ownRule + " && @request.body.user:changed = false && @request.body.activity:changed = false"
		history.ListRule, history.ViewRule = &ownRule, &ownRule
		history.CreateRule, history.UpdateRule, history.DeleteRule = &createRule, &updateRule, &ownRule

		history.Fields.Add(&core.SelectField{Name: "state", Values: []string{"STARTED", "FINISHED"}, MaxSelect: 1, Required: true})
		history.RemoveIndex("idx_user_activity_history_user_activity")
		// The history reads one user's runs, newest first.
		history.AddIndex("idx_user_activity_history_user_created", false, "`user`, `created`", "")
		if err := app.Save(history); err != nil {
			return err
		}

		_, err = app.DB().NewQuery(finishExistingRunsQuery).Execute()
		return err
	}, func(app core.App) error {
		if _, err := app.DB().NewQuery(keepLatestRunQuery).Execute(); err != nil {
			return err
		}

		history, err := app.FindCollectionByNameOrId("user_activity_history")
		if err != nil {
			return err
		}

		history.Fields.RemoveByName("state")
		history.RemoveIndex("idx_user_activity_history_user_created")
		history.AddIndex("idx_user_activity_history_user_activity", true, "`user`, `activity`", "")
		return app.Save(history)
	})
}
