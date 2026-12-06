# DropSense (source)

DropSense adds a short list of noteworthy drops to enemy tooltips in WoW: Forever. Hover a mob to see what its drops are useful for. Hold Shift for estimated chances, sample sizes, and sources. Auctionator or TradeSkillMaster adds auction estimates when local pricing data is available.

## Data sources

DropSense presents loot observations collected by other projects. The main dataset is the shared export from [Forever Drop Tables](https://www.curseforge.com/wow/addons/forever-drop-tables), licensed under CC BY-SA 4.0. That export includes observations from Forever Drop Tables contributors, [Everloot](https://everloot.app), [Efficient Games’ EG Link](https://efficient.games), and Blackthornes Farmer. The supplemental EG Link quest-drop data is credited to Efficient Games under CC BY 4.0 and distributed in its adapted CC BY-SA 4.0 form. Thanks to the contributors who collected and shared these observations.

See the [player guide](addon/DropSense/README.md) and [full third-party notices](addon/DropSense/THIRD_PARTY_NOTICES.md).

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
