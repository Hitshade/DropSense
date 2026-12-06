-- DropSense core: one private namespace, one event frame, initialisation at our own ADDON_LOADED.
local ADDON, ns = ...
local L = ns.L

local frame = CreateFrame("Frame")
ns.eventFrame = frame
local handlers = {}

function ns.On(event, fn)
  local list = handlers[event]
  if not list then
    list = {}
    handlers[event] = list
    frame:RegisterEvent(event)
  end
  list[#list + 1] = fn
end

function ns.Off(event)
  handlers[event] = nil
  frame:UnregisterEvent(event)
end

frame:SetScript("OnEvent", function(_, event, ...)
  local list = handlers[event]
  if not list then return end
  for i = 1, #list do list[i](...) end
end)

-- Chat output: only for slash commands, never during play.
function ns.Print(msg)
  local out = DEFAULT_CHAT_FRAME
  if out and out.AddMessage then
    out:AddMessage("|c" .. ns.Brand.accent .. ns.Brand.name .. "|r: " .. tostring(msg))
  end
end

-- Opt-in diagnostics: a bounded ring buffer, filled only while debug is on, read with /dropsense debug show.
local RING = 60
local ring, ringNext = {}, 1
function ns.Debug(fmt, ...)
  local db = ns.db
  if not (db and db.debug) then return end
  local ok, text = pcall(string.format, fmt, ...)
  ring[ringNext] = (GetTime and string.format("%.1f ", GetTime()) or "") .. (ok and text or fmt)
  ringNext = ringNext % RING + 1
end
function ns.DebugLines()
  local out = {}
  for i = 0, RING - 1 do
    local line = ring[(ringNext + i - 1) % RING + 1]
    if line then out[#out + 1] = line end
  end
  return out
end

ns.On("ADDON_LOADED", function(name)
  if name ~= ADDON or ns.initialized then return end
  ns.initialized = true
  ns.Settings:Load()
  ns.Recorder:Init()
  ns.Database:Init()
  ns.Tooltip:Init()
  ns.Options:Init()
  ns.Minimap:Init()
  ns.Commands:Init()
  ns.Off("ADDON_LOADED")
end)
