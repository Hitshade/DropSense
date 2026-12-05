# Classification report

Purposes come from two places: reviewed curation records (shipped in `Data/Purposes.lua`) and the game client's own item class at runtime (Trade Goods, Recipe, pets, mounts, quest items, gear). The client rule needs no shipped item metadata. The class column below uses ForeverDB item classes for this report only.

## Curated records by category

| Category | Records |
|---|---|
| darkmoon | 7 |
| reputation | 44 |

Curated items that appear in shipped drop data: 40 of 51.

Records pending human review (status `source-edge`): 50; verified against a public page: 1.

## Items in drop data by ForeverDB item class (runtime label source)

| Class | Distinct items |
|---|---|
| Armor | 2020 |
| Quest | 1005 |
| Weapon | 589 |
| Recipe | 464 |
| Miscellaneous | 362 |
| Trade Goods | 220 |
| Consumable | 180 |
| unknown in FDB | 162 |
| class 13 | 28 |
| Container | 24 |
| class 6 | 5 |
| class 11 | 1 |

Items whose class is `unknown in FDB` still get a runtime label from the client when it reports one; otherwise they stay unlabelled (unknown), which hides them from the compact tooltip unless wishlisted or priced.

## Pending review

| Item | Name | Category | Label | Quests |
|---|---|---|---|---|
| 4363 | Copper Modulator | darkmoon | DMF_TURNIN | 7894 |
| 4582 | Soft Bushy Tail | darkmoon | DMF_TURNIN | 7901 |
| 5134 | Small Furry Paw | darkmoon | DMF_TURNIN | 7899 |
| 8483 | Wastewander Water Pouch | reputation | REP_TURNIN | 1878 |
| 9259 | Troll Tribal Necklace | reputation | REP_TURNIN | 2881 |
| 11382 | Blood of the Mountain | reputation | REP_TURNIN | 6646 |
| 11404 | Evil Bat Eye | darkmoon | DMF_TURNIN | 7903,7943 |
| 11407 | Torn Bear Pelt | darkmoon | DMF_TURNIN | 7900 |
| 12840 | Minion's Scourgestone | reputation | REP_TURNIN | 5402,5408,5510 |
| 12841 | Invader's Scourgestone | reputation | REP_TURNIN | 5403,5407,5509 |
| 12843 | Corruptor's Scourgestone | reputation | REP_TURNIN | 5404,5406,5508 |
| 14047 | Runecloth | reputation | CLOTH_TURNIN | 7796,7801,7806,7812,7819,7825,7832,7837 |
| 17010 | Fiery Core | reputation | REP_TURNIN | 6643 |
| 17011 | Lava Core | reputation | REP_TURNIN | 6644 |
| 18945 | Dark Iron Residue | reputation | REP_TURNIN | 7737 |
| 19698 | Zulian Coin | reputation | REP_TURNIN | 8195 |
| 19699 | Razzashi Coin | reputation | REP_TURNIN | 8195 |
| 19700 | Hakkari Coin | reputation | REP_TURNIN | 8195 |
| 19701 | Gurubashi Coin | reputation | REP_TURNIN | 8238 |
| 19702 | Vilebranch Coin | reputation | REP_TURNIN | 8238 |
| 19703 | Witherbark Coin | reputation | REP_TURNIN | 8238 |
| 19704 | Sandfury Coin | reputation | REP_TURNIN | 8239 |
| 19705 | Skullsplitter Coin | reputation | REP_TURNIN | 8239 |
| 19706 | Bloodscalp Coin | reputation | REP_TURNIN | 8239 |
| 19813 | Punctured Voodoo Doll | reputation | REP_TURNIN | 8184 |
| 19814 | Punctured Voodoo Doll | reputation | REP_TURNIN | 8186 |
| 19815 | Punctured Voodoo Doll | reputation | REP_TURNIN | 8185 |
| 19816 | Punctured Voodoo Doll | reputation | REP_TURNIN | 8187 |
| 19817 | Punctured Voodoo Doll | reputation | REP_TURNIN | 8188 |
| 19818 | Punctured Voodoo Doll | reputation | REP_TURNIN | 8189 |
| 19819 | Punctured Voodoo Doll | reputation | REP_TURNIN | 8190 |
| 19820 | Punctured Voodoo Doll | reputation | REP_TURNIN | 8191 |
| 19821 | Punctured Voodoo Doll | reputation | REP_TURNIN | 8192 |
| 19933 | Glowing Scorpid Blood | darkmoon | DMF_TURNIN | 8222,8223 |
| 20404 | Encrypted Twilight Text | reputation | REP_TURNIN | 8319 |
| 20513 | Abyssal Crest | reputation | REP_TURNIN | 8362 |
| 20514 | Abyssal Signet | reputation | REP_TURNIN | 8363 |
| 20515 | Abyssal Scepter | reputation | REP_TURNIN | 8364 |
| 20803 | Twilight Battle Orders | reputation | REP_TURNIN | 8498 |
| 21229 | Qiraji Lord's Insignia | reputation | REP_TURNIN | 8595 |
| 21377 | Deadwood Headdress Feather | reputation | REP_TURNIN | 8466,8467 |
| 21383 | Winterfall Spirit Beads | reputation | REP_TURNIN | 8469 |
| 22523 | Insignia of the Dawn | reputation | REP_TURNIN | 9221,9222,9223,9224,9225,9226,9227,9228 |
| 22524 | Insignia of the Crusade | reputation | REP_TURNIN | 9211,9213,9221,9222,9223,9224,9225,9226 |
| 22525 | Crypt Fiend Parts | reputation | REP_TURNIN | 9125 |
| 22526 | Bone Fragments | reputation | REP_TURNIN | 9127 |
| 22527 | Core of Elements | reputation | REP_TURNIN | 9129 |
| 22528 | Dark Iron Scraps | reputation | REP_TURNIN | 9132 |
| 22529 | Savage Frond | reputation | REP_TURNIN | 9137 |
| 22637 | Primal Hakkari Idol | reputation | REP_TURNIN | 8184,8185,8186,8187,8188,8189,8190,8191 |

