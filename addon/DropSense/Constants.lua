-- DropSense: branding and identity live here only, so a rename touches one file (plus the TOC and folder).
local _, ns = ...

ns.Brand = {
  name = "DropSense",
  folder = "DropSense",
  savedVariables = "DropSenseDB",
  version = "1.0.10",
  dataAddonUrl = "https://www.curseforge.com/wow/addons/forever-drop-tables-data",
  slash = { "/dropsense", "/dsense" },
  slashKey = "DROPSENSE",
  priceCaller = "DropSense",           -- caller id passed to Auctionator's API
  icon = "Interface\\AddOns\\DropSense\\Media\\DropSenseIcon",
  frameName = "DropSenseOptionsFrame",
  accent = "ffe8b45c",                 -- BuffTap-style gold, as a colour escape
}
