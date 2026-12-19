package hooks

import (
	"testing"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

// An activity owned by a fresh user, with no step yet.
func newActivity(t *testing.T, app *tests.TestApp) *core.Record {
	users, err := app.FindCollectionByNameOrId(usersCollection)
	if err != nil {
		t.Fatal(err)
	}
	user := core.NewRecord(users)
	user.SetEmail("author@test.local")
	user.SetPassword("Passw0rd1234")
	if err := app.Save(user); err != nil {
		t.Fatal(err)
	}

	activities, err := app.FindCollectionByNameOrId(activitiesCollection)
	if err != nil {
		t.Fatal(err)
	}
	activity := core.NewRecord(activities)
	activity.Set("name", "Relais")
	activity.Set("state", "DRAFT")
	activity.Set("user", user.Id)
	if err := app.Save(activity); err != nil {
		t.Fatal(err)
	}
	return activity
}
