package migrations

import (
	"strings"
	"testing"
	"time"

	"github.com/pocketbase/dbx"
	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

// The migration moving preparation onto the activity block, to run again on old data.
func preparationMigration(t *testing.T) *core.Migration {
	for _, migration := range core.AppMigrations.Items() {
		if strings.Contains(migration.File, "preparation_on_the_activity_block") {
			return migration
		}
	}
	t.Fatal("migration not registered")
	return nil
}

func TestPreparationBlocksHandTheirTicksToTheirActivityBlocks(t *testing.T) {
	app, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer app.Cleanup()
	migration := preparationMigration(t)
	if err := migration.Down(app); err != nil {
		t.Fatal(err)
	}

	users, _ := app.FindCollectionByNameOrId("users")
	user := core.NewRecord(users)
	user.SetEmail("user@test.local")
	user.SetPassword("Passw0rd1234")
	user.Set("role", "USER")
	if err := app.Save(user); err != nil {
		t.Fatal(err)
	}
	blocks, _ := app.FindCollectionByNameOrId("planned_blocks")
	start := time.Date(2026, 12, 12, 9, 0, 0, 0, time.UTC)
	block := func(kind string) *core.Record {
		record := core.NewRecord(blocks)
		record.Set("user", user.Id)
		record.Set("kind", kind)
		record.Set("label", kind)
		record.Set("start", start)
		record.Set("end", start.Add(time.Hour))
		if err := app.SaveNoValidate(record); err != nil {
			t.Fatal(err)
		}
		return record
	}
	activity, shopping, packing := block("ACTIVITY"), block("PREPARATION"), block("PREPARATION")
	items, _ := app.FindCollectionByNameOrId("planned_preparation_items")
	item := func(preparation *core.Record, label string, done bool) {
		record := core.NewRecord(items)
		record.Set("user", user.Id)
		record.Set("preparation", preparation.Id)
		record.Set("block", activity.Id)
		record.Set("label", label)
		record.Set("done", done)
		if err := app.SaveNoValidate(record); err != nil {
			t.Fatal(err)
		}
	}
	item(shopping, "Foulards", true)
	item(packing, "Foulards", true) // bought, then packed: one tick now
	item(shopping, "Cartes", false)

	if err := migration.Up(app); err != nil {
		t.Fatal(err)
	}

	ticked, err := app.FindAllRecords("planned_preparation_items")
	if err != nil {
		t.Fatal(err)
	}
	if len(ticked) != 1 || ticked[0].GetString("label") != "Foulards" || ticked[0].GetString("kind") != "MATERIAL" ||
		ticked[0].GetString("block") != activity.Id {
		t.Fatalf("expected Foulards ticked once on the activity block, got %v", ticked)
	}
	left, err := app.FindAllRecords("planned_blocks", dbx.HashExp{"kind": "PREPARATION"})
	if err != nil {
		t.Fatal(err)
	}
	if len(left) != 0 {
		t.Fatalf("expected no preparation block left, got %d", len(left))
	}
	if _, err := app.FindRecordById("planned_blocks", activity.Id); err != nil {
		t.Fatalf("expected the activity block kept, got %v", err)
	}
}
