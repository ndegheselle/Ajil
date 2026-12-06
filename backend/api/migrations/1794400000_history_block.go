package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// A run of `user_activity_history` may point at the planned block it was started from: a planned
// activity is done once one of its runs is finished, so its state is read from its runs rather
// than stored twice. Deleting the block keeps the run, which happened, and clears the link.
func init() {
	m.Register(func(app core.App) error {
		blocks, err := app.FindCollectionByNameOrId("planned_blocks")
		if err != nil {
			return err
		}
		history, err := app.FindCollectionByNameOrId("user_activity_history")
		if err != nil {
			return err
		}

		history.Fields.Add(&core.RelationField{Name: "block", CollectionId: blocks.Id, MaxSelect: 1})
		// The planning reads the runs of the blocks it shows.
		history.AddIndex("idx_user_activity_history_block", false, "`block`", "")
		return app.Save(history)
	}, func(app core.App) error {
		history, err := app.FindCollectionByNameOrId("user_activity_history")
		if err != nil {
			return err
		}

		history.RemoveIndex("idx_user_activity_history_block")
		history.Fields.RemoveByName("block")
		return app.Save(history)
	})
}
