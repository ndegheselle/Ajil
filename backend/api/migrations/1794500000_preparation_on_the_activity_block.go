package migrations

import (
	"github.com/pocketbase/dbx"
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// Preparation is no longer a block of its own: a planned activity holds its own checklist, its
// material and its set-up steps, ticked on its page.
//
// `planned_preparation_items` now records what is ticked of an activity block, and nothing else:
// a line is ticked while its item exists. An item names its line — a material (`MATERIAL`), the
// activity's own or a workshop's, or a set-up step (`SETUP`) — by its kind, workshop and label,
// which survive importing the activity again. It no longer points at a preparation block.
//
// What the preparation blocks held is carried over: each ticked line moves onto its activity
// block, once; an unticked one goes, since a line is listed from the activity now. Then the
// preparation blocks go, and blocks are activities or times.
const (
	untickedItemsQuery  = `DELETE FROM planned_preparation_items WHERE done = FALSE`
	duplicateItemsQuery = `DELETE FROM planned_preparation_items WHERE rowid NOT IN (SELECT MIN(rowid) FROM planned_preparation_items GROUP BY block, workshop, label)`
	materialItemsQuery  = `UPDATE planned_preparation_items SET kind = 'MATERIAL'`
	preparationKind     = "PREPARATION"
)

func init() {
	m.Register(func(app core.App) error {
		if _, err := app.DB().NewQuery(untickedItemsQuery).Execute(); err != nil {
			return err
		}
		if _, err := app.DB().NewQuery(duplicateItemsQuery).Execute(); err != nil {
			return err
		}

		items, err := app.FindCollectionByNameOrId("planned_preparation_items")
		if err != nil {
			return err
		}
		items.RemoveIndex("idx_planned_preparation_items_line")
		// Removed before the preparation blocks are, which would take their items with them.
		items.Fields.RemoveByName("preparation")
		items.Fields.RemoveByName("done")
		items.Fields.Add(&core.SelectField{Name: "kind", Values: []string{"MATERIAL", "SETUP"}, MaxSelect: 1})
		if err := app.Save(items); err != nil {
			return err
		}
		if _, err := app.DB().NewQuery(materialItemsQuery).Execute(); err != nil {
			return err
		}
		kind := items.Fields.GetByName("kind").(*core.SelectField)
		kind.Required = true
		// A line is ticked once per block: a second tap while saving creates nothing.
		items.AddIndex("idx_planned_preparation_items_line", true, "`block`, `kind`, `workshop`, `label`", "")
		if err := app.Save(items); err != nil {
			return err
		}

		preparations, err := app.FindAllRecords("planned_blocks", dbx.HashExp{"kind": preparationKind})
		if err != nil {
			return err
		}
		for _, preparation := range preparations {
			if err := app.Delete(preparation); err != nil {
				return err
			}
		}

		blocks, err := app.FindCollectionByNameOrId("planned_blocks")
		if err != nil {
			return err
		}
		blocks.Fields.GetByName("kind").(*core.SelectField).Values = []string{"ACTIVITY", "TIME"}
		return app.Save(blocks)
	}, func(app core.App) error {
		// The schema comes back; the preparation blocks and unticked lines do not.
		blocks, err := app.FindCollectionByNameOrId("planned_blocks")
		if err != nil {
			return err
		}
		blocks.Fields.GetByName("kind").(*core.SelectField).Values = []string{"ACTIVITY", "TIME", "PREPARATION"}
		if err := app.Save(blocks); err != nil {
			return err
		}

		items, err := app.FindCollectionByNameOrId("planned_preparation_items")
		if err != nil {
			return err
		}
		if _, err := app.DB().NewQuery(`DELETE FROM planned_preparation_items`).Execute(); err != nil {
			return err
		}
		items.RemoveIndex("idx_planned_preparation_items_line")
		items.Fields.RemoveByName("kind")
		items.Fields.Add(
			&core.RelationField{Name: "preparation", CollectionId: blocks.Id, MaxSelect: 1, Required: true, CascadeDelete: true},
			&core.BoolField{Name: "done"},
		)
		items.AddIndex("idx_planned_preparation_items_line", true, "`preparation`, `block`, `workshop`, `label`", "")
		return app.Save(items)
	})
}
