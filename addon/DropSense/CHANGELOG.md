# Changelog

## 1.0.16 (2026-12-31)

- Refresh bundled Forever loot data with 3,767 enemies and 52,008 enemy-item pairs.

## 1.0.15 (2026-12-30)

- Refresh bundled Forever loot data with 3,758 enemies and 49,522 enemy-item pairs.

## 1.0.14 (2026-12-28)

- Refresh bundled Forever loot data with 3,747 enemies and 48,062 enemy-item pairs.

## 1.0.13 (2026-12-27)

- Refresh bundled Forever loot data with 3,721 enemies and 46,148 enemy-item pairs.

## 1.0.12 (2026-12-26)

- Refresh bundled Forever loot data with 3,675 enemies and 42,478 enemy-item pairs.

## 1.0.11 (2026-12-25)

- Refresh bundled Forever loot data with 3,650 enemies and 41,199 enemy-item pairs.
- Read both pinned ForeverDB quest-objective files to verify all 51 curated item purposes.

## 1.0.10 (2026-12-24)

- Refresh bundled Forever loot data with 3,635 enemies and 40,289 enemy-item pairs.

## 1.0.9 (2026-12-22)

- Refresh bundled Forever loot data with 3,531 enemies and 36,588 enemy-item pairs.

## 1.0.8 (2026-12-18)

- Refresh bundled Forever loot data with 3,459 enemies and 32,161 enemy-item pairs.
- Refresh the ForeverDB snapshot used to verify curated item purposes at build time.

## 1.0.7 (2026-12-13)

- Refresh bundled loot observations and rebuild with the latest pinned ForeverDB verification data.

## 1.0.6 (2026-12-12)

- Refresh bundled loot observations and rebuild with the latest pinned ForeverDB verification data.

## 1.0.5 (2026-12-10)

- Refresh bundled Forever Drop Tables observations to revision ffca47906749.

## 1.0.4 (2026-12-08)

- Refresh bundled Forever loot observations to upstream revision 66881d9fdfea.

- Add a setting to hide sample warning labels in the compact tooltip.

- Add an optional auction-price sort to both tooltip views.

## 1.0.3 (2026-12-06)

- Add optional item icons to the enemy tooltip and native coin icons to its auction and vendor prices.
- Refresh bundled Forever observations to Drop Tables revision 4c23c80fd4b5.

## 1.0.2 (2026-12-06)

- Support the optional Forever Drop Tables Data addon, with bundled fallback and source labels.
- Add optional vendor sell prices and an independent vendor value threshold.
- Skip restricted unit data safely, including in instances.
- Removed the minimum drop chance and one-off sample filters. Small samples retain their warnings.
- Removed Classic loot estimates and their source toggle. DropSense shows only Forever observations.

## 1.0.1 (2026-12-05)

- Refreshed the pinned Drop Tables dataset to `fcce56a0994a` (data `029b98974ab5`).
- Added sample labels alongside approximate compact chances and observed item counts in Shift details.
- Restricted opt-in filtering to one-off drops in fewer than 10 opened corpses.
- Added auction cutoff entry in gold and silver with native coin icons and 5s steps.
- Paused the experimental loot recorder in release builds while preserving its code and saved samples.

## 1.0.0 (2026-12-05)

- First full release for WoW: Forever 1.60.1.
- Failed item data loads now release price lookup slots. Added a regression test for queue recovery.
- Clarified when wishlist drops and auction estimates appear.
- Owner confirmed the options layout and tooltip behavior alongside tooltip skinning addons in a smoke check.

## 1.0.0-beta.6 (2026-12-05) - fixes from the independent Codex audit

### Fixed
- Bound items could show an auction value while the client had not loaded the item yet. Prices now fail closed:
  no value or market row until the item's bind type is known; the item is requested and the tooltip cache is
  cleared when it arrives.
- Failed item loads (`GET_ITEM_INFO_RECEIVED` with success false) now free their slots in the late-name queue, so
  they can no longer use up the 64-entry cap for the rest of the session.
- The options window scales down to fit small screens or large UI scales (scale 1 where it fits, never below 0.6).
- Saved-settings repair now reports corrupt nested values (sources, categories, wishlist, minimap) in diagnostics.

### Docs
- "Recorded kills" corrected to "looted corpses" (the number shown is opened corpses). Release wording no longer
  claims a full in-game test. Stale beta.2 coin-icon note and report heading corrected.

### Tests actually run
- Mocked Lua suite: 47 passed, 0 failed (new: uncached bound/tradable pricing, failed-load queue drain, nested
  settings repair, window fit). The two bug tests fail on beta.5 code and pass on beta.6.

## 1.0.0-beta.5 (2026-12-05) - layout fixes

### Fixed
- Sources page: the Classic estimates description no longer spills past the bottom of the Evidence card.
- Categories page: more room under the footer note.

### Added (repo only, not in the addon ZIP)
- `publishing/screenshots/` with styled CurseForge and Reddit images and `tools/art/make_screenshots.py`.

## 1.0.0-beta.4 (2026-12-05) - colour by purpose

