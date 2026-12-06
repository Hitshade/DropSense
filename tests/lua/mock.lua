-- Minimal mocked WoW API for DropSense unit tests. Mock tests are not live-client tests.
local M = {}

local function noop() end

-- generic widget: unknown methods are no-ops returning nil
local Widget = {}
Widget.__index = function(t, k)
  local v = rawget(Widget, k)
  if v ~= nil then return v end
  return noop
end

function Widget:SetScript(event, fn) self.scripts[event] = fn end
function Widget:GetScript(event) return self.scripts[event] end
function Widget:HookScript(event, fn)
  self.hooks[event] = self.hooks[event] or {}
  table.insert(self.hooks[event], fn)
end
function Widget:HasScript(event) return self.supported == nil or self.supported[event] == true end
function Widget:Fire(event, ...)
  if self.scripts[event] then self.scripts[event](self, ...) end
  for _, fn in ipairs(self.hooks[event] or {}) do fn(self, ...) end
end
function Widget:RegisterEvent(e) self.events[e] = true end
function Widget:UnregisterEvent(e) self.events[e] = nil end
function Widget:Show() self.shown = true; self:Fire("OnShow") end
function Widget:Hide() local was = self.shown; self.shown = false; if was then self:Fire("OnHide") end end
function Widget:IsShown() return self.shown == true end
function Widget:IsVisible() return self.shown == true end
function Widget:SetShown(v) if v then self:Show() else self:Hide() end end
function Widget:SetText(t) self.text = t end
function Widget:GetText() return self.text end
function Widget:SetSize(w, h) self.w, self.h = w, h end
function Widget:SetWidth(w) self.w = w end
function Widget:SetHeight(h) self.h = h end
function Widget:GetWidth() return self.w or 100 end
function Widget:GetHeight() return self.h or 20 end
function Widget:GetName() return self.name end
function Widget:CreateTexture() return M.NewWidget("Texture") end
function Widget:CreateFontString() return M.NewWidget("FontString") end
function Widget:SetFontString(fs) self.fontString = fs end
function Widget:GetFontString() return self.fontString end
function Widget:SetChecked(v) self.checked = v end
function Widget:GetChecked() return self.checked end
function Widget:HasFocus() return self.focus == true end
function Widget:SetTextColor(r, g, b) self.color = { r, g, b } end
function Widget:Click(button) self:Fire("OnClick", button or "LeftButton") end

function M.NewWidget(kind, name)
  local w = setmetatable({ kind = kind, name = name, scripts = {}, hooks = {}, events = {}, shown = false }, Widget)
  if name then _G[name] = w end
  return w
end

-- tooltip with real line storage
local function newTooltip(name)
  local tt = M.NewWidget("GameTooltip", name)
  tt.lines = {}
  tt.refreshes = 0
  tt.supported = { OnTooltipCleared = true, OnHide = true, OnShow = true, OnTooltipSetUnit = false }
  function tt:AddLine(text, r, g, b)
    local i = #self.lines + 1
    self.lines[i] = { left = text }
    local fs = M.NewWidget("FontString", name .. "TextLeft" .. i); fs.text = text
  end
  function tt:AddDoubleLine(l, r)
    local i = #self.lines + 1
    self.lines[i] = { left = l, right = r }
    local fs = M.NewWidget("FontString", name .. "TextLeft" .. i); fs.text = l
  end
  function tt:NumLines() return #self.lines end
  function tt:GetUnit() return self.unitName, self.unit end
  function tt:ClearLines() self.lines = {}; self:Fire("OnTooltipCleared") end
  function tt:RefreshData()
    self.refreshes = (rawget(self, "refreshes") or 0) + 1
    self:ClearLines()
    M.SetUnit(self, self.unit)
  end
  return tt
end

M.units = {}       -- token -> {guid, name, player, controlled, canAttack, dead}
M.items = {}       -- itemId -> {name, quality, classID, subclassID, sellPrice, bindType, cached}
M.shift = false
M.secret = {}      -- values considered secret by issecretvalue
M.chat = {}
M.time = 100

function M.SetUnit(tt, unit)
  tt.unit = unit
  tt.unitName = unit and M.units[unit] and M.units[unit].name
  tt.lines = {}
  tt.shown = true
  for _, cb in ipairs(M.postcalls) do cb(tt, { guid = unit and M.units[unit] and M.units[unit].guid }) end
