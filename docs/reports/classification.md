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
| Armor | 3470 |
| Weapon | 765 |
| Recipe | 549 |
| Miscellaneous | 336 |
| Trade Goods | 195 |
| Consumable | 192 |
| Quest | 59 |
| class 13 | 33 |
| Container | 24 |
| class 6 | 5 |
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
| 737 | 4306 | Silk Cloth | 7 | 3 48 202 203 210 |
| 573 | 2589 | Linen Cloth | 7 | 3 6 38 40 48 |
| 516 | 2592 | Wool Cloth | 7 | 3 48 98 122 125 |
| 450 | 4338 | Mageweave Cloth | 7 | 587 588 595 597 660 |
| 269 | 8766 | Morning Glory Dew | 0 | 950 1783 1784 1785 1787 |
| 237 | 262890 | Sealed Artisan's Writ | 0 | 1783 1784 1785 1789 1806 |
| 217 | 1205 | Melon Juice | 0 | 3 202 203 205 206 |
| 211 | 13446 | Major Healing Potion | 0 | 1783 1784 1785 1787 1789 |
| 204 | 1645 | Moonberry Juice | 0 | 669 670 676 745 750 |
| 194 | 3385 | Lesser Mana Potion | 0 | 3 48 202 203 205 |
| 193 | 1179 | Ice Cold Milk | 0 | 95 98 117 121 122 |
| 187 | 929 | Healing Potion | 0 | 48 202 203 205 212 |
| 185 | 262889 | Sealed Expert's Writ | 0 | 588 595 597 667 674 |
| 175 | 1708 | Sweet Nectar | 0 | 587 588 595 597 660 |
| 174 | 8146 | Wicked Claw | 7 | 682 684 685 686 687 |
| 169 | 7909 | Aquamarine | 7 | 752 766 781 1562 1783 |
| 167 | 818 | Tigerseye | 7 | 36 95 113 114 116 |
| 167 | 213546 | Scroll: SHOOBEEDOOP | 0 | 588 595 667 680 682 |
| 159 | 159 | Refreshing Spring Water | 0 | 6 38 40 46 80 |
| 157 | 213544 | Scroll: TOPAZ YORAK | 0 | 669 677 683 686 699 |
| 157 | 274964 | Mote of Unstable Magic | 15 | 1840 1846 1852 1853 5271 |
| 156 | 3928 | Superior Healing Potion | 0 | 669 670 710 751 782 |
| 154 | 4599 | Cured Ham Steak | 0 | 669 670 672 675 676 |
| 153 | 1710 | Greater Healing Potion | 0 | 587 588 595 660 667 |
| 151 | 858 | Lesser Healing Potion | 0 | 95 117 121 122 123 |
| 147 | 213545 | Scroll: PEATCHY ATTAX | 0 | 588 660 667 669 684 |
| 146 | 1210 | Shadowgem | 7 | 114 122 126 127 171 |
| 142 | 213543 | Scroll: UPDOG | 0 | 92 587 597 682 686 |
| 139 | 774 | Malachite | 7 | 36 43 46 95 113 |
| 139 | 211853 | Scroll: VOCE WELL | 0 | 98 127 206 210 217 |
| 138 | 8952 | Roasted Quail | 0 | 5977 5978 6004 6005 6006 |
| 137 | 213547 | Scroll: THAW WORDS | 0 | 595 597 687 696 697 |
| 131 | 211855 | Scroll: STHENIC LUNATE | 0 | 122 124 154 423 428 |
| 130 | 6149 | Greater Mana Potion | 0 | 670 750 752 781 783 |
| 130 | 7910 | Star Ruby | 7 | 687 1559 1562 1853 2644 |
| 126 | 5635 | Sharp Claw | 7 | 205 206 213 441 533 |
| 123 | 2455 | Minor Mana Potion | 0 | 95 117 122 124 422 |
| 123 | 262888 | Sealed Journeyman's Writ | 0 | 202 203 212 215 232 |
| 122 | 211784 | Scroll: WUBBA WUBBA | 0 | 124 127 171 212 217 |
| 117 | 211854 | Scroll: OMIT KESA | 0 | 3 127 171 202 213 |
| 110 | 1181 | Scroll of Spirit | 0 | 46 116 121 124 126 |
| 107 | 8948 | Dried King Bolete | 0 | 1783 1784 1785 1787 1788 |
| 104 | 3771 | Wild Hog Shank | 0 | 587 588 595 597 660 |
| 102 | 118 | Minor Healing Potion | 0 | 40 46 61 94 97 |
| 102 | 3013 | Scroll of Protection | 0 | 40 46 95 124 285 |
| 99 | 1206 | Moss Agate | 7 | 202 213 424 426 433 |
| 99 | 5637 | Large Fang | 7 | 205 206 533 681 682 |
| 94 | 2287 | Haunch of Meat | 0 | 98 117 123 124 423 |
| 94 | 3770 | Mutton Chop | 0 | 205 206 212 429 431 |
| 94 | 248693 | Waylaid Crate: Expert Textiles | 0 | 92 678 687 691 736 |
| 93 | 248697 | Waylaid Crate: Artisan Ore | 0 | 1787 1794 1826 1834 2645 |
| 91 | 13444 | Major Mana Potion | 0 | 1804 1836 4364 4493 7027 |
| 91 | 248696 | Waylaid Crate: Flowering Artisan Herbs | 0 | 1787 1788 1794 1795 1806 |
| 90 | 211780 | Scroll: KWYJIBO | 0 | 95 116 118 123 124 |
| 90 | 248691 | Waylaid Crate: Flowering Expert Herbs | 0 | 595 682 684 686 764 |
| 89 | 211786 | Scroll: CHAP BALK WELLES | 0 | 40 95 97 114 116 |
| 88 | 248694 | Waylaid Crate: Expert Curiosities | 0 | 314 669 686 742 767 |
| 87 | 7972 | Ichor of Undeath | 7 | 1488 1489 1783 1784 1785 |
| 87 | 211787 | Scroll: LOWER PING WHOMEVER | 0 | 40 123 199 442 454 |
| 87 | 248698 | Waylaid Crate: Artisan Textiles | 0 | 1784 1794 1796 1811 1834 |
| 84 | 5759 | Thorium Lockbox | 15 | 1788 1827 7028 7460 8528 |
| 83 | 248699 | Waylaid Crate: Artisan Curiosities | 0 | 1787 1793 1794 1796 1808 |
| 82 | 17057 | Shiny Fish Scales | 15 | 391 544 645 871 873 |
| 82 | 248690 | Waylaid Crate: Earthly Expert Herbs | 0 | 587 667 677 682 684 |
| 80 | 211785 | Scroll: CWAL | 0 | 36 40 95 116 117 |
| 80 | 248695 | Waylaid Crate: Earthly Artisan Herbs | 0 | 1784 1789 1795 1804 1817 |
| 79 | 1520 | Troll Sweat | 15 | 587 667 669 670 672 |
| 79 | 248712 | Waylaid Crate: Artisan Ingots | 0 | 1783 2647 2648 5280 5711 |
| 77 | 2318 | Light Leather | 7 | 113 213 345 441 454 |
| 77 | 7973 | Big-mouth Clam | 7 | 747 750 751 752 922 |
| 77 | 248711 | Waylaid Crate: Artisan Fabrics | 0 | 1789 2646 2648 5256 5263 |
| 76 | 281015 | Scroll: DOST OREM | 0 | 1787 1789 1794 1816 1833 |
| 74 | 13443 | Superior Mana Potion | 0 | 1783 1784 1787 1789 1791 |
| 74 | 281018 | Scroll: RARE SERVICHI RADAR | 0 | 1794 1821 1835 2648 4474 |
| 72 | 1417 | Beaten Battle Axe | 2 | 40 46 97 116 480 |
| 72 | 13823 | Stout War Staff | 2 | 1784 1785 1791 2648 4494 |
| 72 | 248692 | Waylaid Crate: Expert Ore | 0 | 588 686 696 765 938 |
| 72 | 281017 | Scroll: KEEP CLEF FOCI | 0 | 1789 1831 1883 5991 6005 |
| 71 | 1705 | Lesser Moonstone | 7 | 533 587 694 702 785 |
| 70 | 1411 | Withered Staff | 2 | 40 116 285 478 480 |
| 70 | 2319 | Medium Leather | 7 | 205 206 533 681 682 |
| 70 | 2774 | Rust-covered Blunderbuss | 2 | 40 46 94 97 474 |
| 69 | 117 | Tough Jerky | 0 | 97 448 478 706 707 |
| 69 | 1414 | Cracked Sledge | 2 | 40 116 474 478 481 |
| 69 | 4304 | Thick Leather | 7 | 684 687 767 772 1114 |
| 69 | 248682 | Waylaid Crate: Apprentice Herbs | 0 | 114 203 217 430 441 |
| 68 | 5523 | Small Barnacled Clam | 7 | 126 127 171 391 422 |
| 68 | 281016 | Scroll: FORGOT HOOF THUD | 0 | 1784 1796 1822 5711 5991 |
| 67 | 1416 | Rusty Hatchet | 2 | 40 46 478 480 481 |
| 67 | 1512 | Crude Battle Axe | 2 | 36 95 114 117 124 |
| 66 | 4234 | Heavy Leather | 7 | 681 682 683 685 686 |
| 65 | 13816 | Fine Longsword | 2 | 1783 1784 1787 1789 4472 |
| 65 | 248713 | Waylaid Crate: Artisan Parts | 0 | 950 1784 1787 1827 2642 |
| 64 | 1415 | Carpenter's Mallet | 2 | 116 474 478 480 1116 |
| 64 | 3864 | Citrine | 7 | 674 691 697 940 2254 |
| 63 | 13822 | Spiked Dagger | 2 | 1787 1791 1794 1795 1806 |
| 63 | 248685 | Waylaid Crate: Apprentice Curiosities | 0 | 127 157 213 217 424 |
| 63 | 248687 | Waylaid Crate: Journeyman Ore | 0 | 212 533 579 628 683 |
| 63 | 248689 | Waylaid Crate: Journeyman Curiosities | 0 | 3 206 681 694 787 |
| 62 | 1413 | Feeble Sword | 2 | 40 116 475 478 732 |
