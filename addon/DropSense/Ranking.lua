-- Ranking: filter by enabled categories, evidence and chance floor, then a stable lexicographic sort.
-- Usefulness comes first; a high drop chance never makes an item useful by itself.
local _, ns = ...
local L = ns.L

local Ranking = {}
ns.Ranking = Ranking

local RELIABILITY = { observed = 3, alternate = 2, reference = 1, classic = 0 }
local PRICE_BUDGET = 30      -- price lookups per selection
local LOW_SAMPLE_OPENED = 10
local LIMITED_SAMPLE_OPENED = 50
local CACHE_CAP = 128
local CACHE_TTL = 30
local cache, size = {}, 0

local function now() return (GetTime and GetTime()) or 0 end

function Ranking:Invalidate()
  cache, size = {}, 0
end

local function better(a, b)
  if a.priority ~= b.priority then return a.priority > b.priority end
  if a.reliability ~= b.reliability then return a.reliability > b.reliability end
  local ak, bk = a.chance ~= nil, b.chance ~= nil
  if ak ~= bk then return ak end
  if ak and a.chance ~= b.chance then return a.chance > b.chance end
  local ap, bp = a.price or -1, b.price or -1
  if ap ~= bp then return ap > bp end
  return a.itemId < b.itemId
end
Ranking.Compare = better

-- Returns { rows = {...}, eligible = n, omitted = n, expanded = bool } or nil when nothing qualifies.
function Ranking:Select(npcId, db, expanded)
  db = db or ns.db
  local candidates = ns.Database:GetCandidates(npcId)
  if not candidates then return nil end
  local key = npcId * 2 + (expanded and 1 or 0)
  local hit = cache[key]
  local t = now()
  if hit and hit.rev == ns.Settings.revision and t - hit.at < CACHE_TTL then return hit.result end

  local cats, floor = db.categories, (db.minChance or 0) / 100
  local wantMarket = cats.market and db.priceShow and db.priceProvider ~= "off"
  local priceBudget = PRICE_BUDGET
  local eligible = {}
  -- price lookups go to the most likely drops first, so the budget is spent where it matters
  local order = {}
  for i = 1, #candidates do order[i] = candidates[i] end
  table.sort(order, function(a, b)
    local ac, bc = a.chance or -1, b.chance or -1
    if ac ~= bc then return ac > bc end
    return a.itemId < b.itemId
  end)

  for i = 1, #order do
    local c = order[i]
    local lowSample = c.opened ~= nil and c.opened < LOW_SAMPLE_OPENED
    local limitedSample = c.opened ~= nil and c.opened < LIMITED_SAMPLE_OPENED
    local oneOff = lowSample and c.drops == 1
    if db.sources[c.layer] ~= false and (not oneOff or db.showSmallSampleLoot) then
      local purposes, questClass = ns.Purposes:Resolve(c.itemId)
      local primary, secondary
      local wish = db.wishlist[c.itemId] and cats.wishlist
      if wish then primary = { key = "wishlist", priority = 1000, text = L.WISHLIST } end
      for j = 1, #purposes do
        local p = purposes[j]
        if cats[p.key] then
          if not primary then primary = p elseif not secondary and p.text ~= primary.text then secondary = p end
        end
      end
      local price
      local wantValue = db.priceShow and db.priceProvider ~= "off" and (expanded or db.showValueCompact)
      if (wantMarket or wantValue) and priceBudget > 0 and (primary or wantMarket) then
        priceBudget = priceBudget - 1
        local pr = ns.Prices:Get(c.itemId)
        if pr and pr.tradability ~= "bound" then price = pr end
      end
      if wantMarket and price and price.unitCopper >= db.priceThreshold then
        local m = { key = "market", priority = ns.Settings.CATEGORY.market.priority, text = L.MARKET_FMT:format(ns.Prices.Format(price.unitCopper)) }
        if not primary then primary = m elseif not secondary then secondary = m end
      end
      local vendorPrice
      if db.showVendorValue then
        local _, _, sell = ns.Compat.ItemInfo(c.itemId)
        if type(sell) == "number" and not ns.Compat.IsSecret(sell)
            and sell > 0 and sell < 1e12 and sell % 1 == 0 and sell >= db.vendorThreshold then
          vendorPrice = sell
          if not primary then
            primary = { key = "vendor", priority = ns.Settings.CATEGORY.vendor.priority, text = L.VENDOR }
          end
        end
      end
      if primary then
        local cat = ns.Settings.CATEGORY[primary.key]
        local bypass = cat and cat.bypassFloor
        local passFloor
        if c.chance == nil then
          passFloor = bypass or primary.priority >= 75
        else
          -- Classic estimates always respect the floor; Forever observations may show below it when expanded
          passFloor = bypass or (expanded and c.layer ~= "classic") or c.chance >= floor
        end
        if passFloor then
          eligible[#eligible + 1] = {
            itemId = c.itemId, chance = c.chance, tiny = c.tiny, opened = c.opened, layer = c.layer, source = c.source,
            reliability = RELIABILITY[c.layer] or 0, priority = primary.priority, primary = primary, secondary = secondary,
            price = price and price.unitCopper or nil, priceProvider = price and price.provider or nil,
            priceStale = price and price.stale or false,
            vendorPrice = vendorPrice,
            questClass = questClass, wish = wish and true or false, classic = c.layer == "classic",
            sampleLabel = lowSample and L.SAMPLE_LOW or limitedSample and L.SAMPLE_LIMITED or nil,
            drops = c.drops,
          }
        end
      end
    end
  end
  if #eligible == 0 then
    self:Store(key, t, false)
    return nil
  end
  table.sort(eligible, better)
  local limit = expanded and db.detailLimit or db.compactLimit
  local rows = {}
  local stale = false
  for i = 1, math.min(limit, #eligible) do
    rows[i] = eligible[i]
    if rows[i].priceStale then stale = true end
  end
  local result = { rows = rows, eligible = #eligible, omitted = #eligible - #rows, expanded = expanded and true or false,
                   truncatedPrices = priceBudget <= 0, stalePrices = stale }
  self:Store(key, t, result)
  return result
end

function Ranking:Store(key, t, result)
  if size >= CACHE_CAP then cache, size = {}, 0 end
  if not cache[key] then size = size + 1 end
  cache[key] = { rev = ns.Settings.revision, at = t, result = result or nil }
end
