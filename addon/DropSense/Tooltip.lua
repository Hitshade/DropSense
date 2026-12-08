-- Unit tooltip block. One post-call hook on GameTooltip, at most one DropSense block per tooltip build,
-- no Show() inside the hook, no recursive SetUnit, and late item names only patch the same tooltip build.
local _, ns = ...
local L = ns.L

local Tooltip = {}
ns.Tooltip = Tooltip

local state = setmetatable({}, { __mode = "k" })   -- tooltip -> { token, guid, done }
local token = 0
local building = false
local pending, pendingCount = {}, 0                 -- itemId -> { {tooltip, token, line, placeholder}, ... }
local PENDING_CAP = 64

local GRAY = { 0.62, 0.64, 0.68 }
local MUTED = { 0.78, 0.80, 0.84 }
local GOLD = { 0.91, 0.71, 0.36 }
local STALE = { 0.85, 0.62, 0.38 }

local function pct(p, tiny)
  if p == nil then return L.CHANCE_UNKNOWN end
  if tiny then return L.CHANCE_TINY end
  local v = p * 100
  if v >= 10 then return ("%d%%"):format(math.floor(v + 0.5)) end
  if v >= 1 then return ("%.1f%%"):format(v) end
  return ("%.2f%%"):format(v)
end
Tooltip.FormatChance = pct

local function itemText(itemId)
  local name, quality = ns.Compat.ItemInfo(itemId)
  local icon = ns.db.showItemIcons and ns.Compat.ItemIcon(itemId)
  local prefix = icon and ("|T%s:12:12|t "):format(icon) or ""
  if name then
    local r, g, b = ns.Compat.QualityColor(quality)
    return prefix .. name, r, g, b, false
  end
  return prefix .. L.ITEM_FALLBACK:format(itemId), 1, 1, 1, true
end

local function lineFont(tooltip, side, index)
  local name = tooltip.GetName and tooltip:GetName()
  return name and _G[name .. "Text" .. side .. index]
end

