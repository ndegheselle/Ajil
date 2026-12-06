package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// A block of the planning gets a `kind`: an activity, a time the user names, or a preparation —
// buying, gathering, printing, as its label says. The blocks already there are an activity when
// they point at one, and a time otherwise.
//
// `planned_preparation_items` holds a preparation block's checklist: each item is one line of
// material of an activity planned after it, copied when it is linked — its label, its quantity,
// and the workshop it belongs to, if any — so editing or importing the activity again changes no
// checklist. `material` keeps the catalogue entry, whose id survives an import, for grouping the
// same material across activities. Deleting either block deletes the item.
const kindOfExistingBlocksQuery = `UPDATE planned_blocks SET kind = CASE WHEN activity != '' THEN 'ACTIVITY' ELSE 'TIME' END`

func init() {
	m.Register(func(app core.App) error {
		blocks, err := app.FindCollectionByNameOrId("planned_blocks")
		if err != nil {
			return err
		}
		blocks.Fields.Add(&core.SelectField{
			Name:      "kind",
			Values:    []string{"ACTIVITY", "TIME", "PREPARATION"},
			MaxSelect: 1,
		})
		if err := app.Save(blocks); err != nil {
			return err
		}
		if _, err := app.DB().NewQuery(kindOfExistingBlocksQuery).Execute(); err != nil {
			return err
		}

		materials, err := app.FindCollectionByNameOrId("catalog_materials")
		if err != nil {
			return err
		}

		items := core.NewBaseCollection("planned_preparation_items")
		setOwnRules(items)
		items.Fields.Add(
			&core.RelationField{Name: "user", CollectionId: "_pb_users_auth_", MaxSelect: 1, Required: true, CascadeDelete: true},
			&core.RelationField{Name: "preparation", CollectionId: blocks.Id, MaxSelect: 1, Required: true, CascadeDelete: true},
			&core.RelationField{Name: "block", CollectionId: blocks.Id, MaxSelect: 1, Required: true, CascadeDelete: true},
			&core.RelationField{Name: "material", CollectionId: materials.Id, MaxSelect: 1},
			&core.TextField{Name: "label", Required: true, Max: 200},
			&core.TextField{Name: "quantity", Max: 200},
			&core.TextField{Name: "workshop", Max: 200},
			&core.BoolField{Name: "done"},
			&core.AutodateField{Name: "created", OnCreate: true},
			&core.AutodateField{Name: "updated", OnCreate: true, OnUpdate: true},
		)
		// A line is linked once per preparation: a second tap while saving creates nothing.
		items.AddIndex("idx_planned_preparation_items_line", true, "`preparation`, `block`, `workshop`, `label`", "")
		// The "upcoming activities" sheet reads what other preparations already cover of a block.
		items.AddIndex("idx_planned_preparation_items_block", false, "`block`", "")
		return app.Save(items)
	}, func(app core.App) error {
		items, err := app.FindCollectionByNameOrId("planned_preparation_items")
		if err != nil {
			return err
		}
		if err := app.Delete(items); err != nil {
			return err
		}

		blocks, err := app.FindCollectionByNameOrId("planned_blocks")
		if err != nil {
			return err
		}
		blocks.Fields.RemoveByName("kind")
		return app.Save(blocks)
	})
}
