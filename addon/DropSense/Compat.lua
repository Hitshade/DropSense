-- Compatibility layer: feature-tested client APIs, secret-value guards and creature identification.
-- Nothing here calls protected functions, changes targets or tries to recover restricted values.
local _, ns = ...

local Compat = {}
ns.Compat = Compat

local MAX_ID = 2147483647

-- True when the client marks a value as secret (restricted). If the check itself fails we treat the value
-- as restricted: a pcall protects against incompatibility, never against a secret-value rule.
function Compat.IsSecret(value)
  local check = issecretvalue
  if type(check) ~= "function" then return false end
  local ok, secret = pcall(check, value)
  if not ok then return true end
  return secret == true
end

local function readable(v)
  return not Compat.IsSecret(v) and v ~= nil
end
Compat.Readable = readable

-- "Creature-0-<server>-<instance>-<zone>-<npcId>-<spawn>": only Creature GUIDs are accepted. Pets, players,
-- vehicles and game objects return nil.
function Compat.NpcIdFromGUID(guid)
  if type(guid) ~= "string" or Compat.IsSecret(guid) then return nil, "guid" end
  local kind, id = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-%x+$")
  if kind ~= "Creature" then return nil, "kind" end
  id = tonumber(id)
  if not id or id <= 0 or id > MAX_ID or id % 1 ~= 0 then return nil, "id" end
  return id
end

local function call(fn, ...)
  if type(fn) ~= "function" then return false end
  return pcall(fn, ...)
end

local function bool(fn, unit)
  local ok, v = call(fn, unit)
  if not ok or Compat.IsSecret(v) then return nil end
  return v and true or false
end

-- Returns npcId, reason, unit. reason is set when no id is returned, or "dead" alongside a valid id.
function Compat.GetTooltipNPC(tooltip, data)
  if tooltip ~= GameTooltip then return nil, "tooltip" end
  local unit
  if tooltip.GetUnit then
    local ok, _, u = pcall(tooltip.GetUnit, tooltip)
    if ok then
      if Compat.IsSecret(u) then return nil, "secret" end
      if type(u) == "string" then unit = u end
    end
  end
  if not unit then return nil, "nounit" end
  local okGuid, guid = call(UnitGUID, unit)
  if not okGuid or not readable(guid) then return nil, "guid" end
  if data then
    local tooltipGuid = data.guid
    if Compat.IsSecret(tooltipGuid) then return nil, "secret" end
    if tooltipGuid ~= nil and tooltipGuid ~= guid then return nil, "stale" end
  end
  if bool(UnitIsPlayer, unit) ~= false then return nil, "player" end
  if bool(UnitPlayerControlled, unit) ~= false then return nil, "pet" end
  local okAttack, canAttack = call(UnitCanAttack, "player", unit)
  if not okAttack or Compat.IsSecret(canAttack) or not canAttack then return nil, "friendly" end
  local id, why = Compat.NpcIdFromGUID(guid)
  if not id then return nil, why end
  local dead = bool(UnitIsDead, unit)
  if dead == nil then return nil, "deadstate" end
  if dead then return id, "dead", unit, guid end
  return id, nil, unit, guid
end

local getInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local getSubClass = (C_Item and C_Item.GetItemSubClassInfo) or GetItemSubClassInfo

-- classID, subclassID from the client's own item tables (no cache needed).
function Compat.ItemClass(itemId)
  local ok, id, _, _, _, _, classID, subclassID = call(getInstant, itemId)
  if not ok or not readable(id) then return nil end
  if Compat.IsSecret(classID) or Compat.IsSecret(subclassID) then return nil end
  return classID, subclassID
end

function Compat.ItemIcon(itemId)
  local ok, _, _, _, _, icon = call(getInstant, itemId)
  if ok and not Compat.IsSecret(icon) then
    if type(icon) == "number" and icon > 0 then return icon end
    if type(icon) == "string" and icon ~= "" and not icon:find("|", 1, true) then return icon end
  end
end

-- name, quality, sellPrice, bindType when the item is cached; nil otherwise.
function Compat.ItemInfo(itemId)
  local ok, name, _, quality, _, _, _, _, _, _, _, sellPrice, _, _, bindType = call(getInfo, itemId)
  if not ok or type(name) ~= "string" or Compat.IsSecret(name) then return nil end
  return name, quality, sellPrice, bindType
end

function Compat.SubclassName(classID, subclassID)
  local ok, name = call(getSubClass, classID, subclassID)
  if ok and type(name) == "string" and name ~= "" and not Compat.IsSecret(name) then return name end
end

function Compat.RequestItem(itemId)
  local req = C_Item and C_Item.RequestLoadItemDataByID
  if type(req) == "function" then pcall(req, itemId) return true end
  return false
end

function Compat.FactionName(factionId)
  if C_Reputation and type(C_Reputation.GetFactionDataByID) == "function" then
    local ok, d = pcall(C_Reputation.GetFactionDataByID, factionId)
    if ok and type(d) == "table" and type(d.name) == "string" and d.name ~= "" then return d.name end
  end
  local ok, name = call(GetFactionInfoByID, factionId)
  if ok and type(name) == "string" and name ~= "" and not Compat.IsSecret(name) then return name end
end

function Compat.ShiftDown()
  local ok, v = call(IsShiftKeyDown)
  return ok and not Compat.IsSecret(v) and v == true
end

function Compat.QualityColor(quality)
  local c = type(quality) == "number" and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
  if c and c.r then return c.r, c.g, c.b end
  return 1, 1, 1
end

-- Parses "12345" or an item link ("|Hitem:12345:...|h"). Never guesses from names.
function Compat.ParseItemRef(text)
  if type(text) ~= "string" then return nil end
  local id = text:match("|Hitem:(%d+)") or text:match("^%s*item:(%d+)") or text:match("^%s*(%d+)%s*$")
  id = tonumber(id)
  if not id or id <= 0 or id > MAX_ID or id % 1 ~= 0 then return nil end
  return id
end
