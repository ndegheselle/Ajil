package migrations

import (
	"slices"
	"strings"
	"testing"

	"github.com/pocketbase/dbx"
	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

// An app with the schema as it was before one `tags` relation: a relation per kind, the
// practices, and IDEAL_FOR tags. It has no tag.
func appWithTagRelations(t *testing.T) *tests.TestApp {
	app, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	// The tags the migration made from the practices: it is to make them again.
	if _, err := app.DB().Delete("catalog_tags", nil).Execute(); err != nil {
		t.Fatal(err)
	}
	tags, _ := app.FindCollectionByNameOrId("catalog_tags")
	tags.Fields.GetByName("type").(*core.SelectField).Values = []string{"THEME", "IMAGINARY", "GOAL", "IDEAL_FOR"}
	if err := app.Save(tags); err != nil {
		t.Fatal(err)
	}
	activities, _ := app.FindCollectionByNameOrId("activities")
	activities.Fields.RemoveByName("tags")
	for _, relation := range tagRelations {
		activities.Fields.Add(&core.RelationField{Name: relation, CollectionId: tags.Id, MaxSelect: 999})
	}
	activities.Fields.Add(&core.SelectField{Name: "practices", MaxSelect: 6, Values: slices.Sorted(func(yield func(string) bool) {
		for practice := range practiceThemes {
			if !yield(practice) {
				return
			}
		}
	})})
	if err := app.Save(activities); err != nil {
		t.Fatal(err)
	}
	return app
}

func tagsMigration(t *testing.T) *core.Migration {
	for _, migration := range core.AppMigrations.Items() {
		if strings.Contains(migration.File, "activities_one_tags_relation") {
			return migration
		}
	}
	t.Fatal("migration not registered")
	return nil
}

func TestOneTagsRelationTakesEveryKindAndThePracticesAsThemes(t *testing.T) {
	app := appWithTagRelations(t)
	defer app.Cleanup()

	tags, _ := app.FindCollectionByNameOrId("catalog_tags")
	tag := func(kind, slug string) string {
		record := core.NewRecord(tags)
		record.Set("type", kind)
		record.Set("slug", slug)
		record.Set("name", slug)
		if err := app.Save(record); err != nil {
			t.Fatal(err)
		}
		return record.Id
	}
	cooking := tag("THEME", "cuisine")
	smallGroupGoal, smallGroupIdeal := tag("GOAL", "petit-groupe"), tag("IDEAL_FOR", "petit-groupe")
	bigGroup := tag("IDEAL_FOR", "grand-groupe")

	activities, _ := app.FindCollectionByNameOrId("activities")
	activity := core.NewRecord(activities)
	activity.Set("name", "Biscuits")
	activity.Set("theme_tags", []string{cooking})
	activity.Set("goal_tags", []string{smallGroupGoal})
	activity.Set("ideal_for_tags", []string{smallGroupIdeal, bigGroup})
	activity.Set("practices", []string{"COOKING", "MUSIC"})
	if err := app.SaveNoValidate(activity); err != nil {
		t.Fatal(err)
	}

	if err := tagsMigration(t).Up(app); err != nil {
		t.Fatal(err)
	}

	music, err := app.FindFirstRecordByFilter("catalog_tags", "type = 'THEME' && slug = 'musique'")
	if err != nil {
		t.Fatalf("expected a theme made from the music practice: %v", err)
	}
	stored, _ := app.FindRecordById("activities", activity.Id)
	got := stored.GetStringSlice("tags")
	want := []string{cooking, smallGroupGoal, bigGroup, music.Id}
	if !sameItems(got, want) {
		t.Fatalf("expected the tags %v, each once, got %v", want, got)
	}

	if _, err := app.FindRecordById("catalog_tags", smallGroupIdeal); err == nil {
		t.Fatal("expected the ideal-for tag merged into the goal of its slug, and gone")
	}
	turned, _ := app.FindRecordById("catalog_tags", bigGroup)
	if turned.GetString("type") != "GOAL" {
		t.Fatalf("expected the ideal-for tag turned goal, got %s", turned.GetString("type"))
	}
	var left int
	_ = app.DB().Select("count(*)").From("catalog_tags").Where(dbx.HashExp{"type": "IDEAL_FOR"}).Row(&left)
	if left != 0 {
		t.Fatalf("expected no ideal-for tag left, got %d", left)
	}
}

func sameItems(got, want []string) bool {
	return len(got) == len(want) && slices.Equal(slices.Sorted(slices.Values(got)), slices.Sorted(slices.Values(want)))
}
