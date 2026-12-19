# Architecture

Two apps, one backend. The clients' app (Ajil, `frontend/mobile/`) and the back office
(`frontend/admin/`, admins only) both talk to the same PocketBase. **They share no code: their only
contract is the backend's schema and rules** ([ADR 0020](adr/0020-clients-use-a-flutter-app.md)).
What the clients' app does is in [business/](business/README.md).

The end objective is to have the following :
- A mobile app that focus on the user **doing** the activities.
- A desktop / web app that focus on the management (planning, shifts, events, structures).
- A administration app that allow the Ajil team to add content, unrelated to the two previous app.

```mermaid
flowchart LR
    phone["Ajil — clients' app<br/>frontend/mobile"]
    browser["Back office — admins<br/>frontend/admin"]
    proxy["kamal-proxy<br/>TLS, routing by host"]
    api["PocketBase<br/>backend/api"]
    appweb["Clients' app, web build<br/>app domain"]
    spa["Back office files<br/>admin domain"]
    smtp["Mail server"]

    phone -- "HTTPS, api domain<br/>(and app domain in a browser)" --> proxy
    browser -- "HTTPS, admin and api domains" --> proxy
    proxy --> api
    proxy --> appweb
    proxy --> spa
    api -- "sign-in codes,<br/>password reset links" --> smtp
```

