-- DropSense Lua test suite (mocked client API). Run from the repository root:  lua5.1 tests/lua/run.lua
package.path = "tests/lua/?.lua;" .. package.path
local M = require("mock")
local ADDON = "DropSense"

local FILES = {}
for line in io.lines("addon/DropSense/DropSense.toc") do
  if line ~= "" and not line:match("^##") then FILES[#FILES + 1] = (line:gsub("\\", "/")) end
end

local function load(opts)
  opts = opts or {}
  M.Install()
  if opts.libs then M.InstallLibs() end
  local ns = {}
  if opts.data then ns.Data = opts.data end
  for _, f in ipairs(FILES) do
    local skip = f:match("^Libs/") or (opts.data and f:match("^Data/"))
    if not skip then
      local chunk = assert(loadfile("addon/DropSense/" .. f))
      chunk(ADDON, ns)
    end
  end
  if opts.saved ~= nil then _G.DropSenseDB = opts.saved end
  if opts.recorderPilot then ns.Recorder.pilotEnabled = true end
  M.Fire(ns, "ADDON_LOADED", ADDON)
  return ns
end

-- synthetic data: npc 100 has a useful mix; npc 200 has 100 items; npc 300 only classic
local function synthetic()
  local big = { 1000, 1000, 1000 }
  for i = 1, 100 do big[#big + 1] = 50000 + i; big[#big + 1] = i end
  return {
    Manifest = { dataVersion = "test", counts = { observedNpcs = 2 }, sources = { DT = { dataAsOf = "2026-12-05" } } },
    Observed = {
      [100] = { 100, 100, 100, 5117, 12, 4306, 40, 9001, 1, 9002, 30, 9003, 5 },
      [200] = big,
      [301] = { 100, 100, 100, 4306, 25 },
      [400] = { 100000, 100000, 100000, 9004, 1 },          -- 0.001 %
    },
    Alternate = { [100] = { 50, 50, 50, 12840, 5 } },
    Classic = { [100] = { 9005, 1800 }, [300] = { 4306, 2500, 9006, 50 } },
    Purposes = {
      [5117] = { { k = "darkmoon", l = "DMF_TURNIN", q = { 7902 }, f = { 909 }, c = "event,repeatable", r = "verified-public", n = 5 } },
      [12840] = { { k = "reputation", l = "REP_TURNIN", q = { 5402 }, f = { 529 }, c = "faction,repeatable", r = "source-edge" } },
    },
  }
end

local function items()
  M.items[5117] = { name = "Vibrant Plume", quality = 1, classID = 12, subclassID = 0, cached = true }
  M.items[4306] = { name = "Silk Cloth", quality = 1, classID = 7, subclassID = 5, cached = true }
  M.items[9001] = { name = "Dull Sword", quality = 1, classID = 2, subclassID = 7, cached = true }
  M.items[9002] = { name = "Gray Junk", quality = 0, classID = 15, subclassID = 0, sellPrice = 25, cached = true }
  M.items[9003] = { name = "Recipe: Test", quality = 2, classID = 9, subclassID = 0, cached = true }
  M.items[9004] = { name = "Tiny Pet", quality = 3, classID = 15, subclassID = 2, cached = true }
  M.items[9005] = { name = "Elemental Fire", quality = 1, classID = 7, subclassID = 10, cached = true }
  M.items[9006] = { name = "Rare Mount", quality = 4, classID = 15, subclassID = 5, cached = true }
  M.items[12840] = { name = "Minion's Scourgestone", quality = 1, classID = 12, subclassID = 0, cached = true }
  for i = 1, 100 do M.items[50000 + i] = { name = "Cloth " .. i, quality = 1, classID = 7, subclassID = 5, cached = true } end
end

local GUID = function(id) return ("Creature-0-1-2-3-%d-0000ABCD"):format(id) end
local function hostile(id, extra)
  local u = { guid = GUID(id), name = "Mob " .. id, canAttack = true }
  for k, v in pairs(extra or {}) do u[k] = v end
  M.units.mouseover = u
end

local function lines(tt)
  local out = {}
  for i, l in ipairs(tt.lines) do out[i] = (l.left or "") .. (l.right and (" | " .. l.right) or "") end
  return out
end
local function strip(l) return (l:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
-- Matches the raw line (colour codes included) or the same line with colour codes removed.
local function has(tt, pattern)
  for _, l in ipairs(lines(tt)) do if l:find(pattern) or strip(l):find(pattern) then return true end end
  return false
end
local function count(tt, pattern)
  local n = 0
  for _, l in ipairs(lines(tt)) do if l:find(pattern) then n = n + 1 end end
  return n
end

local tests, passed, failed = {}, 0, 0
local function test(name, fn) tests[#tests + 1] = { name = name, fn = fn } end
local function eq(a, b, msg) if a ~= b then error((msg or "") .. " expected " .. tostring(b) .. " got " .. tostring(a), 2) end end
local function ok(v, msg) if not v then error(msg or "assertion failed", 2) end end

local function fresh(opts)
  opts = opts or {}
  if opts.data == nil then opts.data = synthetic() end
  M.units = {}
  M.items = {}
  M.shift = false
  M.secret = {}
  _G.Auctionator, _G.TSM_API = nil, nil
  items()
  local ns = load(opts)
  return ns
end

------------------------------------------------------------------------------------------------ loading
test("initialises once at own ADDON_LOADED and leaks no globals", function()
  M.Install()
  local before = {}
  for k in pairs(_G) do before[k] = true end
  local ns = load({ data = synthetic() })
  ok(ns.initialized, "initialized")
  local revision = ns.Settings.revision
  M.Fire(ns, "ADDON_LOADED", ADDON)
  eq(ns.Settings.revision, revision, "second ADDON_LOADED ignored")
  local allowed = { DropSenseDB = true, SLASH_DROPSENSE1 = true, SLASH_DROPSENSE2 = true, DropSenseOptionsFrame = true }
  for k in pairs(_G) do
    if not before[k] and not allowed[k] and not tostring(k):match("^DropSenseFont") then error("leaked global " .. tostring(k)) end
  end
end)

test("ignores other addons' ADDON_LOADED", function()
  M.Install()
  local ns = {}
  ns.Data = synthetic()
  for _, f in ipairs(FILES) do if not f:match("^Libs/") and not f:match("^Data/") then assert(loadfile("addon/DropSense/" .. f))(ADDON, ns) end end
  M.Fire(ns, "ADDON_LOADED", "SomethingElse")
  ok(not ns.initialized)
end)

------------------------------------------------------------------------------------------------ identity
test("creature GUID parsing accepts only Creature ids", function()
  local ns = fresh()
  local C = ns.Compat
  eq(C.NpcIdFromGUID("Creature-0-4372-0-17-1529-0000ABCDEF"), 1529)
  eq(C.NpcIdFromGUID("Pet-0-4372-0-17-1529-0000ABCDEF"), nil)
  eq(C.NpcIdFromGUID("Vehicle-0-4372-0-17-1529-0000ABCDEF"), nil)
  eq(C.NpcIdFromGUID("Player-4372-0ABCDEF"), nil)
  eq(C.NpcIdFromGUID("GameObject-0-4372-0-17-1529-0000ABCDEF"), nil)
  eq(C.NpcIdFromGUID("Creature-0-1-2-3-0-00AB"), nil, "zero id")
  eq(C.NpcIdFromGUID("Creature-0-1-2-3-99999999999-00AB"), nil, "huge id")
  eq(C.NpcIdFromGUID(nil), nil)
  eq(C.NpcIdFromGUID(12), nil)
  local g = "Creature-0-1-2-3-1529-00AB"
  M.secret[g] = true
  eq(C.NpcIdFromGUID(g), nil, "secret guid")
end)

test("item reference parsing: ids and links only", function()
  local ns = fresh()
  eq(ns.Compat.ParseItemRef("5117"), 5117)
  eq(ns.Compat.ParseItemRef("|cffffffff|Hitem:5117::::::::60:::::|h[Vibrant Plume]|h|r"), 5117)
  eq(ns.Compat.ParseItemRef("Vibrant Plume"), nil)
  eq(ns.Compat.ParseItemRef("-5"), nil)
  eq(ns.Compat.ParseItemRef("0"), nil)
  eq(ns.Compat.ParseItemRef("1.5"), nil)
end)

------------------------------------------------------------------------------------------------ tooltip
test("hostile creature gets one compact block", function()
  local ns = fresh()
  hostile(100)
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "DropSense %- Noteworthy drops"), "header")
  ok(has(GameTooltip, "Vibrant Plume | Darkmoon Faire turn%-in"), "plume row")
  ok(has(GameTooltip, "Silk Cloth | Crafting: Cloth"), "silk row")
  ok(has(GameTooltip, "Minion's Scourgestone | Argent Dawn turn%-in"), "faction name from client")
  ok(has(GameTooltip, "Hold Shift"), "hint")
  eq(count(GameTooltip, "DropSense"), 1)
  ok(not has(GameTooltip, "Dull Sword"), "gear off by default")
  ok(not has(GameTooltip, "Gray Junk"), "vendor off by default")
end)

test("no lines for friendly, player, pet, unknown, secret or non-GameTooltip", function()
  local ns = fresh()
  hostile(100, { canAttack = false }); M.SetUnit(GameTooltip, "mouseover"); eq(#GameTooltip.lines, 0, "friendly")
  hostile(100, { player = true }); M.SetUnit(GameTooltip, "mouseover"); eq(#GameTooltip.lines, 0, "player")
  hostile(100, { controlled = true }); M.SetUnit(GameTooltip, "mouseover"); eq(#GameTooltip.lines, 0, "pet")
  hostile(999); M.SetUnit(GameTooltip, "mouseover"); eq(#GameTooltip.lines, 0, "unknown npc")
  hostile(100); M.secret[M.units.mouseover.guid] = true; M.SetUnit(GameTooltip, "mouseover"); eq(#GameTooltip.lines, 0, "secret guid")
  M.secret = {}
  M.units.mouseover = { guid = "Pet-0-1-2-3-100-00AB", canAttack = true }; M.SetUnit(GameTooltip, "mouseover"); eq(#GameTooltip.lines, 0, "pet guid")
  M.units.mouseover = { guid = nil, canAttack = true }; M.SetUnit(GameTooltip, "mouseover"); eq(#GameTooltip.lines, 0, "nil guid")
  local other = M.NewWidget("GameTooltip", "ItemRefTooltip"); other.lines = {}
  other.AddLine = function() error("must not touch other tooltips") end
  hostile(100)
  ns.Tooltip.OnUnit(other, {})
end)

test("dead enemies hidden by default, shown when enabled", function()
  local ns = fresh()
  hostile(100, { dead = true })
  M.SetUnit(GameTooltip, "mouseover"); eq(#GameTooltip.lines, 0)
  ns.Settings:Set("showDead", true)
  M.SetUnit(GameTooltip, "mouseover"); ok(has(GameTooltip, "Vibrant Plume"))
end)

test("disabled addon adds nothing", function()
  local ns = fresh()
  ns.Settings:Set("enabled", false)
  hostile(100); M.SetUnit(GameTooltip, "mouseover"); eq(#GameTooltip.lines, 0)
end)

test("repeated post-call on the same build does not duplicate", function()
  local ns = fresh()
  hostile(100)
  M.SetUnit(GameTooltip, "mouseover")
  local n = #GameTooltip.lines
  for _, cb in ipairs(M.postcalls) do cb(GameTooltip, { guid = M.units.mouseover.guid }) end
  eq(#GameTooltip.lines, n)
  eq(count(GameTooltip, "Noteworthy"), 1)
end)

test("reused tooltip frame starts clean after clear", function()
  local ns = fresh()
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  GameTooltip:ClearLines()
  hostile(301); M.SetUnit(GameTooltip, "mouseover")
  eq(count(GameTooltip, "DropSense"), 1)
  ok(has(GameTooltip, "Silk Cloth"), "new mob has its own rows")
  ok(not has(GameTooltip, "Vibrant Plume"), "no stale rows from the previous unit")
end)

test("shift expands to details with evidence and quantity", function()
  local ns = fresh()
  M.shift = true
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Drop details"))
  ok(has(GameTooltip, "12%% observed %(100 looted corpses%)"), "12 of 100 corpses is 12 %")
  ok(has(GameTooltip, "5 per turn%-in"), "verified quantity")
  ok(has(GameTooltip, "Quest item; may require the quest"), "quest-class note")
  ok(has(GameTooltip, "observed by EG Link %(50 solo corpses%)"), "alternate layer label")
  ok(has(GameTooltip, "Sources: Forever Drop Tables, EG Link"), "credit line")
end)

test("probability uses corpses with the item, never stack quantity", function()
  local ns = fresh()
  local c = ns.Database:GetCandidates(100)
  for _, r in ipairs(c) do if r.itemId == 5117 then eq(string.format("%.4f", r.chance), "0.1200") end end
  eq(string.format("%.4f", ns.Database.Chance(100, 90, 90, 9)), "0.0900")
  eq(ns.Database.Chance(0, 0, 0, 1), nil, "no kills is unknown")
  eq(ns.Database.Chance(10, 10, 0, 1), nil, "no opened corpses is unknown")
end)

test("tiny chances are not rounded to zero", function()
  local ns = fresh()
  M.shift = true
  hostile(400); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "<0.01%%"), "tiny shown as <0.01%")
  ok(not has(GameTooltip, " 0%%"), "never 0%")
end)

test("legacy Classic loot never appears in either tooltip", function()
  local ns = fresh({ saved = { sources = { classic = true } } })
  eq(ns.db.sources.classic, nil)
  eq(ns.Database:HasNPC(300), false)
  eq(ns.Database:GetCandidates(300), nil)
  hostile(300); M.SetUnit(GameTooltip, "mouseover")
  eq(#GameTooltip.lines, 0)
  M.shift = true; M.SetUnit(GameTooltip, "mouseover")
  eq(#GameTooltip.lines, 0)
end)

------------------------------------------------------------------------------------------------ ranking
test("ranking: purpose priority first, then evidence, chance, id", function()
  local ns = fresh()
  local r = ns.Ranking:Select(100, ns.db, false)
  eq(r.rows[1].itemId, 5117, "darkmoon (90) first")
  eq(r.rows[2].itemId, 12840, "reputation (85)")
  eq(r.rows[3].itemId, 9003, "recipe (80)")
  eq(r.rows[4].itemId, 4306, "observed profession")
  eq(#r.rows, 4)
end)

test("wishlist ranks a low-chance drop first", function()
  local ns = fresh()
  ns.Settings:Track(9001)          -- gear, 1 % chance
  local r = ns.Ranking:Select(100, ns.db, false)
  eq(r.rows[1].itemId, 9001)
  eq(r.rows[1].primary.key, "wishlist")
end)

test("category toggles still control rare drops", function()
  local d = synthetic()
  d.Observed[100] = { 1000, 1000, 1000, 5117, 1 }
  local ns = fresh({ data = d, saved = { minChance = 25 } })
  eq(ns.Ranking:Select(100, ns.db, false).rows[1].itemId, 5117, "0.1% drop ranks in compact view")
  ns.Settings:SetCategory("darkmoon", false)
  local rows = ns.Ranking:Select(100, ns.db, false).rows
  eq(#rows, 1, "disabled category keeps the item hidden")
  eq(rows[1].itemId, 12840, "other categories still show")
end)

test("compact and detail limits cap rows and count the rest", function()
  local ns = fresh()
  local r = ns.Ranking:Select(200, ns.db, false)
  eq(#r.rows, 5); eq(r.eligible, 100); eq(r.omitted, 95)
  r = ns.Ranking:Select(200, ns.db, true)
  eq(#r.rows, 25); eq(r.omitted, 75)
  hostile(200); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "%+95 more %- hold Shift"))
  M.shift = true; M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "75 more not shown %(limit 25%)"))
end)

test("duplicate items across layers appear once", function()
  local d = synthetic()
  d.Alternate[100] = { 20, 20, 20, 5117, 3 }
  local ns = fresh({ data = d })
  local seen = 0
  for _, c in ipairs(ns.Database:GetCandidates(100)) do if c.itemId == 5117 then seen = seen + 1; eq(c.layer, "observed") end end
  eq(seen, 1)
end)

test("compatible installed loot replaces its bundled NPC record without summing counts", function()
  local d = synthetic()
  d.Manifest.sources.DT.built = 100
  d.Manifest.excludedItems = { [9001] = true }
  d.Manifest.excludedNpcs = { [999] = true }
  local mob = { buckets = {
    [1] = { kills = 40, lootable = 30, opened = 20, items = { [4306] = { drops = 8 }, [9001] = { drops = 1 } } },
    [5] = { kills = 40, lootable = 30, opened = 20, items = { [4306] = { drops = 4 } } },
  } }
  local provider = { format = 1, version = "2026.12.06.1", built = 105 }
  provider.GetMob = function(npcId)
    if npcId == 100 or npcId == 999 then return mob end
  end
  _G.DropTablesData = provider
  local ns = fresh({ data = d })
  _G.DropTablesData = nil
  eq(ns.Database:GetInstalledVersion(), provider.version)
  local candidates = {}
  for _, row in ipairs(ns.Database:GetCandidates(100)) do candidates[row.itemId] = row end
  eq(candidates[4306].source, "DT_INSTALLED")
  eq(candidates[4306].drops, 12)
  eq(candidates[4306].opened, 40)
  ok(math.abs(candidates[4306].chance - .225) < 1e-10, "per-kill chance uses the installed counts")
  eq(candidates[5117], nil, "bundled observation is replaced for this NPC")
  eq(candidates[9001], nil, "curated exclusions also apply to installed loot")
  eq(candidates[12840].source, "EGL", "retain nonoverlapping supplemental quest drop")
  eq(ns.Database:HasNPC(999), false, "curated NPC exclusion applies")
  eq(ns.Database:GetCandidates(301)[1].source, "DT", "missing installed NPC falls back")
  M.shift = true; hostile(100); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "installed Drop Tables Data, 40 looted corpses"))
end)

test("old, incompatible, empty and broken installed records fall back to bundled loot", function()
  local d = synthetic()
  d.Manifest.sources.DT.built = 100
  local provider = { format = 2, version = "2026.12.06", built = 105, GetMob = function() error("bad record") end }
  _G.DropTablesData = provider
  local ns = fresh({ data = d })
  eq(ns.Database:GetInstalledVersion(), nil, "unknown format")
  provider.format, provider.built = 1, 99
  ns.Database:Init()
  eq(ns.Database:GetInstalledVersion(), nil, "older snapshot")
  provider.built = 100
  ns.Database:Init()
  eq(ns.Database:GetInstalledVersion(), provider.version, "same-day installed snapshot supported")
  eq(ns.Database:GetCandidates(100)[1].source, "DT", "provider error")
  provider.GetMob = function() return { buckets = {} } end
  ns.Database:Init()
  eq(ns.Database:GetCandidates(100)[1].source, "DT", "empty record")
  provider.GetMob = function()
    return { buckets = { { kills = 8, lootable = 8, opened = 8, items = { [4306] = { drops = 9 } } } } }
  end
  ns.Database:Init()
  eq(ns.Database:GetCandidates(100)[1].source, "DT", "invalid sample")
  _G.DropTablesData = nil
end)

test("empty database is harmless", function()
  local ns = fresh({ data = { Manifest = {}, Observed = {}, Alternate = {}, Purposes = {} } })
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  eq(#GameTooltip.lines, 0)
  eq(ns.Database:GetCandidates(100), nil)
end)

------------------------------------------------------------------------------------------------ prices
test("prices: no provider means no market rows and no errors", function()
  local ns = fresh()
  eq(ns.Prices:Get(4306), nil)
  eq(#ns.Prices:Available(), 0)
end)

test("prices: Auctionator estimate makes a market row above threshold", function()
  local ns = fresh()
  _G.Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function(caller, id)
    assert(caller == "DropSense"); if id == 9001 then return 25000 end; return nil end } } }
  local r = ns.Ranking:Select(100, ns.db, true)
  local found
  for _, row in ipairs(r.rows) do if row.itemId == 9001 then found = row end end
  ok(found, "gear shown because market value >= 1g")
  eq(found.primary.key, "market")
  ok(found.primary.text:find("UI%-GoldIcon") and found.primary.text:find("UI%-SilverIcon"), found.primary.text)
end)

test("prices: a 5 silver auction estimate qualifies at a 5 silver cutoff", function()
  local ns = fresh()
  _G.TSM_API = { GetCustomPriceValue = function(_, item)
    if item == "i:9001" then return 500 end
  end }
  local function listed()
    local r = ns.Ranking:Select(100, ns.db, true)
    for _, row in ipairs(r.rows) do
      if row.itemId == 9001 then return row.primary.key end
    end
  end
  eq(listed(), nil, "below default cutoff")
  ns.Settings:Set("priceThreshold", 500)
  eq(listed(), "market", "equal to cutoff")
  ns.Settings:Set("priceThreshold", 1000)
  eq(listed(), nil, "below 10 silver cutoff")
end)

test("vendor value is opt-in and qualifies gear independently of auction data", function()
  local ns = fresh()
  M.items[9001].sellPrice = 500
  M.items[9001].bindType = 1
  ns.Settings:Set("priceProvider", "off")
  ns.Settings:Set("priceShow", false)
  ns.Settings:Set("compactLimit", 10)
  hostile(100)
  M.SetUnit(GameTooltip, "mouseover")
  ok(not has(GameTooltip, "Dull Sword"))
  ns.Settings:Set("showVendorValue", true)
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Dull Sword.*Vendor:.*5.*UI%-SilverIcon"), "a 5s bound drop qualifies with the vendor option")
  M.shift = true
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Vendor:.*5.*UI%-SilverIcon"), "Shift also labels vendor value")
  ns.Settings:Set("vendorThreshold", 1000)
  M.SetUnit(GameTooltip, "mouseover")
  ok(not has(GameTooltip, "Dull Sword"), "below the vendor cutoff")
  ns.Settings:Set("vendorThreshold", 0)
  M.items[9001].sellPrice = 0
  M.SetUnit(GameTooltip, "mouseover")
  ok(not has(GameTooltip, "Dull Sword"), "zero sell value is never eligible")
end)

test("prices: malformed provider output is unknown", function()
  local ns = fresh()
  local values = { -5, 0, "12", 0/0, math.huge }
  for _, v in ipairs(values) do
    _G.Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function() return v end } } }
    ns.Prices:Invalidate()
    eq(ns.Prices:Get(9001), nil, "value " .. tostring(v))
  end
  _G.Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function() error("boom") end } } }
  ns.Prices:Invalidate()
  eq(ns.Prices:Get(9001), nil, "error")
end)

test("prices: TSM fallback, provider selection and off", function()
  local ns = fresh()
  _G.TSM_API = { ToItemString = function(s) return s end, GetCustomPriceValue = function(src, s) assert(src == "DBMarket"); return 777 end }
  local p = ns.Prices:Get(4306)
  eq(p.unitCopper, 777); eq(p.provider, "TSM")
  ns.Settings:Set("priceProvider", "auctionator")
  eq(ns.Prices:Get(4306), nil, "auctionator only, not installed")
  ns.Settings:Set("priceProvider", "off")
  eq(ns.Prices:Get(4306), nil)
end)

test("prices: bound items never count as market", function()
  local ns = fresh()
  M.items[9001].bindType = 1
  _G.Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function() return 50000 end } } }
  local r = ns.Ranking:Select(100, ns.db, false)
  for _, row in ipairs(r.rows) do ok(row.itemId ~= 9001, "bound gear not marketed") end
end)

