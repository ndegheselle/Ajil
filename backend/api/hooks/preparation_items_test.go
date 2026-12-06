package hooks

import (
	"testing"
	"time"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

var preparationStart = time.Date(2026, 12, 10, 18, 0, 0, 0, time.UTC)

// A preparation block of [user]'s, an hour long.
func newPreparationBlock(t *testing.T, app *tests.TestApp, user string) *core.Record {
	blocks, err := app.FindCollectionByNameOrId(plannedBlocksCollection)
	if err != nil {
		t.Fatal(err)
	}
	record := core.NewRecord(blocks)
	record.Set("user", user)
	record.Set("kind", "PREPARATION")
	record.Set("label", "Courses")
	record.Set("start", preparationStart)
	record.Set("end", preparationStart.Add(time.Hour))
	if err := app.Save(record); err != nil {
		t.Fatal(err)
	}
	return record
}

// [activity]'s block, two days after the preparation, read back as an update request reads it:
// the record a save returns does not hold its saved state as its original.
func newActivityBlock(t *testing.T, app *tests.TestApp, activity *core.Record) *core.Record {
	start := preparationStart.Add(48 * time.Hour)
	block := newPlannedBlock(t, app, activity, start, start.Add(time.Hour))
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

func newPreparationItem(t *testing.T, app *tests.TestApp, user string, preparation string, block string) *core.Record {
	items, err := app.FindCollectionByNameOrId(preparationItemsCollection)
	if err != nil {
		t.Fatal(err)
	}
	record := core.NewRecord(items)
	record.Set("user", user)
	record.Set("preparation", preparation)
	record.Set("block", block)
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

func TestAPreparationItemLinksTheUsersOwnBlocks(t *testing.T) {
	scenarios := []struct {
		name     string
		accepted bool
		// Which of the two blocks the item is given as its preparation, then as its block.
		swap bool
		// Whose blocks they are: the item's user's, or someone else's.
		othersPreparation bool
		othersBlock       bool
	}{
		{name: "accepts a preparation block and an activity block of its user's", accepted: true},
		{name: "refuses an activity block as its preparation, and a preparation as its block", swap: true},
		{name: "refuses someone else's preparation block", othersPreparation: true},
		{name: "refuses someone else's activity block", othersBlock: true},
	}

	for _, scenario := range scenarios {
		t.Run(scenario.name, func(t *testing.T) {
			app := newTestApp(t)
			defer app.Cleanup()

			activity := newActivity(t, app)
			user := activity.GetString("user")
			other := newOtherUser(t, app)

			preparationOwner := user
			if scenario.othersPreparation {
				preparationOwner = other
			}
			preparation := newPreparationBlock(t, app, preparationOwner)
			block := newActivityBlock(t, app, activity)
			if scenario.othersBlock {
				block.Set("user", other)
				if err := app.Save(block); err != nil {
					t.Fatal(err)
				}
			}

			first, second := preparation.Id, block.Id
			if scenario.swap {
				first, second = second, first
			}
			err := app.Save(newPreparationItem(t, app, user, first, second))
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
	// A second activity, by the same author: newActivity creates the author each time.
	otherActivity := func(t *testing.T, app *tests.TestApp, user string) *core.Record {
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

	scenarios := []struct {
		name   string
		change func(t *testing.T, app *tests.TestApp, activity *core.Record, block *core.Record, preparation *core.Record)
		kept   bool
	}{
		{
			name: "keeps them when the block moves",
			change: func(t *testing.T, app *tests.TestApp, _ *core.Record, block *core.Record, _ *core.Record) {
				block.Set("start", preparationStart.Add(72*time.Hour))
				block.Set("end", preparationStart.Add(73*time.Hour))
				if err := app.Save(block); err != nil {
					t.Fatal(err)
				}
			},
			kept: true,
		},
		{
			name: "keeps them when the activity is deleted, as the block keeps its label",
			change: func(t *testing.T, app *tests.TestApp, activity *core.Record, _ *core.Record, _ *core.Record) {
				if err := app.Delete(activity); err != nil {
					t.Fatal(err)
				}
			},
			kept: true,
		},
		{
			name: "deletes them when the block runs another activity",
			change: func(t *testing.T, app *tests.TestApp, activity *core.Record, block *core.Record, _ *core.Record) {
				block.Set("activity", otherActivity(t, app, activity.GetString("user")).Id)
				if err := app.Save(block); err != nil {
					t.Fatal(err)
				}
			},
		},
		{
			name: "deletes them with the activity block",
			change: func(t *testing.T, app *tests.TestApp, _ *core.Record, block *core.Record, _ *core.Record) {
				if err := app.Delete(block); err != nil {
					t.Fatal(err)
				}
			},
		},
		{
			name: "deletes them with the preparation block",
			change: func(t *testing.T, app *tests.TestApp, _ *core.Record, _ *core.Record, preparation *core.Record) {
				if err := app.Delete(preparation); err != nil {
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
			preparation := newPreparationBlock(t, app, user)
			block := newActivityBlock(t, app, activity)
			item := newPreparationItem(t, app, user, preparation.Id, block.Id)
			if err := app.Save(item); err != nil {
				t.Fatal(err)
			}

			scenario.change(t, app, activity, block, preparation)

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

func TestAPreparationLinksALineOnce(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()

	activity := newActivity(t, app)
	user := activity.GetString("user")
	preparation := newPreparationBlock(t, app, user)
	block := newActivityBlock(t, app, activity)
	if err := app.Save(newPreparationItem(t, app, user, preparation.Id, block.Id)); err != nil {
		t.Fatal(err)
	}

	if err := app.Save(newPreparationItem(t, app, user, preparation.Id, block.Id)); err == nil {
		t.Fatal("expected the second link refused")
	}

	// Another preparation can link the same line: bought on Thursday, packed on Friday.
	packing := newPreparationBlock(t, app, user)
	if err := app.Save(newPreparationItem(t, app, user, packing.Id, block.Id)); err != nil {
		t.Fatalf("expected it linked from another preparation, got %v", err)
	}
}
