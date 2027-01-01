# Coverage report

Built from DT `d47f5d725b83` (data built 2027-01-01T02:24:36Z) and EG Link via DT. Kill loot only; skinning, pickpocket, gathering, fishing and containers are not in 1.0.

Coverage is partial by nature: these are the NPCs that players reported. Absence means *unknown*, never *does not drop*.

## Layers

| Layer | NPCs | NPC-item pairs |
|---|---|---|
| observed (DT shared.json) | 3767 | 51786 |
| alternate (EG Link via DT, quest-class items only) | 167 | 222 |
| any layer | 3767 | 52008 |

## Sample size of item pairs (opened corpses)

| Band | Pairs |
|---|---|
| low (<10) | 2538 |
| limited (10-49) | 10902 |
| established (>=50) | 38568 |

## Observed NPCs by looted-corpse sample

| Band | NPCs |
|---|---|
| low | 864 |
| limited | 1314 |
| established | 1589 |

## Quality checks

| Check | Value |
|---|---|
| pairs with unknown probability (no denominator) | 0 |
| pairs below 0.01 % (flagged tiny, not rounded to 0) | 0 |
| DT mobs without opened corpses (skipped, no chance) | 303 |
| DT mobs with kills but no item drops | 129 |
| EG Link quest-class pairs considered | 222 |
| EG Link pairs shadowed by DT (not added) | 0 |
| pairs removed by curation/exclusions.json | 0 |
| DT records with inconsistent counts (items dropped) | 0 |
| rulesets | WoW Forever live (observed; DT includes a small Forever-beta import, see DATA_AUDIT) |
| methods | kill only |

## Competitor comparison

Not performed with numbers: MobValue and Tnny's Mob Loot publish no licensed data files and their listing figures are marketing claims, so no overlap metric is reported.
