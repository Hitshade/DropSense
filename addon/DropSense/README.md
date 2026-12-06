# DropSense

DropSense adds a few lines to the tooltip of any enemy you hover in WoW: Forever. They tell you which useful
items it drops and what each one is for: Darkmoon Faire turn-ins, reputation turn-ins, crafting materials,
recipes, pets and mounts, quest items, items worth money on the auction house, and your own wishlist.

```
Dread Swoop
  Buzzard Wing             Crafting: Cooking   4s 14c
  Long Tail Feather        Crafting: Leather   3s 3c
  Headhunter's Spaulders   Equipment          35s 36c
  +5 more - hold Shift
```

Item names keep their normal quality colour. The purpose on the right is coloured by category, and the value
uses gold, silver and copper colours.

Hold **Shift** for details: drop chance, how many recorded looted corpses the chance is based on, which data set it
came from, how many are needed for a turn-in, and the auction estimate.

## Install

Unzip so that `Interface/AddOns/DropSense` contains `DropSense.toc`, then restart the game. Requires the
WoW: Forever client (Interface 16001). No other addons are needed.

## Using it

- Hover an enemy. Up to 5 lines show (you can choose 3 to 10). Shift shows up to 25 with details.
- `/dropsense` (or `/dsense`) opens the options. The minimap button does the same. Right-click it to turn the
  tooltip lines on or off.
- `/dropsense track <item ID or link>` adds an item to your wishlist (up to 200). With the Wishlist category on,
  eligible tracked drops from enabled sources rank first and skip the minimum chance. Row limits still apply.
  `/dropsense list` shows tracked items, and `/dropsense untrack` removes one.
- `/dropsense sources` prints the dataset version and credits. `/dropsense help` lists every command.

### Options
- **Tooltip:** Shift details, hint line, chances and values in the short view, dead enemies, minimap button,
  colour by purpose, minimum chance, and how many lines each view shows.
- **Categories:** which kinds of drops count as noteworthy. The coloured dot is the colour used in the tooltip.
- **Small samples:** A drop seen once in fewer than 10 opened corpses is hidden by default. Enable **Show one-off
  drops in tiny samples** on the Tooltip page to see these drops. Below 50 opened corpses, compact rows show a
  sample marker alongside the approximate percentage if compact chances are enabled. Shift shows the estimate
  and how many opened corpses held the item.
- **Prices:** price source (Automatic uses TSM first, then Auctionator), value in the short view, a reminder when
  Auctionator prices are old, and the value at which an item counts as "worth money". The cutoff uses 5s steps
  and defaults to 1g. Enter amounts such as `5s` or `1g 5s`. A number by itself means silver.
- **Wishlist:** add and remove tracked items.
- **Sources:** which evidence is used, plus the installed dataset and credits.

## Prices
Prices are optional and read only from your own TradeSkillMaster or Auctionator data. DropSense never scans the
auction house. If Auctionator last saw a shown item three or more days ago, the tooltip adds a short line asking
you to scan, and chat gets one note per session. TSM does not report the age of its prices, so TSM prices never
trigger that reminder. Bound items never show a value.

## Where the numbers come from
- **Observed on WoW: Forever:** player-recorded loot counts from Forever Drop Tables, which also merges
  Blackthornes Farmer, EG Link and Everloot data. Chance = share of kills that were lootable x share of opened
  corpses that held the item.
- **EG Link:** for quest items that Drop Tables leaves out, Efficient Games' solo-corpse counts.
- **~Classic:** where nothing has been recorded on Forever yet, the Classic loot table chance from pfQuest's
  VMaNGOS-based database, always marked `~Classic`. Forever may differ.

An item that is not listed is unknown, not impossible. Chances are never shown as 0 %, and small samples are
labelled.

## Experimental personal loot log

Use `/dropsense record on` to try the opt-in recorder. While testing, loot your own outdoor kills solo and
target the corpse before opening it. Avoid skinning, picking herbs, or mining corpses with recording on.
The pilot counts only loot windows attributable to one readable dead creature. It skips empty, incomplete,
grouped, instanced, or ambiguous windows and deduplicates a corpse within a session. These are counts per
verified opened window. Kill rates and the bundled data are separate.

Target a recorded NPC and run `/dropsense record export`, or pass its numeric NPC ID. Copy the first field,
open the GitHub Issues link in the second field, and paste the JSON in a public issue titled
**Loot observations: NPC ID**. Include whether the same kills were also recorded for another data project.
If sharing a newer export from the same character or installation, update the original issue rather than
submitting it as a new batch. Exports are cumulative and contain only build, NPC and item IDs, and counts.
They are reviewed manually. The addon never uploads them.

`/dropsense record off` pauses recording. After a client build change, export the previous sample before
running `/dropsense record clear confirm` and opting in again. The client saves the log on its normal
SavedVariables cycle.

## Known limits
- Kill loot only. Skinning, pickpocketing, gathering, fishing and containers are not covered yet.
- Some quest items only drop while you have the quest. Those rows say so.
- Coverage depends on what players have recorded. Rare enemies may only have Classic estimates, or nothing.
- English text only for now.

## Licence
Code: GPL-3.0-or-later (`LICENSE`). Data and libraries keep their own licences: see
`THIRD_PARTY_NOTICES.md` and the `LICENSES` folder. Built with AI-assisted coding and review.