local function remember(tooltip, itemId, line, placeholder)
  if pendingCount >= PENDING_CAP then return end
  local list = pending[itemId]
  if not list then list = {}; pending[itemId] = list end
  list[#list + 1] = { tooltip = tooltip, token = state[tooltip] and state[tooltip].token, line = line, text = placeholder }
  pendingCount = pendingCount + 1
  ns.Compat.RequestItem(itemId)
end

local function addRows(tooltip, result, npcId)
  local db = ns.db
  local expanded = result.expanded
  local usedEGL = false
  tooltip:AddLine((expanded and "%s - %s" or "%s - %s"):format(ns.Brand.name, expanded and L.HEADER_DETAILS or L.HEADER_COMPACT), GOLD[1], GOLD[2], GOLD[3])
  for i = 1, #result.rows do
    local row = result.rows[i]
    local name, r, g, b, placeholder = itemText(row.itemId)
    local purpose = row.primary.text
    if row.layer == "alternate" then usedEGL = true end
    if not expanded then
      local vendorText = row.vendorPrice and L.VENDOR_PRICE_LINE:format(ns.Prices.Coins(row.vendorPrice, true))
      if row.primary.key == "vendor" and vendorText then purpose = vendorText end
      local right = ns.Settings.Tint(row.primary.key, purpose)
      if db.showChanceCompact or (result.priceSorted and row.price) then
        local chance = pct(row.chance, row.tiny)
        if row.sampleLabel and row.chance ~= nil and not row.tiny then chance = "~" .. chance end
        right = right .. "  " .. chance
      end
      if db.showSampleWarningsCompact and row.sampleLabel then
        right = right .. "  |cffd9a461[" .. row.sampleLabel .. "]|r"
      end
      if db.priceShow and (db.showValueCompact or result.priceSorted) and row.price and row.primary.key ~= "market" then
        right = right .. "  " .. ns.Prices.Coins(row.price)
      end
      if vendorText and row.primary.key ~= "vendor" then right = right .. "  " .. vendorText end
      tooltip:AddDoubleLine(name, right, r, g, b, MUTED[1], MUTED[2], MUTED[3])
      if placeholder then remember(tooltip, row.itemId, tooltip:NumLines(), name) end
    else
      local text = ns.Settings.Tint(row.primary.key, purpose)
      if row.secondary then text = text .. ", " .. ns.Settings.Tint(row.secondary.key, row.secondary.text) end
      tooltip:AddDoubleLine(name, text, r, g, b, MUTED[1], MUTED[2], MUTED[3])
      if placeholder then remember(tooltip, row.itemId, tooltip:NumLines(), name) end
      local ev
      if row.chance == nil then
        ev = L.CHANCE_UNKNOWN
      elseif row.layer == "alternate" then
        ev = L.CHANCE_ALTERNATE:format(pct(row.chance, row.tiny), row.opened)
      elseif row.source == "DT_INSTALLED" then
        ev = L.CHANCE_INSTALLED:format(pct(row.chance, row.tiny), row.opened)
      else
        ev = L.CHANCE_OBSERVED:format(pct(row.chance, row.tiny), row.opened)
      end
      if row.sampleLabel then
        ev = ev .. ", " .. row.sampleLabel
        if row.drops then ev = ev .. ", " .. L.SAMPLE_HITS:format(row.drops, row.opened) end
      end
      tooltip:AddLine("   " .. ev, GRAY[1], GRAY[2], GRAY[3])
      local hits, opened = ns.Recorder:GetSample(npcId, row.itemId)
      if hits then tooltip:AddLine("   " .. L.RECORD_SAMPLE:format(hits, opened), GRAY[1], GRAY[2], GRAY[3]) end
      local rec = row.primary.rec
      if rec and rec.n then tooltip:AddLine("   " .. L.QUANTITY_FMT:format(rec.n), GRAY[1], GRAY[2], GRAY[3]) end
      if row.questClass then tooltip:AddLine("   " .. L.QUEST_CONDITIONAL, GRAY[1], GRAY[2], GRAY[3]) end
      if row.price then
        local line = L.PRICE_LINE:format(ns.Prices.Coins(row.price, true), row.priceProvider or "?")
        if row.priceStale then line = line .. L.PRICE_OLD end
        tooltip:AddLine("   " .. line, GRAY[1], GRAY[2], GRAY[3])
      end
      if row.vendorPrice then
        tooltip:AddLine("   " .. L.VENDOR_PRICE_LINE:format(ns.Prices.Coins(row.vendorPrice, true)), GRAY[1], GRAY[2], GRAY[3])
      end
    end
  end
  local stale = result.stalePrices and db.priceShow and (expanded or db.showValueCompact or result.priceSorted)
  if stale and db.staleReminder then
    tooltip:AddLine(L.HINT_STALE, STALE[1], STALE[2], STALE[3])
    ns.Prices:RemindStale()
  end
  if not expanded then
    if db.shiftExpand and db.showHint then
      if result.omitted > 0 then
        tooltip:AddLine(L.HINT_MORE:format(result.omitted), GRAY[1], GRAY[2], GRAY[3])
      else
        tooltip:AddLine(L.HINT_SHIFT, GRAY[1], GRAY[2], GRAY[3])
      end
    end
  else
    if result.omitted > 0 then
      tooltip:AddLine(L.MORE_NOT_SHOWN:format(result.omitted, db.detailLimit), GRAY[1], GRAY[2], GRAY[3])
    end
    local credit = usedEGL and L.SOURCES_SHORT_EGL or L.SOURCES_SHORT
    tooltip:AddLine(credit, GRAY[1], GRAY[2], GRAY[3])
  end
end

function Tooltip.OnUnit(tooltip, data)
  if building then return end
  local db = ns.db
  if not db or not db.enabled or tooltip ~= GameTooltip then return end
  local npcId, why, _, guid = ns.Compat.GetTooltipNPC(tooltip, data)
  if not npcId then
    ns.Debug("skip: %s", why or "?")
    return
  end
  if why == "dead" and not db.showDead then return end
  local st = state[tooltip]
  if st and st.done and st.guid == guid and st.lines and tooltip:NumLines() >= st.lines then
    return -- same build already has our block (repeated callback)
  end
  local expanded = db.shiftExpand and ns.Compat.ShiftDown() or false
  local result = ns.Ranking:Select(npcId, db, expanded)
  if not result or #result.rows == 0 then return end
  building = true
  token = token + 1
  state[tooltip] = { token = token, guid = guid, done = true }
  local ok, err = pcall(addRows, tooltip, result, npcId)
  building = false
  state[tooltip].lines = tooltip:NumLines()
  if not ok then ns.Debug("tooltip error: %s", tostring(err)) end
end

local function cleared(tooltip)
  state[tooltip] = nil
end

-- A late item name only replaces our own placeholder text on the same, still-visible tooltip build.
local function itemArrived(itemId)
  local list = pending[itemId]
  if not list then return end
  pending[itemId] = nil
  pendingCount = math.max(0, pendingCount - #list)
  local name, r, g, b, placeholder = itemText(itemId)
  if placeholder then return end
  local resize
  for _, p in ipairs(list) do
    local st = state[p.tooltip]
    if st and st.token == p.token and p.tooltip:IsShown() then
      local fs = lineFont(p.tooltip, "Left", p.line)
      if fs and fs:GetText() == p.text then
        fs:SetText(name)
        fs:SetTextColor(r, g, b)
        resize = p.tooltip
      end
    end
  end
  if resize then resize:Show() end -- outside any hook: lets the tooltip resize to the longer name
end
Tooltip.ItemArrived = itemArrived

local function modifierChanged(key)
  local db = ns.db
  if not (db and db.enabled and db.shiftExpand and db.liveShift) then return end
  if key ~= "LSHIFT" and key ~= "RSHIFT" then return end
  local tip = GameTooltip
  local st = state[tip]
  if not (st and st.done and tip:IsShown()) then return end
  if type(tip.RefreshData) == "function" then
    -- documented tooltip-data refresh: the client rebuilds the tooltip and calls our post-call again
    state[tip] = nil
    pcall(tip.RefreshData, tip)
  end
end
Tooltip.ModifierChanged = modifierChanged

function Tooltip:Init()
  if self.mode then return end
  if TooltipDataProcessor and type(TooltipDataProcessor.AddTooltipPostCall) == "function"
      and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Unit then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, Tooltip.OnUnit)
    self.mode = "processor"
  elseif GameTooltip and GameTooltip.HasScript and GameTooltip:HasScript("OnTooltipSetUnit") then
    GameTooltip:HookScript("OnTooltipSetUnit", function(tip) Tooltip.OnUnit(tip, nil) end)
    self.mode = "legacy"
  else
    self.mode = "none"
    return
  end
  if GameTooltip.HasScript and GameTooltip:HasScript("OnTooltipCleared") then GameTooltip:HookScript("OnTooltipCleared", cleared) end
  GameTooltip:HookScript("OnHide", cleared)
  ns.On("GET_ITEM_INFO_RECEIVED", function(itemId, success)
    if type(itemId) ~= "number" then return end
    if ns.Prices then ns.Prices:ItemArrived(itemId, success) end
    if success == false then
      -- a definitive failure still frees its queue slots, so failed loads cannot exhaust the cap
      local list = pending[itemId]
      if list then
        pending[itemId] = nil
        pendingCount = math.max(0, pendingCount - #list)
      end
      return
    end
    itemArrived(itemId)
  end)
  ns.On("MODIFIER_STATE_CHANGED", modifierChanged)
end
