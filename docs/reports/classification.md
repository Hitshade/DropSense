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
| Armor | 2577 |
| Weapon | 607 |
| Recipe | 396 |
| Miscellaneous | 288 |
| Trade Goods | 187 |
| Consumable | 180 |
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
| 622 | 4306 | Silk Cloth | 7 | 3 48 202 203 210 |
| 487 | 2589 | Linen Cloth | 7 | 3 6 38 40 48 |
| 437 | 2592 | Wool Cloth | 7 | 3 48 98 122 202 |
| 367 | 4338 | Mageweave Cloth | 7 | 587 595 597 660 667 |
| 149 | 1205 | Melon Juice | 0 | 3 202 203 205 206 |
| 132 | 929 | Healing Potion | 0 | 203 205 212 397 431 |
| 131 | 159 | Refreshing Spring Water | 0 | 6 38 40 46 80 |
| 130 | 1179 | Ice Cold Milk | 0 | 95 122 123 126 171 |
| 130 | 1645 | Moonberry Juice | 0 | 669 670 676 745 750 |
| 117 | 1708 | Sweet Nectar | 0 | 587 588 597 660 667 |
| 117 | 8146 | Wicked Claw | 7 | 682 684 686 687 689 |
| 111 | 4599 | Cured Ham Steak | 0 | 669 670 675 676 781 |
| 106 | 8766 | Morning Glory Dew | 0 | 950 1783 1784 1785 1789 |
| 100 | 1710 | Greater Healing Potion | 0 | 587 588 595 667 671 |
| 99 | 3928 | Superior Healing Potion | 0 | 669 751 782 783 818 |
| 98 | 858 | Lesser Healing Potion | 0 | 117 121 122 126 127 |
| 98 | 3385 | Lesser Mana Potion | 0 | 48 202 203 205 206 |
| 97 | 818 | Tigerseye | 7 | 36 40 113 121 122 |
| 96 | 5635 | Sharp Claw | 7 | 205 206 213 441 533 |
| 92 | 274964 | Mote of Unstable Magic | 15 | 5271 5709 5721 5722 8905 |
| 85 | 13446 | Major Healing Potion | 0 | 1783 1784 1785 1787 1789 |
| 84 | 3771 | Wild Hog Shank | 0 | 587 588 595 597 660 |
| 82 | 1210 | Shadowgem | 7 | 114 126 171 428 441 |
| 81 | 118 | Minor Healing Potion | 0 | 40 46 61 94 97 |
| 81 | 213546 | Scroll: SHOOBEEDOOP | 0 | 92 682 687 701 741 |
| 80 | 2287 | Haunch of Meat | 0 | 117 123 124 423 424 |
| 80 | 213544 | Scroll: TOPAZ YORAK | 0 | 669 677 687 701 736 |
| 78 | 774 | Malachite | 7 | 43 46 113 157 285 |
| 77 | 3770 | Mutton Chop | 0 | 205 206 212 429 431 |
| 74 | 262889 | Sealed Expert's Writ | 0 | 595 597 676 681 684 |
| 73 | 211855 | Scroll: STHENIC LUNATE | 0 | 205 423 452 531 565 |
| 71 | 5637 | Large Fang | 7 | 681 682 684 685 686 |
| 70 | 17057 | Shiny Fish Scales | 15 | 391 544 871 873 875 |
| 69 | 8952 | Roasted Quail | 0 | 6004 6005 6006 6007 6008 |
| 68 | 213547 | Scroll: THAW WORDS | 0 | 597 686 689 697 780 |
| 67 | 3013 | Scroll of Protection | 0 | 95 285 474 475 476 |
| 66 | 1520 | Troll Sweat | 15 | 587 667 669 670 672 |
| 66 | 262890 | Sealed Artisan's Writ | 0 | 1783 2645 4466 5259 5283 |
| 65 | 2455 | Minor Mana Potion | 0 | 117 124 430 481 500 |
| 65 | 7909 | Aquamarine | 7 | 781 2640 2647 2727 4844 |
| 65 | 211853 | Scroll: VOCE WELL | 0 | 217 437 440 452 657 |
| 63 | 7973 | Big-mouth Clam | 7 | 747 750 751 752 950 |
| 63 | 211854 | Scroll: OMIT KESA | 0 | 3 127 213 429 435 |
| 62 | 211784 | Scroll: WUBBA WUBBA | 0 | 124 217 429 533 547 |
| 61 | 5523 | Small Barnacled Clam | 7 | 126 127 171 391 422 |
| 61 | 8948 | Dried King Bolete | 0 | 1783 1784 1785 1787 1789 |
| 60 | 117 | Tough Jerky | 0 | 97 448 478 706 707 |
| 60 | 1181 | Scroll of Spirit | 0 | 40 590 1115 1116 1135 |
| 60 | 6149 | Greater Mana Potion | 0 | 750 781 783 1489 1563 |
| 59 | 213545 | Scroll: PEATCHY ATTAX | 0 | 667 669 684 688 780 |
| 57 | 17056 | Light Feather | 15 | 154 199 428 1109 1194 |
| 57 | 211786 | Scroll: CHAP BALK WELLES | 0 | 95 97 116 124 423 |
| 56 | 12037 | Mystery Meat | 7 | 1082 1084 1150 1151 1152 |
| 55 | 1206 | Moss Agate | 7 | 202 424 435 547 949 |
| 54 | 262888 | Sealed Journeyman's Writ | 0 | 203 212 930 1010 1020 |
| 53 | 213543 | Scroll: UPDOG | 0 | 597 745 750 757 768 |
| 52 | 17058 | Fish Oil | 15 | 747 750 751 752 871 |
| 51 | 248693 | Waylaid Crate: Expert Textiles | 0 | 678 687 691 940 1082 |
| 49 | 1707 | Stormwind Brie | 0 | 937 938 939 940 941 |
| 49 | 248691 | Waylaid Crate: Flowering Expert Herbs | 0 | 595 687 772 780 782 |
| 48 | 211780 | Scroll: KWYJIBO | 0 | 95 116 118 124 126 |
| 48 | 248694 | Waylaid Crate: Expert Curiosities | 0 | 669 686 767 780 941 |
| 47 | 1416 | Rusty Hatchet | 2 | 40 478 480 481 1116 |
| 47 | 4583 | Thick Furry Mane | 15 | 1817 2680 2681 2727 2728 |
| 47 | 7972 | Ichor of Undeath | 7 | 1488 1489 1783 1784 1785 |
| 47 | 211787 | Scroll: LOWER PING WHOMEVER | 0 | 199 454 478 504 1161 |
| 46 | 12203 | Red Wolf Meat | 7 | 1817 2680 2681 2727 2728 |
| 45 | 2774 | Rust-covered Blunderbuss | 2 | 40 474 475 478 735 |
| 44 | 3365 | Frayed Bracers | 4 | 6 38 69 80 257 |
| 44 | 7910 | Star Ruby | 7 | 687 2929 5226 5649 6196 |
| 43 | 1370 | Ragged Leather Bracers | 4 | 6 38 69 80 257 |
| 43 | 1374 | Frayed Shoes | 4 | 38 69 80 257 299 |
| 43 | 1413 | Feeble Sword | 2 | 475 478 735 1115 1135 |
| 43 | 1414 | Cracked Sledge | 2 | 40 474 481 1116 1135 |
| 43 | 1417 | Beaten Battle Axe | 2 | 97 732 1115 1123 1211 |
| 43 | 2773 | Cracked Shortbow | 2 | 40 474 478 735 1117 |
| 43 | 211785 | Scroll: CWAL | 0 | 36 117 199 423 454 |
| 42 | 1367 | Ragged Leather Boots | 4 | 6 38 80 257 299 |
| 42 | 1372 | Ragged Cloak | 4 | 6 38 80 257 299 |
| 42 | 1411 | Withered Staff | 2 | 40 116 285 474 480 |
| 42 | 5524 | Thick-shelled Clam | 7 | 1024 1025 1026 1027 1028 |
| 41 | 730 | Murloc Eye | 7 | 126 127 171 391 422 |
| 41 | 1366 | Ragged Leather Pants | 4 | 38 69 80 257 299 |
| 41 | 2318 | Light Leather | 7 | 113 213 565 822 1022 |
| 40 | 1377 | Frayed Gloves | 4 | 6 38 69 80 257 |
| 40 | 1380 | Frayed Robe | 4 | 6 38 69 80 257 |
| 40 | 2211 | Bent Large Shield | 4 | 6 38 69 80 94 |
| 40 | 2654 | Flimsy Chain Pants | 4 | 6 38 69 80 257 |
| 40 | 6530 | Nightcrawlers | 0 | 3 210 511 570 604 |
| 39 | 1369 | Ragged Leather Belt | 4 | 38 69 80 103 257 |
| 39 | 2210 | Battered Buckler | 4 | 38 80 94 257 299 |
| 39 | 3363 | Frayed Belt | 4 | 6 80 257 299 705 |
| 39 | 4775 | Cracked Bill | 15 | 154 199 428 1109 1194 |
| 38 | 1368 | Ragged Leather Gloves | 4 | 6 80 94 103 257 |
| 37 | 1378 | Frayed Pants | 4 | 6 38 80 299 475 |
| 37 | 1412 | Crude Bastard Sword | 2 | 116 327 478 480 1123 |
| 37 | 1427 | Patchwork Shoes | 4 | 40 116 474 476 735 |
| 37 | 2649 | Flimsy Chain Belt | 4 | 6 38 80 103 257 |
| 37 | 2656 | Flimsy Chain Vest | 4 | 6 38 80 257 299 |
| 37 | 3012 | Scroll of Agility | 0 | 122 424 434 437 440 |
