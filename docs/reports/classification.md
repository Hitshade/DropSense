# Classification report

Purposes come from two places: reviewed curation records (shipped in `Data/Purposes.lua`) and the game client's own item class at runtime (Trade Goods, Recipe, pets, mounts, quest items, gear). The client rule needs no shipped item metadata. The class column below uses ForeverDB item classes for this report only.

## Curated records by category

| Category | Records |
|---|---|
| darkmoon | 7 |
| reputation | 44 |

Curated items that appear in shipped drop data: 12 of 51.

Records pending human review (status `source-edge`): 50; verified against a public page: 1.

## Items in drop data by ForeverDB item class (runtime label source)

| Class | Distinct items |
|---|---|
| Armor | 2374 |
| Weapon | 564 |
| Recipe | 356 |
| Miscellaneous | 261 |
| Trade Goods | 166 |
| Consumable | 146 |
| unknown in FDB | 131 |
| Quest | 51 |
| class 13 | 26 |
| Container | 21 |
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
| 594 | 4306 | Silk Cloth | ? | 3 48 202 203 210 |
| 462 | 2589 | Linen Cloth | ? | 3 6 38 40 48 |
| 411 | 2592 | Wool Cloth | 7 | 3 48 122 202 203 |
| 343 | 4338 | Mageweave Cloth | ? | 595 597 660 667 669 |
| 140 | 1205 | Melon Juice | ? | 3 202 203 205 206 |
| 121 | 159 | Refreshing Spring Water | ? | 6 38 40 46 80 |
| 121 | 1645 | Moonberry Juice | ? | 669 670 676 745 750 |
| 116 | 929 | Healing Potion | 0 | 203 205 212 397 431 |
| 116 | 1179 | Ice Cold Milk | ? | 95 122 126 171 422 |
| 104 | 1708 | Sweet Nectar | ? | 587 588 597 660 667 |
| 101 | 8146 | Wicked Claw | ? | 682 684 686 687 689 |
| 98 | 4599 | Cured Ham Steak | ? | 669 670 675 676 781 |
| 92 | 5635 | Sharp Claw | 7 | 205 206 213 441 533 |
| 90 | 1710 | Greater Healing Potion | 0 | 587 588 595 667 674 |
| 90 | 3928 | Superior Healing Potion | ? | 669 751 783 1488 1564 |
| 89 | 858 | Lesser Healing Potion | 0 | 117 121 122 126 423 |
| 86 | 3385 | Lesser Mana Potion | 0 | 48 202 203 205 206 |
| 85 | 818 | Tigerseye | ? | 36 113 121 157 217 |
| 77 | 3771 | Wild Hog Shank | ? | 587 588 595 597 660 |
| 75 | 8766 | Morning Glory Dew | ? | 950 1783 1784 1789 1791 |
| 74 | 118 | Minor Healing Potion | 0 | 40 46 61 94 116 |
| 72 | 774 | Malachite | 7 | 43 46 285 474 475 |
| 72 | 1210 | Shadowgem | 7 | 126 171 428 441 442 |
| 71 | 2287 | Haunch of Meat | ? | 117 123 124 423 424 |
| 69 | 274964 | Mote of Unstable Magic | 15 | 5271 5709 5721 8905 8909 |
| 68 | 3770 | Mutton Chop | ? | 205 206 212 431 433 |
| 66 | 1520 | Troll Sweat | ? | 587 667 669 670 672 |
| 66 | 17057 | Shiny Fish Scales | 15 | 391 871 873 877 879 |
| 65 | 5637 | Large Fang | 7 | 681 682 684 685 686 |
| 64 | 13446 | Major Healing Potion | 0 | 1783 1784 1789 1791 1795 |
| 64 | 211855 | Scroll: STHENIC LUNATE | 0 | 205 423 441 452 531 |
| 64 | 262889 | Sealed Expert's Writ | 0 | 597 676 681 684 687 |
| 62 | 213544 | Scroll: TOPAZ YORAK | ? | 669 677 701 736 768 |
| 60 | 7973 | Big-mouth Clam | ? | 747 750 751 752 950 |
| 60 | 213546 | Scroll: SHOOBEEDOOP | 0 | 682 701 741 772 784 |
| 58 | 211853 | Scroll: VOCE WELL | 0 | 217 440 452 657 1010 |
| 55 | 1181 | Scroll of Spirit | 0 | 475 590 1116 1522 1525 |
| 55 | 2455 | Minor Mana Potion | 0 | 117 124 430 500 504 |
| 55 | 8952 | Roasted Quail | ? | 6004 6005 6006 6007 6008 |
| 55 | 17056 | Light Feather | 15 | 154 199 428 1109 1194 |
| 54 | 117 | Tough Jerky | ? | 97 448 478 706 707 |
| 54 | 3013 | Scroll of Protection | 0 | 95 285 475 476 589 |
| 54 | 5523 | Small Barnacled Clam | 7 | 126 127 171 391 422 |
| 53 | 6149 | Greater Mana Potion | ? | 750 781 783 1489 1563 |
| 53 | 7909 | Aquamarine | ? | 2640 4844 4850 4853 4854 |
| 53 | 8948 | Dried King Bolete | 0 | 1783 1784 1785 1787 1789 |
| 53 | 12037 | Mystery Meat | ? | 1082 1084 1150 1151 1152 |
| 53 | 211854 | Scroll: OMIT KESA | 0 | 127 213 435 452 531 |
| 52 | 213545 | Scroll: PEATCHY ATTAX | ? | 667 669 684 688 780 |
| 50 | 17058 | Fish Oil | 15 | 747 750 751 752 871 |
| 49 | 211784 | Scroll: WUBBA WUBBA | 0 | 124 217 429 533 547 |
| 49 | 213547 | Scroll: THAW WORDS | 0 | 597 686 689 697 780 |
| 48 | 1206 | Moss Agate | 7 | 202 424 435 547 949 |
| 47 | 1707 | Stormwind Brie | 0 | 937 938 939 940 941 |
| 47 | 211786 | Scroll: CHAP BALK WELLES | ? | 95 97 116 124 423 |
| 47 | 262890 | Sealed Artisan's Writ | ? | 2645 4466 5259 5283 5364 |
| 46 | 211780 | Scroll: KWYJIBO | 0 | 95 116 118 124 126 |
| 44 | 1416 | Rusty Hatchet | 2 | 40 478 480 481 1116 |
| 43 | 4583 | Thick Furry Mane | 15 | 2680 2681 2727 2728 2729 |
| 43 | 12203 | Red Wolf Meat | ? | 1817 2680 2681 2727 2728 |
| 43 | 262888 | Sealed Journeyman's Writ | 0 | 203 212 930 1020 1027 |
| 42 | 1367 | Ragged Leather Boots | ? | 6 38 80 257 299 |
| 42 | 1374 | Frayed Shoes | 4 | 38 69 80 257 299 |
| 42 | 5524 | Thick-shelled Clam | ? | 1024 1025 1026 1027 1028 |
| 42 | 213543 | Scroll: UPDOG | 0 | 597 745 750 757 768 |
| 41 | 1417 | Beaten Battle Axe | 2 | 97 732 1115 1211 1522 |
| 41 | 7972 | Ichor of Undeath | 7 | 1488 1489 1783 1784 1787 |
| 41 | 248693 | Waylaid Crate: Expert Textiles | 0 | 687 940 1082 2242 2371 |
| 40 | 3365 | Frayed Bracers | ? | 6 38 69 80 257 |
| 40 | 248694 | Waylaid Crate: Expert Curiosities | 0 | 669 686 767 941 1557 |
| 39 | 1370 | Ragged Leather Bracers | 4 | 6 38 69 257 299 |
| 39 | 1372 | Ragged Cloak | 4 | 38 80 257 299 475 |
| 39 | 1413 | Feeble Sword | 2 | 285 475 478 735 1520 |
| 39 | 2211 | Bent Large Shield | 4 | 6 38 69 80 257 |
| 39 | 2774 | Rust-covered Blunderbuss | 2 | 40 474 475 478 735 |
| 39 | 3363 | Frayed Belt | ? | 6 38 80 257 299 |
| 39 | 6530 | Nightcrawlers | ? | 3 210 511 570 604 |
| 39 | 211787 | Scroll: LOWER PING WHOMEVER | 0 | 199 454 478 504 1172 |
| 38 | 730 | Murloc Eye | 7 | 126 127 171 391 422 |
| 38 | 1366 | Ragged Leather Pants | 4 | 80 257 299 475 705 |
| 38 | 1369 | Ragged Leather Belt | ? | 38 69 80 257 475 |
| 38 | 2210 | Battered Buckler | ? | 38 80 94 257 299 |
| 38 | 211785 | Scroll: CWAL | 0 | 36 117 199 423 454 |
| 38 | 248691 | Waylaid Crate: Flowering Expert Herbs | 0 | 595 772 780 782 2573 |
| 37 | 1368 | Ragged Leather Gloves | 4 | 6 38 80 94 103 |
| 37 | 1377 | Frayed Gloves | 4 | 6 38 69 80 257 |
| 37 | 1380 | Frayed Robe | 4 | 6 38 69 80 257 |
| 37 | 4775 | Cracked Bill | 15 | 154 199 428 1109 1194 |
| 37 | 7910 | Star Ruby | 7 | 687 2929 5226 6200 6500 |
| 36 | 1378 | Frayed Pants | ? | 38 80 299 475 708 |
| 36 | 1414 | Cracked Sledge | 2 | 474 481 1116 1520 1523 |
| 36 | 2649 | Flimsy Chain Belt | ? | 6 38 103 257 299 |
| 36 | 2654 | Flimsy Chain Pants | 4 | 6 38 69 80 299 |
| 36 | 2656 | Flimsy Chain Vest | ? | 6 38 80 257 299 |
| 35 | 1376 | Frayed Cloak | 4 | 6 38 69 80 257 |
| 35 | 1415 | Carpenter's Mallet | 2 | 474 478 1116 1135 1522 |
| 35 | 2138 | Sharpened Letter Opener | 2 | 116 474 480 1115 1522 |
| 35 | 2652 | Flimsy Chain Cloak | ? | 6 38 69 80 257 |
| 34 | 4776 | Ruffled Feather | 15 | 154 199 428 1109 1194 |
| 33 | 1364 | Ragged Leather Vest | 4 | 6 38 80 257 475 |