test("optional auction sort finds rare expensive loot beyond the normal lookup budget", function()
  local ns = fresh()
  for id = 50001, 50100 do M.items[id].bindType = 2 end
  _G.TSM_API = { GetCustomPriceValue = function(_, item)
    if item == "i:50001" then return 50000 end
    if item == "i:50100" then return 20000 end
  end }
  eq(ns.db.sortByAuctionPrice, false)
  eq(ns.Ranking:Select(200, ns.db, false).rows[1].itemId, 50100)
  ns.Settings:Set("showValueCompact", false)
  ns.Settings:Set("sortByAuctionPrice", true)
  local result = ns.Ranking:Select(200, ns.db, false)
  eq(result.rows[1].itemId, 50001)
  eq(result.rows[2].itemId, 50100)
  eq(#result.rows, ns.db.compactLimit)
  eq(ns.Ranking:Select(200, ns.db, true).rows[1].itemId, 50001)
  hostile(200); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "0%.10%%.*UI%-GoldIcon"), "priced compact rows show chance and value")
  ns.Settings:Set("priceProvider", "off")
  eq(ns.Ranking:Select(200, ns.db, false).rows[1].itemId, 50100)
end)

test("prices: lookups per selection are bounded", function()
  local ns = fresh()
  local calls = 0
  _G.Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function() calls = calls + 1 return nil end } } }
  ns.Ranking:Select(200, ns.db, true)
  ok(calls <= 30, "calls " .. calls)
