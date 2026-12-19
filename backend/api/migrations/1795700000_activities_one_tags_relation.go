package migrations

import (
	"encoding/json"
	"slices"

	"github.com/pocketbase/dbx"
	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// An activity links its tags through one relation, `tags`, in place of one per kind: the kind is
// the tag's own `type`, so the relations only said it again. Three kinds are left:
//   - a workshop's practices (`practices`) become themes, one THEME tag per practice;
//   - what an activity is ideal for becomes goals: an IDEAL_FOR tag turns GOAL, or merges into the
//     GOAL tag of the same slug when there is one.
//
// Forward only: undoing it is a new migration.

// The THEME tag each practice becomes, by the name the back office gave it.
var practiceThemes = map[string]string{
	"MANUAL_CREATION": "Création manuelle",
	"EXPRESSION":      "Expression",
	"COOKING":         "Cuisine",
	"OBSERVATION":     "Observation",
	"MUSIC":           "Musique",
	"EXPERIMENTATION": "Expérimentation",
}

var tagRelations = []string{"theme_tags", "imaginary_tags", "goal_tags", "ideal_for_tags"}

func init() {
	m.Register(func(app core.App) error {
		tagsCollection, err := app.FindCollectionByNameOrId("catalog_tags")
		if err != nil {
			return err
		}

		themeOfPractice, err := practiceThemeTags(app, tagsCollection)
		if err != nil {
			return err
		}
		mergedGoals, err := idealForAsGoals(app)
		if err != nil {
			return err
		}

		activities, err := app.FindCollectionByNameOrId("activities")
		if err != nil {
			return err
		}
		activities.Fields.Add(&core.RelationField{
			Name:         "tags",
			CollectionId: tagsCollection.Id,
			MaxSelect:    999,
		})
		if err := app.Save(activities); err != nil {
			return err
		}

		if err := copyTags(app, themeOfPractice, mergedGoals); err != nil {
			return err
		}

		for _, field := range append(slices.Clone(tagRelations), "practices") {
			activities.Fields.RemoveByName(field)
		}
		if err := app.Save(activities); err != nil {
			return err
		}

		for merged := range mergedGoals {
			if _, err := app.DB().Delete("catalog_tags", dbx.HashExp{"id": merged}).Execute(); err != nil {
				return err
			}
		}
		tagsCollection.Fields.GetByName("type").(*core.SelectField).Values = []string{"THEME", "IMAGINARY", "GOAL"}
		return app.Save(tagsCollection)
	}, nil)
}

// practiceThemeTags finds or creates the THEME tag of each practice, and returns their ids by
// practice.
func practiceThemeTags(app core.App, tags *core.Collection) (map[string]string, error) {
	ids := map[string]string{}
	for practice, name := range practiceThemes {
		slug := slugOf(name)
		existing, err := app.FindFirstRecordByFilter(tags, "type = 'THEME' && slug = {:slug}", dbx.Params{"slug": slug})
		if err == nil {
			ids[practice] = existing.Id
			continue
		}
		tag := core.NewRecord(tags)
		tag.Set("type", "THEME")
		tag.Set("slug", slug)
		tag.Set("name", name)
		if err := app.Save(tag); err != nil {
			return nil, err
		}
		ids[practice] = tag.Id
	}
	return ids, nil
}

// idealForAsGoals turns the IDEAL_FOR tags into GOAL ones. One whose slug a GOAL tag already
// holds cannot: it is returned, by id, with the GOAL tag that takes its place.
func idealForAsGoals(app core.App) (map[string]string, error) {
	var idealFor []struct {
		Id   string `db:"id"`
		Slug string `db:"slug"`
		Goal string `db:"goal"`
	}
	err := app.DB().NewQuery(`SELECT ideal.id, ideal.slug, COALESCE(goal.id, '') AS goal
		FROM catalog_tags ideal
		LEFT JOIN catalog_tags goal ON goal.type = 'GOAL' AND goal.slug = ideal.slug
		WHERE ideal.type = 'IDEAL_FOR'`).All(&idealFor)
	if err != nil {
		return nil, err
	}

	merged := map[string]string{}
	for _, tag := range idealFor {
		if tag.Goal != "" {
			merged[tag.Id] = tag.Goal
			continue
		}
		if _, err := app.DB().Update("catalog_tags", dbx.Params{"type": "GOAL"}, dbx.HashExp{"id": tag.Id}).Execute(); err != nil {
			return nil, err
		}
	}
	return merged, nil
}

// copyTags fills each activity's `tags` from its four relations and its practices, each tag
// once. It writes the column directly: saving the record would run the activity's hooks.
func copyTags(app core.App, themeOfPractice map[string]string, mergedGoals map[string]string) error {
	var rows []struct {
		Id        string `db:"id"`
		Theme     string `db:"theme_tags"`
		Imaginary string `db:"imaginary_tags"`
		Goal      string `db:"goal_tags"`
		IdealFor  string `db:"ideal_for_tags"`
		Practices string `db:"practices"`
	}
	err := app.DB().NewQuery(`SELECT id, theme_tags, imaginary_tags, goal_tags, ideal_for_tags, practices
		FROM activities`).All(&rows)
	if err != nil {
		return err
	}

	for _, row := range rows {
		var tags []string
		add := func(ids ...string) {
			for _, id := range ids {
				if merged, ok := mergedGoals[id]; ok {
					id = merged
				}
				if id != "" && !slices.Contains(tags, id) {
					tags = append(tags, id)
				}
			}
		}
		for _, column := range []string{row.Theme, row.Imaginary, row.Goal, row.IdealFor} {
			add(jsonList(column)...)
		}
		for _, practice := range jsonList(row.Practices) {
			add(themeOfPractice[practice])
		}

		stored, err := json.Marshal(append([]string{}, tags...))
		if err != nil {
			return err
		}
		_, err = app.DB().Update("activities", dbx.Params{"tags": string(stored)}, dbx.HashExp{"id": row.Id}).Execute()
		if err != nil {
			return err
		}
	}
	return nil
}

// jsonList reads a multiple field as SQLite holds it: a JSON list, or nothing.
func jsonList(column string) []string {
	var values []string
	_ = json.Unmarshal([]byte(column), &values)
	return values
}
