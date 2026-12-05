# Implementation summary (baseline 1.0.0-beta.1; release facts updated through 1.0.0-beta.6)

Built to `LootSense_Master_Implementation_Handoff.md` with the owner's later changes. Everything that can be done
without the live client is done; client checks are listed in `CLIENT_TESTS.md`.

## What was built

- **Data pipeline** (`tools/`): pinned, hash-checked fetch from raw.githubusercontent.com only; restricted Lua
  data parser (never executes upstream code); adapters for Drop Tables, EG Link, pfQuest and ForeverDB;
  normalisation, validation, deterministic Lua emission, staged build with atomic replace (a failed build leaves
  the last good data untouched); reports; source audit; release verifier; deterministic packager.
- **Addon** (`addon/DropSense/`): tooltip, ranking, purposes, optional prices, wishlist, settings with
  sanitising and repair, slash commands, BuffTap-style options window, native settings entry, minimap button,
  original icon. No hard dependencies; Auctionator and TSM optional.
- **Curation** (`curation/`): 51 purpose records, each re-verified against quest objectives at every build.
- **Tests**: 37 Lua (mocked client) and 47 Python, all passing. CI workflow in `.github/workflows/ci.yml`.

## Deviations from the specification

| Spec | Built | Why |
|---|---|---|
| Name LootSense, `/hls`, `HitshadeLootSense` | DropSense, `/dropsense` + `/dsense`, `DropSenseDB` | Owner: LootSense is taken. "dropsense" had no CurseForge or Wago project on 2026-12-05. Owner confirmed DropSense as the final name on 2026-12-05. |
| No minimap button; native Settings only | Original icon, LibDBIcon minimap button, BuffTap-style window plus a native Settings entry that opens it | Owner request |
| Observed + reference layers | Observed + Alternate (EG Link quest items) + Classic estimates (pfQuest/VMaNGOS); no Reference layer | Drop Tables leaves quest-class items (e.g. Vibrant Plume) out; owner asked for wider enemy coverage; ForeverDB constituents are not cleanly licensed for redistribution |
| cMaNGOS for Classic data | pfQuest's VMaNGOS-derived chances | Ships as a parseable Lua data file with a clear licence chain; same Classic server lineage |
| All Classic pairs | Pairs >= 0.1 % only | Below that are world drops that say nothing about the enemy and would add ~130k rows |
| `Names.lua`, item metadata | None | Names, quality, class and price come from the client at runtime (localised, always current) |
| Live Shift "verify before enabling" | On by default | Drop Tables uses the same `MODIFIER_STATE_CHANGED` + `RefreshData` path on Forever; still a pending client check |
| Skinning | Deferred | Not in the purpose-first scope for 1.0 |
| Everloot as a separate source | Not fetched | Already merged into Drop Tables; summing would double count |
| In-game patch notes (BuffTap convention) | Not added | DropSense has no in-game notes panel; CHANGELOG (technical) and RELEASE-NOTES (CurseForge) are kept separately |

## Release candidate

- ZIP: `DropSense-1.0.0-beta.6.zip` (addon folder only: no tests, raw data, Python or build tools).
- 56 files, 1,316,591 bytes, SHA-256 `60b3ebeb4e44d1e235cf6d2131c8fae66f886a9cdef94b4d4ddcc54a9bc01b62`.
  Rebuilding the ZIP from the same tree gives the same bytes.

## Not done (needs the owner)

- Live-client checks (`CLIENT_TESTS.md`).
- Any publishing (GitHub, CurseForge, Wago) and pushing to a remote.
