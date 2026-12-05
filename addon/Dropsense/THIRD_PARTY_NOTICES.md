# Third-party notices

DropSense code is licensed under GPL-3.0-or-later (`LICENSE`). The files below are not original DropSense code
and keep their own terms.

## Data

| File | Source | Licence | Changes |
|---|---|---|---|
| `Data/Observed.lua` | Forever Drop Tables contributors, https://github.com/valcheffnet/DropTables (data/shared.json at b3ea6f02c1a6). Includes Blackthornes Farmer counts (MIT, (c) 2026 Blackthornes), EG Link output (CC BY 4.0, Efficient Games) and the Everloot public corpus (CC BY-SA 4.0) as merged by Drop Tables. | CC BY-SA 4.0 (`LICENSES/CC-BY-SA-4.0.txt`, notices in `LICENSES/DropTables-LICENSE-DATA.txt`) | Group-size buckets summed; names, maps, spots, money, skinning and install ids removed; reformatted as Lua. |
| `Data/Alternate.lua` | Data from Efficient Games (https://efficient.games), licensed under CC BY 4.0, via the Drop Tables EG Link import (data/imports/eglink.json at b3ea6f02c1a6). | CC BY 4.0 (`LICENSES/CC-BY-4.0.txt`), adapted under CC BY-SA 4.0 | Only quest-class items that the Drop Tables merge leaves out; solo corpses; reformatted as Lua. |
| `Data/Classic.lua` | pfQuest by Shagu, https://github.com/shagu/pfQuest (db/items.lua at 104f35678ca3), MIT, (c) 2017-2021 Eric Mauser; generated from the VMaNGOS world database (GPL-2.0-or-later). | GPL-3.0-or-later as part of DropSense (`LICENSE`); pfQuest notice in `LICENSES/pfQuest-MIT.txt` | Creature-loot chances only, >= 0.1 %, only pairs not observed on Forever; reformatted as Lua. |
| `Data/Purposes.lua` | Original DropSense curation; facts checked against ForeverDB quest objectives (not shipped). | CC BY-SA 4.0 | - |
| `Data/Manifest.lua` | Generated counts and checksums. | GPL-3.0-or-later | - |

Credit line for the data, as the sources ask: "Forever Drop Tables contributors,
https://github.com/valcheffnet/DropTables"; "Data from Efficient Games (https://efficient.games), licensed under
CC BY 4.0"; "pfQuest by Shagu, database powered by VMaNGOS".

## Libraries (`Libs/`, unchanged copies)

- LibStub: public domain.
- CallbackHandler-1.0, LibDBIcon-1.0: BSD-style Ace3 licence, `Libs/LICENSE-Ace3.txt`.
- LibDataBroker-1.1: see `Libs/LibDataBroker-1.1/README.textile`.

See `Libs/NOTICES.txt` for versions.

## Fonts

`Media/Fonts/Inter-*.ttf`: Inter, Copyright 2020 The Inter Project Authors (https://github.com/rsms/inter),
SIL Open Font License 1.1 (`Media/Fonts/OFL-Inter.txt`). Unchanged.

## Art

All `.tga` files in `Media/` (icon, banner, sidebar icons, UI textures) are original artwork drawn by a script in
the DropSense source tree (`tools/art/make_art.py`), GPL-3.0-or-later with the rest of DropSense. The banner
wordmark was rendered with Caladea Bold (Apache-2.0); no Caladea file ships. No game art is included.

WoW: Forever and World of Warcraft are trademarks of their owners. DropSense is not affiliated with them.
