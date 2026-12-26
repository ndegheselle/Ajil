package hooks

import (
	"testing"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"

	_ "backend/migrations"
)

func playDuration(t *testing.T, app *tests.TestApp, id string) int {
	activity, err := app.FindRecordById(activitiesCollection, id)
	if err != nil {
		t.Fatal(err)
	}
	return activity.GetInt("play_duration")
}

func TestKeepsThePlayDurationAsTheSumOfTheStepsPlayed(t *testing.T) {
	app, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer app.Cleanup()
	registerDefaultRole(app)
	registerActivityDuration(app)
	activity := newActivity(t, app)

	steps, err := app.FindCollectionByNameOrId(stepsCollection)
	if err != nil {
		t.Fatal(err)
	}
	addStep := func(kind string, minutes int) *core.Record {
		step := core.NewRecord(steps)
		step.Set("activity", activity.Id)
		step.Set("kind", kind)
		step.Set("duration", minutes)
		// Only the sum is under test: the step's other required fields do not matter.
		if err := app.SaveNoValidate(step); err != nil {
			t.Fatal(err)
		}
		return step
	}

	addStep("PREPARE", 15)
	played := addStep("CUSTOM", 20)
	addStep("CONCLUSION", 5)
	if got := playDuration(t, app, activity.Id); got != 25 {
		t.Fatalf("after adding steps: %d", got)
	}

	if err := app.Delete(played); err != nil {
		t.Fatal(err)
	}
	if got := playDuration(t, app, activity.Id); got != 5 {
		t.Fatalf("after deleting a step: %d", got)
	}

	// What a client sends is overwritten.
	record, err := app.FindRecordById(activitiesCollection, activity.Id)
	if err != nil {
		t.Fatal(err)
	}
	record.Set("play_duration", 999)
	if err := app.SaveNoValidate(record); err != nil {
		t.Fatal(err)
	}
	if got := playDuration(t, app, activity.Id); got != 5 {
		t.Fatalf("after saving the activity: %d", got)
	}
}
