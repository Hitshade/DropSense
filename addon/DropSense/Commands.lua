-- Slash commands: /dropsense and /dsense.
local _, ns = ...
local L = ns.L

local Commands = {}
ns.Commands = Commands

local function itemLabel(itemId)
  local name = ns.Compat.ItemInfo(itemId)
  return name and ("%s (%d)"):format(name, itemId) or L.ITEM_FALLBACK:format(itemId)
end

local function sources()
  local m = ns.Database:GetManifest()
  local c = m.counts or {}
  local installed = ns.Database:GetInstalledVersion()
  ns.Print(installed and L.DATASET_PROVIDER:format(installed) or L.DATASET_BUNDLED)
  ns.Print(L.DATASET_LINE:format(m.dataVersion or "?"))
  ns.Print(L.DATASET_COUNTS:format(c.allNpcs or 0, (c.observedPairs or 0) + (c.alternatePairs or 0),
    c.purposeItems or 0))
  local dt = m.sources and m.sources.DT
  if dt then ns.Print(L.DATASET_DT:format(dt.dataAsOf or "?")) end
  ns.Print(L.CREDIT_DT)
  ns.Print(L.CREDIT_EGL)
  ns.Print(L.LIMITATIONS)
end

function Commands.Handle(msg)
  msg = type(msg) == "string" and msg or ""
  local cmd, rest = msg:match("^%s*(%S*)%s*(.-)%s*$")
  cmd = (cmd or ""):lower()
  if cmd == "" or cmd == "options" or cmd == "config" then
    ns.Options:Toggle()
  elseif cmd == "help" then
    for _, line in ipairs(L.CMD_HELP) do ns.Print(line) end
  elseif cmd == "track" or cmd == "untrack" then
    local id = ns.Compat.ParseItemRef(rest)
    if not id then ns.Print(L.MSG_BAD_ITEM) return end
    if cmd == "track" then
      local ok, why = ns.Settings:Track(id)
      if ok then ns.Print(L.MSG_TRACKED:format(itemLabel(id)))
      elseif why == "full" then ns.Print(L.MSG_WISH_FULL:format(ns.Settings.WISHLIST_CAP)) end
    else
      if ns.Settings:Untrack(id) then ns.Print(L.MSG_UNTRACKED:format(itemLabel(id)))
      else ns.Print(L.MSG_NOT_TRACKED:format(itemLabel(id))) end
    end
    ns.Options:Refresh()
  elseif cmd == "list" then
    local ids = {}
    for id in pairs(ns.db.wishlist) do ids[#ids + 1] = id end
    table.sort(ids)
    if #ids == 0 then ns.Print(L.MSG_WISH_EMPTY) return end
    for _, id in ipairs(ids) do ns.Print(itemLabel(id)) end
  elseif cmd == "sources" then
    sources()
  elseif cmd == "record" then
    ns.Recorder:Command(rest)
  elseif cmd == "minimap" then
    ns.Minimap:SetShown(ns.db.minimap.hide)
  elseif cmd == "reset" then
    if rest:lower() == "confirm" then
      ns.Settings:Reset()
      ns.Options:Refresh()
      ns.Print(L.MSG_RESET_DONE)
    else
      ns.Print(L.MSG_RESET_ASK)
    end
  elseif cmd == "debug" then
    if rest:lower() == "show" then
      ns.Print(("tooltip hook: %s"):format(ns.Tooltip.mode or "none"))
      for _, line in ipairs(ns.DebugLines()) do ns.Print(line) end
    else
      ns.db.debug = not ns.db.debug
      ns.Print(L.MSG_DEBUG:format(ns.db.debug and "on" or "off"))
    end
  else
    for _, line in ipairs(L.CMD_HELP) do ns.Print(line) end
  end
end

function Commands:Init()
  local key = ns.Brand.slashKey
  for i, s in ipairs(ns.Brand.slash) do _G["SLASH_" .. key .. i] = s end
  SlashCmdList[key] = Commands.Handle
end
