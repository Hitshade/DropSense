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
| Armor | 1731 |
| Weapon | 447 |
| Recipe | 245 |
| Miscellaneous | 240 |
| Trade Goods | 151 |
| Consumable | 141 |
| unknown in FDB | 116 |
| Quest | 47 |
| class 13 | 19 |
| Container | 16 |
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
| 504 | 4306 | Silk Cloth | ? | 3 202 203 210 212 |
| 404 | 2589 | Linen Cloth | ? | 3 6 38 40 48 |
| 345 | 2592 | Wool Cloth | 7 | 3 48 122 202 203 |
| 252 | 4338 | Mageweave Cloth | ? | 597 660 667 669 670 |
| 108 | 1205 | Melon Juice | ? | 3 202 205 206 210 |
| 97 | 159 | Refreshing Spring Water | ? | 6 38 40 46 80 |
| 93 | 1179 | Ice Cold Milk | ? | 95 122 126 171 422 |
| 84 | 929 | Healing Potion | 0 | 205 212 437 531 533 |
| 78 | 1645 | Moonberry Juice | ? | 676 745 751 782 1489 |
| 73 | 5635 | Sharp Claw | 7 | 205 206 213 441 565 |
| 73 | 8146 | Wicked Claw | ? | 682 684 685 686 687 |
| 72 | 1708 | Sweet Nectar | ? | 587 588 597 660 671 |
| 69 | 818 | Tigerseye | ? | 36 113 121 157 217 |
| 67 | 1710 | Greater Healing Potion | 0 | 587 588 595 674 694 |
| 63 | 3385 | Lesser Mana Potion | 0 | 48 205 206 432 531 |
| 62 | 858 | Lesser Healing Potion | 0 | 95 117 122 126 423 |
| 61 | 118 | Minor Healing Potion | 0 | 40 46 116 285 475 |
| 60 | 17057 | Shiny Fish Scales | 15 | 391 871 873 877 879 |
| 59 | 3771 | Wild Hog Shank | ? | 587 588 595 597 660 |
| 58 | 774 | Malachite | 7 | 46 285 474 478 480 |
| 57 | 4599 | Cured Ham Steak | ? | 669 670 675 676 782 |
| 56 | 2287 | Haunch of Meat | ? | 117 123 423 426 430 |
| 56 | 7973 | Big-mouth Clam | ? | 747 750 751 752 950 |
| 53 | 1210 | Shadowgem | 7 | 95 126 171 441 442 |
| 52 | 5637 | Large Fang | 7 | 682 683 684 686 687 |
| 51 | 1520 | Troll Sweat | ? | 587 667 669 670 672 |
| 51 | 3770 | Mutton Chop | ? | 205 206 212 433 445 |
| 51 | 5523 | Small Barnacled Clam | 7 | 126 127 171 391 422 |
| 51 | 274964 | Mote of Unstable Magic | 15 | 5271 5709 5721 8905 8909 |
| 50 | 117 | Tough Jerky | ? | 97 448 478 706 707 |
| 49 | 17056 | Light Feather | 15 | 154 199 428 1109 1194 |
| 46 | 1181 | Scroll of Spirit | 0 | 95 475 590 1522 1525 |
| 45 | 3013 | Scroll of Protection | 0 | 95 285 475 476 589 |
| 45 | 3928 | Superior Healing Potion | ? | 751 1488 1907 2645 2648 |
| 45 | 12037 | Mystery Meat | ? | 1082 1084 1150 1151 1152 |
| 45 | 17058 | Fish Oil | 15 | 747 750 751 752 871 |
| 44 | 211855 | Scroll: STHENIC LUNATE | 0 | 423 570 930 1010 1044 |
| 43 | 8766 | Morning Glory Dew | ? | 950 1783 1791 1795 6195 |
| 42 | 2455 | Minor Mana Potion | 0 | 117 124 430 500 504 |
| 41 | 211786 | Scroll: CHAP BALK WELLES | ? | 95 116 423 822 1526 |
| 41 | 262889 | Sealed Expert's Writ | 0 | 681 687 699 772 782 |
| 38 | 1367 | Ragged Leather Boots | ? | 6 38 80 257 299 |
| 37 | 1374 | Frayed Shoes | 4 | 38 80 257 299 475 |
| 37 | 5524 | Thick-shelled Clam | ? | 1024 1025 1028 1259 1418 |
| 37 | 213546 | Scroll: SHOOBEEDOOP | 0 | 682 741 772 784 877 |
| 36 | 12203 | Red Wolf Meat | ? | 2680 2681 2727 2728 2729 |
| 35 | 211853 | Scroll: VOCE WELL | 0 | 657 1889 1973 2103 2120 |
| 34 | 730 | Murloc Eye | 7 | 126 127 171 391 422 |
| 34 | 1366 | Ragged Leather Pants | 4 | 80 257 299 475 724 |
| 34 | 4583 | Thick Furry Mane | 15 | 2680 2728 2729 2730 2923 |
| 34 | 211784 | Scroll: WUBBA WUBBA | 0 | 1069 1110 1715 1914 1954 |
| 33 | 1370 | Ragged Leather Bracers | 4 | 6 38 69 257 299 |
| 33 | 1417 | Beaten Battle Axe | 2 | 732 1115 1211 1522 1529 |
| 33 | 1707 | Stormwind Brie | 0 | 937 938 939 940 978 |
| 33 | 2774 | Rust-covered Blunderbuss | 2 | 40 474 475 1525 1535 |
| 33 | 3365 | Frayed Bracers | ? | 6 38 69 257 299 |
| 33 | 4775 | Cracked Bill | 15 | 154 199 428 1109 1996 |
| 33 | 213544 | Scroll: TOPAZ YORAK | ? | 669 677 736 768 1094 |
| 32 | 1377 | Frayed Gloves | 4 | 6 38 69 80 257 |
| 32 | 1378 | Frayed Pants | ? | 38 80 475 708 1501 |
| 32 | 1416 | Rusty Hatchet | 2 | 40 480 1123 1523 1525 |
| 32 | 2211 | Bent Large Shield | 4 | 6 38 69 80 257 |
| 32 | 2656 | Flimsy Chain Vest | ? | 6 38 80 299 1501 |
| 32 | 8952 | Roasted Quail | ? | 6005 6007 6202 7033 7035 |
| 32 | 211780 | Scroll: KWYJIBO | 0 | 116 118 126 423 478 |
| 32 | 213545 | Scroll: PEATCHY ATTAX | ? | 667 684 687 688 1142 |
| 31 | 1368 | Ragged Leather Gloves | 4 | 6 38 80 103 1501 |
| 31 | 1372 | Ragged Cloak | 4 | 38 80 257 1501 1502 |
| 31 | 1376 | Frayed Cloak | 4 | 6 38 69 257 299 |
| 31 | 2650 | Flimsy Chain Boots | 4 | 6 80 299 706 1502 |
| 31 | 3363 | Frayed Belt | ? | 38 80 257 475 706 |
| 31 | 248693 | Waylaid Crate: Expert Textiles | 0 | 685 687 940 1082 2371 |
| 30 | 1206 | Moss Agate | 7 | 202 547 1707 1708 1953 |
| 30 | 1369 | Ragged Leather Belt | ? | 38 69 257 475 1134 |
| 30 | 1380 | Frayed Robe | 4 | 6 38 69 80 257 |
| 30 | 2210 | Battered Buckler | ? | 38 80 257 299 475 |
| 30 | 4538 | Snapvine Watermelon | 0 | 2266 2403 2451 3434 3457 |
| 29 | 4776 | Ruffled Feather | 15 | 199 428 1194 2015 2321 |
| 29 | 211787 | Scroll: LOWER PING WHOMEVER | 0 | 478 504 1536 1548 1553 |
| 28 | 1364 | Ragged Leather Vest | 4 | 6 38 80 257 705 |
| 28 | 2654 | Flimsy Chain Pants | 4 | 6 69 80 299 705 |
| 28 | 4606 | Spongy Morel | 0 | 3 48 202 531 570 |
| 28 | 213547 | Scroll: THAW WORDS | 0 | 597 686 687 689 1142 |
| 27 | 1081 | Crisp Spider Meat | 7 | 217 442 505 539 569 |
| 27 | 1414 | Cracked Sledge | 2 | 474 1116 1520 1523 1526 |
| 27 | 6149 | Greater Mana Potion | ? | 781 783 2649 2928 2929 |
| 27 | 6302 | Delicate Insect Wing | 15 | 4130 4131 4133 5244 5245 |
| 27 | 6530 | Nightcrawlers | ? | 3 210 511 570 604 |
| 27 | 211854 | Scroll: OMIT KESA | 0 | 213 547 1083 2244 2260 |
| 26 | 1412 | Crude Bastard Sword | 2 | 285 478 1520 1525 1526 |
| 26 | 1413 | Feeble Sword | 2 | 285 735 1520 1526 1536 |
| 26 | 1415 | Carpenter's Mallet | 2 | 1116 1135 1522 1523 1527 |
| 26 | 1429 | Patchwork Cloak | 4 | 478 1123 1520 1529 1538 |
| 26 | 2649 | Flimsy Chain Belt | ? | 6 38 103 257 1501 |
| 26 | 2652 | Flimsy Chain Cloak | ? | 38 69 257 475 1502 |
| 26 | 3676 | Slimy Ichor | ? | 1031 1032 2655 2656 3638 |
| 26 | 12208 | Tender Wolf Meat | 7 | 2680 2681 2923 2924 2925 |
| 26 | 13446 | Major Healing Potion | 0 | 1783 6518 6519 7101 7110 |
| 25 | 2653 | Flimsy Chain Gloves | 4 | 6 38 80 257 705 |
| 25 | 3299 | Fractured Canine | 15 | 118 525 833 834 1547 |
