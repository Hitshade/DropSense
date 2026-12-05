# Coverage report

Built from DT `b3ea6f02c1a6` (data built 2026-12-05T16:16:55Z) and EG Link via DT, plus Classic estimates from pfQuest `104f35678ca3` (VMaNGOS). Kill loot only; skinning, pickpocket, gathering, fishing and containers are not in 1.0.

Coverage is partial by nature: these are the NPCs that players reported. Absence means *unknown*, never *does not drop*.

## Layers

| Layer | NPCs | NPC-item pairs |
|---|---|---|
| observed (DT shared.json) | 2763 | 15808 |
| alternate (EG Link via DT, quest-class items only) | 122 | 162 |
| classic estimate (pfQuest/VMaNGOS, pairs without Forever observations, >=0.1 %) | 4049 | 59397 |
| any layer | 4527 | 75367 |

## Sample size of item pairs (opened corpses)

| Band | Pairs |
|---|---|
| low (<10) | 3981 |
| limited (10-49) | 6895 |
| established (>=50) | 5094 |
| Classic estimate (no sample) | 59397 |

## Observed NPCs by looted-corpse sample

| Band | NPCs |
|---|---|
| low | 1463 |
| limited | 981 |
| established | 319 |

## Quality checks

| Check | Value |
|---|---|
| pairs with unknown probability (no denominator) | 0 |
| pairs below 0.01 % (flagged tiny, not rounded to 0) | 0 |
| DT mobs without opened corpses (skipped, no chance) | 210 |
| DT mobs with kills but no item drops | 231 |
| EG Link quest-class pairs considered | 162 |
| EG Link pairs shadowed by DT (not added) | 0 |
| pairs removed by curation/exclusions.json | 0 |
| DT records with inconsistent counts (items dropped) | 0 |
| Classic pairs below 0.1 % (world drops, not shipped) | 132337 |
| Classic pairs already observed on Forever (Forever wins, not shipped) | 7077 |
| NPCs known only from Classic estimates | 1763 |
| rulesets | WoW Forever live (observed; DT includes a small Forever-beta import, see DATA_AUDIT) and Classic 1.12 (estimates, labelled) |
| methods | kill only |

## Competitor comparison

Not performed with numbers: MobValue and Tnny's Mob Loot publish no licensed data files and their listing figures are marketing claims, so no overlap metric is reported.
