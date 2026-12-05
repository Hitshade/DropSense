-- Optional auction price estimates from Auctionator (API v1) or TradeSkillMaster, read only, never scanning.
-- Missing, zero, negative or invalid values are unknown. Vendor prices are never presented as auction prices.
local _, ns = ...

local Prices = {}
ns.Prices = Prices

local TTL = 60
Prices.STALE_DAYS = 3     -- Auctionator prices older than this many days get a gentle "scan the AH" reminder
local CACHE_CAP = 1024
local cache, size = {}, 0
local waiting, waitingCount = {}, 0   -- items whose bind type we asked the client for

local function now() return (GetTime and GetTime()) or 0 end

local function valid(v)
  return type(v) == "number" and v == v and v > 0 and v < 1e12 and not ns.Compat.IsSecret(v)
end

local function auctionator(itemId)
  local api = type(Auctionator) == "table" and type(Auctionator.API) == "table" and Auctionator.API.v1
  if type(api) ~= "table" or type(api.GetAuctionPriceByItemID) ~= "function" then return nil end
  local ok, v = pcall(api.GetAuctionPriceByItemID, ns.Brand.priceCaller, itemId)
  if not (ok and valid(v)) then return nil end
  -- Auctionator reports how many days ago it last saw the item on the AH, or nil past 21 days.
  local stale = false
  if type(api.GetAuctionAgeByItemID) == "function" then
    local okAge, days = pcall(api.GetAuctionAgeByItemID, ns.Brand.priceCaller, itemId)
    if okAge then
      if days == nil then stale = true
      elseif type(days) == "number" and not ns.Compat.IsSecret(days) then stale = days >= Prices.STALE_DAYS end
    end
  end
  return math.floor(v), stale
end

local function tsm(itemId)
  if type(TSM_API) ~= "table" or type(TSM_API.GetCustomPriceValue) ~= "function" then return nil end
  local itemString = "i:" .. itemId
  if type(TSM_API.ToItemString) == "function" then
    local ok, s = pcall(TSM_API.ToItemString, itemString)
    if ok and type(s) == "string" then itemString = s end
  end
  local ok, v = pcall(TSM_API.GetCustomPriceValue, "DBMarket", itemString)
  if ok and valid(v) then return math.floor(v) end
end

local PROVIDERS = {
  auctionator = { fn = auctionator, name = "Auctionator" },
  tsm = { fn = tsm, name = "TSM" },
}

function Prices:Available()
  local out = {}
  local api = type(Auctionator) == "table" and type(Auctionator.API) == "table" and Auctionator.API.v1
  if type(TSM_API) == "table" and type(TSM_API.GetCustomPriceValue) == "function" then out[#out + 1] = "tsm" end
  if type(api) == "table" and type(api.GetAuctionPriceByItemID) == "function" then out[#out + 1] = "auctionator" end
  return out
end

local function order()
  local mode = ns.db.priceProvider
  if not ns.db.priceShow or mode == "off" then return nil end
  if mode == "auto" then return { "tsm", "auctionator" } end -- TSM first: its market value refreshes more often
  return { mode }
end

-- Returns {unitCopper, provider, age, tradability} or nil.
function Prices:Get(itemId)
  local providers = order()
  if not providers or type(itemId) ~= "number" then return nil end
  local t = now()
  local hit = cache[itemId]
  if hit and t - hit.at < TTL then
    if not hit.value then return nil end
    return { unitCopper = hit.value, provider = hit.provider, age = t - hit.at, tradability = hit.trade, stale = hit.stale }
  end
  -- Tradability first: until the client has the item's bind type we cannot tell bound from tradable, so no
  -- value is shown (fail closed). The item is requested; ItemArrived clears the caches when it loads.
  local name, _, _, bindType = ns.Compat.ItemInfo(itemId)
  local trade = "unknown"
  if name then
    if bindType == 1 or bindType == 4 then trade = "bound" elseif bindType == 0 or bindType == 2 or bindType == 3 then trade = "tradable" end
  end
  if trade == "unknown" then
    if not waiting[itemId] and waitingCount < CACHE_CAP then
      waiting[itemId] = true
      waitingCount = waitingCount + 1
    end
    ns.Compat.RequestItem(itemId)
    return nil
  end
  local value, provider, stale
  for _, key in ipairs(providers) do
    local p = PROVIDERS[key]
    if p then value, stale = p.fn(itemId) end
    if value then provider = p.name break end
  end
  stale = (value and stale) and true or false
  if size >= CACHE_CAP then cache, size = {}, 0 end
  if not cache[itemId] then size = size + 1 end
  cache[itemId] = { at = t, value = value, provider = provider, trade = trade, stale = stale }
  if not value then return nil end
  return { unitCopper = value, provider = provider, age = 0, tradability = trade, stale = stale }
end

function Prices:Invalidate()
  cache, size = {}, 0
end

-- Release the wait slot on either outcome. Only a successful load can change the ranking.
function Prices:ItemArrived(itemId, success)
  if not waiting[itemId] then return end
  waiting[itemId] = nil
  waitingCount = math.max(0, waitingCount - 1)
  if success ~= false and ns.Ranking then ns.Ranking:Invalidate() end
end

function Prices.Format(copper)
  if type(copper) ~= "number" or copper < 0 then return "?" end
  local g = math.floor(copper / 10000)
  local s = math.floor((copper % 10000) / 100)
  local c = copper % 100
  if g > 0 then return s > 0 and ("%dg %ds"):format(g, s) or ("%dg"):format(g) end
  if s > 0 then return c > 0 and ("%ds %dc"):format(s, c) or ("%ds"):format(s) end
  return ("%dc"):format(c)
end

-- Short value for the compact tooltip: rounded (no copper above 1g, no silver above 100g) and coloured the usual
-- WoW way, gold amounts in gold, silver in silver, copper in copper.
local GOLD, SILVER, COPPER = "|cffffd100", "|cffc7c7cf", "|cffeda55f"
function Prices.Coins(copper, exact)
  if type(copper) ~= "number" or copper <= 0 then return "" end
  if exact then -- keep every coin
  elseif copper >= 1000000 then copper = math.floor(copper / 10000 + 0.5) * 10000
  elseif copper >= 10000 then copper = math.floor(copper / 100 + 0.5) * 100 end
  local g = math.floor(copper / 10000)
  local s = math.floor((copper % 10000) / 100)
  local c = copper % 100
  local out = {}
  if g > 0 then out[#out + 1] = GOLD .. g .. "g|r" end
  if s > 0 then out[#out + 1] = SILVER .. s .. "s|r" end
  if c > 0 then out[#out + 1] = COPPER .. c .. "c|r" end
  return table.concat(out, " ")
end

-- Once per session, a chat note when old Auctionator prices were shown.
local remindedThisSession = false
function Prices:RemindStale()
  if remindedThisSession or not ns.db.staleReminder then return end
  remindedThisSession = true
  if ns.Print then ns.Print(ns.L.STALE_CHAT:format(Prices.STALE_DAYS)) end
end
