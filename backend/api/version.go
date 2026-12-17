package main

import (
	"log"
	"net/http"
	"os"

	"github.com/pocketbase/pocketbase/core"
)

// release is what GET /api/version answers. Both fields are empty outside a deploy, as under
// `go run .` or backend/compose.yml.
type release struct {
	// The tag Kamal deployed, such as v1.4.0: Kamal sets KAMAL_VERSION in every container it starts.
	Version string `json:"version"`
	// The commit the image was built from, which the Dockerfile sets from the deploy workflow.
	Commit string `json:"commit"`
}

// registerVersionRoute answers GET /api/version with the version this api runs, so the apps can
// show it beside theirs (ADR 0039). Public: anyone may read it, signed in or not.
func registerVersionRoute(app core.App) {
	running := release{Version: os.Getenv("KAMAL_VERSION"), Commit: os.Getenv("APP_COMMIT")}

	app.OnServe().BindFunc(func(se *core.ServeEvent) error {
		log.Printf("Version %q, commit %q", running.Version, running.Commit)
		se.Router.GET("/api/version", func(e *core.RequestEvent) error {
			return e.JSON(http.StatusOK, running)
		})
		return se.Next()
	})
}
