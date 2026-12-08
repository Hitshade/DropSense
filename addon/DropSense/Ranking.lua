-- Ranking: filter by enabled categories and sources, then a stable lexicographic sort.
-- Usefulness comes first; a high drop chance never makes an item useful by itself.
local _, ns = ...
local L = ns.L

local Ranking = {}
ns.Ranking = Ranking

local RELIABILITY = { observed = 3, alternate = 2, reference = 1 }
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

local function higherPrice(a, b)
  local ap, bp = a.price or 0, b.price or 0
  if ap ~= bp then return ap > bp end
  return better(a, b)
end

-- Returns { rows = {...}, eligible = n, omitted = n, expanded = bool } or nil when nothing qualifies.
function Ranking:Select(npcId, db, expanded)
  db = db or ns.db
  local candidates = ns.Database:GetCandidates(npcId)
  if not candidates then return nil end
  local key = npcId * 2 + (expanded and 1 or 0)
  local hit = cache[key]
  local t = now()
  if hit and hit.rev == ns.Settings.revision and t - hit.at < CACHE_TTL then return hit.result end

  local cats = db.categories
  local pricesEnabled = db.priceShow and db.priceProvider ~= "off"
  local wantMarket = cats.market and pricesEnabled
  local priceSort = false
  if db.sortByAuctionPrice and pricesEnabled then
    for _, provider in ipairs(ns.Prices:Available()) do
      if db.priceProvider == "auto" or db.priceProvider == provider then priceSort = true; break end
    end
  end
  local wantValue = pricesEnabled and (priceSort or expanded or db.showValueCompact)
  local priceBudget = PRICE_BUDGET
  local eligible = {}
  -- Default ranking spends its price lookup budget on the most likely drops.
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
    if db.sources[c.layer] ~= false then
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
      if (wantMarket or wantValue) and (priceSort or priceBudget > 0) and (primary or wantMarket or (priceSort and db.showVendorValue)) then
        if not priceSort then priceBudget = priceBudget - 1 end
        local pr = ns.Prices:Get(c.itemId)
        if pr and pr.tradability ~= "bound" then price = pr end
      end
      if wantMarket and price and price.unitCopper >= db.priceThreshold then
        local m = { key = "market", priority = ns.Settings.CATEGORY.market.priority, text = L.MARKET_FMT:format(ns.Prices.Coins(price.unitCopper, expanded)) }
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
        eligible[#eligible + 1] = {
          itemId = c.itemId, chance = c.chance, tiny = c.tiny, opened = c.opened, layer = c.layer, source = c.source,
          reliability = RELIABILITY[c.layer] or 0, priority = primary.priority, primary = primary, secondary = secondary,
          price = price and price.unitCopper or nil, priceProvider = price and price.provider or nil,
          priceStale = price and price.stale or false,
          vendorPrice = vendorPrice,
          questClass = questClass, wish = wish and true or false,
          sampleLabel = lowSample and L.SAMPLE_LOW or limitedSample and L.SAMPLE_LIMITED or nil,
          drops = c.drops,
        }
      end
    end
  end
  if #eligible == 0 then
    self:Store(key, t, false)
    return nil
  end
  table.sort(eligible, priceSort and higherPrice or better)
  local limit = expanded and db.detailLimit or db.compactLimit
  local rows = {}
  local stale = false
  for i = 1, math.min(limit, #eligible) do
    rows[i] = eligible[i]
    if rows[i].priceStale then stale = true end
  end
  local result = { rows = rows, eligible = #eligible, omitted = #eligible - #rows, expanded = expanded and true or false,
                   priceSorted = priceSort and eligible[1].price ~= nil, truncatedPrices = priceBudget <= 0, stalePrices = stale }
  self:Store(key, t, result)
  return result
end

function Ranking:Store(key, t, result)
  if size >= CACHE_CAP then cache, size = {}, 0 end
  if not cache[key] then size = size + 1 end
  cache[key] = { rev = ns.Settings.revision, at = t, result = result or nil }
end
