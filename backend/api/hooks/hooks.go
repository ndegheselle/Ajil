package hooks

import (
	"github.com/pocketbase/pocketbase/core"
)

const activitiesCollection = "activities"

// Register binds every application hook. Called once from main.
func Register(app core.App) {
	registerDefaultRole(app)
	registerSignUpWithoutPassword(app)
	registerVerifiedOnly(app)
	registerPlannedBlockEndCheck(app)
	registerPreparationItemCheck(app)
	registerBlockActivityChange(app)
	registerRunBlockCheck(app)
	registerDevOTPLog(app)
}
