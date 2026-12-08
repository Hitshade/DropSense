# Coverage report

Built from DT `66881d9fdfea` (data built 2026-12-08T05:28:07Z) and EG Link via DT. Kill loot only; skinning, pickpocket, gathering, fishing and containers are not in 1.0.

Coverage is partial by nature: these are the NPCs that players reported. Absence means *unknown*, never *does not drop*.

## Layers

| Layer | NPCs | NPC-item pairs |
|---|---|---|
| observed (DT shared.json) | 2993 | 19369 |
| alternate (EG Link via DT, quest-class items only) | 131 | 171 |
| any layer | 2993 | 19540 |

## Sample size of item pairs (opened corpses)

| Band | Pairs |
|---|---|
| low (<10) | 3981 |
| limited (10-49) | 8204 |
| established (>=50) | 7355 |

## Observed NPCs by looted-corpse sample

| Band | NPCs |
|---|---|
| low | 1415 |
| limited | 1134 |
| established | 444 |

## Quality checks

| Check | Value |
|---|---|
| pairs with unknown probability (no denominator) | 0 |
| pairs below 0.01 % (flagged tiny, not rounded to 0) | 0 |
| DT mobs without opened corpses (skipped, no chance) | 238 |
| DT mobs with kills but no item drops | 225 |
| EG Link quest-class pairs considered | 171 |
| EG Link pairs shadowed by DT (not added) | 0 |
| pairs removed by curation/exclusions.json | 0 |
| DT records with inconsistent counts (items dropped) | 0 |
| rulesets | WoW Forever live (observed; DT includes a small Forever-beta import, see DATA_AUDIT) |
| methods | kill only |

## Competitor comparison

Not performed with numbers: MobValue and Tnny's Mob Loot publish no licensed data files and their listing figures are marketing claims, so no overlap metric is reported.
