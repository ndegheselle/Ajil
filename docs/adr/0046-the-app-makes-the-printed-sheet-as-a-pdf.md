# 0046. The app makes the printed sheet as a PDF

Status: Accepted.

## Context

A leader wants an activity's sheet on paper, on the field. The clients' app runs on Android, on
Windows and in a browser. Printing the screen would carry its buttons and menus, and cut the
pages anywhere. Downloading the sheet as a PDF is asked for next.

## Decision

**The app lays the sheet out as an A4 PDF, in Dart, and hands it to the system's print dialog, or
over as a file**,
with the `pdf` and `printing` packages. Nothing on the server changes.

The PDF embeds Roboto, from `assets/fonts/`: the built-in PDF fonts lack French's ligatures and
curly quotes, and a font fetched at print time would need a network on the field.

## Consequences

- One layout serves every platform, for paper and for the file.
- The sheet's layout is written apart from the screen's: a new field is added to both.
- The app is heavier by the four font files.
