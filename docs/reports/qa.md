# QA record (1.0.0-beta.6)

## 1.0.0 follow-up

- Lua 5.1 suite: 48 passed, including the pricing queue regression.
- Python suite: 46 passed, one skipped because the standalone Lua executable was unavailable.
- All 23 TOC files compiled in Lua 5.1. Manifest hashes, TOC completeness, version agreement, and byte-for-byte data regeneration passed. The standalone bytecode global-write scan was unavailable.
- Packaged 56 files. SHA-256: `a6947a4eb0f8e919b56b41eee932a9765a9400e0cf7cbe3d0a54058c17240a01`.
- See `CLIENT_TESTS.md` for the owner's observations on the updated beta.6 install.

## Earlier beta.6 checks

All results below come from runs in the build environment (Linux, Lua 5.1, Python 3). No live-client result is
claimed; see `CLIENT_TESTS.md`.

| Check | Command | Result |
|---|---|---|
| Lua behaviour suite (mocked WoW API, synthetic and real data) | `lua5.1 tests/lua/run.lua` | 47 passed, 0 failed |
| Python build tests (adapters, normalisation, purposes, emission, end-to-end build) | `python -m pytest tests/python` | 47 passed, 0 failed |
| Release verification (TOC, `luac5.1 -p`, global writes, manifest checksums, version agreement, reproducible build) | `python -m tools.verify` | OK |
| Source audit | `python -m tools.audit` | all pinned input hashes match |
| Package | `python -m tools.package` | see `IMPLEMENTATION_SUMMARY.md` for ZIP size and SHA-256 |

Informational, mock VM only (not client measurements): addon plus generated data use about 3.2 MiB of Lua
memory; building the tooltip for an uncached 100-item NPC takes a median 0.36 ms (p95 0.56 ms).

Earlier failures fixed during this RC: four Lua test-harness issues (float equality, a test not lowering the 1 %
floor, a price test reading the compact instead of the detail view, and a mock field resolving to a function).
None was a runtime defect.
