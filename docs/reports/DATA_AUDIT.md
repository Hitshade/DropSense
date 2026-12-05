# Data audit (1.0.0-beta.1, data 6ef4530ffd0d)

Field-level evidence is in `source_audit.md` (generated). This file records the decisions.

## Sources used

| Key | What | Pinned | Licence decision | Shipped |
|---|---|---|---|---|
| DT | Forever Drop Tables `data/shared.json` (merged player counts incl. Blackthornes Farmer, EG Link, Everloot) | b3ea6f02c1a6 | Data CC BY-SA 4.0 per `LICENSE-DATA`. Drop Tables addon code is all rights reserved and is not used. | Yes, `Observed.lua` |
| DT/EGL | `data/imports/eglink.json`, Efficient Games solo counts | b3ea6f02c1a6 | CC BY 4.0, adaptable under CC BY-SA 4.0; credited as EG asks | Yes, `Alternate.lua` (quest-class items only) |
| PFQ | pfQuest `db/items.lua` (VMaNGOS-derived Classic loot chances) | 104f35678ca3 | pfQuest MIT; VMaNGOS GPL-2.0-or-later, so the file ships under GPL-3.0-or-later with the addon | Yes, `Classic.lua` |
| FDB | ForeverDB quest objectives, items, factions | e31cb7220ddb | Declared GPL-3.0, but constituents include QuestieDB (notes unlicensed older contributions), Blizzard client tables and unlicensed recordings | **No.** Build-time verification of curated purposes only |
| EL | Everloot corpus | - | CC BY-SA 4.0 | Disabled: already merged into DT; summing would double count. everloot.app unreachable from the build environment |
| CM, NDB | cMaNGOS classic-db, NorgannonDB | - | GPL-3.0 | Disabled (PFQ and FDB cover the need) |

## Rules applied

- Chance = (lootable / kills) × (corpses with item / opened corpses), group buckets summed before dividing
  (Drop Tables' documented formula). Quantity is never used as the numerator.
- Unknown is never zero: pairs without a denominator are skipped, zero-drop items are not emitted, pfQuest `0`
  means unknown and is dropped.
- DT and EG Link counts are never summed; DT wins for any pair it has. Conflicts are reported, not merged.
- Classic chances are a separate layer, shown as `~Classic`, only for pairs Forever has not observed and only at
  >= 0.1 % (132,337 world-drop pairs below that were cut; 7,077 pairs Forever already observed were not shipped).
- `quest-items.json` (Blizzard client item ids, not CC-licensed) is used only at build time to choose which EG
  Link items to keep; it is not shipped.
- Item names and metadata are not shipped: the client supplies names, quality, class and sell price at runtime.

## Bias and limits

- Coverage follows where players recorded: 2,763 NPCs observed, 122 more via EG Link, 1,763 only from Classic
  estimates; 4,527 in total. 1,463 observed NPCs have fewer than 10 looted corpses (labelled "low sample").
- DT includes a small Forever-beta import (Blackthornes Farmer); drop rates may differ slightly from live.
- EG Link counts are solo corpses only (flagged per row).
- Kill loot only. Skinning, pickpocketing, gathering, fishing and containers are deferred.

## Owner decisions (2026-12-05)

1. ForeverDB quest data stays out of the shipped addon (used only to check curated purposes at build time).
2. Curated purposes (`curation/`, `Data/Purposes.lua`) are CC BY-SA 4.0, the same share-alike licence as the
   Drop Tables data they ship with.
3. Still open for later: 50 of 51 curated purposes are `source-edge` (checked against ForeverDB quest objectives,
   not yet against a public page by a person). Listed in `classification.md`.
