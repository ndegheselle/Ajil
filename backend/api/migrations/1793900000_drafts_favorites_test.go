package migrations

import (
	"net/http"
	"testing"

	"github.com/pocketbase/pocketbase/tests"
)

// A favorite unpublished since stays on the user record, and is left out of what its owner reads.
func TestLeavesDraftsOutOfFavorites(t *testing.T) {
	app := newDraftsTestApp(t)
	user, err := app.FindAuthRecordByEmail("users", "user@test.local")
	if err != nil {
		t.Fatal(err)
	}
	user.Set("favorites", []string{"publishedact01", draftId})
	if err := app.SaveNoValidate(user); err != nil {
		t.Fatal(err)
	}
	token, err := user.NewAuthToken()
	if err != nil {
		t.Fatal(err)
	}

	scenario := tests.ApiScenario{
		Method:             http.MethodGet,
		URL:                "/api/collections/users/records/" + user.Id + "?expand=favorites",
		Headers:            map[string]string{"Authorization": token},
		TestAppFactory:     func(testing.TB) *tests.TestApp { return app },
		ExpectedStatus:     http.StatusOK,
		ExpectedContent:    []string{publishedName},
		NotExpectedContent: []string{draftName},
	}
	scenario.Test(t)
}
