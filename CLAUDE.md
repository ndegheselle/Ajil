# Working in this repository

An npm workspace rooted in `frontend/`: the `frontend/admin/` Vue app on three packages in
`frontend/packages/`, with a PocketBase backend in `backend/api/`. Read [docs/architecture.md](docs/architecture.md) first — it is short, and the
boundaries it describes are enforced.

## Standards

Follow these shared standards when you write code, tests or documentation in this repo. They
live in the `standards/` submodule — if it is empty, run `git submodule update --init` first.
Where they and this file disagree, this file wins for this repo.

@standards/working/as-a-dev.md
@standards/writting/code.md
@standards/writting/database.md
@standards/writting/documentation.md
@standards/writting/tests.md

## Before you finish

```bash
cd frontend && npm run check     # lint:arch + build (typecheck) + test
```

All three must pass. `npm run build` typechecks the specs along with the app, so a spec that no
longer compiles fails the build.

In `frontend/mobile/`, the Flutter app has its own check, and the same rules carry over
([architecture](docs/architecture.md#the-mobile-app)):

```bash
cd frontend/mobile && dart run tool/check_architecture.dart && flutter analyze && flutter test
```

After changing a `.i18n.json`, run `dart run slang` there: it writes `lib/ui/i18n/strings.g.dart`.

## Where code goes

The one rule to internalise: **a component is wiring and markup.** Logic goes one or two layers
down, which is what makes it testable without mounting anything.

| Layer | Holds | May import |
|---|---|---|
| `features/<name>/models/` | rules that hold whatever renders them — pure functions over plain data | `@chapelure/core`, other models. **No `vue`.** |
| `features/<name>/api/` | the feature's backend calls, and `<entity>.mapper.ts` — the payload type and the translation to the model | `@/backend`, the feature's `models/`. **No `vue`.** |
| `features/<name>/composables/` | reactive state and orchestration | `vue`, the feature's `api/` and `models/` |
| `features/<name>/ui/` | markup and bindings: route targets (`Name.page.vue`) and the components beside them | anything above, and other features' `ui/` |
| `features/<name>/tests/` | the feature's specs — and the only place they may live | anything |

Adding behaviour usually means: a pure function in `models/`, then a line in a composable, then
a binding in the template. If you find yourself writing a `computed` that makes a decision
inside `<script setup>`, it belongs in `models/`.

**One file per entity or screen, not per concept.** `models/activity.ts` holds the activity's
types, its factory, its enums and its formatters together; `models/step.ts` does the same for a
step and the materials and resources hanging off it. What the backend sends is not part of that:
an entity's payload type and its `EntityMapper` live in `api/<entity>.mapper.ts`, with the rest
of the code that knows a backend exists. A three-line type alias is not a file.
A composable covers a screen — `useActivitiesEditList` owns the list of activities and its add
and delete buttons, `useActivityEdit` the editor and its save — rather than one slice of one.

Full reasoning in [ADR 0009](docs/adr/0009-logic-lives-outside-components.md); the rest of the
decisions are in [docs/adr/](docs/adr/README.md), and each feature is documented in
[docs/business/](docs/business/README.md).

## Writing tests

[docs/testing.md](docs/testing.md) is the guide. In short:

- **Specs live in `features/<name>/tests/`**, never beside what they cover. `lint:arch` fails
  on a `.spec.ts` anywhere else under a feature.
- **Write one only for code with a decision in it** — a branch over data, a dedup, a limit, an
  ordering constraint, a translation between two shapes. Type aliases, factories, formatters,
  `api/` wrappers, components and one-call composables get none. A composable earns a spec only
  for multi-step orchestration with an ordering or rollback rule
  ([ADR 0013](docs/adr/0013-specs-live-in-a-feature-tests-folder.md)).
- Prefer a pure test over a mounted one. Mount only to test the wiring.
- Import builders, fakes and mount helpers from `@tests`.
- Fake the **port**, never the SDK: `vi.mock` the feature's `api/` module with a `fakeCrud`.
- Use `mountWithRouter` when the subject navigates or reads a route param.

A **Vue warning** fails a test on purpose — a wrong prop type, a missing injection. vue-i18n's
warnings do not: an untranslated key renders as its own path and fails nothing
([ADR 0011](docs/adr/0011-tests-fail-on-vue-warnings.md)). Components still mount against the
app's real catalogue, so assertions are on the copy a user would read.

## Conventions

- **Four-space indent**, single quotes, semicolons. Match the file you are in.
- **The UI is shadcn-vue's components**, vendored in `@chapelure/ui/shadcn/<name>`, with
  Tailwind for layout; a variant is a prop, and there are no wrappers of our own over them
  ([ADR 0004](docs/adr/0004-shadcn-vue-components.md)). No colours outside the theme's roles.
- **Icons** come straight from `lucide-vue-next` by their real names
  ([ADR 0005](docs/adr/0005-icons-imported-directly.md)).
- **Imports are non-relative** across folders: `@/`, `@features/`, `@chapelure/*`.
- **Every user-facing string is a translation key**, in the feature's `locales/`. Add it to
  both `en.json` and `fr.json` where you can — but this is a convention, not a gate, and a
  locale is allowed to lag. `fr` is the fallback, so a key missing from `en` renders in French.
- **Destructure a composable** in `<script setup>` — a ref reached through an object is not
  unwrapped in a template.

## Things that will bite

- A model's `EntityMapper` owns the relations it needs expanded, so `toEntity` and the fetch
  cannot drift — but nothing checks the mapper against the payload type it claims to read
  ([ADR 0007](docs/adr/0007-models-map-their-own-payloads.md)).
- Relations read as entities but **write as ids**. Saving a parent does not save its children.
- Adding an alias means adding it in `backend/scripts/aliases.mjs` *and* `frontend/admin/tsconfig.json`;
  `lint:arch` fails if they drift.
- Tailwind does not scan `node_modules`, so `frontend/admin/src/app/styles/index.css` declares
  `@source` for `frontend/packages/ui/src`. Removing it silently drops every class used only there
  — the shadcn components' included.
- reka's overlays (dialog, popover, dropdown menu, tooltip) are portalled to `<body>` and render
  only while open: a spec reads them from `document.body`, after opening them.
- A new route is private by default — `features/user/guard.ts` whitelists login and register
  only.

## Scope

Do what was asked. If you find something else broken, say so rather than fixing it in the same
change — and if a fix is unavoidable, keep it in its own commit with the reason.

Known gaps are listed under **Not finished** in each feature's document. They are known; do not
fix them as a side effect of something else.
