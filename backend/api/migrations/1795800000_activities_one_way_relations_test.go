package migrations

import (
	"strings"
	"testing"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

func oneWayMigration(t *testing.T) *core.Migration {
	for _, migration := range core.AppMigrations.Items() {
		if strings.Contains(migration.File, "activities_one_way_relations") {
			return migration
		}
	}
	t.Fatal("migration not registered")
	return nil
}

func TestAStepTakesItsPlaceInTheListAndOneLeftOutComesLast(t *testing.T) {
	app, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer app.Cleanup()

	// The schema as it was: the activity lists its steps, which have no order.
	stepsCollection, _ := app.FindCollectionByNameOrId("activities_steps")
	stepsCollection.Fields.RemoveByName("order")
	if err := app.Save(stepsCollection); err != nil {
		t.Fatal(err)
	}
	activities, _ := app.FindCollectionByNameOrId("activities")
	activities.Fields.Add(&core.RelationField{Name: "steps", CollectionId: stepsCollection.Id, MaxSelect: 999})
	if err := app.Save(activities); err != nil {
		t.Fatal(err)
	}

	activity := core.NewRecord(activities)
	activity.Set("name", "Relais")
	if err := app.SaveNoValidate(activity); err != nil {
		t.Fatal(err)
	}
	step := func() string {
		record := core.NewRecord(stepsCollection)
		record.Set("activity", activity.Id)
		record.Set("kind", "CUSTOM")
		if err := app.SaveNoValidate(record); err != nil {
			t.Fatal(err)
		}
		return record.Id
	}
	first, second, leftOut := step(), step(), step()
	activity.Set("steps", []string{second, first})
	if err := app.SaveNoValidate(activity); err != nil {
		t.Fatal(err)
	}

	if err := oneWayMigration(t).Up(app); err != nil {
		t.Fatal(err)
	}

	ordered, err := app.FindRecordsByFilter("activities_steps", "activity = {:id}", "order", 0, 0, map[string]any{"id": activity.Id})
	if err != nil {
		t.Fatal(err)
	}
	var got []string
	for _, record := range ordered {
		got = append(got, record.Id)
	}
	if want := []string{second, first, leftOut}; strings.Join(got, ",") != strings.Join(want, ",") {
		t.Fatalf("expected the steps %v, got %v", want, got)
	}
}
