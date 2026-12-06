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

## DropSense community loot database pilot

The pilot is paused in the public build. To resume internal testing, enable `Recorder.pilotEnabled` in a
development copy. In WoW, use `/dropsense record on`, then loot solo outdoor corpses without gathering.
Target a recorded creature and run `/dropsense record export`, or pass the NPC ID. Use `record off` to pause
and `record clear confirm` only after preserving any needed exports. The GitHub issue template draft is kept
in `docs/loot-observations-pilot-template.md` until public submissions are opened.

The collector records verified solo outdoor loot windows. An empty kill, a window with unresolved sources,
or an unidentified item slot contributes no sample. The sample is per accepted opened corpse. It cannot
substitute for a per-kill chance. Until live tests verify Auto Loot, repeated opens, gathering interactions,
and patch transitions, use the data for review only.

1. Collect a small, hand-checked sample with the opt-in recorder. Compare manual tallies with exports before
   inviting other players. Check normal and Auto Loot separately and document any unsupported cases.
2. Review GitHub submissions. Confirm permission to redistribute before accepting anything for a public
   snapshot. Give each participant or installation a stable private reviewer key. Keep the same key for
   updates and check whether the same observations were submitted elsewhere. Repeated snapshots, identical
   copies under different keys, and a sample reset are different cases. Keep ambiguous batches out of the pool.
3. Store reviewed entries in a JSON array outside the release tree, each with a `contributor` reviewer key and
   a `snapshot` containing the unmodified recorder export. Run
   `python -m tools.personal_loot reviewed.json` to produce a separate evidence report. It accepts only
   consistent cumulative growth and pools the latest snapshot per reviewer key, build, and NPC.
4. Once the pilot is validated, package community aggregates separately from the tooltip addon. Keep existing
   licensed sources and our own samples labelled separately. Scale intake with a private submission service only
   after defining contributor consent, deduplication, versioning, and a public correction process.

The intake report carries aggregate counts by build and NPC. It contains no contributor keys, is not loaded
by the addon, and never changes the current source lock or generated data. Different contributors can still
report the same encounter. The reviewer must resolve that before admitting their snapshots.
