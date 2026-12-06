-- Experimental solo loot-window census. Its denominator is verified opened corpses.
local _, ns = ...
local L = ns.L
local Recorder = { pilotEnabled = false }
ns.Recorder = Recorder

local MAX_MOBS, MAX_ITEMS, MAX_SEEN = 200, 128, 10000
local MAX_COUNT = 1000000
local seen, seenCount = {}, 0
local issues = "https://github.com/Hitshade/DropSense/issues/new"

local function integer(v, max)
  return type(v) == "number" and not ns.Compat.IsSecret(v) and v >= 1 and v <= max and v % 1 == 0
end

local function sortedKeys(t)
  local ids = {}
  for id in pairs(t) do ids[#ids + 1] = id end
  table.sort(ids)
  return ids
end

function Recorder.Sanitize(saved)
  local clean = { mobs = {} }
  if type(saved) ~= "table" or not integer(saved.build, 2147483647) or type(saved.mobs) ~= "table" then
    return clean
  end
  clean.build = saved.build
  local mobs = 0
  for id, row in pairs(saved.mobs) do
    if mobs >= MAX_MOBS then break end
    if integer(id, 2147483647) and type(row) == "table" and integer(row.opened, MAX_COUNT)
        and type(row.items) == "table" then
      local items, n = {}, 0
      for item, count in pairs(row.items) do
        if n >= MAX_ITEMS then break end
        if integer(item, 2147483647) and integer(count, row.opened) then
          items[item], n = count, n + 1
        end
      end
      clean.mobs[id] = { opened = row.opened, items = items }
      mobs = mobs + 1
    end
  end
  return clean
end

local function read(fn, ...)
  if type(fn) ~= "function" then return end
  local ok, a, b, c = pcall(fn, ...)
  if not ok or ns.Compat.IsSecret(a) or ns.Compat.IsSecret(b) or ns.Compat.IsSecret(c) then return end
  return a, b, c
end

local function getBuild()
  local _, build = read(GetBuildInfo)
  local id = tonumber(build)
  if integer(id, 2147483647) then return id end
end

local function deadCreature(guid)
  for _, unit in ipairs({ "softinteract", "mouseover", "target" }) do
    if read(UnitGUID, unit) == guid and read(UnitIsDead, unit) == true then return true end
  end
end

function Recorder:Capture(fromItem)
  if not self.pilotEnabled or not ns.db.recordLoot then return end
  self.lastWindow = "context"
  if ns.Compat.IsSecret(fromItem) or fromItem
      or read(IsInGroup) ~= false or read(IsInInstance) ~= false then return end
  self.lastWindow = "limit"
  if seenCount >= MAX_SEEN then return end
  self.lastWindow = "build"
  local build = getBuild()
  local data = ns.db.personalLoot
  if not build or (data.build and data.build ~= build) then return end
  self.lastWindow = "slots"
  local slots = read(GetNumLootItems)
  if not integer(slots, MAX_ITEMS) then return end
  local kinds = Enum and Enum.LootSlotType
  local itemKind = kinds and kinds.Item or LOOT_SLOT_ITEM or 1
  local moneyKind = kinds and kinds.Money or LOOT_SLOT_MONEY or 2

  local guid, itemIds = nil, {}
  for slot = 1, slots do
    self.lastWindow = "source"
    -- This census counts presence once per corpse. A missing stack size is immaterial.
    local source, _, extra = read(GetLootSourceInfo, slot)
    if type(source) ~= "string" or extra ~= nil
        or (guid and guid ~= source) then return end
    guid = source
    self.lastWindow = "item"
    local kind = read(GetLootSlotType, slot)
    if kind ~= nil and kind == itemKind then
      local item = ns.Compat.ParseItemRef(read(GetLootSlotLink, slot))
      if not item then return end
      itemIds[item] = true
    elseif kind == nil or kind ~= moneyKind then
      return
    end
  end
  self.lastWindow = "corpse"
  local npc = ns.Compat.NpcIdFromGUID(guid)
  if not npc or not deadCreature(guid) then return end
  self.lastWindow = "duplicate"
  if seen[guid] then return end
  self.lastWindow = "limit"
  local row = data.mobs[npc]
  if not row and #sortedKeys(data.mobs) >= MAX_MOBS then return end
  if row and row.opened >= MAX_COUNT then return end
  local items = row and row.items or {}
  local count = #sortedKeys(items)
  for item in pairs(itemIds) do
    if not items[item] then count = count + 1 end
  end
  if count > MAX_ITEMS then return end

  data.build = build
  seen[guid], seenCount = true, seenCount + 1
  row = row or { opened = 0, items = items }
  data.mobs[npc] = row
  row.opened = row.opened + 1
  for item in pairs(itemIds) do items[item] = (items[item] or 0) + 1 end
  self.lastWindow = "accepted"
end

function Recorder:GetSample(npc, item)
  if not self.pilotEnabled then return end
  local data = ns.db.personalLoot
  local row = data.mobs[npc]
  if row and row.items[item] and data.build == getBuild() then return row.items[item], row.opened end
end

-- Export one NPC's cumulative snapshot so the player can replace an earlier issue snapshot.
function Recorder:Export(npc)
  local data = ns.db.personalLoot
  local row = npc and data.mobs[npc]
  if not row then return end
  local items = {}
  for _, id in ipairs(sortedKeys(row.items)) do
    items[#items + 1] = ('"%d":%d'):format(id, row.items[id])
  end
  return ('{"schema":1,"method":"solo_opened_corpse","build":%d,"npc":%d,"opened":%d,"items":{%s}}')
    :format(data.build, npc, row.opened, table.concat(items, ","))
end

function Recorder:ShowExport(npc)
  local export = self:Export(npc)
  if not export then ns.Print(L.RECORD_NO_EXPORT); return end
  if not self.frame then
    local T = ns.Theme
    T.InitFonts()
    local f = CreateFrame("Frame", "DropSenseLootExportFrame", UIParent)
    f:SetSize(550, 172)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(true)
    if UISpecialFrames then table.insert(UISpecialFrames, "DropSenseLootExportFrame") end
    f.box = T.Box(f, 8)
    f.box:SetFill(T.window)
    local title = T.Text(f, "Section", L.RECORD_EXPORT_TITLE)
    title:SetPoint("TOPLEFT", 18, -16)
    local help = T.Text(f, "Small", L.RECORD_SUBMIT)
    help:SetPoint("TOPLEFT", 18, -44)
    help:SetWidth(514)
    help:SetWordWrap(true)
    f.export = T.EditField(f, 514, 24)
    f.export:SetPoint("TOPLEFT", 18, -82)
    f.url = T.EditField(f, 514, 24)
    f.url:SetPoint("TOPLEFT", 18, -116)
    local close = T.CloseButton(f)
    close:SetPoint("TOPRIGHT", -10, -10)
    close:SetScript("OnClick", function() f:Hide() end)
    self.frame = f
  end
  self.frame.export:SetText(export)
  self.frame.url:SetText(issues)
  self.frame:Show()
  self.frame.export:SetFocus()
  self.frame.export:HighlightText()
end

function Recorder:Command(rest)
  if not self.pilotEnabled then ns.Print(L.RECORD_PILOT_PAUSED); return end
  local mode, arg = rest:lower():match("^(%S+)%s*(.-)$")
  if mode == "on" then
    local build = getBuild()
    local prior = ns.db.personalLoot.build
    if not build then ns.Print(L.RECORD_UNAVAILABLE); return end
    if prior and prior ~= build then ns.Print(L.RECORD_BUILD_CHANGED); return end
    ns.Settings:Set("recordLoot", true)
    ns.Print(L.RECORD_ON)
  elseif mode == "off" then
    ns.Settings:Set("recordLoot", false)
    ns.Print(L.RECORD_OFF)
  elseif mode == "export" then
    local npc
    if arg == "" then npc = ns.Compat.NpcIdFromGUID(read(UnitGUID, "target"))
    elseif arg:match("^%d+$") and integer(tonumber(arg), 2147483647) then npc = tonumber(arg) end
    self:ShowExport(npc)
  elseif mode == "clear" and arg == "confirm" then
    ns.db.personalLoot = { mobs = {} }
    ns.Settings:Set("recordLoot", false)
    ns.Print(L.RECORD_CLEARED)
  else
    ns.Print(L.RECORD_STATUS:format(ns.db.recordLoot and L.RECORD_ENABLED or L.RECORD_DISABLED,
      #sortedKeys(ns.db.personalLoot.mobs)))
    if self.lastWindow then ns.Print(L.RECORD_LAST_WINDOW:format(L.RECORD_WINDOW_RESULT[self.lastWindow])) end
    ns.Print(L.RECORD_HELP)
  end
end

function Recorder:Init()
  if not self.pilotEnabled then return end
  ns.On("LOOT_OPENED", function(_, fromItem) self:Capture(fromItem) end)
end
