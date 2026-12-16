package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// A catalogue material gets a `category`, so the back office can sort a long catalogue: one of a
// fixed list, or none. A material written before it has none, until an admin gives it one.
//
// The list is changed by a migration. Removing a value empties it on the materials holding it.
func init() {
	m.Register(func(app core.App) error {
		materials, err := app.FindCollectionByNameOrId("catalog_materials")
		if err != nil {
			return err
		}
		materials.Fields.Add(&core.SelectField{
			Name:      "category",
			MaxSelect: 1,
			Values: []string{
				"SPORT",
				"GAMES",
				"STATIONERY",
				"CRAFT",
				"KITCHEN",
				"COSTUME",
				"NATURE",
				"MEDIA",
				"OTHER",
			},
		})
		return app.Save(materials)
	}, func(app core.App) error {
		materials, err := app.FindCollectionByNameOrId("catalog_materials")
		if err != nil {
			return err
		}
		materials.Fields.RemoveByName("category")
		return app.Save(materials)
	})
}