end)

------------------------------------------------------------------------------------------------ settings
test("settings: corrupt or hostile saved data is repaired", function()
  local ns = fresh({ saved = "garbage" })
  eq(ns.db.enabled, true); eq(ns.db.compactLimit, 5)
  ns = fresh({ saved = { enabled = "yes", compactLimit = 99, detailLimit = -3, minChance = 0/0, priceProvider = "evil",
    categories = { darkmoon = false, bogus = true }, wishlist = { [5117] = true, [-1] = true, ["x"] = true, [1.5] = true },
    sources = { classic = false, extra = true }, unknownField = { 1 } } })
  eq(ns.db.enabled, true); eq(ns.db.compactLimit, 10); eq(ns.db.detailLimit, 10); eq(ns.db.minChance, nil)
  eq(ns.db.priceProvider, "auto"); eq(ns.db.categories.darkmoon, false); eq(ns.db.categories.bogus, nil)
  eq(ns.db.wishlist[5117], true); eq(ns.db.wishlist[-1], nil); eq(ns.db.wishlist[1.5], nil)
  eq(ns.db.sources.classic, nil); eq(ns.db.sources.extra, nil); eq(ns.db.unknownField, nil)
  eq(ns.db.schema, ns.Settings.SCHEMA)
end)

test("settings: wishlist capped at 200", function()
  local ns = fresh()
  for i = 1, 200 do ok(ns.Settings:Track(i)) end
  local okv, why = ns.Settings:Track(201)
  eq(okv, false); eq(why, "full")
end)

