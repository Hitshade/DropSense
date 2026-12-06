# Coverage report

Built from DT `4c23c80fd4b5` (data built 2026-12-06T23:25:30Z) and EG Link via DT. Kill loot only; skinning, pickpocket, gathering, fishing and containers are not in 1.0.

Coverage is partial by nature: these are the NPCs that players reported. Absence means *unknown*, never *does not drop*.

## Layers

| Layer | NPCs | NPC-item pairs |
|---|---|---|
| observed (DT shared.json) | 2894 | 17560 |
| alternate (EG Link via DT, quest-class items only) | 129 | 169 |
| any layer | 2895 | 17729 |

## Sample size of item pairs (opened corpses)

| Band | Pairs |
|---|---|
| low (<10) | 3981 |
| limited (10-49) | 7610 |
| established (>=50) | 6138 |

## Observed NPCs by looted-corpse sample

| Band | NPCs |
|---|---|
| low | 1447 |
| limited | 1071 |
| established | 376 |

## Quality checks

| Check | Value |
|---|---|
| pairs with unknown probability (no denominator) | 0 |
| pairs below 0.01 % (flagged tiny, not rounded to 0) | 0 |
| DT mobs without opened corpses (skipped, no chance) | 205 |
| DT mobs with kills but no item drops | 232 |
| EG Link quest-class pairs considered | 169 |
| EG Link pairs shadowed by DT (not added) | 0 |
| pairs removed by curation/exclusions.json | 0 |
| DT records with inconsistent counts (items dropped) | 0 |
| rulesets | WoW Forever live (observed; DT includes a small Forever-beta import, see DATA_AUDIT) |
| methods | kill only |

## Competitor comparison

Not performed with numbers: MobValue and Tnny's Mob Loot publish no licensed data files and their listing figures are marketing claims, so no overlap metric is reported.
