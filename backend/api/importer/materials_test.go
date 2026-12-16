package importer

import (
	"testing"

	"github.com/pocketbase/pocketbase/core"
)

// An activity record with only what the collection requires.
func anActivity(t *testing.T, app core.App, name string) string {
	t.Helper()
	admin, err := app.FindAuthRecordByEmail("users", "admin@test.local")
	if err != nil {
		t.Fatal(err)
	}
	record, err := newRecord(app, "activities")
	if err != nil {
		t.Fatal(err)
	}
	record.Set("name", name)
	record.Set("user", admin.Id)
	record.Set("state", "DRAFT")
	record.Set("description", "<p>"+name+"</p>")
	if err := app.Save(record); err != nil {
		t.Fatal(err)
	}
	return record.Id
}

func ficheNaming(names ...string) *fiche {
	file := &fiche{}
	for _, name := range names {
		file.Materials = append(file.Materials, struct {
			Name     string `json:"name"`
			Quantity string `json:"quantity"`
		}{Name: name})
	}
	return file
}

func scopeOf(t *testing.T, app core.App, name string) string {
	t.Helper()
	record, err := app.FindFirstRecordByData("catalog_materials", "name", name)
	if err != nil {
		t.Fatal(err)
	}
	return record.GetString("activity")
}

func TestAMaterialNewToTheCatalogueIsTheImportedActivitysOwn(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()
	activity := anActivity(t, app, "Les phares")
	references := &catalogues{materials: map[string]string{}}

	if _, err := writeMaterials(app, activity, ficheNaming("Lampe frontale"), references); err != nil {
		t.Fatal(err)
	}

	if scope := scopeOf(t, app, "Lampe frontale"); scope != activity {
		t.Fatalf("expected the new material to belong to the activity, got %q", scope)
	}
}

func TestACommonMaterialStaysCommon(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()
	activity := anActivity(t, app, "Les phares")
	common, _ := newRecord(app, "catalog_materials")
	common.Set("name", "Boussole")
	if err := app.Save(common); err != nil {
		t.Fatal(err)
	}
	references := &catalogues{materials: map[string]string{"boussole": common.Id}}

	if _, err := writeMaterials(app, activity, ficheNaming("Boussole"), references); err != nil {
		t.Fatal(err)
	}

	if scope := scopeOf(t, app, "Boussole"); scope != "" {
		t.Fatalf("expected the existing material left common, got %q", scope)
	}
}

func TestAnotherActivitysMaterialBecomesCommonOnceASecondActivityUsesIt(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()
	first := anActivity(t, app, "Les phares")
	second := anActivity(t, app, "La forêt")
	references := &catalogues{materials: map[string]string{}}
	if _, err := writeMaterials(app, first, ficheNaming("Lampe frontale"), references); err != nil {
		t.Fatal(err)
	}

	if _, err := writeMaterials(app, second, ficheNaming("lampe FRONTALE"), references); err != nil {
		t.Fatal(err)
	}

	if scope := scopeOf(t, app, "Lampe frontale"); scope != "" {
		t.Fatalf("expected the material shared by two activities to be common, got %q", scope)
	}
}