Everything below kamal-proxy is one environment, three containers each deployed by Kamal, and a
fourth that only redirects (the bare domain, another domain); a
server runs one set per environment behind the same kamal-proxy. The deployment itself is in
[the readme](../readme.md#deploy).

## Signing in

```mermaid
sequenceDiagram
    participant App
    participant API as PocketBase
    participant Mail as Mail server

    App->>API: ask for a code (email)
    API->>Mail: send a 6-digit code, only if the account exists
    API-->>App: the same answer, account or not
    App->>API: sign in (code)
    API-->>App: a session, valid 7 days, renewable
    App->>App: keep it in the device's secure storage
    Note over App,API: at the next start, the app renews the stored session, or shows the login
```

## The mobile app

`frontend/mobile/` is Flutter, on [forui](https://forui.dev)'s widgets
([ADR 0020](adr/0020-clients-use-a-flutter-app.md), [0024](adr/0024-mobile-app-uses-forui-theme.md), [0030](adr/0030-the-mobile-look-is-one-brand-file.md)).
It has the web's shape, layer for layer ([ADR 0021](adr/0021-the-mobile-app-mirrors-the-web-layers.md)):

```mermaid
flowchart LR
    app["app/<br/>layout, tabs, router, sign-in gate"]
    subgraph feature["features/&lt;name&gt;/"]
        ui["ui/<br/>screens"] --> state["state/<br/>one notifier per screen"]
        state --> api_["api/<br/>calls and mappers"]
        state --> models["models/<br/>rules, plain Dart"]
        api_ --> models
    end
    shared["ui/ (shared)<br/>widgets, theme, strings"]
    core["core/<br/>ports: crud, auth, mapper, filters"]
    backend["backend/<br/>PocketBase adapter"]

    app --> feature
    ui --> shared
    api_ --> core
    backend --> core
    app --> backend
```

- **Only `backend/pocketbase/` knows PocketBase.** Changing backend means rewriting that folder.
- **`models/` and `api/` import no Flutter.** The rules are plain Dart.
- `dart run tool/check_architecture.dart` fails when a boundary is crossed.
- **The layout is a parent route, as on the web**: `app/layout.dart`, over every screen of a
  signed-in user. From 1024 pixels wide the tabs are a sidebar and the screens open beside it; the
  width is read only through `context.isWide` (`ui/shell/layout.dart`), and the check fails on a
  read anywhere else ([ADR 0040](adr/0040-the-mobile-app-is-laid-out-by-the-screen-s-width.md)).
- **Every toast goes through `showAppToast`** (`ui/overlays/toast.dart`): at the bottom, over any
  sheet, dismissed by a swipe right. The check fails on a `showFToast` anywhere else.
- **The look is `ui/theme/brand.dart`**: palette, fonts, radii and each tab's colour
  ([ADR 0030](adr/0030-the-mobile-look-is-one-brand-file.md)). Widgets read colour roles from
  `context.theme`, never a value: restyling is editing that one file.
- **Every padding and gap is an `AppSpaces`** (`ui/theme/tokens.dart`): a scale from `xxs` (2) to
  `xxxl` (48), with `spacing` and `page` naming the usual two. The check fails on a number in an
  `EdgeInsets`, a `spacing:` or a spacer `SizedBox` anywhere else. Sizes stay where they are used.
- A screen not built yet has its route and says *Bientôt disponible*
  ([ADR 0023](adr/0023-unbuilt-screens-throw-at-the-api-seam.md)).
- Specs live in `test/`, mirroring `lib/` ([ADR 0022](adr/0022-mobile-specs-live-in-test.md)).

How to run and check it: [the readme](../readme.md#the-mobile-app).

## Changing the mobile app's technology

**Rewrite the screens, port the rules, keep the backend.** Nothing on the server changes, and the
back office is not touched.

### What carries over as it is

| What | Where | Why it survives |
|---|---|---|
| What the app does | [business/](business/README.md) | Written without technical terms, with each screen's status. |
| The backend and its rules | `backend/api/` | It is the contract. The back office relies on it too. |
| The wording | `frontend/mobile/lib/**/i18n/*.i18n.json` | JSON, one namespace per feature, `fr` the fallback. `(map)` keys and `{param}` are slang's syntax and need converting. |
| The screen ids | the wireframes | `A03`, `B07`… name the same screen in the design, the docs and the code. |

### What is rewritten

The screens, the navigation and the state: everything under `app/`, `ui/`, and each feature's
`ui/` and `state/`. The rules under `models/` and `api/` are plain Dart and short: port them line
by line, with their specs.

### What a client must honour

These are not visible in the screens, and the current app's specs assert them. A new client gets
them wrong unless it reproduces them.

| Rule | Today in | Asserted by |
|---|---|---|
| **An activity is read in one request with its relations expanded**: its steps with their tips, resources and the stations they name (read by name only: the step's station is found among the activity's), its material links with the catalogue material, its workshops, its documents to print, its tag relations, its safety instructions. A relation that was not expanded reads as empty, never as ids. | `features/activities/api/activity_mapper.dart`, `step_mapper.dart` | `activity_mapper_test.dart` |
| **An activity's columns are flat, its model grouped by family** ([ADR 0015](adr/0015-activity-attributes-grouped-by-family.md)). Tags are one collection, read into their family by relation ([ADR 0014](adr/0014-activity-tags-are-one-collection.md)). | `activity_mapper.dart` | `activity_mapper_test.dart` |
| **A step's actions are a JSON list of text**, in order. Only text is an action, trimmed; a blank one, anything else in the list, or a column holding no list (null on a step written before it existed) is none. Ticking them is written nowhere. | `features/activities/api/step_mapper.dart` | `activity_mapper_test.dart` |
| **A file is stored as a name**; its url is built from the record. | `core/files/file_url_resolver.dart` | `activity_mapper_test.dart` |
| **A choice is stored in CONSTANT_CASE**; an empty one is unset, and a value this version does not know reads as unset. | `core/data/mapper.dart` | `activity_mapper_test.dart` |
| **A range bound of 0 is unset**, on an activity and on the user's defaults; an unset bound is written as 0. | `activity_mapper.dart`, `features/user/api/filter_defaults_mapper.dart` | `activity_mapper_test.dart`, `user_test.dart` |
| **The catalogue filter**: a range keeps an activity whose range overlaps, an unset upper bound being no limit; a multiple choice is compared value by value (`:each`), any one being enough. | `activity_mapper.dart`, `models/catalogue_filters.dart` | `activity_mapper_test.dart`, `catalogue_filters_test.dart` |
| **A favourite is added or removed one at a time** (`favorites+`, `favorites-`), never by writing the list. Two writes in flight must not cancel each other. | `features/activities/api/activities_api.dart` | `favorites_test.dart` |
| **One feedback per user and activity**, under a unique index: update it when it exists; a second tap while saving creates nothing. | `state/feedback.dart`, `models/feedback.dart` | `feedback_test.dart` |
| **Pages are appended**; a new search starts over and drops a page that answers the previous one. | `state/catalogue.dart` | `library_feed_test.dart` |
| **A date is stored in UTC and read in the device's time.** The planning asks for the user's events starting before the period ends and ending as or after it starts, then keeps those that overlap it. forui's calendars count days as UTC midnights; the app converts them to local days. | `features/planning/api/`, `models/period.dart` | `planning_test.dart`, `period_test.dart` |
| **A saved block is a `planned_blocks` record**: the user, its kind (`ACTIVITY`, `TIME` or `PREPARATION`), a label, its start and its end, and the activity it runs, if any. The label and the end are set when the block is planned and kept: renaming the activity or changing its steps moves nothing. Deleting the activity keeps the block and clears the link, and the block then reads as a time, whatever its kind says. The backend refuses a block that does not end after it starts (a hook in the repository's `backend/api/hooks/planned_blocks.go`, tested beside it). The planning asks for those starting before the period ends and ending after it starts. | `features/planning/api/` | `planning_test.dart`, `preparation_test.dart` |
| **A preparation's checklist is `planned_preparation_items`**: one record per line of material of an activity block, copied when linked — its label, its quantity, its workshop's name, the catalogue material — so editing or importing the activity changes nothing in it. A line is linked once per preparation (a unique index), from any number of preparations. The activities offered are the activity blocks starting after the preparation and less than 30 days later. Ticking writes `done`, and changes no stock. Deleting either block deletes the item; the backend deletes a block's items when it runs another activity, and refuses an item whose blocks are not its user's, a preparation and an activity block (hooks in the repository's `backend/api/hooks/preparation_items.go`, tested beside it). | `features/planning/models/preparation.dart`, `api/` | `preparation_test.dart` |
| **A run is a `user_activity_history` record**: created `STARTED` when the guided mode opens, set to `FINISHED` by *Terminer*; finishing with none started creates it `FINISHED`. Every run is its own record. `step` is the step reached, 1-based, written in the order the steps were reached, on the run started or resumed on the device. A run started from the planning carries its `block`; an activity block is finished when one of its runs is, and started when its latest run is — nothing is stored on the block. The backend unlinks a block's runs when it runs another activity, keeps them when it is deleted, and refuses a run whose block is not its user's or runs another activity (hooks in the repository's `backend/api/hooks/history.go` and `preparation_items.go`, tested beside them). | `features/follow_up/state/history.dart`, `features/planning/models/block_runs.dart`, `state/block_run.dart` | `history_test.dart`, `block_runs_test.dart` |
| **The router waits for the session**, sends nobody signed in to the login, a user not onboarded to the onboarding (`onboarded` on the user), and a signed-in user away from the login and the sign-up. | `features/user/guard.dart` | `user_test.dart` |
| **A sign-up creates an unverified account, then asks for a code**: using it verifies the email. The backend refuses a session (the `users` auth rule) and any request (a hook in the repository's `backend/api/hooks/users.go`, tested beside it) to a user whose email is not verified. An email already taken is not an error. | `features/user/state/login_form.dart`, `backend/pocketbase/auth.dart` | `user_test.dart` |
| **The session is kept in the device's secure storage**, not in plain preferences. | `backend/pocketbase/client.dart` | — |

Paths are under `frontend/mobile/lib/` and `frontend/mobile/test/features/`.

### What the design asks of the platform

To weigh a technology against. Each line points to the screens that need it.

- **Phones, and a link opened in a browser.** Store apps for iOS and Android; and "code or link →
  catalogue → sheet → guided mode, with no account" as the first priority
  ([business](business/README.md#not-decided)). A link has to open the right screen.
- **Navigation**: five tabs each keeping its history, full-screen pages over them, panels from the
  bottom, immersive modes, the phone's back button behaving as the arrow
  ([the frame](business/README.md#the-frame)).
- **A secure session on the device** ([signing in](business/account.md#signing-in)).
- **Rich lists and inputs**: blocks reordered by dragging (B08, B18), a calendar by day, week,
  month and year (B01), a time grid across units (B14), bars of a breakdown (C05).
- **PDF export and printing** of a chosen folder, with a preview (A11, A12).
- **Notifications** that open the right screen (E08, E10).
- **Light and dark themes, French and English, fewer animations on request** (E03).

Not in the design, but worth weighing: the guided mode is used during the activity, often
outdoors, where the network may be poor.

### Doing it

1. Write an ADR that replaces [0020](adr/0020-clients-use-a-flutter-app.md), and
   [0021](adr/0021-the-mobile-app-mirrors-the-web-layers.md) to
   [0024](adr/0024-mobile-app-uses-forui-theme.md) where they no longer hold.
2. Build the new app beside `frontend/mobile/`, against the same backend.
3. Port the built screens first, in the order a user meets them: signing in and the onboarding,
   the catalogue, the sheet, the guided mode, *Mon espace*. Port each rule above with its spec.
4. Copy the wording over.
5. Delete `frontend/mobile/` once the new app covers the same screens, and update the readme,
   `CLAUDE.md` and this file.
