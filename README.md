# DropSense (source)

WoW: Forever addon that shows why an enemy is worth killing: useful drops and their purpose in the enemy
tooltip. Player documentation: [addon/DropSense/README.md](addon/DropSense/README.md).

## Layout

| Path | What |
|---|---|
| `addon/DropSense/` | The addon exactly as shipped (this folder is the ZIP content) |
| `tools/` | Fetch, build, audit, verify and package scripts (Python 3.10+, standard library only) |
| `curation/` | Reviewed purpose records and fixtures (data, checked by the build) |
| `tests/lua/`, `tests/python/` | Mocked-client Lua suite and build tests |
| `docs/reports/` | Coverage, conflicts, classification, build, source audit, data audit, QA, client checks |
| `assets/` | Icon source and preview |
| `inputs/`, `dist/` | Fetched upstream files and built ZIPs (not committed) |

## Build

```
python -m tools.fetch                 # download pinned inputs, hash-checked
python -m tools.build --offline --locked
lua5.1 tests/lua/run.lua
python -m pytest tests/python
python -m tools.audit
python -m tools.package               # runs tools.verify first
```

See [DEVELOPMENT.md](DEVELOPMENT.md) for refreshing sources and adding curated purposes.

## Licence

Code GPL-3.0-or-later. Shipped data and libraries keep their own licences: see
[addon/DropSense/THIRD_PARTY_NOTICES.md](addon/DropSense/THIRD_PARTY_NOTICES.md).
