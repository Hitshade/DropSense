-- Account-wide settings in DropSenseDB: defaults, schema migration and sanitising of every field.
local _, ns = ...
local L = ns.L

local Settings = {}
ns.Settings = Settings

local SCHEMA = 1
Settings.SCHEMA = SCHEMA
Settings.WISHLIST_CAP = 200

-- Category taxonomy (mirrors curation/rules.json). priority is the base ranking weight; color (RRGGBB) tints the
-- purpose label in the tooltip and the legend dot on the Categories page. Item names keep their quality colour.
Settings.CATEGORIES = {
  { key = "wishlist", color = "ff6ad5",            default = true,  priority = 1000, bypassFloor = true },
  { key = "darkmoon", color = "b68cff",            default = true,  priority = 90 },
  { key = "reputation", color = "3ccf8e",          default = true,  priority = 85 },
  { key = "rare_recipe", color = "ff9f40",         default = true,  priority = 80,   bypassFloor = true },
  { key = "collectible", color = "6cc4ff",         default = true,  priority = 75,   bypassFloor = true },
  { key = "forever_special", color = "ff7a7a",     default = true,  priority = 75 },
  { key = "consumable_material", color = "a8e06a", default = true,  priority = 65 },
  { key = "profession", color = "f0f0f0",          default = true,  priority = 55 },
  { key = "quest", color = "fff26a",               default = false, priority = 50 },
  { key = "market", color = "e8b45c",              default = true,  priority = 40 },
  { key = "gear", color = "9fb0c8",                default = false, priority = 20 },
  { key = "vendor", color = "9d9d9d",              default = false, priority = 5 },
}
Settings.CATEGORY = {}

-- Wraps text in its category colour, or returns it unchanged when colouring is off or the key is unknown.
function Settings.Tint(key, text)
  local c = Settings.CATEGORY[key]
  if not c or not c.color or not (ns.db and ns.db.colorPurposes) then return text end
  return "|cff" .. c.color .. text .. "|r"
end

function Settings.RGB(key)
  local c = Settings.CATEGORY[key]
  local h = c and c.color or "c7c7cf"
  return tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255
end
for _, c in ipairs(Settings.CATEGORIES) do Settings.CATEGORY[c.key] = c end

Settings.PROVIDERS = { "auto", "auctionator", "tsm", "off" }
local PROVIDER_OK = { auto = true, auctionator = true, tsm = true, off = true }

local DEFAULTS = {
  enabled = true,
  shiftExpand = true,
  liveShift = true,
  showHint = true,
  showChanceCompact = false,
  showSmallSampleLoot = false,
  recordLoot = false,
  showValueCompact = true,  -- auction value next to each row in the short view
  colorPurposes = true,     -- tint each purpose label by its category
  showDead = false,
  minChance = 1,            -- percent, 0..100
  compactLimit = 5,         -- 3..10
  detailLimit = 25,         -- 10..40
  sources = { observed = true, alternate = true, classic = true },
  priceProvider = "auto",
  priceShow = true,
  staleReminder = true,     -- remind to scan the AH when Auctionator prices are old
  priceThreshold = 10000,   -- copper, 0..1000g
  showVendorValue = false,
  vendorThreshold = 500,    -- 5 silver, independent of auction prices
  debug = false,
}

local RANGES = {
  minChance = { 0, 100 },
  compactLimit = { 3, 10 },
  detailLimit = { 10, 40 },
  priceThreshold = { 0, 10000000 },
  vendorThreshold = { 0, 1000000 },
}

local function copyDefaults()
  local db = { schema = SCHEMA, categories = {}, wishlist = {}, minimap = { hide = false }, personalLoot = { mobs = {} } }
  for k, v in pairs(DEFAULTS) do
    if type(v) == "table" then
      db[k] = {}
      for kk, vv in pairs(v) do db[k][kk] = vv end
    else
      db[k] = v
    end
  end
  for _, c in ipairs(Settings.CATEGORIES) do db.categories[c.key] = c.default end
  return db
end
Settings.Defaults = copyDefaults

local function num(v, lo, hi, fallback, integer)
  if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return fallback end
  if integer then v = math.floor(v + 0.5) end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