### Added
- Purpose labels in the tooltip are tinted by category (for example Darkmoon violet, recipes orange, crafting
  materials white, vendor grey). Item names keep their normal quality colour. Option `colorPurposes` (Tooltip
  page, default on). The Categories page shows each category's colour as a dot beside its switch.

### Tests actually run
- Mocked Lua suite: 43 passed, 0 failed (new: purpose colours on/off, every category has a unique colour).

## 1.0.0-beta.3 (2026-12-05) - owner feedback from the beta.2 test

### Changed
- Prices are coloured the usual WoW way: gold amounts in gold, silver in silver, copper in copper, in both the
  short view and the Shift details (details keep every coin).
- Automatic price source now tries TSM first (its market value refreshes more often) and falls back to
  Auctionator. The header status lists them in that order.
- Slider units ("%", "items", "g") sit beside the value box instead of inside it, so they no longer overlap the
  number.

### Added
- Reminder to scan the AH when prices are old: if Auctionator last saw a shown item 3 or more days ago (or over 21
  days, when it reports none), the tooltip adds one muted line and chat gets one note per session. Uses
  Auctionator's own `GetAuctionAgeByItemID`; TSM exposes no age, so TSM prices never trigger it. Option
  `staleReminder` (Prices page, default on). Shift details mark old prices with ", old".

### Tests actually run
- Mocked Lua suite: 42 passed, 0 failed (new: coin colours, TSM-first order, old-price reminder). Test reset now
  clears Auctionator and TSM mocks between tests.

## 1.0.0-beta.2 (2026-12-05) - owner feedback from the first in-game test

### Added
- Short view shows each item's estimated auction value next to its purpose (`showValueCompact`, default on;
  needs Auctionator or TSM; bound items never show a value). Values are rounded. (beta.2 used the client's coin
  icons via `GetCoinTextureString`; beta.3 replaced them with coloured g/s/c text.) Price lookups now run in the short view when this is on.
- New options window layout in BuffTap's style: banner header with wordmark, master switch and status line
  (enemies covered, detected price addon), icon sidebar, page titles with icon and subtitle, rounded cards,
  pill switches with round knobs, rail sliders with typed values, a field-style dropdown for the price source,
  footer hint, reset moved to the sidebar. Inter font (OFL) for the window.
- New icon (gold bezel, blue crystal drop, coin badge), banner and sidebar icons, all drawn by
  `tools/art/make_art.py`.

### Fixed
- "Show minimap button" no longer spills outside its card over the Close row (it now sits in the Display card).

### Tests actually run
- Mocked Lua suite: 40 passed, 0 failed (new: value in the short view, coin rounding, every options control).
- Still not run in the live client beyond the owner's first look at beta.1.

## 1.0.0-beta.1 (2026-12-05) - release candidate, not yet tested in the live client

First release candidate.

### Added
- Unit tooltip hook through `TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit)`, with a
  fallback to `OnTooltipSetUnit`. Creature GUIDs only; players, pets, friendly units and secret values
  (`issecretvalue`) are skipped. Re-entry and duplicate guards per tooltip build.
- Purpose-first rows: compact view (default 5) and Shift view (default 25) with chance, sample band, source,
  quantity, quest note and market value. Live Shift refresh via `MODIFIER_STATE_CHANGED` + `RefreshData`.
- Ranking: category priority, then reliability, then known chance, chance, price, item ID. A minimum-chance floor
  (default 1 %) that wishlist, rare recipes and collectibles bypass; Classic rows always respect it.
- Purposes: 51 curated, build-verified records (Darkmoon Faire and repeatable reputation turn-ins) plus runtime
  labels from the client's own item class (trade goods subclass, recipes, pets, mounts, quest items, gear, grey
  vendor items with a known sell price). No item metadata ships.
- Optional prices: `Auctionator.API.v1.GetAuctionPriceByItemID`, then TSM `DBMarket`. 60 s cache, 1,024 entries,
  30 lookups per tooltip; bound items are never marked as market items.
- Wishlist (200 cap), slash commands `/dropsense` and `/dsense`, debug ring buffer.
- BuffTap-style options window (sidebar pages Tooltip, Categories, Prices, Wishlist, Sources), native Settings
  entry, original icon, minimap button via embedded LibDataBroker-1.1 and LibDBIcon-1.0.
- SavedVariables `DropSenseDB` with schema version, sanitising of every field and repair of corrupt data.
- Data: Observed (Drop Tables, 2,763 NPCs), Alternate (EG Link quest-class items, 122 NPCs), Classic estimates
  (pfQuest/VMaNGOS, 4,049 NPCs, pairs >= 0.1 % without a Forever observation). 4,527 NPCs in total.
  Data version `6ef4530ffd0d`.

### Tests actually run
- Mocked Lua 5.1 suite: 37 passed, 0 failed (`lua5.1 tests/lua/run.lua`).
- Python build tests: 47 passed (`python -m pytest tests/python`).
- `python -m tools.verify`: all TOC files compile with `luac5.1 -p`, no global writes, manifest checksums match,
  fresh build reproduces the shipped data byte for byte.
- Not run: anything in the live WoW: Forever client. See `docs/reports/CLIENT_TESTS.md` in the source tree.
