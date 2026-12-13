# Coverage report

Built from DT `6389555070ec` (data built 2026-12-13T16:11:45Z) and EG Link via DT. Kill loot only; skinning, pickpocket, gathering, fishing and containers are not in 1.0.

Coverage is partial by nature: these are the NPCs that players reported. Absence means *unknown*, never *does not drop*.

## Layers

| Layer | NPCs | NPC-item pairs |
|---|---|---|
| observed (DT shared.json) | 3303 | 26365 |
| alternate (EG Link via DT, quest-class items only) | 140 | 180 |
| any layer | 3303 | 26545 |

## Sample size of item pairs (opened corpses)

| Band | Pairs |
|---|---|
| low (<10) | 3328 |
| limited (10-49) | 10662 |
| established (>=50) | 12555 |

## Observed NPCs by looted-corpse sample

| Band | NPCs |
|---|---|
| low | 1212 |
| limited | 1377 |
| established | 714 |

## Quality checks

| Check | Value |
|---|---|
| pairs with unknown probability (no denominator) | 0 |
| pairs below 0.01 % (flagged tiny, not rounded to 0) | 0 |
| DT mobs without opened corpses (skipped, no chance) | 256 |
| DT mobs with kills but no item drops | 186 |
| EG Link quest-class pairs considered | 180 |
| EG Link pairs shadowed by DT (not added) | 0 |
| pairs removed by curation/exclusions.json | 0 |
| DT records with inconsistent counts (items dropped) | 0 |
| rulesets | WoW Forever live (observed; DT includes a small Forever-beta import, see DATA_AUDIT) |
| methods | kill only |

## Competitor comparison

Not performed with numbers: MobValue and Tnny's Mob Loot publish no licensed data files and their listing figures are marketing claims, so no overlap metric is reported.