test("settings: defaults match the specification", function()
  local ns = fresh()
  local d = ns.db
  eq(d.enabled, true); eq(d.compactLimit, 5); eq(d.detailLimit, 25); eq(d.shiftExpand, true)
  eq(d.priceThreshold, 10000); eq(d.categories.quest, false); eq(d.categories.gear, false); eq(d.categories.vendor, false)
  eq(d.categories.darkmoon, true); eq(d.debug, false); eq(d.showChanceCompact, false); eq(d.priceProvider, "auto")
end)

------------------------------------------------------------------------------------------------ commands
test("slash commands: track, untrack, list, invalid, reset confirm", function()
  local ns = fresh()
  local h = SlashCmdList.DROPSENSE
  eq(SLASH_DROPSENSE1, "/dropsense"); eq(SLASH_DROPSENSE2, "/dsense")
  h("track 5117"); eq(ns.db.wishlist[5117], true)
  h("track |cffffffff|Hitem:4306::|h[Silk Cloth]|h|r"); eq(ns.db.wishlist[4306], true)
  M.chat = {}
  h("track Vibrant Plume"); ok(M.chat[1]:find("Give an item ID"), "names rejected")
  h("untrack 5117"); eq(ns.db.wishlist[5117], nil)
  M.chat = {}; h("list"); ok(M.chat[1]:find("Silk Cloth"))
  h("reset"); eq(ns.db.wishlist[4306], true, "reset needs confirm")
  h("reset confirm"); eq(ns.db.wishlist[4306], nil)
  M.chat = {}; h("sources"); ok(#M.chat >= 4)
  M.chat = {}; h("debug"); eq(ns.db.debug, true); h("debug show"); h("debug"); eq(ns.db.debug, false)
  h("help")
end)

------------------------------------------------------------------------------------------------ async + modifier
test("optional item icons work with cached and late item data in both tooltip views", function()
  local ns = fresh()
  hostile(100)
  M.items[5117].icon = 123456
  M.SetUnit(GameTooltip, "mouseover")
  ok(not has(GameTooltip, "|T123456"))
  ns.Settings:Set("showItemIcons", true)
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "|T123456:12:12|t Vibrant Plume"))
  M.shift = true
  M.items[5117].cached = false
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "|T123456:12:12|t Item #5117"))
  M.items[5117].cached = true
  M.Fire(ns, "GET_ITEM_INFO_RECEIVED", 5117, true)
  eq(_G.GameTooltipTextLeft2.text, "|T123456:12:12|t Vibrant Plume")
  M.items[5117].icon = nil
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Vibrant Plume"))
  ok(not has(GameTooltip, "|T123456"))
