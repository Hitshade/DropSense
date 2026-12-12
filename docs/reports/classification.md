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
| Armor | 2447 |
| Weapon | 584 |
| Recipe | 370 |
| Miscellaneous | 284 |
| Trade Goods | 185 |
| Consumable | 179 |
| Quest | 54 |
| class 13 | 27 |
| Container | 22 |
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
| 610 | 4306 | Seidenstoff | 7 | 3 48 202 203 210 |
| 475 | 2589 | Linen Cloth | 7 | 3 6 38 40 48 |
| 432 | 2592 | Wool Cloth | 7 | 3 48 98 122 202 |
| 355 | 4338 | Magiestoff | 7 | 587 595 597 660 667 |
| 144 | 1205 | Melon Juice | 0 | 3 202 203 205 206 |
| 128 | 159 | Refreshing Spring Water | 0 | 6 38 40 46 80 |
| 122 | 1179 | Ice Cold Milk | 0 | 95 122 126 171 422 |
| 121 | 929 | Healing Potion | 0 | 203 205 212 397 431 |
| 121 | 1645 | Moonberry Juice | 0 | 669 670 676 745 750 |
| 113 | 1708 | Sweet Nectar | 0 | 587 588 597 660 667 |
| 103 | 8146 | Wicked Claw | 7 | 682 684 686 687 689 |
| 102 | 4599 | Cured Ham Steak | 0 | 669 670 675 676 781 |
| 97 | 1710 | Greater Healing Potion | 0 | 587 588 595 667 671 |
| 94 | 5635 | Sharp Claw | 7 | 205 206 213 441 533 |
| 93 | 818 | Tigerseye | 7 | 36 113 121 122 157 |
| 92 | 858 | Lesser Healing Potion | 0 | 117 121 122 126 127 |
| 92 | 3928 | Superior Healing Potion | 0 | 669 751 782 783 818 |
| 91 | 3385 | Lesser Mana Potion | 0 | 48 202 203 205 206 |
| 82 | 3771 | Wild Hog Shank | 0 | 587 588 595 597 660 |
| 79 | 8766 | Morning Glory Dew | 0 | 950 1783 1784 1789 1791 |
| 77 | 774 | Malachite | 7 | 43 46 157 285 474 |
| 77 | 1210 | Shadowgem | 7 | 126 171 428 441 442 |
| 75 | 118 | Minor Healing Potion | 0 | 40 46 61 94 116 |
| 75 | 2287 | Haunch of Meat | 0 | 117 123 124 423 424 |
| 72 | 3770 | Mutton Chop | 0 | 205 206 212 431 432 |
| 69 | 17057 | Shiny Fish Scales | 15 | 391 544 871 873 875 |
| 69 | 262889 | Sealed Expert's Writ | 0 | 595 597 676 681 684 |
| 69 | 274964 | Mote of Unstable Magic | 15 | 5271 5709 5721 8905 8909 |
| 68 | 5637 | Large Fang | 7 | 681 682 684 685 686 |
| 68 | 211855 | Scroll: STHENIC LUNATE | 0 | 205 423 441 452 531 |
| 67 | 213544 | Scroll: TOPAZ YORAK | 0 | 669 677 687 701 736 |
| 66 | 1520 | Troll Sweat | 15 | 587 667 669 670 672 |
| 66 | 13446 | Major Healing Potion | 0 | 1783 1784 1789 1791 1795 |
| 66 | 213546 | Scroll: SHOOBEEDOOP | 0 | 682 687 701 741 772 |
| 61 | 211853 | Scroll: VOCE WELL | 0 | 217 437 440 452 657 |
| 60 | 7973 | Big-mouth Clam | 7 | 747 750 751 752 950 |
| 59 | 2455 | Minor Mana Potion | 0 | 117 124 430 481 500 |
| 58 | 211854 | Scroll: OMIT KESA | 0 | 3 127 213 429 435 |
| 57 | 3013 | Scroll of Protection | 0 | 95 285 475 476 589 |
| 57 | 5523 | Small Barnacled Clam | 7 | 126 127 171 391 422 |
| 57 | 8952 | Roasted Quail | 0 | 6004 6005 6006 6007 6008 |
| 57 | 211784 | Scroll: WUBBA WUBBA | 0 | 124 217 429 533 547 |
| 56 | 1181 | Scroll of Spirit | 0 | 475 590 1116 1135 1522 |
| 56 | 7909 | Aquamarine | 7 | 781 2640 2727 4844 4850 |
| 56 | 17056 | Light Feather | 15 | 154 199 428 1109 1194 |
| 56 | 213547 | Scroll: THAW WORDS | 0 | 597 686 689 697 780 |
| 55 | 117 | Tough Jerky | 0 | 97 448 478 706 707 |
| 54 | 6149 | Greater Mana Potion | 0 | 750 781 783 1489 1563 |
| 54 | 213545 | Scroll: PEATCHY ATTAX | 0 | 667 669 684 688 780 |
| 53 | 8948 | Dried King Bolete | 0 | 1783 1784 1785 1787 1789 |
| 53 | 12037 | Mystery Meat | 7 | 1082 1084 1150 1151 1152 |
| 52 | 17058 | Fish Oil | 15 | 747 750 751 752 871 |
| 51 | 211786 | Scroll: CHAP BALK WELLES | 0 | 95 97 116 124 423 |
| 50 | 1206 | Moss Agate | 7 | 202 424 435 547 949 |
| 50 | 262888 | Sealed Journeyman's Writ | 0 | 203 212 930 1010 1020 |
| 49 | 1707 | Stormwind Brie | 0 | 937 938 939 940 941 |
| 49 | 262890 | Sealed Artisan's Writ | 0 | 2645 4466 5259 5283 5364 |
| 47 | 211780 | Scroll: KWYJIBO | 0 | 95 116 118 124 126 |
| 47 | 248693 | Waylaid Crate: Expert Textiles | 0 | 678 687 691 940 1082 |
| 45 | 213543 | Scroll: UPDOG | 0 | 597 745 750 757 768 |
| 44 | 1416 | Rusty Hatchet | 2 | 40 478 480 481 1116 |
| 43 | 4583 | Thick Furry Mane | 15 | 2680 2681 2727 2728 2729 |
| 43 | 12203 | Red Wolf Meat | 7 | 1817 2680 2681 2727 2728 |
| 43 | 248694 | Waylaid Crate: Expert Curiosities | 0 | 669 686 767 780 941 |
| 42 | 1367 | Ragged Leather Boots | 4 | 6 38 80 257 299 |
| 42 | 1374 | Frayed Shoes | 4 | 38 69 80 257 299 |
| 42 | 3365 | Frayed Bracers | 4 | 6 38 69 80 257 |
| 42 | 5524 | Thick-shelled Clam | 7 | 1024 1025 1026 1027 1028 |
| 42 | 248691 | Waylaid Crate: Flowering Expert Herbs | 0 | 595 687 772 780 782 |
| 41 | 730 | Murloc Eye | 7 | 126 127 171 391 422 |
| 41 | 1370 | Ragged Leather Bracers | 4 | 6 38 69 257 299 |
| 41 | 1413 | Feeble Sword | 2 | 285 475 478 735 1520 |
| 41 | 1414 | Cracked Sledge | 2 | 474 481 1116 1135 1173 |
| 41 | 1417 | Beaten Battle Axe | 2 | 97 732 1115 1211 1522 |
| 41 | 7972 | Ichor of Undeath | 7 | 1488 1489 1783 1784 1787 |
| 41 | 211787 | Scroll: LOWER PING WHOMEVER | 0 | 199 454 478 504 1172 |
| 40 | 1372 | Ragged Cloak | 4 | 38 80 257 299 475 |
| 40 | 1377 | Frayed Gloves | 4 | 6 38 69 80 257 |
| 40 | 2211 | Bent Large Shield | 4 | 6 38 69 80 94 |
| 40 | 2774 | Rust-covered Blunderbuss | 2 | 40 474 475 478 735 |
| 40 | 3363 | Frayed Belt | 4 | 6 38 80 257 299 |
| 39 | 1366 | Ragged Leather Pants | 4 | 80 257 299 475 705 |
| 39 | 1380 | Frayed Robe | 4 | 6 38 69 80 257 |
| 39 | 2210 | Battered Buckler | 4 | 38 80 94 257 299 |
| 39 | 6530 | Nightcrawlers | 0 | 3 210 511 570 604 |
| 39 | 211785 | Scroll: CWAL | 0 | 36 117 199 423 454 |
| 38 | 1369 | Ragged Leather Belt | 4 | 38 69 80 257 475 |
| 37 | 1368 | Ragged Leather Gloves | 4 | 6 38 80 94 103 |
| 37 | 2654 | Flimsy Chain Pants | 4 | 6 38 69 80 299 |
| 37 | 4775 | Cracked Bill | 15 | 154 199 428 1109 1194 |
| 37 | 7910 | Star Ruby | 7 | 687 2929 5226 6200 6500 |
| 36 | 1378 | Frayed Pants | 4 | 38 80 299 475 708 |
| 36 | 2649 | Flimsy Chain Belt | 4 | 6 38 103 257 299 |
| 36 | 2656 | Flimsy Chain Vest | 4 | 6 38 80 257 299 |
| 36 | 2773 | Cracked Shortbow | 2 | 478 735 1134 1522 1526 |
| 36 | 3012 | Scroll of Agility | 0 | 122 424 434 437 440 |
| 35 | 1376 | Frayed Cloak | 4 | 6 38 69 80 257 |
| 35 | 1415 | Carpenter's Mallet | 2 | 474 478 1116 1135 1522 |
| 35 | 2138 | Sharpened Letter Opener | 2 | 116 474 480 1115 1522 |
| 35 | 2318 | Light Leather | 7 | 113 213 565 822 1022 |
