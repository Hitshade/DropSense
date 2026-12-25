# Classification report

Purposes come from two places: reviewed curation records (shipped in `Data/Purposes.lua`) and the game client's own item class at runtime (Trade Goods, Recipe, pets, mounts, quest items, gear). The client rule needs no shipped item metadata. The class column below uses ForeverDB item classes for this report only.

## Curated records by category

| Category | Records |
|---|---|
| darkmoon | 7 |
| reputation | 44 |

Curated items that appear in shipped drop data: 14 of 51.

Records pending human review (status `source-edge`): 50; verified against a public page: 1.

## Items in drop data by ForeverDB item class (runtime label source)

| Class | Distinct items |
|---|---|
| Armor | 3272 |
| Weapon | 732 |
| Recipe | 520 |
| Miscellaneous | 329 |
| Trade Goods | 195 |
| Consumable | 189 |
| Quest | 59 |
| class 13 | 33 |
| Container | 24 |
| class 6 | 4 |
| class 11 | 2 |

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
| 714 | 4306 | Silk Cloth | 7 | 3 48 202 203 210 |
| 550 | 2589 | Linen Cloth | 7 | 3 6 38 40 48 |
| 495 | 2592 | Wool Cloth | 7 | 3 48 98 122 125 |
| 431 | 4338 | Mageweave Cloth | 7 | 587 595 597 660 667 |
| 231 | 8766 | Morning Glory Dew | 0 | 950 1783 1784 1785 1787 |
| 197 | 1205 | Melon Juice | 0 | 3 202 203 205 206 |
| 189 | 1645 | Moonberry Juice | 0 | 669 670 676 745 750 |
| 185 | 262890 | Sealed Artisan's Writ | 0 | 1783 1784 1785 1789 1811 |
| 184 | 13446 | Major Healing Potion | 0 | 1783 1784 1785 1787 1789 |
| 173 | 1179 | Ice Cold Milk | 0 | 95 98 117 121 122 |
| 165 | 929 | Healing Potion | 0 | 48 202 203 205 212 |
| 163 | 3385 | Lesser Mana Potion | 0 | 3 48 202 203 205 |
| 162 | 8146 | Wicked Claw | 7 | 682 684 686 687 689 |
| 157 | 274964 | Mote of Unstable Magic | 15 | 1840 1846 1852 1853 5271 |
| 154 | 1708 | Sweet Nectar | 0 | 587 588 595 597 660 |
| 152 | 159 | Refreshing Spring Water | 0 | 6 38 40 46 80 |
| 150 | 262889 | Sealed Expert's Writ | 0 | 595 597 667 674 676 |
| 146 | 818 | Tigerseye | 7 | 36 95 113 114 116 |
| 144 | 4599 | Cured Ham Steak | 0 | 669 670 672 675 676 |
| 142 | 3928 | Superior Healing Potion | 0 | 669 710 751 782 783 |
| 140 | 7909 | Aquamarine | 7 | 752 781 1562 1783 2256 |
| 136 | 1710 | Greater Healing Potion | 0 | 587 588 595 660 667 |
| 134 | 213546 | Scroll: SHOOBEEDOOP | 0 | 92 667 680 683 687 |
| 129 | 858 | Lesser Healing Potion | 0 | 95 117 121 122 123 |
| 122 | 1210 | Shadowgem | 7 | 114 122 126 127 171 |
| 121 | 774 | Malachite | 7 | 36 43 46 95 113 |
| 119 | 5635 | Sharp Claw | 7 | 205 206 213 441 533 |
| 119 | 8952 | Roasted Quail | 0 | 5977 6004 6005 6006 6007 |
| 119 | 213544 | Scroll: TOPAZ YORAK | 0 | 669 677 686 687 701 |
| 113 | 213547 | Scroll: THAW WORDS | 0 | 597 687 689 696 697 |
| 112 | 213545 | Scroll: PEATCHY ATTAX | 0 | 660 667 669 684 686 |
| 110 | 211855 | Scroll: STHENIC LUNATE | 0 | 124 154 423 428 430 |
| 108 | 211853 | Scroll: VOCE WELL | 0 | 98 127 206 210 217 |
| 106 | 6149 | Greater Mana Potion | 0 | 750 781 783 1489 1490 |
| 101 | 213543 | Scroll: UPDOG | 0 | 597 682 697 736 745 |
| 100 | 2455 | Minor Mana Potion | 0 | 95 117 124 422 423 |
| 99 | 3771 | Wild Hog Shank | 0 | 587 588 595 597 660 |
| 99 | 262888 | Sealed Journeyman's Writ | 0 | 202 203 212 215 232 |
| 98 | 7910 | Star Ruby | 7 | 687 1559 2644 2647 2648 |
| 97 | 118 | Minor Healing Potion | 0 | 40 46 61 94 97 |
| 95 | 1181 | Scroll of Spirit | 0 | 124 126 474 504 589 |
| 93 | 3013 | Scroll of Protection | 0 | 46 95 124 285 474 |
| 93 | 8948 | Dried King Bolete | 0 | 1783 1784 1785 1787 1788 |
| 93 | 211854 | Scroll: OMIT KESA | 0 | 3 127 171 202 213 |
| 92 | 5637 | Large Fang | 7 | 205 206 533 681 682 |
| 91 | 3770 | Mutton Chop | 0 | 205 206 212 429 431 |
| 90 | 211784 | Scroll: WUBBA WUBBA | 0 | 124 127 171 212 217 |
| 88 | 2287 | Haunch of Meat | 0 | 98 117 123 124 423 |
| 85 | 1206 | Moss Agate | 7 | 202 213 424 433 435 |
| 79 | 17057 | Shiny Fish Scales | 15 | 391 544 645 871 873 |
| 79 | 248693 | Waylaid Crate: Expert Textiles | 0 | 92 678 687 691 940 |
| 78 | 1520 | Troll Sweat | 15 | 587 667 669 670 672 |
| 78 | 7972 | Ichor of Undeath | 7 | 1488 1489 1783 1784 1785 |
| 78 | 211786 | Scroll: CHAP BALK WELLES | 0 | 40 95 97 114 116 |
| 77 | 211780 | Scroll: KWYJIBO | 0 | 95 116 118 123 124 |
| 76 | 248691 | Waylaid Crate: Flowering Expert Herbs | 0 | 595 682 686 687 772 |
| 72 | 7973 | Big-mouth Clam | 7 | 747 750 751 752 922 |
| 72 | 248698 | Waylaid Crate: Artisan Textiles | 0 | 1784 1794 1811 1834 2645 |
| 71 | 13444 | Major Mana Potion | 0 | 1804 1836 4364 4493 4494 |
| 70 | 2318 | Light Leather | 7 | 113 213 345 441 454 |
| 70 | 5759 | Thorium Lockbox | 15 | 1788 1827 7028 7460 8528 |
| 70 | 248694 | Waylaid Crate: Expert Curiosities | 0 | 314 669 686 767 780 |
| 70 | 248696 | Waylaid Crate: Flowering Artisan Herbs | 0 | 1787 1788 1794 1795 1821 |
| 70 | 248697 | Waylaid Crate: Artisan Ore | 0 | 1794 2645 2648 4493 5277 |
| 68 | 211787 | Scroll: LOWER PING WHOMEVER | 0 | 40 199 454 478 1161 |
| 67 | 117 | Tough Jerky | 0 | 97 448 478 706 707 |
| 67 | 248690 | Waylaid Crate: Earthly Expert Herbs | 0 | 667 677 684 697 772 |
| 67 | 248695 | Waylaid Crate: Earthly Artisan Herbs | 0 | 1784 1789 1795 1804 1817 |
| 65 | 1414 | Cracked Sledge | 2 | 40 116 474 478 481 |
| 65 | 13443 | Superior Mana Potion | 0 | 1783 1784 1787 1789 1791 |
| 65 | 211785 | Scroll: CWAL | 0 | 36 95 117 199 423 |
| 64 | 248711 | Waylaid Crate: Artisan Fabrics | 0 | 1789 2646 2648 5256 5263 |
| 63 | 1411 | Withered Staff | 2 | 40 116 285 474 480 |
| 63 | 1416 | Rusty Hatchet | 2 | 40 478 480 481 1116 |
| 63 | 1417 | Beaten Battle Axe | 2 | 40 97 480 732 1115 |
| 63 | 5523 | Small Barnacled Clam | 7 | 126 127 171 391 422 |
| 62 | 2774 | Rust-covered Blunderbuss | 2 | 40 474 475 478 732 |
| 62 | 13823 | Stout War Staff | 2 | 1784 1785 2648 4494 5271 |
| 62 | 248692 | Waylaid Crate: Expert Ore | 0 | 686 696 938 1557 2250 |
| 61 | 12037 | Mystery Meat | 7 | 1082 1084 1150 1151 1152 |
| 61 | 248712 | Waylaid Crate: Artisan Ingots | 0 | 1783 2647 2648 5280 5711 |
| 60 | 248699 | Waylaid Crate: Artisan Curiosities | 0 | 1787 1793 1794 2643 2645 |
| 60 | 281017 | Scroll: KEEP CLEF FOCI | 0 | 1789 1831 1883 5991 6005 |
| 59 | 17056 | Light Feather | 15 | 154 199 428 1109 1194 |
| 58 | 3365 | Frayed Bracers | 4 | 6 38 69 80 257 |
| 57 | 1514 | Rusty Warhammer | 2 | 95 117 124 126 500 |
| 57 | 2319 | Medium Leather | 7 | 205 206 533 681 683 |
| 57 | 17058 | Fish Oil | 15 | 747 750 751 752 871 |
| 57 | 281018 | Scroll: RARE SERVICHI RADAR | 0 | 1794 1821 1835 2648 4474 |
| 56 | 2777 | Feeble Shortbow | 2 | 114 117 123 423 448 |
| 56 | 4583 | Thick Furry Mane | 15 | 1817 2680 2681 2727 2728 |
| 56 | 248682 | Waylaid Crate: Apprentice Herbs | 0 | 114 203 217 430 452 |
| 56 | 281015 | Scroll: DOST OREM | 0 | 1787 1789 1794 1816 1833 |
| 55 | 1413 | Feeble Sword | 2 | 475 478 732 735 1115 |
| 55 | 1705 | Lesser Moonstone | 7 | 533 587 694 702 785 |
| 55 | 2138 | Sharpened Letter Opener | 2 | 40 116 474 480 732 |
| 54 | 1415 | Carpenter's Mallet | 2 | 116 474 478 480 1116 |
| 54 | 1433 | Patchwork Armor | 4 | 94 116 474 478 480 |
| 54 | 1707 | Stormwind Brie | 0 | 937 938 939 940 941 |
| 54 | 2773 | Cracked Shortbow | 2 | 474 478 735 1117 1134 |
