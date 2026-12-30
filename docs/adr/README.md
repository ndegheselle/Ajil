# Architecture decisions

One file per decision, numbered in the order they were taken. An ADR records *why* something
is the way it is - the constraint at the time, the alternatives, and what the choice costs -
so that changing it later is a decision rather than an accident.

[architecture.md](../architecture.md) describes the shape of the code as it stands today. These describe how it
got that shape. When the two disagree, architecture.md is wrong.

| # | Decision | Status |
|---|---|---|
| [0001](0001-workspace-packages-resolve-to-source.md) | Workspace packages resolve to source, with no build step | Accepted |
| [0002](0002-backend-behind-core-ports.md) | The backend sits behind ports in `@chapelure/core` | Accepted |
| [0003](0003-features-are-vertical-slices.md) | Features are vertical slices with a fixed folder shape | Accepted |
| [0004](0004-shadcn-vue-components.md) | The back office is drawn with shadcn-vue's components | Accepted |
| [0005](0005-icons-imported-directly.md) | Icons are imported directly from lucide | Accepted |
| [0006](0006-the-view-layer-stays-vue.md) | The view layer is Vue, and stays Vue | Accepted |
| [0007](0007-models-map-their-own-payloads.md) | Models map their own payloads, relations and files included | Accepted |
| [0008](0008-boundaries-are-enforced-by-a-script.md) | The boundaries are enforced by a script, not by convention | Accepted |
| [0009](0009-logic-lives-outside-components.md) | Logic lives in `models/` and `composables/`, not in components | Accepted |
| [0010](0010-component-tests-over-end-to-end.md) | The suite is component tests, not end-to-end | Accepted |
| [0011](0011-tests-fail-on-vue-warnings.md) | Tests fail on Vue warnings, and use the real translations | Accepted |
| [0012](0012-fakes-at-the-port-not-the-sdk.md) | Tests fake the port, never the SDK | Accepted |
| [0013](0013-specs-live-in-a-feature-tests-folder.md) | Specs live in a feature's `tests/` folder, and fewer are written | Accepted |
| [0014](0014-activity-tags-are-one-collection.md) | An activity's tags are one collection, told apart by `type` | Partly superseded by 0041 |
| [0015](0015-activity-attributes-grouped-by-family.md) | An activity's attributes are grouped by family in the model, flat in the database | Partly superseded by 0041 |
| [0016](0016-materials-are-a-catalogue.md) | Materials are a catalogue, and an activity links what it needs | Accepted |
| [0017](0017-an-activity-is-saved-in-one-batch.md) | An activity is saved in one batch, everything under it included | Partly superseded by 0041 |
| [0018](0018-safety-instructions-and-tips-are-catalogues.md) | Safety instructions and tips are catalogues of their own | Accepted |
| [0019](0019-catalogues-are-prefixed.md) | Catalogues are prefixed `catalog_` | Accepted |
| [0020](0020-clients-use-a-flutter-app.md) | Clients use a Flutter app; the Vue app becomes the back office | Accepted |
| [0021](0021-the-mobile-app-mirrors-the-web-layers.md) | The mobile app mirrors the web's slices and layers | Accepted |
| [0022](0022-mobile-specs-live-in-test.md) | Mobile specs live in `test/`, mirroring `lib/` | Accepted |
| [0023](0023-unbuilt-screens-throw-at-the-api-seam.md) | A screen not built yet has its route, and says *Bientôt disponible* | Accepted |
| [0024](0024-mobile-app-uses-forui-theme.md) | The mobile app uses forui's own theme and icons | Palette superseded by 0030 |
| [0025](0025-structures-are-managed-in-a-web-app.md) | Structures are managed in a web app of their own | Proposed |
| [0026](0026-fiches-are-imported-from-a-zip-written-at-the-source.md) | Fiches are imported from a zip, written as JSON at the source | Partly superseded by 0041 |
| [0027](0027-a-planned-activity-is-prepared-on-its-block.md) | A planned activity is prepared on its own block, its checklist read from the activity | Accepted |
| [0028](0028-a-planned-activity-is-done-when-a-run-from-it-is.md) | A planned activity is done when a run started from its block is finished | Accepted |
| [0029](0029-the-planning-calendar-is-kalender.md) | The planning's calendar is kalender, and a block opens on a page of its own | Accepted |
| [0030](0030-the-mobile-look-is-one-brand-file.md) | The mobile app's look is one brand file, and each tab has its colour | Accepted |
| [0031](0031-kamal-deploys-each-service-behind-kamal-proxy.md) | Kamal deploys each service, behind kamal-proxy | Accepted |
| [0032](0032-images-are-built-by-ci-and-pulled-from-ghcr.md) | The images are built by CI and pulled from GHCR | Accepted |
| [0033](0033-deploys-are-run-by-hand-from-a-version-tag.md) | Deploys are run by hand, from a version tag, per service | Partly superseded by 0042 and 0043 |
| [0034](0034-materials-have-a-fixed-category.md) | A catalogue material has one category, from a fixed list | Accepted |
| [0035](0035-a-step-names-the-stations-it-runs.md) | A step names the stations it runs | Partly superseded by 0041 |
| [0036](0036-an-activity-has-documents-of-its-own.md) | An activity has documents of its own, apart from its steps' resources | Partly superseded by 0041 |
| [0037](0037-materials-have-a-management-mode.md) | A catalogue material has one management mode, from a fixed list | Accepted |
| [0038](0038-a-material-may-belong-to-one-activity.md) | A catalogue material may belong to one activity | Partly superseded by 0045 |
| [0039](0039-each-service-shows-the-version-it-runs.md) | Each service shows the version it runs | Accepted |
| [0040](0040-the-mobile-app-is-laid-out-by-the-screen-s-width.md) | The mobile app is laid out by the screen's width | Accepted |
| [0041](0041-an-activity-keeps-only-what-is-used.md) | An activity keeps only what the apps use | Partly superseded by 0044 |
| [0042](0042-a-release-tags-and-deploys-from-one-form.md) | A release tags a version and deploys it, from one form | Partly superseded by 0043 |
| [0043](0043-a-deploy-does-not-run-the-check.md) | A deploy does not run the check | Accepted |
| [0044](0044-an-activity-stores-its-play-time.md) | An activity stores its play time | Accepted |
| [0045](0045-near-duplicate-materials-are-suggested.md) | The editor suggests near duplicates of a new material | Accepted |
| [0046](0046-the-app-makes-the-printed-sheet-as-a-pdf.md) | The app makes the printed sheet as a PDF | Accepted |

## Writing a new one

Copy the shape of any of the above: **Context** (what forced a choice), **Decision** (what was
chosen, in the present tense), **Consequences** (what it buys, and what it costs).

Number it next in sequence. An accepted ADR is never edited
([documentation standard](../../standards/writting/documentation.md)): a decision that changes
it is a new ADR, which names what it supersedes, and the index gives the old one's status —
*Superseded by NNNN*, or *Partly superseded by NNNN*.
