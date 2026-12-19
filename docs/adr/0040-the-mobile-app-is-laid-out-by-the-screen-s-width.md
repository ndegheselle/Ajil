# 0040. The mobile app is laid out by the screen's width

Status: Accepted. Builds on [0021](0021-the-mobile-app-mirrors-the-web-layers.md); stays within
[0025](0025-structures-are-managed-in-a-web-app.md), which allows the phone app to adapt its own
screens to a large one.

## Context

The clients' app is also opened in a browser on a computer (its web build), where a dock of five
tabs at the bottom and panels rising from the bottom of a wide screen read as a phone stretched
out. Its screens were built for a phone: each one drew its own frame, and each feature said
whether a route slid in over the dock. Nothing could change the frame without touching every
feature.

The back office already separates the two: a layout is a parent route, and the pages under it
know nothing of it ([its router](../../frontend/admin/src/app/router.ts)).

## Decision

**The app's layout is a parent route, as on the web.** `app/layout.dart` is a go_router
`ShellRoute` over every screen of a signed-in user. The sign-in, the sign-up and the onboarding
hang outside it, as the back office's login hangs under its bare layout. A feature declares its
routes and never picks its layout.

**From forui's `lg` breakpoint (1024 logical pixels), the tabs are a sidebar.** Below it the app
is laid out as before. On a wide screen:

| | Phone | Wide screen |
|---|---|---|
| The tabs | a dock at the bottom | a sidebar, with quick mode and *Mon espace* at its foot |
| A full-screen view | slides in over the dock | fades in beside the sidebar |
| A page | the whole width | a column in the middle, unless it fills the width (the planning) |
| A short choice | a panel from the bottom | a dialog |

**One place reads the width**: `context.isWide`, in `ui/shell/layout.dart`.
`tool/check_architecture.dart` fails on a read of the screen's size anywhere else. A feature that
adapts its content to a wide screen asks the same question.

**A page still draws its own header.** Moving the header into the layout, the page giving only
its title and actions, is the next step if the two layouts' headers have to differ.

## Consequences

- The sidebar switches tabs through the tabs' shell (`StatefulNavigationShellState`), so a tab
  keeps its history as with the dock. Opened straight on a full-screen view, with no tab behind
  it, the sidebar goes to the tab's first screen.
- A window widened or narrowed past the breakpoint keeps the view open and every tab's history:
  the navigators keep their keys as the sidebar comes and goes.
- The guided mode keeps the sidebar on a wide screen. On a phone it has no tabs.
- A route that must open over the tabs names the layout's navigator, which the app hands to the
  feature's route builder (`planningTab`, `pedagogyTab`).
- The back office's ADRs on its own layout do not apply: the two apps still share no code
  ([0020](0020-clients-use-a-flutter-app.md)).