end)

test("late item names patch only the same tooltip build", function()
  local ns = fresh()
  M.items[5117].cached = false
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Item #5117"), "placeholder")
  ok(M.requested and M.requested[5117], "load requested")
  M.items[5117].cached = true
  M.Fire(ns, "GET_ITEM_INFO_RECEIVED", 5117, true)
  eq(_G["GameTooltipTextLeft2"].text, "Vibrant Plume", "patched in place")
  -- stale: tooltip moved on before the name arrived
  M.items[5117].cached = false
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  local line
  for i, l in ipairs(GameTooltip.lines) do if l.left == "Item #5117" then line = i end end
  GameTooltip:ClearLines()
  hostile(300); M.SetUnit(GameTooltip, "mouseover")
  local before = _G["GameTooltipTextLeft" .. line] and _G["GameTooltipTextLeft" .. line].text
  M.items[5117].cached = true
  M.Fire(ns, "GET_ITEM_INFO_RECEIVED", 5117, true)
  eq(_G["GameTooltipTextLeft" .. line] and _G["GameTooltipTextLeft" .. line].text, before, "stale entry ignored")
end)

test("failed item loads free their queue slots, later names still patch", function()
  local ns = fresh()
  ns.Settings:Set("detailLimit", 25)
  for i = 1, 100 do M.items[50000 + i].cached = false end
  M.shift = true
  for round = 1, 4 do
    GameTooltip:ClearLines()
    hostile(200); M.SetUnit(GameTooltip, "mouseover")
    for i = 1, 100 do M.Fire(ns, "GET_ITEM_INFO_RECEIVED", 50000 + i, false) end
  end
  M.shift = false
  GameTooltip:ClearLines()
  M.items[5117].cached = false
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  local line
  for i, l in ipairs(GameTooltip.lines) do if l.left == "Item #5117" then line = i end end
  ok(line, "placeholder")
  M.items[5117].cached = true
  M.Fire(ns, "GET_ITEM_INFO_RECEIVED", 5117, true)
  eq(_G["GameTooltipTextLeft" .. line].text, "Vibrant Plume", "still patched after many failed loads")
end)

test("prices: failed loads release wait slots for later tradable items", function()
  local ns = fresh()
  _G.TSM_API = { GetCustomPriceValue = function() return 50000 end }
  -- Synthetic IDs with no metadata fill the price wait queue.
  for i = 1, 1024 do ns.Prices:Get(80000 + i) end
  for i = 1, 1024 do M.Fire(ns, "GET_ITEM_INFO_RECEIVED", 80000 + i, false) end

  M.items[9001].cached = false
  ns.Ranking:Select(100, ns.db, true)
  M.items[9001].cached = true
  M.Fire(ns, "GET_ITEM_INFO_RECEIVED", 9001, true)
  local found
  for _, row in ipairs(ns.Ranking:Select(100, ns.db, true).rows) do
    if row.itemId == 9001 then found = row end
  end
  ok(found and found.price == 50000, "later item gets its value without waiting for the ranking cache to expire")
end)

test("prices: no value until the bind type is known, then decided correctly", function()
  local ns = fresh()
  _G.TSM_API = { GetCustomPriceValue = function() return 50000 end }
  M.items[9001].cached = false
  M.items[9001].bindType = 1
  local r = ns.Ranking:Select(100, ns.db, true)
  for _, row in ipairs(r and r.rows or {}) do
    ok(not (row.itemId == 9001 and row.price), "uncached item shows no value")
    ok(not (row.itemId == 9001 and row.primary.key == "market"), "uncached item is not a market row")
  end
  ok(M.requested and M.requested[9001], "item requested")
  -- arrives as bound: still no value
  M.items[9001].cached = true
  M.Fire(ns, "GET_ITEM_INFO_RECEIVED", 9001, true)
  r = ns.Ranking:Select(100, ns.db, true)
  for _, row in ipairs(r and r.rows or {}) do ok(not (row.itemId == 9001 and row.price), "bound item shows no value") end
  -- same flow for a tradable item: value appears once it loads
  local ns2 = fresh()
  _G.TSM_API = { GetCustomPriceValue = function() return 50000 end }
  M.items[9001].cached = false
  ns2.Ranking:Select(100, ns2.db, true)
  M.items[9001].cached = true
  M.Fire(ns2, "GET_ITEM_INFO_RECEIVED", 9001, true)
  local found
  for _, row in ipairs(ns2.Ranking:Select(100, ns2.db, true).rows) do if row.itemId == 9001 then found = row end end
  ok(found and found.price == 50000, "tradable item gets its value after loading")
end)

test("settings: nested corruption is reported as repaired", function()
  local ns = fresh()
  local S = ns.Settings
  local function rep(saved) local _, r = S.Sanitize(saved); return r end
  eq(rep({}), false, "empty table is clean")
  eq(rep({ sources = { observed = "yes" } }), true, "bad source flag")
  eq(rep({ sources = 5 }), true, "sources not a table")
  eq(rep({ categories = { darkmoon = 1 } }), true, "bad category flag")
  eq(rep({ wishlist = { [-3] = true } }), true, "bad wishlist id")
  eq(rep({ wishlist = "x" }), true, "wishlist not a table")
  eq(rep({ minimap = { hide = "no" } }), true, "bad minimap flag")
  eq(rep({ minimap = { minimapPos = 999 } }), true, "minimap position clamped")
  eq(rep({ minimap = { hide = true, minimapPos = 100 } }), false, "valid minimap")
end)

test("options window scales down only when the screen is too small", function()
  local ns = fresh()
  local F = ns.Options.FitScale
  eq(F(1920, 1080), 1)
  ok(F(1024, 600) < 1 and F(1024, 600) >= 0.6, "shrinks on a small screen")
  eq(F(400, 300), 0.6, "never below 0.6")
  eq(F(nil, nil), 1)
end)