end

function M.Install()
  M.postcalls = {}
  M.chat = {}
  M.events = {}
  _G.GetTime = function() return M.time end
  _G.issecretvalue = function(v) return M.secret[v] == true or (type(v) == "table" and v.secret == true) end
  _G.CreateFrame = function(kind, name) return M.NewWidget(kind, name) end
  _G.CreateFont = function(name) local f = M.NewWidget("Font", name); return f end
  _G.UIParent = M.NewWidget("Frame", "UIParent")
  _G.GameTooltip = newTooltip("GameTooltip")
  _G.Enum = { TooltipDataType = { Unit = 2, Item = 0 } }
  _G.TooltipDataProcessor = { AddTooltipPostCall = function(kind, fn) assert(kind == 2); table.insert(M.postcalls, fn) end }
  _G.UnitGUID = function(u) return M.units[u] and M.units[u].guid end
  _G.UnitIsPlayer = function(u) return M.units[u] and M.units[u].player or false end
  _G.UnitPlayerControlled = function(u) return M.units[u] and M.units[u].controlled or false end
  _G.UnitCanAttack = function(_, u) return M.units[u] and M.units[u].canAttack or false end
  _G.UnitIsDead = function(u) return M.units[u] and M.units[u].dead or false end
  _G.IsShiftKeyDown = function() return M.shift end
  _G.C_Item = {
    GetItemInfoInstant = function(id)
      local it = M.items[id]; if not it then return nil end
      return id, "type", "sub", "", it.icon, it.classID, it.subclassID
    end,
    GetItemInfo = function(id)
      local it = M.items[id]; if not it or not it.cached then return nil end
      return it.name, "link", it.quality, 1, 1, "t", "s", 1, "", 0, it.sellPrice or 0, it.classID, it.subclassID, it.bindType or 0
    end,
    GetItemSubClassInfo = function(c, s) if c == 7 and s == 5 then return "Cloth" end; return nil end,
    RequestLoadItemDataByID = function(id) M.requested = M.requested or {}; M.requested[id] = (M.requested[id] or 0) + 1 end,
  }
  _G.C_Reputation = { GetFactionDataByID = function(id) if id == 529 then return { name = "Argent Dawn" } end end }
  _G.ITEM_QUALITY_COLORS = { [0] = { r = .6, g = .6, b = .6 }, [1] = { r = 1, g = 1, b = 1 }, [2] = { r = 0, g = 1, b = 0 } }
  _G.DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) table.insert(M.chat, msg) end }
  _G.SlashCmdList = {}
  _G.UISpecialFrames = {}
  _G.STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
  _G.GameFontNormal = { GetFont = function() return "Fonts\\FRIZQT__.TTF", 12 end }
  _G.hooksecurefunc = function(name, fn) M.secureHooks = M.secureHooks or {}; M.secureHooks[name] = fn end
  _G.ChatEdit_InsertLink = function() end
  _G.Settings = {
    RegisterCanvasLayoutCategory = function(panel, name) M.settingsPanel = panel; return { name = name } end,
    RegisterAddOnCategory = function(cat) M.settingsCategory = cat end,
  }
  _G.Auctionator = nil
  _G.TSM_API = nil
  _G.LibStub = nil
  _G.DropSenseDB = nil
  M.protectedCalls = 0
  -- any protected action would be a bug: trap the obvious ones
  for _, fn in ipairs({ "CastSpellByName", "TargetUnit", "UseItemByName", "PlaceAuctionBid", "PostAuction" }) do
    _G[fn] = function() M.protectedCalls = M.protectedCalls + 1 end
  end
end

-- fake LDB + LibDBIcon via a tiny LibStub
function M.InstallLibs()
  local libs = {}
  _G.LibStub = setmetatable({}, { __call = function(_, name, silent) return libs[name] end })
  libs["LibDataBroker-1.1"] = { NewDataObject = function(_, name, obj) M.ldbObject = obj; return obj end }
  libs["LibDBIcon-1.0"] = {
    Register = function(_, name, obj, db) M.iconRegistered = { name = name, obj = obj, db = db } end,
    Show = function(_, name) M.iconShown = true end,
    Hide = function(_, name) M.iconShown = false end,
    Refresh = function(_, name, db) M.iconRefreshed = db end,
  }
end

function M.Fire(ns, event, ...)
  local f = ns.eventFrame
  if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
end

return M
