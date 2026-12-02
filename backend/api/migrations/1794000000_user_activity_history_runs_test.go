package migrations

import (
	"testing"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

// An app with every migration, a user and an activity, and a run of it saved for the user.
func newHistoryTestApp(t testing.TB) (*tests.TestApp, func(state string) error) {
	app, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}

	users, err := app.FindCollectionByNameOrId("users")
	if err != nil {
		t.Fatal(err)
	}
	user := core.NewRecord(users)
	user.SetEmail("user@test.local")
	user.SetPassword("Passw0rd1234")
	user.SetVerified(true)
	user.Set("role", "USER")
	if err := app.Save(user); err != nil {
		t.Fatal(err)
	}

	activities, err := app.FindCollectionByNameOrId("activities")
	if err != nil {
		t.Fatal(err)
	}
	activity := core.NewRecord(activities)
	activity.Set("name", "Activity")
	// Only the history is under test: the activity's required fields do not matter.
	if err := app.SaveNoValidate(activity); err != nil {
		t.Fatal(err)
	}

	history, err := app.FindCollectionByNameOrId("user_activity_history")
	if err != nil {
		t.Fatal(err)
	}
	saveRun := func(state string) error {
		run := core.NewRecord(history)
		run.Set("user", user.Id)
		run.Set("activity", activity.Id)
		run.Set("state", state)
		return app.Save(run)
	}
	return app, saveRun
}

func TestKeepsEveryRunOfAnActivity(t *testing.T) {
	app, saveRun := newHistoryTestApp(t)
	defer app.Cleanup()

	for _, state := range []string{"FINISHED", "STARTED"} {
		if err := saveRun(state); err != nil {
			t.Fatalf("saving a %s run: %v", state, err)
		}
	}
}

func TestRefusesARunWithoutState(t *testing.T) {
	app, saveRun := newHistoryTestApp(t)
	defer app.Cleanup()

	if err := saveRun(""); err == nil {
		t.Fatal("a run without a state was saved")
	}
}