test("shift press redraws via RefreshData once; repeated events stay single", function()
  local ns = fresh()
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  M.shift = true
  M.Fire(ns, "MODIFIER_STATE_CHANGED", "LSHIFT", 1)
  eq(GameTooltip.refreshes, 1)
  ok(has(GameTooltip, "Drop details")); eq(count(GameTooltip, "DropSense"), 1)
  M.Fire(ns, "MODIFIER_STATE_CHANGED", "LCTRL", 1)
  eq(GameTooltip.refreshes, 1, "other keys ignored")
  ns.Settings:Set("liveShift", false)
  M.Fire(ns, "MODIFIER_STATE_CHANGED", "RSHIFT", 0)
  eq(GameTooltip.refreshes, 1, "setting off")
end)

------------------------------------------------------------------------------------------------ UI
test("options window, native settings entry and minimap button", function()
  local ns = fresh({ libs = true })
  ok(M.settingsCategory, "native settings category registered")
  ok(M.iconRegistered and M.iconRegistered.name == "DropSense", "minimap icon registered")
  ns.Options:Toggle()
  ok(DropSenseOptionsFrame:IsShown())
  ns.Options:Refresh()
  ns.Options:Toggle()
  ok(not DropSenseOptionsFrame:IsShown())
  M.ldbObject.OnClick(nil, "RightButton")
  eq(ns.db.enabled, false)
  M.ldbObject.OnClick(nil, "RightButton")
  eq(ns.db.enabled, true)
  M.ldbObject.OnClick(nil, "LeftButton")
  ok(DropSenseOptionsFrame:IsShown())
  local tt = { AddLine = function() end }
  M.ldbObject.OnTooltipShow(tt)
  SlashCmdList.DROPSENSE("minimap"); eq(ns.db.minimap.hide, true); eq(M.iconShown, false)
  SlashCmdList.DROPSENSE("minimap"); eq(ns.db.minimap.hide, false)
end)

test("short view shows auction value next to the purpose", function()
  local ns = fresh()
  _G.Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function(_, id) if id == 5117 then return 1234 end end } } }
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "|cffb68cffDarkmoon Faire turn%-in|r  |cffc7c7cf12|r|TInterface\\MoneyFrame\\UI%-SilverIcon:12:12|t |cffeda55f34|r|TInterface\\MoneyFrame\\UI%-CopperIcon:12:12|t"), table.concat(lines(GameTooltip), "\n"))
  ns.Settings:Set("showValueCompact", false)
  M.SetUnit(GameTooltip, "mouseover")
  ok(not has(GameTooltip, "UI%-SilverIcon"), "value hidden when the option is off")
  ns.Settings:Set("showValueCompact", true); ns.Settings:Set("priceShow", false)
  M.SetUnit(GameTooltip, "mouseover")
  ok(not has(GameTooltip, "UI%-SilverIcon"), "value hidden when prices are off")
  _G.Auctionator = nil
end)

test("purpose labels are coloured by category, and can be plain", function()
  local ns = fresh()
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "|cffb68cffDarkmoon Faire turn%-in|r"), table.concat(lines(GameTooltip), "\n"))
  ns.Settings:Set("colorPurposes", false)
  M.SetUnit(GameTooltip, "mouseover")
  for _, l in ipairs(lines(GameTooltip)) do ok(not l:find("|cffb68cff", 1, true), "plain when turned off") end
  ok(has(GameTooltip, "Darkmoon Faire turn%-in"), "label still shown")
  local seen = {}
  for _, c in ipairs(ns.Settings.CATEGORIES) do
    ok(type(c.color) == "string" and #c.color == 6, c.key .. " has a colour")
    ok(not seen[c.color], c.key .. " colour is unique"); seen[c.color] = true
  end
end)

test("prices: coin text rounds and colours gold, silver and copper", function()
  local ns = fresh()
  eq(ns.Prices.Coins(1234), "|cffc7c7cf12|r|TInterface\\MoneyFrame\\UI-SilverIcon:12:12|t |cffeda55f34|r|TInterface\\MoneyFrame\\UI-CopperIcon:12:12|t")
  eq(ns.Prices.Coins(25049), "|cffffd1002|r|TInterface\\MoneyFrame\\UI-GoldIcon:12:12|t |cffc7c7cf50|r|TInterface\\MoneyFrame\\UI-SilverIcon:12:12|t")
  eq(ns.Prices.Coins(1234567), "|cffffd100123|r|TInterface\\MoneyFrame\\UI-GoldIcon:12:12|t")
  eq(ns.Prices.Coins(25049, true), "|cffffd1002|r|TInterface\\MoneyFrame\\UI-GoldIcon:12:12|t |cffc7c7cf50|r|TInterface\\MoneyFrame\\UI-SilverIcon:12:12|t |cffeda55f49|r|TInterface\\MoneyFrame\\UI-CopperIcon:12:12|t")
  eq(ns.Prices.Coins(5), "|cffeda55f5|r|TInterface\\MoneyFrame\\UI-CopperIcon:12:12|t")
  eq(ns.Prices.Coins(0), "")
end)

test("prices: automatic mode tries TSM first, then Auctionator", function()
  local ns = fresh()
  _G.TSM_API = { GetCustomPriceValue = function() return 900 end }
  _G.Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function() return 500 end } } }
  local p = ns.Prices:Get(4306)
  eq(p.provider, "TSM"); eq(p.unitCopper, 900)
  eq(ns.Prices:Available()[1], "tsm")
  _G.TSM_API = { GetCustomPriceValue = function() return nil end }
  ns.Prices:Invalidate()
  p = ns.Prices:Get(4306)
  eq(p.provider, "Auctionator"); eq(p.unitCopper, 500)
end)

test("prices: old Auctionator data adds a scan reminder, once in chat", function()
  local ns = fresh()
  local age = 5
  _G.Auctionator = { API = { v1 = {
    GetAuctionPriceByItemID = function(_, id) if id == 5117 then return 1234 end end,
    GetAuctionAgeByItemID = function() return age end } } }
  local printed = 0
  local realPrint = ns.Print
  ns.Print = function(msg) if tostring(msg):find("Auctionator prices") then printed = printed + 1 end end
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "scan the AH"), table.concat(lines(GameTooltip), "\n"))
  M.SetUnit(GameTooltip, "mouseover")
  eq(printed, 1, "chat note once per session")
  age = 1; ns.Prices:Invalidate(); ns.Ranking:Invalidate()
  M.SetUnit(GameTooltip, "mouseover")
  ok(not has(GameTooltip, "scan the AH"), "fresh data, no reminder")
  age = nil; ns.Prices:Invalidate(); ns.Ranking:Invalidate()
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "scan the AH"), "over 21 days counts as old")
  ns.Settings:Set("staleReminder", false)
  M.SetUnit(GameTooltip, "mouseover")
  ok(not has(GameTooltip, "scan the AH"), "reminder can be turned off")
  _G.TSM_API = { GetCustomPriceValue = function() return 1234 end }
  ns.Settings:Set("staleReminder", true); ns.Prices:Invalidate(); ns.Ranking:Invalidate()
  M.SetUnit(GameTooltip, "mouseover")
  ok(not has(GameTooltip, "scan the AH"), "TSM prices never trigger it")
  ns.Print = realPrint