-- Returns a clean table built from whatever was saved. Unknown fields are dropped, wrong types replaced.
function Settings.Sanitize(saved)
  local db = copyDefaults()
  if type(saved) ~= "table" then return db, saved ~= nil end
  db.personalLoot = ns.Recorder.Sanitize(saved.personalLoot)
  local repaired = false
  for k, v in pairs(DEFAULTS) do
    local s = saved[k]
    if type(v) == "boolean" then
      if type(s) == "boolean" then db[k] = s elseif s ~= nil then repaired = true end
    elseif type(v) == "number" then
      local r = RANGES[k]
      if s ~= nil then
        local clean = num(s, r[1], r[2], v, k ~= "minChance")
        if clean ~= s then repaired = true end
        db[k] = clean
      end
    elseif k == "priceProvider" then
      if PROVIDER_OK[s] then db[k] = s elseif s ~= nil then repaired = true end
    elseif k == "sources" then
      if type(s) == "table" then
        for kk in pairs(v) do
          if type(s[kk]) == "boolean" then db.sources[kk] = s[kk] elseif s[kk] ~= nil then repaired = true end
        end
      elseif s ~= nil then repaired = true end
    end
  end
  if type(saved.categories) == "table" then
    for key in pairs(Settings.CATEGORY) do
      local s = saved.categories[key]
      if type(s) == "boolean" then db.categories[key] = s elseif s ~= nil then repaired = true end
    end
  elseif saved.categories ~= nil then repaired = true end
  if type(saved.wishlist) == "table" then
    local n = 0
    local ids = {}
    for id, on in pairs(saved.wishlist) do
      if on == true and type(id) == "number" and id > 0 and id <= 2147483647 and id % 1 == 0 then ids[#ids + 1] = id
      else repaired = true end
    end
    table.sort(ids)
    for _, id in ipairs(ids) do
      if n >= Settings.WISHLIST_CAP then repaired = true break end
      db.wishlist[id] = true
      n = n + 1
    end
  elseif saved.wishlist ~= nil then repaired = true end
  if type(saved.minimap) == "table" then
    local mm = saved.minimap
    if type(mm.hide) == "boolean" then db.minimap.hide = mm.hide elseif mm.hide ~= nil then repaired = true end
    if type(mm.minimapPos) == "number" then
      db.minimap.minimapPos = num(mm.minimapPos, 0, 360, 220)
      if db.minimap.minimapPos ~= mm.minimapPos then repaired = true end
    elseif mm.minimapPos ~= nil then repaired = true end
  elseif saved.minimap ~= nil then repaired = true end
  if db.detailLimit < db.compactLimit then db.detailLimit = math.max(db.compactLimit, 10) end
  return db, repaired
end

-- Migrations from older schemas go here; schema 1 is the first release, so unknown future schemas are
-- sanitised rather than trusted.
local function migrate(saved)
  if type(saved) ~= "table" then return saved end
  return saved
end

function Settings:Load()
  local saved = _G[ns.Brand.savedVariables]
  local db, repaired = Settings.Sanitize(migrate(saved))
  _G[ns.Brand.savedVariables] = db
  ns.db = db
  self.revision = (self.revision or 0) + 1
  if repaired and saved ~= nil then ns.Debug("settings repaired on load") end
  return db
end

function Settings:Changed()
  self.revision = (self.revision or 0) + 1
  if ns.Ranking then ns.Ranking:Invalidate() end
  if ns.Prices then ns.Prices:Invalidate() end
end

function Settings:Set(key, value)
  local db = ns.db
  if DEFAULTS[key] == nil then return false end
  local clean = Settings.Sanitize({ [key] = value })[key]
  if type(DEFAULTS[key]) == "boolean" and type(value) ~= "boolean" then return false end
  db[key] = clean
  if key == "compactLimit" and db.detailLimit < clean then db.detailLimit = math.max(clean, 10) end
  self:Changed()
  return true
end

function Settings:SetCategory(key, on)
  if not Settings.CATEGORY[key] or type(on) ~= "boolean" then return false end
  ns.db.categories[key] = on
  self:Changed()
  return true
end

function Settings:SetSource(key, on)
  if ns.db.sources[key] == nil or type(on) ~= "boolean" then return false end
  ns.db.sources[key] = on
  self:Changed()
  return true
end

function Settings:WishlistCount()
  local n = 0
  for _ in pairs(ns.db.wishlist) do n = n + 1 end
  return n
end

function Settings:Track(itemId)
  if type(itemId) ~= "number" then return false, "bad" end
  if ns.db.wishlist[itemId] then return true end
  if self:WishlistCount() >= Settings.WISHLIST_CAP then return false, "full" end
  ns.db.wishlist[itemId] = true
  self:Changed()
  return true
end

function Settings:Untrack(itemId)
  if not ns.db.wishlist[itemId] then return false end
  ns.db.wishlist[itemId] = nil
  self:Changed()
  return true
end

function Settings:Reset()
  local keepMinimap = ns.db and ns.db.minimap
  local db = copyDefaults()
  if ns.db then db.personalLoot = ns.db.personalLoot end
  if keepMinimap and type(keepMinimap.minimapPos) == "number" then db.minimap.minimapPos = keepMinimap.minimapPos end
  _G[ns.Brand.savedVariables] = db
  ns.db = db
  self:Changed()
  if ns.Minimap then ns.Minimap:Refresh() end
  return db
end
