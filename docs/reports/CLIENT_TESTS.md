# Client tests (WoW: Forever 1.60.1)

Follow-up smoke check on the updated beta.6 install: the owner reported that the options layout looked fine and the tooltip behaved well with tooltip skinning addons. The individual checklist results below record the scope of earlier checks.

Status of every check that needs the live client. The mocked suite covers the logic; these confirm the real API
behaves as the mocks assume. "Seen by owner" means the owner's in-game screenshots (beta.2 to beta.4, 2026-12-05)
show it working; it is not a full run of the check.

| # | Check | How | Status |
|---|---|---|---|
| 1 | Addon loads without errors | Enable DropSense, `/reload`, watch for a Lua error popup (enable script errors: `/console scriptErrors 1`) | seen by owner (no error reported) |
| 2 | Tooltip lines on a hostile NPC | Hover Northspring Windcaller (Feralas) or Primitive Owlbeast (Hinterlands): "Vibrant Plume - Darkmoon Faire turn-in" | seen by owner (Dread Swoop, Deepstrider Giant) |
| 3 | Lines appear once | Hover the same NPC repeatedly, move between NPCs; no duplicated DropSense block | not run |
| 4 | Live Shift | With the tooltip open, press and release Shift: view switches between compact and details without moving the mouse | not run |
| 5 | Nothing on players, pets, friendly NPCs | Hover a player, your pet, a vendor | not run |
| 6 | Dead NPC | Hover a corpse: hidden by default; shown when "Show lines on dead enemies" is on | not run |
| 7 | Uncached items | Fresh login, hover an NPC with rare drops: rows may say "Item #id" briefly, then the name fills in | not run |
| 8 | Options window | `/dropsense`: window opens, pages switch, switches and steppers change the tooltip; Esc closes it | seen by owner (all five pages) |
| 9 | Native settings entry | Game Menu > Options > AddOns > DropSense > "Open DropSense options" | not run |
| 10 | Minimap button | Icon shows; left-click opens options; right-click toggles lines; drag moves it; `/dropsense minimap` hides it | not run |
| 11 | Wishlist | `/dropsense track` + shift-click an item link; it shows on an NPC that drops it even below 1 % | not run |
| 12 | Prices | With Auctionator (after a scan) or TSM: details show a value; a tradable item worth >= 1 g gets a market row | seen by owner (TSM and Auctionator detected, values shown) |
| 13 | SavedVariables | Change settings, `/reload`, settings kept; `/dropsense reset confirm` restores defaults | not run |
| 14 | Combat | Hover enemies in combat: no taint or "action blocked" messages | not run |
| 15 | Performance | Hover many NPCs quickly in a busy zone: no stutter; `/dropsense debug show` lists no errors | not run |
| 16 | Window fits the screen | At your normal UI scale, `/dropsense`: the whole window is visible; at a large UI scale it shrinks instead of running off screen | not run |
| 17 | Uncached item prices | Fresh login, hover an enemy with soulbound gear you have never seen: no value on that gear, even after the name loads | not run |
