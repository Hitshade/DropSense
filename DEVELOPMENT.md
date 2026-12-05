# Development

## Requirements
Python 3.10+, `pytest` (`requirements-dev.txt`), Lua 5.1 with `luac5.1`.

## Refreshing upstream data
1. `python -m tools.fetch --refresh` writes `tools/sources.lock.proposed.json` with the newest revisions.
2. Review upstream licence files and schema changes, then copy the revisions you accept into
   `tools/sources.lock.json`, run `python -m tools.fetch`, and update each file's `sha256` and `bytes`.
3. `python -m tools.build --offline --locked`. The adapters fail loudly on unknown fields; fix the adapter
   rather than loosening the check.
4. Run both test suites and `python -m tools.audit`; read `docs/reports/coverage.md` and `conflicts.md`.

## Rules
- Never hand-edit `addon/DropSense/Data/*.lua`; they are generated.
- Never invent item ids, rates or purposes. A curated purpose needs a quest that *requires* the item.
- Never ship a source whose lock entry has `distribute: false`.
- Never claim a live-client test that was not run. Record client results in `docs/reports/CLIENT_TESTS.md`.
- Publishing, pushing and naming need the owner's approval.

## Release
1. Bump `## Version` in `DropSense.toc` and `version` in `Constants.lua`.
2. Update `CHANGELOG.md` (technical) and `RELEASE-NOTES.md` (players) separately.
3. `python -m tools.package`, then record the SHA-256 in the delivery note.