## Top 100 items without a curated purpose, by number of NPCs that drop them

Representative NPC ids are the five lowest ids in the shipped data. This is a review queue, not an importance ranking.

| NPCs | Item | Name (FDB) | Class | Example NPCs |
|---|---|---|---|---|
| 1001 | 7909 | Aquamarine | ? | 92 429 672 676 678 |
| 958 | 4306 | Silk Cloth | ? | 3 48 202 203 210 |
| 872 | 7910 | Star Ruby | 7 | 193 675 677 678 680 |
| 735 | 818 | Tigerseye | ? | 30 36 40 43 46 |
| 728 | 2592 | Wool Cloth | 7 | 3 48 98 122 125 |
| 727 | 2589 | Linen Cloth | ? | 3 6 38 40 48 |
| 711 | 1206 | Moss Agate | 7 | 3 48 98 115 122 |
| 709 | 4338 | Mageweave Cloth | ? | 232 587 588 595 597 |
| 683 | 8766 | Morning Glory Dew | ? | 193 603 950 1045 1046 |
| 668 | 13446 | Major Healing Potion | 0 | 193 603 868 950 1045 |
| 643 | 1210 | Shadowgem | 7 | 36 61 95 98 100 |
| 615 | 3385 | Lesser Mana Potion | 0 | 3 48 202 203 205 |
| 600 | 10306 | Scroll of Spirit IV | 0 | 193 603 950 1045 1046 |
| 597 | 10305 | Scroll of Protection IV | 0 | 193 868 950 1045 1046 |
| 477 | 929 | Healing Potion | 0 | 3 48 202 203 205 |
| 475 | 774 | Malachite | 7 | 30 36 40 43 46 |
| 466 | 1205 | Melon Juice | ? | 3 48 202 203 205 |
| 437 | 5759 | Thorium Lockbox | 15 | 603 1045 1046 1047 1048 |
| 418 | 1478 | Scroll of Protection II | 0 | 3 48 202 203 205 |
| 415 | 1712 | Scroll of Spirit II | 0 | 3 48 202 203 205 |
| 412 | 1705 | Lesser Moonstone | 7 | 210 232 334 335 397 |
| 401 | 13444 | Major Mana Potion | 0 | 603 1045 1046 1047 1048 |
| 395 | 3928 | Superior Healing Potion | ? | 669 670 672 675 676 |
| 394 | 1708 | Sweet Nectar | ? | 412 422 587 588 595 |
| 392 | 1710 | Greater Healing Potion | 0 | 422 587 588 595 597 |
| 391 | 1529 | Jade | 7 | 92 300 314 315 334 |
| 380 | 4421 | Scroll of Protection III | 0 | 660 667 669 670 671 |
| 380 | 4424 | Scroll of Spirit III | 0 | 660 667 669 670 671 |
| 376 | 6149 | Greater Mana Potion | ? | 669 670 672 675 676 |
| 375 | 20400 | Pumpkin Bag | 1 | 1045 1046 1559 1788 1805 |
| 374 | 4500 | Traveler's Backpack | 1 | 1045 1046 1559 1788 1805 |
| 373 | 2290 | Scroll of Intellect II | 0 | 205 206 210 212 300 |
| 372 | 858 | Lesser Healing Potion | 0 | 95 98 117 121 122 |
| 371 | 954 | Scroll of Strength | 0 | 3 48 98 122 125 |
| 369 | 1179 | Ice Cold Milk | ? | 95 98 117 121 122 |
| 369 | 1645 | Moonberry Juice | ? | 422 669 670 672 675 |
| 369 | 1711 | Scroll of Stamina II | 0 | 205 206 210 212 300 |
| 368 | 3012 | Scroll of Agility | 0 | 3 48 98 122 127 |
| 365 | 4425 | Scroll of Agility III | 0 | 193 863 864 950 1492 |
| 364 | 4426 | Scroll of Strength III | 0 | 193 864 865 868 950 |
| 361 | 10307 | Scroll of Stamina IV | 0 | 1045 1046 1047 1049 1050 |
| 360 | 3864 | Citrine | ? | 92 115 314 315 412 |
| 353 | 10308 | Scroll of Intellect IV | 0 | 1045 1046 1048 1049 1050 |
| 352 | 2289 | Scroll of Strength II | 0 | 587 588 595 597 660 |
| 351 | 1477 | Scroll of Agility II | 0 | 587 588 595 597 660 |
| 351 | 2770 | Copper Ore | 7 | 30 40 43 46 60 |
| 350 | 2455 | Minor Mana Potion | 0 | 95 98 117 121 122 |
| 347 | 1181 | Scroll of Spirit | 0 | 40 46 60 61 79 |
| 347 | 3013 | Scroll of Protection | 0 | 40 46 60 61 79 |
| 320 | 4422 | Scroll of Stamina III | 0 | 669 670 672 675 676 |
| 318 | 955 | Scroll of Intellect | 0 | 95 98 117 121 122 |
| 318 | 4419 | Scroll of Intellect III | 0 | 669 670 672 675 676 |
| 316 | 1180 | Scroll of Stamina | 0 | 95 98 117 121 122 |
| 307 | 8952 | Roasted Quail | ? | 193 603 868 1045 1046 |
| 298 | 5758 | Mithril Lockbox | 15 | 1559 1785 1787 1794 1800 |
| 296 | 805 | Small Red Pouch | 1 | 6 30 38 40 43 |
| 292 | 828 | Small Blue Pouch | 1 | 6 30 38 40 43 |
| 291 | 5571 | Small Black Pouch | 1 | 6 30 38 40 43 |
| 290 | 4496 | Small Brown Pouch | ? | 6 30 38 40 43 |
| 289 | 5572 | Small Green Pouch | 1 | 6 30 38 40 43 |
| 277 | 10310 | Scroll of Strength IV | 0 | 1045 1046 1048 1788 1802 |
| 271 | 8146 | Wicked Claw | ? | 682 684 685 686 687 |
| 264 | 10309 | Scroll of Agility IV | 0 | 1050 1788 1802 1805 1832 |
| 260 | 2598 | Pattern: Red Linen Robe | 9 | 30 40 43 46 60 |
| 251 | 3609 | Plans: Copper Chain Vest | 9 | 30 40 43 46 79 |
| 246 | 13443 | Superior Mana Potion | ? | 193 868 950 1783 1784 |
| 238 | 3827 | Mana Potion | 0 | 762 763 764 765 766 |
| 237 | 4636 | Strong Iron Lockbox | ? | 92 667 671 684 687 |
| 233 | 159 | Refreshing Spring Water | ? | 6 38 40 46 60 |
| 227 | 4638 | Reinforced Steel Lockbox | ? | 193 818 950 1492 1493 |
| 224 | 856 | Blue Leather Bag | 1 | 36 98 100 117 127 |
| 219 | 4599 | Cured Ham Steak | ? | 422 669 670 672 675 |
| 218 | 4633 | Heavy Bronze Lockbox | ? | 205 206 210 212 334 |
| 211 | 4637 | Steel Lockbox | ? | 670 672 677 678 679 |
| 205 | 118 | Minor Healing Potion | 0 | 40 46 60 61 79 |
| 201 | 2835 | Rough Stone | 7 | 30 40 43 61 79 |
| 193 | 4634 | Iron Lockbox | ? | 314 315 412 503 507 |
| 188 | 2772 | Iron Ore | 7 | 92 212 300 534 598 |
| 188 | 3858 | Mithril Ore | 7 | 92 679 680 710 751 |
| 184 | 2771 | Tin Ore | 7 | 125 171 203 212 300 |
| 180 | 3771 | Wild Hog Shank | ? | 412 422 587 588 595 |
| 178 | 5635 | Sharp Claw | 7 | 205 206 213 335 441 |
| 177 | 8948 | Dried King Bolete | 0 | 1783 1784 1785 1787 1788 |
| 173 | 7912 | Solid Stone | 7 | 92 679 680 710 813 |
| 172 | 4563 | Billy Club | 2 | 43 46 79 97 99 |
| 170 | 17683 | Book: Gift of the Wild II | 9 | 8895 8898 8899 8903 8906 |
| 168 | 768 | Lumberjack Axe | 2 | 43 46 79 97 99 |
| 167 | 3770 | Mutton Chop | ? | 205 206 212 300 315 |
| 163 | 8181 | Hunting Rifle | 2 | 43 46 60 79 97 |
| 162 | 17414 | Codex: Prayer of Fortitude II | 9 | 8903 8908 8911 9045 9096 |
| 162 | 18335 | Pristine Black Diamond | 12 | 1788 1832 1836 1843 1846 |
| 158 | 5637 | Large Fang | 7 | 205 206 507 533 534 |
| 154 | 765 | Silverleaf | 7 | 30 79 94 118 448 |
| 152 | 2447 | Peacebloom | 7 | 30 60 118 448 472 |
| 151 | 2287 | Haunch of Meat | ? | 98 117 123 124 125 |
| 150 | 3914 | Journeyman's Backpack | 1 | 232 675 680 709 710 |
| 147 | 18600 | Tome of Arcane Brilliance | 9 | 8903 8907 8908 8911 9096 |
| 143 | 10620 | Thorium Ore | 7 | 1806 1808 1812 1816 1821 |
| 138 | 3190 | Beatstick | 2 | 43 46 60 97 116 |
| 135 | 767 | Long Bo Staff | 2 | 43 46 60 97 116 |