end)

test("slider refresh does not write settings or a global guard", function()
  local ns = fresh()
  local writes = 0
  local slider = ns.Theme.Slider(UIParent, {
    label = "Test", get = function() return 2 end, set = function() writes = writes + 1 end,
    min = 1, max = 5,
  })
  function slider.track:SetValue(value) self:Fire("OnValueChanged", value) end
  slider:Refresh()
  eq(writes, 0)
  eq(_G.syncing, nil)
  slider.track:Fire("OnValueChanged", 3)
  eq(writes, 1)
end)

test("options controls: every switch, slider, dropdown and page works", function()
  local ns = fresh({ libs = true })
  ns.Options:Open()
  local f = DropSenseOptionsFrame
  for _, b in ipairs(f.nav) do b:Click(); eq(f.current, b.key); ok(f.pages[b.key]:IsShown(), b.key) end
  eq(f.dataAddonLink:GetText(), "https://www.curseforge.com/wow/addons/forever-drop-tables-data")
  local switches, sliders, dropdowns = 0, 0, 0
  for _, c in ipairs(f.controls) do
    if getmetatable(c) and c:GetScript("OnClick") then
      local before, hid = ns.Settings.revision, ns.db.minimap.hide
      c:Click()
      ok(ns.Settings.revision > before or ns.db.minimap.hide ~= hid, "switch changes a setting")
      c:Click()
      switches = switches + 1
    elseif rawget(c, "edit") then
      if c.label:GetText() == ns.L.OPT_THRESHOLD then
        c.edit:SetText("5"); c.edit:Fire("OnEnterPressed")
        eq(ns.db.priceThreshold, 500, "5 silver is stored as 500 copper")
        ok(c.readout:GetText():find("5|TInterface", 1, true) and c.readout:GetText():find("UI-SilverIcon", 1, true))
        c.edit:SetText("200"); c.edit:Fire("OnEnterPressed")
        ok(c.readout:GetText():find("2|TInterface", 1, true) and c.readout:GetText():find("UI-GoldIcon", 1, true))
        c.edit:SetText("1g 5s"); c.edit:Fire("OnEnterPressed")
        eq(ns.db.priceThreshold, 10500, "mixed coin input")
        c.track:Fire("OnValueChanged", 25)
        eq(ns.db.priceThreshold, 500, "5s has its own usable rail position")
        c.track:Fire("OnValueChanged", 500)
        eq(ns.db.priceThreshold, 10000, "1g is halfway along the rail")
        c.edit:SetText("8"); c.edit:Fire("OnEnterPressed")
        ok(c.readout:GetText():find("10|TInterface", 1, true), "round to the nearest 5 silver")
      else
        c.edit:SetText("4"); c.edit:Fire("OnEnterPressed")
      end
      sliders = sliders + 1
    elseif rawget(c, "items") then
      c.field:Click(); ok(c.menu:IsShown(), "menu opens")
      c.items[2]:Click(); ok(not c.menu:IsShown(), "menu closes")
      eq(ns.db.priceProvider, "auctionator")
      dropdowns = dropdowns + 1
    end
  end
  ok(switches >= 22, "switches found: " .. switches)
  eq(sliders, 4); eq(dropdowns, 1)
  eq(ns.db.compactLimit, 4); eq(ns.db.detailLimit, 10); eq(ns.db.priceThreshold, 1000)
  ns.Options:Refresh()
end)

test("no protected or auction actions are ever called", function()
  local ns = fresh({ libs = true })
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  M.shift = true; M.SetUnit(GameTooltip, "mouseover")
  ns.Options:Toggle()
  eq(M.protectedCalls, 0)
end)

test("localized item names come from the client", function()
  local ns = fresh()
  M.items[5117].name = "Pluma vibrante"
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Pluma vibrante"))
end)

------------------------------------------------------------------------------------------------ real data
test("compact sample warnings can be hidden while Shift retains the evidence", function()
  local d = synthetic()
  d.Observed[100] = { 17, 17, 17, 4306, 1 }
  d.Alternate[100] = { 8, 8, 8, 12840, 1 }
  local ns = fresh({ data = d, saved = { showChanceCompact = true } })
  hostile(100); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Silk Cloth.*limited sample"))
  ok(has(GameTooltip, "Scourgestone.*low sample"))
  ns.Settings:Set("showSampleWarningsCompact", false)
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Silk Cloth.*~5%.9%%"))
  ok(not has(GameTooltip, "limited sample") and not has(GameTooltip, "low sample"))
  M.shift = true
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "limited sample.*found in 1 of 17 opened"))
  ok(has(GameTooltip, "low sample.*found in 1 of 8 opened"))
end)

test("one-off drops show in both views with sample warnings", function()
  local d = synthetic()
  d.Observed[100] = { 60, 9, 9, 4306, 2, 9001, 1 }
  d.Alternate[100] = { 60, 17, 17, 12840, 1 }
  local ns = fresh({ data = d, saved = { minChance = 100, showSmallSampleLoot = false,
    showChanceCompact = true, categories = { gear = true } } })
  eq(ns.db.showSmallSampleLoot, nil)
  eq(ns.db.minChance, nil)
  hostile(100)
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Silk Cloth.*low sample"), "repeat drops in tiny samples still show")
  ok(has(GameTooltip, "Scourgestone.*limited sample"), "a 17-corpse sample is labeled")
  ok(has(GameTooltip, "Dull Sword.*low sample"), "tiny one-off appears with a warning")
  M.shift = true
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Dull Sword"), "tiny one-off also shown in Shift")
  ok(has(GameTooltip, "found in 2 of 9 opened"), "Shift explains the evidence for a repeat drop")
  M.shift = false
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Silk Cloth.*low sample"))
  ok(has(GameTooltip, "Dull Sword.*low sample"))
  ok(has(GameTooltip, "Scourgestone.*limited sample"))
  ok(has(GameTooltip, "Scourgestone.*~1%.7%%.*limited sample"), "limited sample shows an approximate rate")
  ok(has(GameTooltip, "Silk Cloth.*~3%.3%%.*low sample"), "low sample shows an approximate rate")
  ns.Settings:Set("showChanceCompact", false)
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Silk Cloth.*low sample") and not has(GameTooltip, "Silk Cloth.*%%"),
    "sample label stays visible when compact rates are turned off")
  M.shift = true
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "limited sample"), "details retain the sample context")
end)

test("release keeps personal samples but does not activate the recorder", function()
  local ns = fresh({ saved = { recordLoot = true, personalLoot = {
    build = 71309, mobs = { [100] = { opened = 2, items = { [4306] = 1 } } },
  } } })
  eq(ns.eventFrame.events.LOOT_OPENED, nil, "release registers no loot event")
  ns.Commands.Handle("record clear confirm")
  eq(ns.db.personalLoot.mobs[100].opened, 2, "release retains existing observations")
  eq(ns.Recorder:GetSample(100, 4306), nil)
end)

