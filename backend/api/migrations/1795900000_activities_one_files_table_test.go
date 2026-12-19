package migrations

import (
	"io"
	"strings"
	"testing"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

func filesTableMigration(t *testing.T) *core.Migration {
	for _, migration := range core.AppMigrations.Items() {
		if strings.Contains(migration.File, "activities_one_files_table") {
			return migration
		}
	}
	t.Fatal("migration not registered")
	return nil
}

func TestAResourceBecomesAFileOfItsStepsActivityAndKeepsWhatItStored(t *testing.T) {
	app, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer app.Cleanup()

	// The schema as it was: documents apart, and a step's resources in a collection of their own.
	if err := renameCollection(app, "activities_files", "activities_documents"); err != nil {
		t.Fatal(err)
	}
	documents, _ := app.FindCollectionByNameOrId("activities_documents")
	documents.Fields.RemoveByName("step")
	if err := app.Save(documents); err != nil {
		t.Fatal(err)
	}
	stepsCollection, _ := app.FindCollectionByNameOrId("activities_steps")
	resources := core.NewBaseCollection("steps_resources")
	resources.Fields.Add(
		&core.RelationField{Name: "step", CollectionId: stepsCollection.Id, MaxSelect: 1, Required: true, CascadeDelete: true},
		&core.TextField{Name: "name", Required: true},
		&core.FileField{Name: "file", MaxSelect: 1},
		&core.AutodateField{Name: "created", OnCreate: true},
		&core.AutodateField{Name: "updated", OnCreate: true, OnUpdate: true},
	)
	if err := app.Save(resources); err != nil {
		t.Fatal(err)
	}

	activities, _ := app.FindCollectionByNameOrId("activities")
	activity := core.NewRecord(activities)
	activity.Set("name", "Relais")
	if err := app.SaveNoValidate(activity); err != nil {
		t.Fatal(err)
	}
	step := core.NewRecord(stepsCollection)
	step.Set("activity", activity.Id)
	step.Set("kind", "CUSTOM")
	if err := app.SaveNoValidate(step); err != nil {
		t.Fatal(err)
	}
	resource := core.NewRecord(resources)
	resource.Set("step", step.Id)
	resource.Set("name", "Plan")
	resource.Set("file", "plan.pdf")
	if err := app.SaveNoValidate(resource); err != nil {
		t.Fatal(err)
	}
	named := core.NewRecord(resources)
	named.Set("step", step.Id)
	named.Set("name", "Un nom sans fichier")
	if err := app.SaveNoValidate(named); err != nil {
		t.Fatal(err)
	}
	storage, err := app.NewFilesystem()
	if err != nil {
		t.Fatal(err)
	}
	defer storage.Close()
	if err := storage.Upload([]byte("the plan"), resources.Id+"/"+resource.Id+"/plan.pdf"); err != nil {
		t.Fatal(err)
	}

	if err := filesTableMigration(t).Up(app); err != nil {
		t.Fatal(err)
	}

	if _, err := app.FindCollectionByNameOrId("steps_resources"); err == nil {
		t.Fatal("expected the resources collection gone")
	}
	file, err := app.FindRecordById("activities_files", resource.Id)
	if err != nil {
		t.Fatal(err)
	}
	if file.GetString("activity") != activity.Id || file.GetString("step") != step.Id || file.GetString("name") != "Plan" {
		t.Fatalf("expected the plan under its step and activity, got %v", file.FieldsData())
	}
	reader, err := storage.GetReader(file.BaseFilesPath() + "/plan.pdf")
	if err != nil {
		t.Fatal(err)
	}
	defer reader.Close()
	content, _ := io.ReadAll(reader)
	if string(content) != "the plan" {
		t.Fatalf("expected the stored plan copied, got %q", content)
	}
	if _, err := app.FindRecordById("activities_files", named.Id); err == nil {
		t.Fatal("expected a resource with no file left out")
	}
}
