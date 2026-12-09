# 0029. The planning's calendar is kalender, and a block opens on a page of its own

Status: Accepted.

## Context

The planning drew its calendar itself: a pager of periods, a grid of hours with its own lane
layout for overlapping blocks, a month grid, a schedule list, a line of days, and dragging by
hand. That was some 1,100 lines of widgets, plus the rules behind them — which day a swipe lands
on, how blocks share a column —, all ours to keep working on every screen size.

Its blocks opened in a bottom sheet. A sheet cannot be left and come back to: picking an activity
in the catalogue closed it, and the sheet opened afresh with the activity once one was picked, so
a new activity block was asked for its activity before anything else.

## Decision

**[kalender](https://pub.dev/packages/kalender) draws the planning's days**: the schedule, a
day, a few days, a week and a month. Ours are what it shows and what a gesture does: the planning's
view (`calendarProvider`) stays the app's, the header and its menu with it, and the calendar
follows it. kalender says which days it has on screen; the planning keeps its day among them
(`showing` in `models/calendar.dart`) and reads what they hold. An event sits above the hours, on
every day it takes part of; a block at its time, moved by holding it, not resized.

kalender is built on Material's widgets and reads Material's theme. The app has none (ADR 0024):
the calendar is wrapped in a Material theme made from forui's colour roles, in
`ui/calendar/planning_calendar.dart` alone. Its day and month names come from `intl`, whose
locales `main` initialises.

**A block opens on a page of its own**, full screen, a cross to leave it and *Enregistrer* at the
top right — new or saved, whatever its kind. The block being edited is held in memory
(`openBlockProvider`) while the user picks its activity in the catalogue; picked, they come back
to the page with it, and save there.

## Consequences

- The rules the calendar's widgets held go with them: there is no lane layout of ours to test,
  and kalender decides how overlapping blocks share a column.
- kalender is before 1.0: a minor version may break its API ([its migration
  guide](https://github.com/werner-scholtz/kalender/blob/main/MIGRATION.md)). The caret range keeps
  the app on one minor version.
- `package:flutter/material.dart` is imported in one file, for the theme kalender reads, and
  marked as such; Material's widgets appear nowhere else.
- The page can be reached only with a block open: a link to it from outside, or after a restart,
  shows an error.
