package hooks

import (
	"database/sql"
	"errors"

	"github.com/pocketbase/dbx"
	validation "github.com/pocketbase/ozzo-validation/v4"
	"github.com/pocketbase/pocketbase/core"
)

const preparationItemsCollection = "planned_preparation_items"

// registerPreparationItemCheck refuses an item whose two blocks are not its user's, whose
// preparation is not a preparation block, or whose block is one. The collection's rules only
// check the item's own `user`: a relation to someone else's block would pass them.
func registerPreparationItemCheck(app core.App) {
	app.OnRecordValidate(preparationItemsCollection).BindFunc(func(e *core.RecordEvent) error {
		user := e.Record.GetString("user")
		errs := validation.Errors{}

		preparation, err := findBlock(e.App, e.Record.GetString("preparation"))
		if err != nil {
			return err
		}
		if preparation != nil && (preparation.GetString("user") != user || preparation.GetString("kind") != "PREPARATION") {
			errs["preparation"] = validation.NewError("validation_not_a_preparation", "Not one of the user's preparation blocks.")
		}

		block, err := findBlock(e.App, e.Record.GetString("block"))
		if err != nil {
			return err
		}
		if block != nil && (block.GetString("user") != user || block.GetString("kind") == "PREPARATION") {
			errs["block"] = validation.NewError("validation_not_an_activity_block", "Not one of the user's activity blocks.")
		}

		if len(errs) > 0 {
			return errs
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
// one: its preparation items, copies of the first one's material, are deleted, and its runs keep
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
