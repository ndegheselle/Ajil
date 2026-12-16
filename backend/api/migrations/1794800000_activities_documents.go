package migrations

import (
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// An activity gets documents of its own: the files to print before running it, which belong to
// no step. `activities_documents` holds them, a name and a file each, and `activities.documents`
// lists them in order, as `activities.workshops` lists the stations.
//
// A document belongs to one activity and goes with it. The list does not cascade: a cascading
// relation would delete the activity once its last document went. The editor deletes a document
// it takes off the list itself, after saving the list.
//
// Read as openly as a step's resources, written by admins only, as everything the editor writes.
// Forward only: undoing it is a new migration.
func init() {
	m.Register(func(app core.App) error {
		activities, err := app.FindCollectionByNameOrId("activities")
		if err != nil {
			return err
		}

		documents := core.NewBaseCollection("activities_documents")
		open, admin := "", adminWriteRule
		documents.ListRule, documents.ViewRule = &open, &open
		documents.CreateRule, documents.UpdateRule, documents.DeleteRule = &admin, &admin, &admin
		documents.Fields.Add(
			&core.RelationField{Name: "activity", CollectionId: activities.Id, MaxSelect: 1, Required: true, CascadeDelete: true},
			&core.TextField{Name: "name", Max: 200},
			&core.FileField{Name: "file", MaxSelect: 1, Required: true},
			&core.AutodateField{Name: "created", OnCreate: true},
			&core.AutodateField{Name: "updated", OnCreate: true, OnUpdate: true},
		)
		if err := app.Save(documents); err != nil {
			return err
		}

		activities.Fields.Add(&core.RelationField{Name: "documents", CollectionId: documents.Id, MaxSelect: 999})
		return app.Save(activities)
	}, nil)
}
