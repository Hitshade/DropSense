-- Read-only access to loot data. Nothing here mutates ns.Data; results are cached per NPC.
local _, ns = ...

local DB = {}
ns.Database = DB

local CACHE_CAP = 256
local cache, cacheSize = {}, 0
local observed, alternate, purposes, manifest
local installed, excludedItems, excludedNpcs

local function count(value)
  return type(value) == "number" and value >= 0 and value <= 2147483647 and value % 1 == 0
end

local function installedProvider(provider, bundledBuilt)
  if type(provider) == "table" and provider.format == 1 and type(provider.GetMob) == "function"
      and count(provider.built) and provider.built > 0 and provider.built >= bundledBuilt
      and type(provider.version) == "string" and provider.version:match("^%d%d%d%d%.%d%d%.%d%d[%.%d]*$")
      and #provider.version <= 20 then
    return provider
  end
end

-- Format 1 exposes counts by group size. Use a single snapshot for the whole mob.
local function installedRecord(npcId)
  if not installed or excludedNpcs[npcId] then return nil end
  local ok, mob = pcall(installed.GetMob, npcId)
  if not ok or type(mob) ~= "table" or type(mob.buckets) ~= "table" then return nil end
  local totals, items = { 0, 0, 0 }, {}
  for _, bucket in pairs(mob.buckets) do
    if type(bucket) ~= "table" or not count(bucket.kills) or not count(bucket.lootable)
        or not count(bucket.opened) or bucket.opened > bucket.lootable or bucket.lootable > bucket.kills
        or type(bucket.items) ~= "table" then return nil end
    totals[1] = totals[1] + bucket.kills
    totals[2] = totals[2] + bucket.lootable
    totals[3] = totals[3] + bucket.opened
    for itemId, item in pairs(bucket.items) do
      if not count(itemId) or itemId == 0 or type(item) ~= "table" or not count(item.drops)
          or item.drops > bucket.opened then return nil end
      if item.drops > 0 and not excludedItems[itemId] then items[itemId] = (items[itemId] or 0) + item.drops end
    end
  end
  if not next(items) then return nil end
  for itemId, drops in pairs(items) do
    totals[#totals + 1] = itemId
    totals[#totals + 1] = drops
  end
  return totals
end

function DB:Init()
  local d = ns.Data or {}
  observed = d.Observed or {}
  alternate = d.Alternate or {}
  purposes = d.Purposes or {}
  manifest = d.Manifest or {}
  excludedItems, excludedNpcs = manifest.excludedItems or {}, manifest.excludedNpcs or {}
  local bundled = manifest.sources and manifest.sources.DT
  installed = installedProvider(_G.DropTablesData, bundled and bundled.built or 0)
  cache, cacheSize = {}, 0
end

-- probability that an item is in the loot, per the Drop Tables formula: lootable/kills * drops/opened.
local function chance(kills, lootable, opened, drops)
  if not kills or kills <= 0 or not opened or opened <= 0 or not drops or drops <= 0 then return nil end
  return (lootable / kills) * (drops / opened)
end
DB.Chance = chance

local function addLayer(list, seen, rec, layer, source)
  if type(rec) ~= "table" then return end
  local kills, lootable, opened = rec[1], rec[2], rec[3]
  local i = 4
  while rec[i] do
    local itemId, drops = rec[i], rec[i + 1]
    if not seen[itemId] then
      seen[itemId] = true
      local p = chance(kills, lootable, opened, drops)
      list[#list + 1] = {
        itemId = itemId, chance = p, tiny = p ~= nil and p < 0.0001, drops = drops,
        opened = opened, kills = kills, layer = layer, source = source,
      }
    end
    i = i + 2
  end
end

-- Returns the candidate list for an NPC (shared, do not modify) or nil when nothing is known.
function DB:GetCandidates(npcId)
  if type(npcId) ~= "number" then return nil end
  local hit = cache[npcId]
  if hit ~= nil then return hit or nil end
  local list, seen = {}, {}
  local record = installedRecord(npcId)
  addLayer(list, seen, record or observed[npcId], "observed", record and "DT_INSTALLED" or "DT")
  addLayer(list, seen, alternate[npcId], "alternate", "EGL")
  if cacheSize >= CACHE_CAP then cache, cacheSize = {}, 0 end
  cacheSize = cacheSize + 1
  if #list == 0 then
    cache[npcId] = false
    return nil
  end
  cache[npcId] = list
  return list
end

function DB:GetPurposes(itemId)
  return purposes[itemId]
end

function DB:GetManifest()
  return manifest
end

function DB:GetInstalledVersion()
  return installed and installed.version
end

function DB:HasNPC(npcId)
  return self:GetCandidates(npcId) ~= nil
end
