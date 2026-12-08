# Classification report

Purposes come from two places: reviewed curation records (shipped in `Data/Purposes.lua`) and the game client's own item class at runtime (Trade Goods, Recipe, pets, mounts, quest items, gear). The client rule needs no shipped item metadata. The class column below uses ForeverDB item classes for this report only.

## Curated records by category

| Category | Records |
|---|---|
| darkmoon | 7 |
| reputation | 44 |

Curated items that appear in shipped drop data: 11 of 51.

Records pending human review (status `source-edge`): 50; verified against a public page: 1.

## Items in drop data by ForeverDB item class (runtime label source)

| Class | Distinct items |
|---|---|
| Armor | 2036 |
| Weapon | 508 |
| Recipe | 294 |
| Miscellaneous | 249 |
| Trade Goods | 155 |
| Consumable | 142 |
| unknown in FDB | 123 |
| Quest | 49 |
| class 13 | 24 |
| Container | 18 |
| class 6 | 4 |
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
| 548 | 4306 | Silk Cloth | ? | 3 48 202 203 210 |
| 445 | 2589 | Linen Cloth | ? | 3 6 38 40 48 |
| 381 | 2592 | Wool Cloth | 7 | 3 48 122 202 203 |
| 285 | 4338 | Mageweave Cloth | ? | 597 660 667 669 670 |
| 128 | 1205 | Melon Juice | ? | 3 202 203 205 206 |
| 113 | 159 | Refreshing Spring Water | ? | 6 38 40 46 80 |
| 101 | 1179 | Ice Cold Milk | ? | 95 122 126 171 422 |
| 96 | 929 | Healing Potion | 0 | 203 205 212 435 437 |
| 95 | 1645 | Moonberry Juice | ? | 669 676 745 751 782 |
| 88 | 1708 | Sweet Nectar | ? | 587 588 597 660 671 |
| 86 | 8146 | Wicked Claw | ? | 682 686 687 689 772 |
| 85 | 5635 | Sharp Claw | 7 | 205 206 213 441 533 |
| 80 | 1710 | Greater Healing Potion | 0 | 587 588 595 667 674 |
| 77 | 818 | Tigerseye | ? | 36 113 121 157 217 |
| 76 | 858 | Lesser Healing Potion | 0 | 117 122 126 423 426 |
| 72 | 3385 | Lesser Mana Potion | 0 | 48 202 203 205 206 |
| 68 | 118 | Minor Healing Potion | 0 | 40 46 94 116 285 |
| 68 | 4599 | Cured Ham Steak | ? | 669 670 675 676 782 |
| 66 | 2287 | Haunch of Meat | ? | 117 123 423 426 430 |
| 65 | 3771 | Wild Hog Shank | ? | 587 588 595 597 660 |
| 64 | 774 | Malachite | 7 | 46 285 474 475 478 |
| 63 | 1210 | Shadowgem | 7 | 114 126 171 441 442 |
| 63 | 17057 | Shiny Fish Scales | 15 | 391 871 873 877 879 |
| 62 | 3928 | Superior Healing Potion | ? | 669 751 1488 1907 2645 |
| 60 | 274964 | Mote of Unstable Magic | 15 | 5271 5709 5721 8905 8909 |
| 59 | 8766 | Morning Glory Dew | ? | 950 1783 1784 1791 1795 |
| 58 | 7973 | Big-mouth Clam | ? | 747 750 751 752 950 |
| 57 | 1520 | Troll Sweat | ? | 587 667 669 670 672 |
| 57 | 3770 | Mutton Chop | ? | 205 206 212 433 434 |
| 57 | 5637 | Large Fang | 7 | 681 682 684 685 686 |
| 55 | 211855 | Scroll: STHENIC LUNATE | 0 | 423 531 565 570 681 |
| 53 | 117 | Tough Jerky | ? | 97 448 478 706 707 |
| 53 | 3013 | Scroll of Protection | 0 | 95 285 475 476 589 |
| 53 | 17056 | Light Feather | 15 | 154 199 428 1109 1194 |
| 52 | 2455 | Minor Mana Potion | 0 | 117 124 430 500 504 |
| 52 | 5523 | Small Barnacled Clam | 7 | 126 127 171 391 422 |
| 51 | 12037 | Mystery Meat | ? | 1082 1084 1150 1151 1152 |
| 51 | 211853 | Scroll: VOCE WELL | 0 | 657 1010 1251 1270 1418 |
| 50 | 1181 | Scroll of Spirit | 0 | 475 590 1116 1522 1525 |
| 48 | 262889 | Sealed Expert's Writ | 0 | 597 681 687 699 740 |
| 46 | 17058 | Fish Oil | 15 | 747 750 751 752 871 |
| 44 | 211786 | Scroll: CHAP BALK WELLES | ? | 95 97 116 124 423 |
| 44 | 213546 | Scroll: SHOOBEEDOOP | 0 | 682 701 741 772 784 |
| 43 | 211784 | Scroll: WUBBA WUBBA | 0 | 217 429 533 547 615 |
| 42 | 1416 | Rusty Hatchet | 2 | 40 478 480 481 1116 |
| 42 | 1707 | Stormwind Brie | 0 | 937 938 939 940 941 |
| 42 | 211854 | Scroll: OMIT KESA | 0 | 213 435 531 547 1023 |
| 41 | 1367 | Ragged Leather Boots | ? | 6 38 80 257 299 |
| 41 | 5524 | Thick-shelled Clam | ? | 1024 1025 1026 1027 1028 |
| 41 | 8952 | Roasted Quail | ? | 6005 6006 6007 6201 6202 |
| 41 | 13446 | Major Healing Potion | 0 | 1783 1784 1789 1791 5981 |
| 40 | 4583 | Thick Furry Mane | 15 | 2680 2681 2728 2729 2730 |
| 40 | 12203 | Red Wolf Meat | ? | 1817 2680 2681 2727 2728 |
| 39 | 1206 | Moss Agate | 7 | 202 435 547 1707 1708 |
| 39 | 1374 | Frayed Shoes | 4 | 38 80 257 299 475 |
| 39 | 213544 | Scroll: TOPAZ YORAK | ? | 669 677 701 736 768 |
| 38 | 1372 | Ragged Cloak | 4 | 38 80 257 299 475 |
| 38 | 213547 | Scroll: THAW WORDS | 0 | 597 686 689 697 780 |
| 37 | 730 | Murloc Eye | 7 | 126 127 171 391 422 |
| 37 | 3363 | Frayed Belt | ? | 38 80 257 299 475 |
| 37 | 3365 | Frayed Bracers | ? | 6 38 69 80 257 |
| 37 | 248693 | Waylaid Crate: Expert Textiles | 0 | 687 940 1082 2371 2557 |
| 36 | 1366 | Ragged Leather Pants | 4 | 80 257 299 475 706 |
| 36 | 1370 | Ragged Leather Bracers | 4 | 6 38 69 257 299 |
| 36 | 1377 | Frayed Gloves | 4 | 6 38 69 80 257 |
| 36 | 1378 | Frayed Pants | ? | 38 80 299 475 708 |
| 36 | 2211 | Bent Large Shield | 4 | 6 38 69 80 257 |
| 36 | 4775 | Cracked Bill | 15 | 154 199 428 1109 1996 |
| 35 | 1369 | Ragged Leather Belt | ? | 38 69 80 257 475 |
| 35 | 6530 | Nightcrawlers | ? | 3 210 511 570 604 |
| 35 | 211780 | Scroll: KWYJIBO | 0 | 116 118 126 423 478 |
| 34 | 1368 | Ragged Leather Gloves | 4 | 6 38 80 103 475 |
| 34 | 1417 | Beaten Battle Axe | 2 | 732 1115 1211 1522 1529 |
| 34 | 2656 | Flimsy Chain Vest | ? | 6 38 80 257 299 |
| 34 | 2774 | Rust-covered Blunderbuss | 2 | 40 474 475 735 1525 |
| 34 | 7909 | Aquamarine | ? | 4850 4853 4854 5226 5236 |
| 34 | 211787 | Scroll: LOWER PING WHOMEVER | 0 | 454 478 504 1536 1548 |
| 33 | 1376 | Frayed Cloak | 4 | 6 38 69 80 257 |
| 33 | 1380 | Frayed Robe | 4 | 6 38 69 80 257 |
| 33 | 2652 | Flimsy Chain Cloak | ? | 38 69 80 257 299 |
| 33 | 4776 | Ruffled Feather | 15 | 154 199 428 1109 1194 |
| 33 | 213545 | Scroll: PEATCHY ATTAX | ? | 667 684 688 940 979 |
| 32 | 1364 | Ragged Leather Vest | 4 | 6 38 80 257 475 |
| 32 | 2210 | Battered Buckler | ? | 38 80 94 257 299 |
| 32 | 2654 | Flimsy Chain Pants | 4 | 6 69 80 299 705 |
| 32 | 6149 | Greater Mana Potion | ? | 781 783 2649 2928 2929 |
| 31 | 1413 | Feeble Sword | 2 | 285 475 478 735 1520 |
| 31 | 2649 | Flimsy Chain Belt | ? | 6 38 103 257 299 |
| 31 | 2650 | Flimsy Chain Boots | 4 | 6 80 299 706 1502 |
| 31 | 3676 | Slimy Ichor | ? | 1031 1032 2655 2656 3638 |
| 31 | 4538 | Snapvine Watermelon | 0 | 2266 2403 2451 3434 3457 |
| 31 | 4584 | Large Trophy Paw | 15 | 1817 2680 2681 2923 2924 |
| 31 | 4606 | Spongy Morel | 0 | 3 48 202 203 531 |
| 30 | 954 | Scroll of Strength | 0 | 202 203 426 430 432 |
| 30 | 1412 | Crude Bastard Sword | 2 | 285 327 478 1123 1520 |
| 30 | 1414 | Cracked Sledge | 2 | 474 481 1116 1520 1523 |
| 29 | 414 | Dalaran Sharp | 0 | 95 122 481 504 589 |
| 29 | 1429 | Patchwork Cloak | 4 | 478 1123 1397 1520 1529 |
| 29 | 2138 | Sharpened Letter Opener | 2 | 116 474 1115 1522 1526 |
| 29 | 2651 | Flimsy Chain Bracers | ? | 6 103 257 299 475 |
