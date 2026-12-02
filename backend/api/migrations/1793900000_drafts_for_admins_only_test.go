package migrations

import (
	"net/http"
	"testing"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

const (
	activitiesURL = "/api/collections/activities/records"
	publishedName = "Published activity"
	draftName     = "Draft activity"
	draftId       = "draftactivity01"
)

// An app with every migration, an admin, a plain user, and one activity in each state.
func newDraftsTestApp(t testing.TB) *tests.TestApp {
	app, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}

	users, err := app.FindCollectionByNameOrId("users")
	if err != nil {
		t.Fatal(err)
	}
	for email, role := range map[string]string{"admin@test.local": "ADMIN", "user@test.local": "USER"} {
		user := core.NewRecord(users)
		user.SetEmail(email)
		user.SetPassword("Passw0rd1234")
		user.SetVerified(true)
		user.Set("role", role)
		if err := app.Save(user); err != nil {
			t.Fatal(err)
		}
	}

	activities, err := app.FindCollectionByNameOrId("activities")
	if err != nil {
		t.Fatal(err)
	}
	for id, fields := range map[string][2]string{"publishedact01": {publishedName, "PUBLISHED"}, draftId: {draftName, "DRAFT"}} {
		activity := core.NewRecord(activities)
		activity.Id = id
		activity.Set("name", fields[0])
		activity.Set("state", fields[1])
		// Only the read rule is under test: the activity's other required fields do not matter.
		if err := app.SaveNoValidate(activity); err != nil {
			t.Fatal(err)
		}
	}
	return app
}

// readAs sends a GET to url as email, or signed out when email is empty.
func readAs(t *testing.T, email string, url string, status int, expected []string, notExpected []string) {
	t.Helper()

	app := newDraftsTestApp(t)
	headers := map[string]string{}
	if email != "" {
		user, err := app.FindAuthRecordByEmail("users", email)
		if err != nil {
			t.Fatal(err)
		}
		token, err := user.NewAuthToken()
		if err != nil {
			t.Fatal(err)
		}
		headers["Authorization"] = token
	}

	scenario := tests.ApiScenario{
		Method:             http.MethodGet,
		URL:                url,
		Headers:            headers,
		TestAppFactory:     func(testing.TB) *tests.TestApp { return app },
		ExpectedStatus:     status,
		ExpectedContent:    expected,
		NotExpectedContent: notExpected,
	}
	scenario.Test(t)
}

func TestHidesDraftsFromSignedOutVisitor(t *testing.T) {
	readAs(t, "", activitiesURL, http.StatusOK, []string{publishedName}, []string{draftName})
}

func TestHidesDraftsFromPlainUser(t *testing.T) {
	readAs(t, "user@test.local", activitiesURL, http.StatusOK, []string{publishedName}, []string{draftName})
}

func TestRefusesPlainUserDraftById(t *testing.T) {
	readAs(t, "user@test.local", activitiesURL+"/"+draftId, http.StatusNotFound, []string{`"status":404`}, []string{draftName})
}

func TestListsDraftsToAdmin(t *testing.T) {
	readAs(t, "admin@test.local", activitiesURL, http.StatusOK, []string{publishedName, draftName}, nil)
}
