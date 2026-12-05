-- Read-only access to the generated data. Nothing here mutates ns.Data; results are cached per NPC.
local _, ns = ...

local DB = {}
ns.Database = DB

local CACHE_CAP = 256
local cache, cacheSize = {}, 0
local observed, alternate, classic, purposes, manifest

function DB:Init()
  local d = ns.Data or {}
  observed = d.Observed or {}
  alternate = d.Alternate or {}
  classic = d.Classic or {}
  purposes = d.Purposes or {}
  manifest = d.Manifest or {}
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

-- Classic estimates: {itemId, basisPoints, ...}. No sample size exists for these.
local function addClassic(list, seen, rec)
  if type(rec) ~= "table" then return end
  local i = 1
  while rec[i] do
    local itemId, bps = rec[i], rec[i + 1]
    if not seen[itemId] and type(bps) == "number" and bps > 0 then
      seen[itemId] = true
      list[#list + 1] = { itemId = itemId, chance = bps / 10000, tiny = false, layer = "classic", source = "PFQ" }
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
  addLayer(list, seen, observed[npcId], "observed", "DT")
  addLayer(list, seen, alternate[npcId], "alternate", "EGL")
  addClassic(list, seen, classic[npcId])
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

function DB:HasNPC(npcId)
  return observed[npcId] ~= nil or alternate[npcId] ~= nil or classic[npcId] ~= nil
end
