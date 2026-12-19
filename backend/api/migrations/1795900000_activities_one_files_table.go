package migrations

import (
	"github.com/pocketbase/dbx"
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// An activity's files are one collection: `activities_files`. A file names its activity, and a
// step when it is that step's resource; a file with no step is a document of the activity. The two
// collections held the same thing, a name and a file, and only differed by their owner.
//
// `activities_documents` is renamed, so its records and their stored files stay where they are,
// and gets the `step`. Each `steps_resources` record is copied into it under the same id, with its
// step's activity, and its file copied to the new collection's storage before the old collection
// goes. A resource with no file is not copied: it was a name alone, which nothing showed. A name
// keeps its first 200 characters, the documents' limit.
//
// Forward only: undoing it is a new migration.
func init() {
	m.Register(func(app core.App) error {
		if err := renameCollection(app, "activities_documents", "activities_files"); err != nil {
			return err
		}

		files, err := app.FindCollectionByNameOrId("activities_files")
		if err != nil {
			return err
		}
		steps, err := app.FindCollectionByNameOrId("activities_steps")
		if err != nil {
			return err
		}
		files.Fields.Add(&core.RelationField{Name: "step", CollectionId: steps.Id, MaxSelect: 1, CascadeDelete: true})
		if err := app.Save(files); err != nil {
			return err
		}

		resources, err := app.FindCollectionByNameOrId("steps_resources")
		if err != nil {
			return err
		}
		if err := copyResources(app, resources, files); err != nil {
			return err
		}
		return app.Delete(resources)
	}, nil)
}

// copyResources writes each resource as a file of its step's activity, and copies what it stored.
func copyResources(app core.App, resources *core.Collection, files *core.Collection) error {
	var rows []struct {
		Id       string `db:"id"`
		Step     string `db:"step"`
		Activity string `db:"activity"`
		Name     string `db:"name"`
		File     string `db:"file"`
		Created  string `db:"created"`
		Updated  string `db:"updated"`
	}
	err := app.DB().NewQuery(`
		SELECT r.id, r.step, s.activity, substr(r.name, 1, 200) AS name, r.file, r.created, r.updated
		FROM steps_resources r JOIN activities_steps s ON s.id = r.step
		WHERE r.file != ''`).All(&rows)
	if err != nil {
		return err
	}

	storage, err := app.NewFilesystem()
	if err != nil {
		return err
	}
	defer storage.Close()

	for _, row := range rows {
		from := resources.Id + "/" + row.Id + "/" + row.File
		to := files.Id + "/" + row.Id + "/" + row.File
		// A file already missing from the storage stays missing: its record is copied all the same.
		stored, err := storage.Exists(from)
		if err != nil {
			return err
		}
		if stored {
			if err := storage.Copy(from, to); err != nil {
				return err
			}
		}

		_, err = app.DB().Insert("activities_files", dbx.Params{
			"id":       row.Id,
			"activity": row.Activity,
			"step":     row.Step,
			"name":     row.Name,
			"file":     row.File,
			"created":  row.Created,
			"updated":  row.Updated,
		}).Execute()
		if err != nil {
			return err
		}
	}
	return nil
}
