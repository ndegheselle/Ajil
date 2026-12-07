package hooks

import (
	"testing"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

func newRun(t *testing.T, app *tests.TestApp, user string, activity string, block string) *core.Record {
	history, err := app.FindCollectionByNameOrId(historyCollection)
	if err != nil {
		t.Fatal(err)
	}
	run := core.NewRecord(history)
	run.Set("user", user)
	run.Set("activity", activity)
	run.Set("block", block)
	run.Set("state", "STARTED")
	return run
}

// Another activity by the same author: newActivity creates the author each time.
func newOtherActivity(t *testing.T, app *tests.TestApp, user string) *core.Record {
	activities, err := app.FindCollectionByNameOrId(activitiesCollection)
	if err != nil {
		t.Fatal(err)
	}
	activity := core.NewRecord(activities)
	activity.Set("name", "Course d'orientation")
	activity.Set("state", "DRAFT")
	activity.Set("user", user)
	if err := app.Save(activity); err != nil {
		t.Fatal(err)
	}
	return activity
}

func TestARunPointsAtABlockOfItsUserRunningItsActivity(t *testing.T) {
	scenarios := []struct {
		name     string
		accepted bool
		// The run is of another activity than the block's.
		otherActivity bool
		// The block is someone else's.
		othersBlock bool
	}{
		{name: "accepts the user's block running the run's activity", accepted: true},
		{name: "refuses a block running another activity", otherActivity: true},
		{name: "refuses someone else's block", othersBlock: true},
	}

	for _, scenario := range scenarios {
		t.Run(scenario.name, func(t *testing.T) {
			app := newTestApp(t)
			defer app.Cleanup()

			activity := newActivity(t, app)
			user := activity.GetString("user")
			block := newActivityBlock(t, app, activity)
			if scenario.othersBlock {
				block.Set("user", newOtherUser(t, app))
				if err := app.Save(block); err != nil {
					t.Fatal(err)
				}
			}
			ran := activity.Id
			if scenario.otherActivity {
				ran = newOtherActivity(t, app, user).Id
			}

			err := app.Save(newRun(t, app, user, ran, block.Id))
			if scenario.accepted && err != nil {
				t.Fatalf("expected it saved, got %v", err)
			}
			if !scenario.accepted && err == nil {
				t.Fatal("expected it refused")
			}
		})
	}
}

func TestARunOutlivesItsLinkToABlock(t *testing.T) {
	scenarios := []struct {
		name   string
		change func(t *testing.T, app *tests.TestApp, activity *core.Record, block *core.Record)
		linked bool
	}{
		{
			name:   "stays linked while the block moves",
			linked: true,
			change: func(t *testing.T, app *tests.TestApp, _ *core.Record, block *core.Record) {
				block.Set("label", "Renommé")
				if err := app.Save(block); err != nil {
					t.Fatal(err)
				}
			},
		},
		{
			name: "is unlinked, and kept, when the block runs another activity",
			change: func(t *testing.T, app *tests.TestApp, activity *core.Record, block *core.Record) {
				block.Set("activity", newOtherActivity(t, app, activity.GetString("user")).Id)
				if err := app.Save(block); err != nil {
					t.Fatal(err)
				}
			},
		},
		{
			name: "is unlinked, and kept, when the block is deleted",
			change: func(t *testing.T, app *tests.TestApp, _ *core.Record, block *core.Record) {
				if err := app.Delete(block); err != nil {
					t.Fatal(err)
				}
			},
		},
	}

	for _, scenario := range scenarios {
		t.Run(scenario.name, func(t *testing.T) {
			app := newTestApp(t)
			defer app.Cleanup()

			activity := newActivity(t, app)
			block := newActivityBlock(t, app, activity)
			run := newRun(t, app, activity.GetString("user"), activity.Id, block.Id)
			if err := app.Save(run); err != nil {
				t.Fatal(err)
			}

			scenario.change(t, app, activity, block)

			kept, err := app.FindRecordById(historyCollection, run.Id)
			if err != nil {
				t.Fatalf("expected the run kept, got %v", err)
			}
			if linked := kept.GetString("block") != ""; linked != scenario.linked {
				t.Fatalf("expected linked=%v, got block %q", scenario.linked, kept.GetString("block"))
			}
		})
	}
}
