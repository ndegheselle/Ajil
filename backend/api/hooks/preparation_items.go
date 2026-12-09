package hooks

import (
	"database/sql"
	"errors"

	"github.com/pocketbase/dbx"
	validation "github.com/pocketbase/ozzo-validation/v4"
	"github.com/pocketbase/pocketbase/core"
)

const preparationItemsCollection = "planned_preparation_items"

// registerPreparationItemCheck refuses an item whose block is not one of its user's activity
// blocks. The collection's rules only check the item's own `user`: a relation to someone else's
// block would pass them.
func registerPreparationItemCheck(app core.App) {
	app.OnRecordValidate(preparationItemsCollection).BindFunc(func(e *core.RecordEvent) error {
		block, err := findBlock(e.App, e.Record.GetString("block"))
		if err != nil {
			return err
		}
		if block != nil && (block.GetString("user") != e.Record.GetString("user") || block.GetString("kind") != "ACTIVITY") {
			return validation.Errors{
				"block": validation.NewError("validation_not_an_activity_block", "Not one of the user's activity blocks."),
			}
		}
		return e.Next()
	})
}

// findBlock reads a planned block, or nil when [id] is empty or names none: an unset relation is
// the `Required` check's to report, a wrong one the relation field's.
func findBlock(app core.App, id string) (*core.Record, error) {
	if id == "" {
		return nil, nil
	}
	record, err := app.FindRecordById(plannedBlocksCollection, id)
	if errors.Is(err, sql.ErrNoRows) {
		return nil, nil
	}
	return record, err
}

// registerBlockActivityChange lets go of what a block held of its activity once it runs another
// one: its preparation items, the lines of the first one ticked, are deleted, and its runs keep
// their activity but no longer point at it, so the block is not done. A block whose activity is
// deleted keeps its items, as it keeps its label; its runs go with the activity.
func registerBlockActivityChange(app core.App) {
	app.OnRecordUpdate(plannedBlocksCollection).BindFunc(func(e *core.RecordEvent) error {
		previous := e.Record.Original().GetString("activity")

		if err := e.Next(); err != nil {
			return err
		}

		current := e.Record.GetString("activity")
		if current == "" || current == previous {
			return nil
		}

		items, err := e.App.FindAllRecords(preparationItemsCollection, dbx.HashExp{"block": e.Record.Id})
		if err != nil {
			return err
		}
		for _, item := range items {
			if err := e.App.Delete(item); err != nil {
				return err
			}
		}

		runs, err := e.App.FindAllRecords(historyCollection, dbx.HashExp{"block": e.Record.Id})
		if err != nil {
			return err
		}
		for _, run := range runs {
			run.Set("block", "")
			if err := e.App.Save(run); err != nil {
				return err
			}
		}
		return nil
	})
}
