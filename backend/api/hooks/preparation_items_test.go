package hooks

import (
	"testing"
	"time"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

var blockStart = time.Date(2026, 12, 12, 18, 0, 0, 0, time.UTC)

// [activity]'s block, read back as an update request reads it:
// the record a save returns does not hold its saved state as its original.
func newActivityBlock(t *testing.T, app *tests.TestApp, activity *core.Record) *core.Record {
	block := newPlannedBlock(t, app, activity, blockStart, blockStart.Add(time.Hour))
	block.Set("kind", "ACTIVITY")
	if err := app.Save(block); err != nil {
		t.Fatal(err)
	}
	saved, err := app.FindRecordById(plannedBlocksCollection, block.Id)
	if err != nil {
		t.Fatal(err)
	}
	return saved
}

// A ticked line of [block]'s material, for [user].
func newPreparationItem(t *testing.T, app *tests.TestApp, user string, block string) *core.Record {
	items, err := app.FindCollectionByNameOrId(preparationItemsCollection)
	if err != nil {
		t.Fatal(err)
	}
	record := core.NewRecord(items)
	record.Set("user", user)
	record.Set("block", block)
	record.Set("kind", "MATERIAL")
	record.Set("label", "Foulards")
	record.Set("quantity", "4")
	return record
}

func newOtherUser(t *testing.T, app *tests.TestApp) string {
	users, err := app.FindCollectionByNameOrId(usersCollection)
	if err != nil {
		t.Fatal(err)
	}
	user := core.NewRecord(users)
	user.SetEmail("other@test.local")
	user.SetPassword("Passw0rd1234")
	if err := app.Save(user); err != nil {
		t.Fatal(err)
	}
	return user.Id
}

func TestAPreparationItemTicksALineOfTheUsersOwnActivityBlock(t *testing.T) {
	scenarios := []struct {
		name     string
		accepted bool
		others   bool
		named    bool
	}{
		{name: "accepts an activity block of its user's", accepted: true},
		{name: "refuses someone else's activity block", others: true},
		{name: "refuses a named time", named: true},
	}

	for _, scenario := range scenarios {
		t.Run(scenario.name, func(t *testing.T) {
			app := newTestApp(t)
			defer app.Cleanup()

			activity := newActivity(t, app)
			user := activity.GetString("user")
			block := newActivityBlock(t, app, activity)
			if scenario.others {
				block.Set("user", newOtherUser(t, app))
			}
			if scenario.named {
				block.Set("kind", "TIME")
			}
			if err := app.Save(block); err != nil {
				t.Fatal(err)
			}

			err := app.Save(newPreparationItem(t, app, user, block.Id))
			if scenario.accepted && err != nil {
				t.Fatalf("expected it saved, got %v", err)
			}
			if !scenario.accepted && err == nil {
				t.Fatal("expected it refused")
			}
		})
	}
}

func TestPreparationItemsFollowTheirBlocks(t *testing.T) {
	scenarios := []struct {
		name   string
		change func(t *testing.T, app *tests.TestApp, activity *core.Record, block *core.Record)
		kept   bool
	}{
		{
			name: "keeps them when the block moves",
			change: func(t *testing.T, app *tests.TestApp, _ *core.Record, block *core.Record) {
				block.Set("start", blockStart.Add(24*time.Hour))
				block.Set("end", blockStart.Add(25*time.Hour))
				if err := app.Save(block); err != nil {
					t.Fatal(err)
				}
			},
			kept: true,
		},
		{
			name: "keeps them when the activity is deleted, as the block keeps its label",
			change: func(t *testing.T, app *tests.TestApp, activity *core.Record, _ *core.Record) {
				if err := app.Delete(activity); err != nil {
					t.Fatal(err)
				}
			},
			kept: true,
		},
		{
			name: "deletes them when the block runs another activity",
			change: func(t *testing.T, app *tests.TestApp, activity *core.Record, block *core.Record) {
				block.Set("activity", newOtherActivity(t, app, activity.GetString("user")).Id)
				if err := app.Save(block); err != nil {
					t.Fatal(err)
				}
			},
		},
		{
			name: "deletes them with the activity block",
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
			user := activity.GetString("user")
			block := newActivityBlock(t, app, activity)
			item := newPreparationItem(t, app, user, block.Id)
			if err := app.Save(item); err != nil {
				t.Fatal(err)
			}

			scenario.change(t, app, activity, block)

			_, err := app.FindRecordById(preparationItemsCollection, item.Id)
			if scenario.kept && err != nil {
				t.Fatalf("expected the item kept, got %v", err)
			}
			if !scenario.kept && err == nil {
				t.Fatal("expected the item deleted")
			}
		})
	}
}

func TestABlockTicksALineOnce(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()

	activity := newActivity(t, app)
	user := activity.GetString("user")
	block := newActivityBlock(t, app, activity)
	if err := app.Save(newPreparationItem(t, app, user, block.Id)); err != nil {
		t.Fatal(err)
	}

	if err := app.Save(newPreparationItem(t, app, user, block.Id)); err == nil {
		t.Fatal("expected the second tick refused")
	}

	// A set-up step of the same name is another line.
	step := newPreparationItem(t, app, user, block.Id)
	step.Set("kind", "SETUP")
	if err := app.Save(step); err != nil {
		t.Fatalf("expected a set-up step ticked, got %v", err)
	}
}
