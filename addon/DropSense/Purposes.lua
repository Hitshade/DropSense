-- Purpose resolution: reviewed records first, then the game client's own item class. Unknown stays unknown.
local _, ns = ...
local L = ns.L

local P = {}
ns.Purposes = P

local CACHE_CAP = 1024
local cache, size = {}, 0

local function label(rec)
  if rec.l == "DMF_TURNIN" then return L.DMF_TURNIN end
  if rec.l == "CLOTH_TURNIN" then return L.CLOTH_TURNIN end
  if rec.l == "REP_TURNIN" then
    local f = rec.f and rec.f[1]
    local name = f and ns.Compat.FactionName(f)
    if name then return L.REP_TURNIN_FMT:format(name) end
    return L.REP_TURNIN
  end
  return L[rec.l] or rec.l
end

local function fromClass(itemId)
  local classID, subclassID = ns.Compat.ItemClass(itemId)
  if classID == nil then return nil, false end
  if classID == 7 then
    local sub = subclassID and ns.Compat.SubclassName(7, subclassID)
    return { key = "profession", text = sub and L.CRAFTING_FMT:format(sub) or L.CRAFTING }, true
  elseif classID == 9 then
    return { key = "rare_recipe", text = L.RECIPE }, true
  elseif classID == 15 and subclassID == 2 then
    return { key = "collectible", text = L.PET }, true
  elseif classID == 15 and subclassID == 5 then
    return { key = "collectible", text = L.MOUNT }, true
  elseif classID == 12 then
    return { key = "quest", text = L.QUEST_ITEM, questClass = true }, true
  elseif classID == 2 or classID == 4 then
    return { key = "gear", text = L.GEAR }, true
  end
  return nil, true
end

-- Returns an array of {key, priority, text, curated, rec} sorted by priority (highest first), plus a flag
-- telling whether the item is a quest-class item. Results are cached once the client answered.
function P:Resolve(itemId)
  local hit = cache[itemId]
  if hit then return hit.list, hit.questClass end
  local list, questClass = {}, false
  local recs = ns.Database:GetPurposes(itemId)
  if recs then
    for i = 1, #recs do
      local r = recs[i]
      local cat = ns.Settings.CATEGORY[r.k]
      if cat then list[#list + 1] = { key = r.k, priority = cat.priority, text = label(r), curated = true, rec = r } end
    end
  end
  local generic, answered = fromClass(itemId)
  if generic then
    if generic.questClass then questClass = true end
    local dup = false
    for i = 1, #list do if list[i].key == generic.key then dup = true end end
    -- A quest-class item with a reviewed purpose keeps that purpose; the class only adds the quest note.
    local addGeneric = not dup and (generic.key ~= "quest" or #list == 0)
    if addGeneric then
      local cat = ns.Settings.CATEGORY[generic.key]
      list[#list + 1] = { key = generic.key, priority = cat.priority, text = generic.text, curated = false }
    end
  end
  -- vendor: only poor-quality items with a known positive sell price
  local _, quality, sellPrice = ns.Compat.ItemInfo(itemId)
  if quality == 0 and type(sellPrice) == "number" and sellPrice > 0 and #list == 0 then
    list[#list + 1] = { key = "vendor", priority = ns.Settings.CATEGORY.vendor.priority, text = ns.L.VENDOR, curated = false }
  end
  table.sort(list, function(a, b)
    if a.priority ~= b.priority then return a.priority > b.priority end
    return a.key < b.key
  end)
  if answered then
    if size >= CACHE_CAP then cache, size = {}, 0 end
    size = size + 1
    cache[itemId] = { list = list, questClass = questClass }
  end
  return list, questClass
end

function P:Invalidate()
  cache, size = {}, 0
end
