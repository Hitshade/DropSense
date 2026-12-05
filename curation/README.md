# Curation

Hand-reviewed facts that the generated data cannot supply on its own. Everything here is data, checked by
`python -m tools.build`; nothing is executed.

| File | What it holds |
|---|---|
| `purposes.json` | Reviewed item purposes (Darkmoon Faire turn-ins, repeatable reputation turn-ins). Each record names the quests and factions that support it. The build re-checks every record against the pinned ForeverDB quest objectives and fails if a quest no longer requires the item, is no longer repeatable, or no longer rewards the faction. |
| `sources.json` | Source ids used in `sourceRefs`, resolved to URLs and notes. |
| `rules.json` | Category taxonomy, default priorities and the runtime item-class rules (which use the game client's own item class, so no item metadata ships). |
| `exclusions.json` | Sourced removals (none yet). Small samples are never treated as removal. |
| `corrections.json` | Reviewed label overrides (none yet). Corrections never change drop evidence. |
| `reviewed_fixtures.json` | Real NPC/item pairs cross-checked against a public reference, asserted by the tests. |

## Review status values

- `verified-public`: matches the source edge **and** a human-readable public page (see `sources.json`).
- `source-edge`: matches the cited source edge; not yet checked by a person. Shipped, but listed in
  `docs/reports/classification.md` as pending human review.

## Adding a record

1. Find the quest that *requires* the item (objective), not one that rewards it.
2. Confirm the quest is repeatable and what it rewards (reputation faction) in the pinned ForeverDB.
3. Add the record with `review: "source-edge"`; upgrade to `verified-public` only after checking a public page,
   and add that page to `sources.json`.
4. Run `python -m tools.build --offline --locked` and the tests.

Do not paste quest or guide prose. Labels are short string keys resolved in `addon/DropSense/Locale/enUS.lua`.
