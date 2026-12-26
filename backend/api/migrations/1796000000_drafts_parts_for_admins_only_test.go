package migrations

import (
	"net/http"
	"testing"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

var activityParts = []string{"activities_steps", "activities_workshops", "activities_materials", "activities_files"}

const (
	publishedPartId = "publishedpart01"
	draftPartId     = "draftpart000001"
)

// The drafts app, with one part of each kind in each of its two activities.
func newPartsTestApp(t testing.TB) *tests.TestApp {
	app := newDraftsTestApp(t)
	for _, name := range activityParts {
		collection, err := app.FindCollectionByNameOrId(name)
		if err != nil {
			t.Fatal(err)
		}
		for id, activity := range map[string]string{publishedPartId: "publishedact01", draftPartId: draftId} {
			part := core.NewRecord(collection)
			part.Id = id
			part.Set("activity", activity)
			// Only the read rule is under test: the part's other required fields do not matter.
			if err := app.SaveNoValidate(part); err != nil {
				t.Fatal(err)
			}
		}
	}
	return app
}

// readParts sends a GET to url as email, or signed out when email is empty.
func readParts(t *testing.T, email string, url string, status int, expected []string, notExpected []string) {
	t.Helper()

	app := newPartsTestApp(t)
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
		Name:               url + " as " + email,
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

func TestHidesDraftPartsFromAllButAdmins(t *testing.T) {
	for _, name := range activityParts {
		url := "/api/collections/" + name + "/records"
		for _, email := range []string{"", "user@test.local"} {
			readParts(t, email, url, http.StatusOK, []string{publishedPartId}, []string{draftPartId})
			readParts(t, email, url+"/"+publishedPartId, http.StatusOK, []string{publishedPartId}, nil)
			readParts(t, email, url+"/"+draftPartId, http.StatusNotFound, []string{`"status":404`}, []string{draftPartId})
		}
		readParts(t, "admin@test.local", url, http.StatusOK, []string{publishedPartId, draftPartId}, nil)
	}
}

// Through the activity, the parts come to whoever reads the activity.
func TestExpandsPartsWithTheirActivity(t *testing.T) {
	for _, name := range activityParts {
		expand := "?expand=" + name + "_via_activity"
		readParts(t, "user@test.local", activitiesURL+"/publishedact01"+expand, http.StatusOK, []string{publishedPartId}, nil)
		readParts(t, "admin@test.local", activitiesURL+"/"+draftId+expand, http.StatusOK, []string{draftPartId}, nil)
	}
}
