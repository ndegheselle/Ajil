# Documentation against the standards

**Verdict:** the content is mostly good (ADRs, business docs, package READMEs), but the readme no
longer works as the index after the recent moves. Fix the dead links first, then the duplication
around deploying.

## Structure

1. **The readme has dead links.**
   - `docs/coding-guidelines.md` (readme.md:12) was deleted.
   - `backend/DEPLOYMENT.md` (readme.md:15, 103, 207) is now `docs/deploying/first-setup.md`.
   - Docs not reachable from the readme: `docs/deploying/deploying.md`, `docs/resources/resources.md`,
     `frontend/mobile/README.md`, `frontend/packages/*/README.md`, `CLAUDE.md`.
2. **CLAUDE.md has dead links.** `ARCHITECTURE.md` (line 4) is now `docs/architecture.md`, and
   `docs/features/README.md` (line 52) is now `docs/business/`. Plain mentions of `ARCHITECTURE.md`
   remain in `docs/adr/README.md:7-8` and ADR 0008, and `backend/compose.yml:1` still names
   `DEPLOYMENT.md`. CLAUDE.md talks about **Not finished** sections, but the business docs say
   *Not built*.
3. **A merge brought back a deleted doc.** a7e4567 removed `docs/user/import/README.md` (moved to
   Confluence). Merge 2c8fe45 restored it. It is 644 lines, most of it a JSON schema, and links
   files that are gone. ADR 0026 links the deleted `docs/mcp.md` and schema file.
   Fix: delete it again and point to Confluence from `docs/resources.md`.
4. **The folders don't match the layout.**
   - `docs/resources/resources.md` → `docs/resources.md` (a folder for one file).
   - `docs/deploying/deploying.md` has no title. Keeping two deploy files is fine.
   - No `docs/setup.md`: first setup lives in the readme (lines 23-99). Move it out.
5. **`docs/deploying/first-setup.md` kept its old relative paths** when it moved from `backend/`:
   `compose.yml`, `scripts/deploy.sh`, `scripts/backup.sh`, `../frontend/…`, `../.github/…` and
   the anchor `#running-it-from-here` are dead.
6. **ADRs are replaced in place.** `docs/adr/README.md:44-46` says a new decision takes the old
   one's number and the old file goes. The standard says: never edit an accepted ADR, write a new
   one that supersedes it. ADRs 0003 and 0009 were also edited after acceptance. Pick one rule. If
   the project keeps its own, say so in CLAUDE.md.

## Content

7. **The deploy steps exist three times**: readme.md:101-207, `first-setup.md`, `deploying.md`.
   Keep two lines and a link in the readme.
8. **Personal data**: a real e-mail as `CERTBOT_EMAIL` (readme.md:135, first-setup.md:215), and
   the server's real username (first-setup.md:107-120, 410). Line 446 also uses a different
   username. Use placeholders.
9. **`backend/api/readme.md`**: the superuser is `admin@example.local` (line 9), but the typegen
   command uses `admin@test.local` (line 58).
10. **`docs/architecture.md` mixes topics.** Lines 87-161 are a plan for changing the mobile
    app's technology, and the table at lines 112-129 names files, not components. The admin app's
    layers are described only in CLAUDE.md. The vision list (lines 8-11) has typos.
11. **`docs/testing.md` covers only the Vue admin.** Mobile tests (ADR 0022) are missing, and it
    does not say which folder to run the commands from.
12. **The back office has no business doc.** Authoring and import rules live only in ADRs and code.
13. **A little technical wording in business docs**: catalogue.md:23 ("the backend enforces
    it"), running-an-activity.md:67 ("the same record").

## Deliberate deviations (acceptable)

- `docs/testing.md` is outside the standard layout, but CLAUDE.md names it as the testing guide.
- Migrations are PocketBase Go files (`backend/api/migrations/<unix-ts>_name.go`) with
  PocketBase's `_migrations` table as the journal. This meets the intent of database.md, but no
  ADR records the choice.
- `README.md` index files in `docs/adr/` and `docs/business/`.

## Already compliant

- All 26 ADRs: `NNNN-title.md`, *Context / Decision / Consequences*, an index.
- Business docs: one per feature, plain language, each screen's status.
- Entry points (dev, build, test, check, mobile) match `frontend/package.json` and CI.
- Package READMEs lead with the why. The mobile README links instead of duplicating.