test("personal recorder counts verified solo corpse windows once and exports only aggregate data", function()
  local ns = fresh({ recorderPilot = true })
  local unitGuid = GUID(100)
  local sourceGuid, secondSource = unitGuid, unitGuid
  local grouped, instanced = false, false
  local build = "71309" -- synthetic client build for the test
  _G.GetBuildInfo = function() return "1.60.1", build end
  _G.IsInGroup = function() return grouped end
  _G.IsInInstance = function() return instanced end
  _G.GetNumLootItems = function() return 2 end
  _G.LOOT_SLOT_ITEM, _G.LOOT_SLOT_MONEY = 1, 2
  _G.GetLootSlotType = function(slot) return slot == 1 and LOOT_SLOT_ITEM or LOOT_SLOT_MONEY end
  _G.GetLootSlotLink = function() return "|Hitem:4306:0|h[Silk Cloth]|h" end
  _G.GetLootSourceInfo = function(slot) return slot == 1 and sourceGuid or secondSource end
  local function window(fromItem)
    M.units.softinteract = { guid = unitGuid, dead = true }
    M.Fire(ns, "LOOT_OPENED", false, fromItem)
  end
  window()
  eq(ns.Recorder:Export(100), nil, "opt-in")
  ns.Commands.Handle("record on")
  grouped = true; window(); grouped = false
  instanced = true; window(); instanced = false
  window(true)
  eq(ns.Recorder.lastWindow, "context", "item container skipped")
  secondSource = GUID(200); window(); secondSource = sourceGuid
  eq(ns.Recorder.lastWindow, "source", "mixed sources are reported")
  M.secret[sourceGuid] = true; window(); M.secret = {}
  eq(ns.Recorder:Export(100), nil, "reject ambiguous or restricted windows")
  window(); window()
  eq(ns.Recorder.lastWindow, "duplicate")
  eq(ns.Recorder:Export(100),
    '{"schema":1,"method":"solo_opened_corpse","build":71309,"npc":100,"opened":1,"items":{"4306":1}}')
  ns.Commands.Handle("record export 100")
  ok(ns.Recorder.frame:IsShown())
  eq(ns.Recorder.frame.export:GetText(), ns.Recorder:Export(100))
  build = "71310"
  unitGuid = unitGuid:gsub("ABCD", "ABCE")
  sourceGuid, secondSource = unitGuid, unitGuid
  window()
  eq(ns.db.personalLoot.mobs[100].opened, 1, "new client builds cannot contaminate the prior sample")
  eq(ns.Recorder:GetSample(100, 4306), nil, "old samples are not shown on a new build")
  local persisted = fresh({ saved = ns.db })
  eq(persisted.Recorder:Export(100), ns.Recorder:Export(100), "aggregate survives settings reload")
end)

test("real generated data loads; Vibrant Plume shows on Northspring Windcaller", function()
  collectgarbage("collect")
  local before = collectgarbage("count")
  M.units = {}; M.items = {}; M.shift = false; M.secret = {}
  items()
  local ns = load({})
  collectgarbage("collect")
  local after = collectgarbage("count")
  local m = ns.Database:GetManifest()
  ok(m.counts.observedNpcs > 2000, "observed npcs")
  ok(ns.Database:GetPurposes(5117)[1].n == 5)
  hostile(5366); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Vibrant Plume | Darkmoon Faire turn%-in"), table.concat(lines(GameTooltip), "\n"))
  io.write(("    [info] generated data + addon Lua memory: %.1f MiB (mock VM, Lua 5.1)\n"):format((after - before) / 1024))
end)

test("dungeon tooltip uses observed data and skips restricted or unknown enemies", function()
  M.units = {}; M.items = {}; M.shift = false; M.secret = {}
  items()
  local ns = load({})
  local previousInstance = IsInInstance
  local previousDead = UnitIsDead
  _G.IsInInstance = function() return true, "party" end
  hostile(4421, { guid = "Creature-0-4372-129-17-4421-0000ABCDEF" })
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Silk Cloth.*limited sample"), "instance GUID matches the shipped boss record")
  M.shift = true
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "found in 1 of 13 opened"), "instance uses the actual observed sample")

  GameTooltip:ClearLines()
  ns.Tooltip.OnUnit(GameTooltip, { guid = { secret = true } })
  eq(#GameTooltip.lines, 0, "restricted tooltip payload is skipped even with a readable unit GUID")

  _G.UnitIsDead = function() return { secret = true } end
  M.SetUnit(GameTooltip, "mouseover")
  eq(#GameTooltip.lines, 0, "restricted corpse state is skipped")
  _G.UnitIsDead = previousDead

  hostile(2147483647, { guid = "Creature-0-4372-129-17-2147483647-0000ABCDEF" })
  M.SetUnit(GameTooltip, "mouseover")
  eq(#GameTooltip.lines, 0, "unknown instance enemy stays quiet")
  _G.IsInInstance = previousInstance
  M.shift = false
end)

test("real Dread Swoop data shows crafting drops and priced gear with limited-sample labels", function()
  M.units = {}; M.items = {}; M.shift = false; M.secret = {}
  items()
  M.items[3404] = { name = "Buzzard Wing", quality = 1, classID = 7, subclassID = 8, cached = true }
  M.items[15354] = { name = "Headhunter's Cloak", quality = 2, classID = 4, cached = true, bindType = 2 }
  local ns = load({})
  _G.TSM_API = { GetCustomPriceValue = function(_, item)
    if item == "i:15354" then return 500 end
  end }
  ns.Settings:Set("priceThreshold", 500)
  ns.Settings:Set("showChanceCompact", true)
  hostile(4692); M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "Buzzard Wing.*limited sample"))
  ok(has(GameTooltip, "Headhunter's Cloak.*limited sample"))
  ok(has(GameTooltip, "Headhunter's Cloak.*~2%.9%%.*limited sample"), "one observation shows its rate and caveat")
  M.shift = true
  M.SetUnit(GameTooltip, "mouseover")
  ok(has(GameTooltip, "found in 13 of 28 opened"))
  ok(has(GameTooltip, "found in 1 of 28 opened"))
  _G.TSM_API = nil
end)

test("tooltip build timing (mock, informational)", function()
  local ns = fresh()
  hostile(200)
  local samples = {}
  for i = 1, 200 do
    ns.Ranking:Invalidate()
    local t0 = os.clock()
    M.SetUnit(GameTooltip, "mouseover")
    samples[i] = (os.clock() - t0) * 1000
  end
  table.sort(samples)
  io.write(("    [info] uncached 100-item NPC tooltip: median %.3f ms, p95 %.3f ms (mock VM, not a client measurement)\n")
    :format(samples[100], samples[190]))
end)

for _, t in ipairs(tests) do
  local okv, err = pcall(t.fn)
  if okv then passed = passed + 1; io.write("ok   ", t.name, "\n")
  else failed = failed + 1; io.write("FAIL ", t.name, "\n     ", tostring(err), "\n") end
end
io.write(("\n%d passed, %d failed\n"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
