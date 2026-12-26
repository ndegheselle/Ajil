package hooks

import (
	"github.com/pocketbase/dbx"
	"github.com/pocketbase/pocketbase/core"
)

// An activity's play time is the sum of its steps' durations, those preparing the game aside. The
// catalogue filters on it, and a filter cannot add up a relation, so it is stored on the activity
// and kept in step here (ADR 0044).
const refreshPlayDurationQuery = "UPDATE activities SET play_duration = " +
	"(SELECT COALESCE(SUM(duration), 0) FROM activities_steps WHERE activity = {:id} AND kind != 'PREPARE') " +
	"WHERE id = {:id}"

// registerActivityDuration recomputes `play_duration` whenever one of the activity's steps is
// written or deleted, and whenever the activity itself is saved, which also overwrites what a
// client sent. It runs inside the write's transaction, so a batch saving an activity and its
// steps lands with the right sum.
func registerActivityDuration(app core.App) {
	refreshParent := func(e *core.RecordEvent) error {
		if err := e.Next(); err != nil {
			return err
		}
		return refreshPlayDuration(e.App, e.Record.GetString("activity"))
	}
	app.OnRecordCreate(stepsCollection).BindFunc(refreshParent)
	app.OnRecordUpdate(stepsCollection).BindFunc(refreshParent)
	app.OnRecordDelete(stepsCollection).BindFunc(refreshParent)

	refreshSelf := func(e *core.RecordEvent) error {
		if err := e.Next(); err != nil {
			return err
		}
		return refreshPlayDuration(e.App, e.Record.Id)
	}
	app.OnRecordCreate(activitiesCollection).BindFunc(refreshSelf)
	app.OnRecordUpdate(activitiesCollection).BindFunc(refreshSelf)
}

// refreshPlayDuration writes the column directly rather than saving the record, so it neither
// touches `updated` nor runs the activity's hooks again.
func refreshPlayDuration(app core.App, activityId string) error {
	if activityId == "" {
		return nil
	}
	_, err := app.DB().NewQuery(refreshPlayDurationQuery).Bind(dbx.Params{"id": activityId}).Execute()
	return err
}
