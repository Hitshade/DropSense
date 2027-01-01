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
| Armor | 3521 |
| Weapon | 777 |
| Recipe | 559 |
| Miscellaneous | 336 |
| Trade Goods | 197 |
| Consumable | 192 |
| Quest | 58 |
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
| 751 | 4306 | Silk Cloth | 7 | 3 48 202 203 210 |
| 583 | 2589 | Linen Cloth | 7 | 3 6 38 40 48 |
| 529 | 2592 | Wool Cloth | 7 | 3 48 98 122 125 |
| 460 | 4338 | Mageweave Cloth | 7 | 587 588 595 597 660 |
| 275 | 8766 | Morning Glory Dew | 0 | 950 1783 1784 1785 1787 |
| 264 | 262890 | Sealed Artisan's Writ | 0 | 1783 1784 1785 1789 1806 |
| 230 | 1205 | Melon Juice | 0 | 3 202 203 205 206 |
| 223 | 13446 | Major Healing Potion | 0 | 1783 1784 1785 1787 1789 |
| 213 | 3385 | Lesser Mana Potion | 0 | 3 48 202 203 205 |
| 209 | 1645 | Moonberry Juice | 0 | 669 670 676 745 750 |
| 201 | 1179 | Ice Cold Milk | 0 | 95 98 117 121 122 |
| 201 | 262889 | Sealed Expert's Writ | 0 | 92 588 595 597 667 |
| 200 | 929 | Healing Potion | 0 | 48 202 203 205 212 |
| 187 | 818 | Tigerseye | 7 | 36 40 95 113 114 |
| 182 | 1708 | Sweet Nectar | 0 | 587 588 595 597 660 |
| 179 | 7909 | Aquamarine | 7 | 752 766 781 1562 1783 |
| 179 | 8146 | Wicked Claw | 7 | 682 684 685 686 687 |
| 174 | 213546 | Scroll: SHOOBEEDOOP | 0 | 92 588 595 667 680 |
| 169 | 213544 | Scroll: TOPAZ YORAK | 0 | 669 674 677 683 686 |
| 164 | 1210 | Shadowgem | 7 | 95 114 122 126 127 |
| 163 | 858 | Lesser Healing Potion | 0 | 95 117 121 122 123 |
| 162 | 3928 | Superior Healing Potion | 0 | 669 670 710 751 782 |
| 161 | 159 | Refreshing Spring Water | 0 | 6 38 40 46 80 |
| 160 | 1710 | Greater Healing Potion | 0 | 587 588 595 597 660 |
| 157 | 213543 | Scroll: UPDOG | 0 | 92 587 597 682 686 |
| 157 | 274964 | Mote of Unstable Magic | 15 | 1840 1846 1852 1853 5271 |
| 156 | 211853 | Scroll: VOCE WELL | 0 | 98 127 206 210 217 |
| 156 | 213545 | Scroll: PEATCHY ATTAX | 0 | 92 588 660 667 669 |
| 154 | 4599 | Cured Ham Steak | 0 | 669 670 672 675 676 |
| 152 | 774 | Malachite | 7 | 36 43 46 95 113 |
| 149 | 213547 | Scroll: THAW WORDS | 0 | 595 597 687 689 696 |
| 147 | 211855 | Scroll: STHENIC LUNATE | 0 | 122 124 154 205 423 |
| 144 | 7910 | Star Ruby | 7 | 687 1559 1562 1853 2644 |
| 142 | 6149 | Greater Mana Potion | 0 | 670 750 752 781 783 |
| 141 | 8952 | Roasted Quail | 0 | 5977 5978 6004 6005 6006 |
| 139 | 211784 | Scroll: WUBBA WUBBA | 0 | 124 127 171 202 212 |
| 136 | 262888 | Sealed Journeyman's Writ | 0 | 202 203 212 215 232 |
| 129 | 2455 | Minor Mana Potion | 0 | 95 98 117 122 124 |
| 128 | 5635 | Sharp Claw | 7 | 205 206 213 441 533 |
| 126 | 211854 | Scroll: OMIT KESA | 0 | 3 127 171 202 213 |
| 119 | 1206 | Moss Agate | 7 | 202 213 424 426 433 |
| 115 | 1181 | Scroll of Spirit | 0 | 40 95 116 121 124 |
| 112 | 3013 | Scroll of Protection | 0 | 40 46 95 124 285 |
| 109 | 211780 | Scroll: KWYJIBO | 0 | 95 114 116 118 123 |
| 108 | 8948 | Dried King Bolete | 0 | 1783 1784 1785 1787 1788 |
| 107 | 118 | Minor Healing Potion | 0 | 40 46 61 94 97 |
| 105 | 3771 | Wild Hog Shank | 0 | 587 588 595 597 660 |
| 105 | 248697 | Waylaid Crate: Artisan Ore | 0 | 1787 1794 1826 1834 2645 |
| 103 | 248693 | Waylaid Crate: Expert Textiles | 0 | 92 678 687 691 736 |
| 102 | 5637 | Large Fang | 7 | 205 206 533 681 682 |
| 100 | 3770 | Mutton Chop | 0 | 205 206 212 429 431 |
| 99 | 211786 | Scroll: CHAP BALK WELLES | 0 | 40 95 97 114 116 |
| 98 | 13444 | Major Mana Potion | 0 | 1804 1836 4364 4493 7027 |
| 98 | 248691 | Waylaid Crate: Flowering Expert Herbs | 0 | 595 682 684 686 687 |
| 98 | 248694 | Waylaid Crate: Expert Curiosities | 0 | 314 669 686 742 767 |
| 98 | 248696 | Waylaid Crate: Flowering Artisan Herbs | 0 | 1787 1788 1794 1795 1806 |
| 98 | 248698 | Waylaid Crate: Artisan Textiles | 0 | 1784 1794 1796 1811 1824 |
| 95 | 2287 | Haunch of Meat | 0 | 98 117 123 124 423 |
| 95 | 248699 | Waylaid Crate: Artisan Curiosities | 0 | 1787 1793 1794 1795 1796 |
| 93 | 211787 | Scroll: LOWER PING WHOMEVER | 0 | 40 95 123 199 442 |
| 93 | 248690 | Waylaid Crate: Earthly Expert Herbs | 0 | 587 667 677 682 684 |
| 92 | 5759 | Thorium Lockbox | 15 | 1788 1827 7028 7460 8528 |
| 89 | 211785 | Scroll: CWAL | 0 | 36 40 95 116 117 |
| 89 | 248695 | Waylaid Crate: Earthly Artisan Herbs | 0 | 1784 1789 1795 1804 1817 |
| 89 | 248712 | Waylaid Crate: Artisan Ingots | 0 | 1783 2647 2648 5280 5711 |
| 88 | 7972 | Ichor of Undeath | 7 | 1488 1489 1783 1784 1785 |
| 84 | 17057 | Shiny Fish Scales | 15 | 391 544 645 871 873 |
| 84 | 281018 | Scroll: RARE SERVICHI RADAR | 0 | 1794 1821 1835 2648 4474 |
| 83 | 2318 | Light Leather | 7 | 113 213 345 441 454 |
| 83 | 13443 | Superior Mana Potion | 0 | 1783 1784 1787 1789 1791 |
| 83 | 248692 | Waylaid Crate: Expert Ore | 0 | 588 597 686 696 709 |
| 82 | 248711 | Waylaid Crate: Artisan Fabrics | 0 | 1789 2646 2648 5256 5263 |
| 82 | 281015 | Scroll: DOST OREM | 0 | 1787 1789 1794 1816 1833 |
| 79 | 1520 | Troll Sweat | 15 | 587 667 669 670 672 |
| 79 | 281017 | Scroll: KEEP CLEF FOCI | 0 | 1789 1831 1883 5991 6005 |
| 78 | 1414 | Cracked Sledge | 2 | 40 97 116 474 478 |
| 78 | 1705 | Lesser Moonstone | 7 | 533 587 683 694 702 |
| 78 | 7973 | Big-mouth Clam | 7 | 747 750 751 752 922 |
| 77 | 13823 | Stout War Staff | 2 | 1784 1785 1791 2648 4494 |
| 76 | 281016 | Scroll: FORGOT HOOF THUD | 0 | 1784 1796 1822 5711 5991 |
| 75 | 248682 | Waylaid Crate: Apprentice Herbs | 0 | 114 203 217 430 441 |
| 74 | 1416 | Rusty Hatchet | 2 | 40 285 478 480 481 |
| 74 | 1417 | Beaten Battle Axe | 2 | 40 46 97 116 475 |
| 74 | 2774 | Rust-covered Blunderbuss | 2 | 40 94 97 474 475 |
| 74 | 4304 | Thick Leather | 7 | 684 687 767 772 1114 |
| 73 | 117 | Tough Jerky | 0 | 97 448 478 706 707 |
| 73 | 954 | Scroll of Strength | 0 | 127 202 203 215 424 |
| 73 | 1411 | Withered Staff | 2 | 40 116 285 474 475 |
| 73 | 248713 | Waylaid Crate: Artisan Parts | 0 | 950 1784 1787 1827 2505 |
| 72 | 1512 | Crude Battle Axe | 2 | 36 95 114 117 124 |
| 72 | 13816 | Fine Longsword | 2 | 1783 1784 1787 1789 4472 |
| 71 | 1415 | Carpenter's Mallet | 2 | 116 285 474 478 480 |
| 71 | 1529 | Jade | 7 | 667 677 697 940 1023 |
| 70 | 2319 | Medium Leather | 7 | 205 206 533 681 682 |
| 70 | 3864 | Citrine | 7 | 92 667 674 691 697 |
| 70 | 248689 | Waylaid Crate: Journeyman Curiosities | 0 | 3 206 681 694 787 |
| 69 | 5523 | Small Barnacled Clam | 7 | 126 127 171 391 422 |
| 69 | 248685 | Waylaid Crate: Apprentice Curiosities | 0 | 127 157 213 217 424 |
| 69 | 248688 | Waylaid Crate: Journeyman Textiles | 0 | 203 531 604 681 697 |
| 68 | 3827 | Mana Potion | 0 | 765 813 871 879 937 |
