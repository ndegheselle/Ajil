package hooks

import (
	validation "github.com/pocketbase/ozzo-validation/v4"
	"github.com/pocketbase/pocketbase/core"
)

const historyCollection = "user_activity_history"

// registerRunBlockCheck refuses a run pointing at a block that is not its user's, or that does not
// run the run's activity: the block would read as done by a run of something else. The
// collection's rules only check the run's own `user`.
func registerRunBlockCheck(app core.App) {
	app.OnRecordValidate(historyCollection).BindFunc(func(e *core.RecordEvent) error {
		block, err := findBlock(e.App, e.Record.GetString("block"))
		if err != nil {
			return err
		}
		if block != nil && (block.GetString("user") != e.Record.GetString("user") ||
			block.GetString("activity") != e.Record.GetString("activity")) {
			return validation.Errors{
				"block": validation.NewError("validation_not_the_runs_block", "Not one of the user's blocks running this activity."),
			}
		}
		return e.Next()
	})
}
