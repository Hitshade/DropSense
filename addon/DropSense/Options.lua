-- Options window in BuffTap's style: banner header with status, icon sidebar, page headers, rounded cards,
-- pill switches, sliders and dropdowns, footer hint. Plus a small native Settings entry that opens it.
-- Built lazily on first open.
local _, ns = ...
local L = ns.L
local T = ns.Theme

local Options = {}
ns.Options = Options

local W, H = 920, 680
local HEADER, SIDEBAR, FOOTER = 132, 208, 32
local PAGE_X = SIDEBAR + 28
local PAGE_W = W - PAGE_X - 28
local CARD_PAD = 18
local INNER_W = PAGE_W - CARD_PAD * 2

local NAV = {
  { key = "general", text = L.NAV_GENERAL, icon = "NavTooltip", sub = L.PAGE_GENERAL_SUB },
  { key = "categories", text = L.NAV_CATEGORIES, icon = "NavCategories", sub = L.PAGE_CATEGORIES_SUB },
  { key = "prices", text = L.NAV_PRICES, icon = "NavPrices", sub = L.PAGE_PRICES_SUB },
  { key = "wishlist", text = L.NAV_WISHLIST, icon = "NavWishlist", sub = L.PAGE_WISHLIST_SUB },
  { key = "sources", text = L.NAV_SOURCES, icon = "NavSources", sub = L.PAGE_SOURCES_SUB },
}

local function setter(key) return function(v) ns.Settings:Set(key, v) end end
local function getter(key) return function() return ns.db[key] end end

local function card(parent, y, height, title)
  local c = T.Card(parent)
  c:SetPoint("TOPLEFT", 0, y)
  c:SetSize(PAGE_W, height)
  if title then
    c.title = T.Section(c, title)
    c.title:SetPoint("TOPLEFT", CARD_PAD, -16)
  end
  return c
end

-- Two-column grid of switches inside a card; returns the y below the last row.
local function switchGrid(f, c, y, rows)
  local colW = (INNER_W - 24) / 2
  for i, r in ipairs(rows) do
    local col = (i - 1) % 2
    local s = T.Switch(c, r[1], nil, r[2], r[3], colW)
    s:SetPoint("TOPLEFT", CARD_PAD + col * (colW + 24), y - math.floor((i - 1) / 2) * 32)
    if r[4] then -- legend dot in the category's tooltip colour
      local dot = s:CreateTexture(nil, "OVERLAY")
      dot:SetTexture(T.media .. "UIKnob")
      dot:SetSize(10, 10)
      dot:SetPoint("RIGHT", s, "RIGHT", -14, 0)
      dot:SetVertexColor(r[4][1], r[4][2], r[4][3], 1)
      s.label:SetPoint("RIGHT", s, "RIGHT", -32, 0)
      s.dot = dot
    end
    f.controls[#f.controls + 1] = s
  end
  return y - math.ceil(#rows / 2) * 32
end

local pages = {}

pages.general = function(page, f)
  local c1 = card(page, 0, 242, L.SEC_DISPLAY)
  switchGrid(f, c1, -42, {
    { L.OPT_SHIFT, getter("shiftExpand"), setter("shiftExpand") },
    { L.OPT_LIVE_SHIFT, getter("liveShift"), setter("liveShift") },
    { L.OPT_HINT, getter("showHint"), setter("showHint") },
    { L.OPT_CHANCE_COMPACT, getter("showChanceCompact"), setter("showChanceCompact") },
    { L.OPT_VALUE_COMPACT, getter("showValueCompact"), setter("showValueCompact") },
    { L.OPT_DEAD, getter("showDead"), setter("showDead") },
    { L.OPT_MINIMAP, function() return not ns.db.minimap.hide end, function(v) ns.Minimap:SetShown(v) end },
    { L.OPT_COLOR_PURPOSES, getter("colorPurposes"), setter("colorPurposes") },
    { L.OPT_ITEM_ICONS, getter("showItemIcons"), setter("showItemIcons") },
    { L.OPT_SORT_AUCTION_PRICE, getter("sortByAuctionPrice"), setter("sortByAuctionPrice") },
    { L.OPT_SAMPLE_WARNINGS_COMPACT, getter("showSampleWarningsCompact"), setter("showSampleWarningsCompact") },
  })
  local c2 = card(page, -254, 112, L.SEC_LIMITS)
  local sliders = {
    T.Slider(c2, { label = L.OPT_COMPACT_LIMIT, get = getter("compactLimit"), set = setter("compactLimit"), min = 3, max = 10,
                   step = 1, unit = L.UNIT_ITEMS, width = INNER_W }),
    T.Slider(c2, { label = L.OPT_DETAIL_LIMIT, get = getter("detailLimit"), set = setter("detailLimit"), min = 10, max = 40,
                   step = 1, unit = L.UNIT_ITEMS, width = INNER_W }),
  }
  for i, s in ipairs(sliders) do
    s:SetPoint("TOPLEFT", CARD_PAD, -40 - (i - 1) * 36)
    f.controls[#f.controls + 1] = s
  end
end

pages.categories = function(page, f)
  local rows = {}
  for _, cat in ipairs(ns.Settings.CATEGORIES) do
    rows[#rows + 1] = { L["CAT_" .. cat.key], function() return ns.db.categories[cat.key] end,
                        function(v) ns.Settings:SetCategory(cat.key, v) end, { ns.Settings.RGB(cat.key) } }
  end
  local c = card(page, 0, 42 + math.ceil(#rows / 2) * 32 + 56, L.SEC_CATEGORIES)
  local y = switchGrid(f, c, -42, rows)
  local note = T.Text(c, "Small", L.DESC_CATEGORIES)
  note:SetPoint("TOPLEFT", CARD_PAD, y - 12)
  note:SetWidth(INNER_W)
  note:SetWordWrap(true)
end

-- Reserve half the rail for 0-1g, the next quarter for 1-10g, and the rest for 10-100g.
local MONEY_POINTS = { { 0, 0 }, { 100, 500 }, { 1000, 750 }, { 10000, 1000 } }
local function moneyScale(value, input, output)
  for i = 2, #MONEY_POINTS do
    local a, b = MONEY_POINTS[i - 1], MONEY_POINTS[i]
    if value <= b[input] then
      local fraction = math.max(0, (value - a[input]) / (b[input] - a[input]))
      return a[output] + fraction * (b[output] - a[output])
    end
  end
  return MONEY_POINTS[#MONEY_POINTS][output]
end

local function moneyText(silver, goldUnit, silverUnit)
  local gold, rest = math.floor(silver / 100), silver % 100
  if gold == 0 then return rest .. silverUnit end
  if rest == 0 then return gold .. goldUnit end
  return gold .. goldUnit .. " " .. rest .. silverUnit
end

local function parseMoney(text)
  text = text:lower():match("^%s*(.-)%s*$")
  local gold, silver = text:match("^(%d+)%s*g%s*(%d+)%s*s$")
  if gold then return tonumber(gold) * 100 + tonumber(silver) end
  gold = text:match("^(%d+)%s*g$")
  if gold then return tonumber(gold) * 100 end
  return tonumber(text:match("^(%d+)%s*s?$"))
end

pages.prices = function(page, f)
  local c1 = card(page, 0, 214, L.SEC_PROVIDER)
  local labels = {}
  for _, k in ipairs(ns.Settings.PROVIDERS) do labels[k] = L["PROVIDER_" .. k] end
  local dd = T.Dropdown(c1, { label = L.OPT_PROVIDER, values = ns.Settings.PROVIDERS, labels = labels,
                              get = getter("priceProvider"), set = setter("priceProvider"), width = INNER_W })
  dd:SetPoint("TOPLEFT", CARD_PAD, -40)
  f.controls[#f.controls + 1] = dd
  local status = T.Text(c1, "Small", "")
  status:SetPoint("TOPLEFT", CARD_PAD + 210, -74)
  f.controls[#f.controls + 1] = { Refresh = function()
    local found = ns.Prices:Available()
    local names = {}
    for _, k in ipairs(found) do names[#names + 1] = L["PROVIDER_" .. k] end
    status:SetText(L.PROVIDER_STATUS:format(#names > 0 and table.concat(names, ", ") or L.PROVIDER_NONE))
  end }
  local sv = T.Switch(c1, L.OPT_VALUE_COMPACT, L.DESC_VALUE_COMPACT, getter("showValueCompact"), setter("showValueCompact"), INNER_W)
  sv:SetPoint("TOPLEFT", CARD_PAD, -100)
  f.controls[#f.controls + 1] = sv
  local ss = T.Switch(c1, L.OPT_STALE, L.DESC_STALE, getter("staleReminder"), setter("staleReminder"), INNER_W)
  ss:SetPoint("TOPLEFT", CARD_PAD, -150)
  f.controls[#f.controls + 1] = ss
  local c2 = card(page, -226, 180, L.SEC_THRESHOLD)
  local vendor = T.Switch(c2, L.OPT_VENDOR_VALUE, nil, getter("showVendorValue"), setter("showVendorValue"), 260)
  vendor:SetPoint("TOPRIGHT", -CARD_PAD, -10)
  f.controls[#f.controls + 1] = vendor
  local function threshold(label, key, y)
    local th = T.Slider(c2, { label = label, get = getter(key), set = setter(key),
                            min = 0, max = 10000, step = 5, editWidth = 96, width = INNER_W,
                            toDisplay = function(c) return c / 100 end,
                            fromDisplay = function(silver) return silver * 100 end,
                            format = function(v) return moneyText(v, "g", "s") end,
                            displayText = function(v)
                              return moneyText(v, "|TInterface\\MoneyFrame\\UI-GoldIcon:13:13|t",
                                "|TInterface\\MoneyFrame\\UI-SilverIcon:13:13|t")
                            end,
                            parse = parseMoney,
                            trackScale = {
                              toTrack = function(v) return moneyScale(v, 1, 2) end,
                              fromTrack = function(v) return moneyScale(v, 2, 1) end,
                            } })
    th:SetPoint("TOPLEFT", CARD_PAD, y)
    f.controls[#f.controls + 1] = th
  end
  threshold(L.OPT_THRESHOLD, "priceThreshold", -40)
  threshold(L.OPT_VENDOR_THRESHOLD, "vendorThreshold", -76)
  local note = T.Text(c2, "Small", L.DESC_THRESHOLD_INPUT .. " " .. L.DESC_VENDOR_VALUE .. " " .. L.DESC_PRICES)
  note:SetPoint("TOPLEFT", CARD_PAD, -114)
  note:SetWidth(INNER_W)
  note:SetWordWrap(true)
end

local WISH_ROWS = 8
pages.wishlist = function(page, f)
  local c = card(page, 0, 404, L.SEC_WISHLIST)
  local box = T.EditField(c, INNER_W - 112, 28)
  box:SetPoint("TOPLEFT", CARD_PAD, -40)
  local hint = T.Text(box, "Small", L.WISH_PLACEHOLDER)
  hint:SetPoint("LEFT", 10, 0)
  box:SetScript("OnTextChanged", function(self) hint:SetShown(self:GetText() == "") end)
  local add = T.Button(c, L.WISH_ADD, 100, "primary", 28)
  add:SetPoint("LEFT", box, "RIGHT", 12, 0)
  f.wishBox = box
  local count = T.Text(c, "Small", "")
  count:SetPoint("TOPRIGHT", -CARD_PAD, -16)
  count:SetJustifyH("RIGHT")
  local empty = T.Text(c, "Small", L.WISH_EMPTY)
  empty:SetPoint("TOPLEFT", CARD_PAD, -86)
  empty:SetWidth(INNER_W)
  local rows, offset = {}, 0
  for i = 1, WISH_ROWS do
    local r = CreateFrame("Frame", nil, c)
    r:SetSize(INNER_W, 32)
    r:SetPoint("TOPLEFT", CARD_PAD, -82 - (i - 1) * 36)
    r.box = T.Box(r, 6)
    r.box:SetFill(T.control, .55); r.box:SetBorder(T.border, .06)
    r.icon = T.Icon(r, "NavWishlist", 14, T.gold)
    r.icon:SetPoint("LEFT", 10, 0)
    r.text = T.Text(r, "Body", "")
    r.text:SetPoint("LEFT", 32, 0)
    r.remove = T.Button(r, L.WISH_REMOVE, 84, "danger", 24)
    r.remove:SetPoint("RIGHT", -4, 0)
    rows[i] = r
  end
  local function refresh()
    local ids = {}
    for id in pairs(ns.db.wishlist) do ids[#ids + 1] = id end
    table.sort(ids)
    offset = math.max(0, math.min(offset, #ids - WISH_ROWS))
    count:SetText(L.WISH_COUNT:format(#ids, ns.Settings.WISHLIST_CAP))
    empty:SetShown(#ids == 0)
    for i, r in ipairs(rows) do
      local id = ids[offset + i]
      if id then
        local name = ns.Compat.ItemInfo(id)
        r.text:SetText(name and ("%s  |cff8a8f99#%d|r"):format(name, id) or L.ITEM_FALLBACK:format(id))
        if not name then ns.Compat.RequestItem(id) end
        r.remove:SetScript("OnClick", function() ns.Settings:Untrack(id); refresh() end)
        r:Show()
      else
        r:Hide()
      end
    end
  end
  c:EnableMouseWheel(true)
  c:SetScript("OnMouseWheel", function(_, delta) offset = offset - delta; refresh() end)
  local function submit()
    local id = ns.Compat.ParseItemRef(box:GetText())
    if not id then ns.Print(L.MSG_BAD_ITEM) return end
    local ok, why = ns.Settings:Track(id)
    if not ok and why == "full" then ns.Print(L.MSG_WISH_FULL:format(ns.Settings.WISHLIST_CAP)) end
    box:SetText("")
    box:ClearFocus()
    refresh()
  end
  add:SetScript("OnClick", submit)
  box:SetScript("OnEnterPressed", submit)
  f.controls[#f.controls + 1] = { Refresh = refresh }
end

pages.sources = function(page, f)
  local c1 = card(page, 0, 158, L.SEC_EVIDENCE)
  local y = -40
  for _, r in ipairs({ { "observed", L.OPT_SRC_OBSERVED, L.DESC_OBSERVED },
                       { "alternate", L.OPT_SRC_ALTERNATE, L.DESC_ALTERNATE } }) do
    local s = T.Switch(c1, r[2], r[3], function() return ns.db.sources[r[1]] end,
      function(v) ns.Settings:SetSource(r[1], v) end, INNER_W)
    s:SetPoint("TOPLEFT", CARD_PAD, y)
    f.controls[#f.controls + 1] = s
    y = y - 48
  end
  local m = ns.Database:GetManifest()
  local cnt = m.counts or {}
  local c2 = card(page, -170, 232, L.SEC_DATASET)
  local installed = ns.Database:GetInstalledVersion()
  local stamp = T.Text(c2, "Tiny", L.DATASET_LINE:format(m.dataVersion or "?") .. "  |  " ..
    L.DATASET_DT:format(m.sources and m.sources.DT and m.sources.DT.dataAsOf or "?"))
  stamp:SetPoint("TOPRIGHT", -CARD_PAD, -16)
  stamp:SetJustifyH("RIGHT")
  local lines = {
    { "Body", installed and L.DATASET_PROVIDER:format(installed) or L.DATASET_BUNDLED },
    { "Tiny", L.DATASET_COUNTS:format(cnt.allNpcs or 0, (cnt.observedPairs or 0) + (cnt.alternatePairs or 0),
        cnt.purposeItems or 0) },
    { "Tiny", L.CREDIT_DT }, { "Tiny", L.CREDIT_EGL }, { "Tiny", L.CREDIT_FDB },
    { "Tiny", L.LIMITATIONS },
  }
  local prev
  for _, ln in ipairs(lines) do
    local fs = T.Text(c2, ln[1], ln[2])
    fs:SetWidth(INNER_W)
    fs:SetWordWrap(true)
    if prev then fs:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -4) else fs:SetPoint("TOPLEFT", CARD_PAD, -40) end
    prev = fs
  end
  local url = T.EditField(c2, INNER_W, 23)
  url:SetPoint("BOTTOMLEFT", CARD_PAD, 12)
  url:SetText(ns.Brand.dataAddonUrl)
  url:HookScript("OnEditFocusGained", function(self) self:HighlightText() end)
  url:SetScript("OnTextChanged", function(self, userInput)
    if userInput then self:SetText(ns.Brand.dataAddonUrl); self:HighlightText() end
  end)
  local label = T.Text(c2, "Tiny", L.DATASET_LINK)
  label:SetPoint("BOTTOMLEFT", url, "TOPLEFT", 0, 3)
  f.dataAddonLink = url
end

local function selectPage(f, key)
  f.current = key
  for _, n in ipairs(f.nav) do
    local on = n.key == key
    n.indicator:SetShown(on)
    n.box:SetFill(T.white, on and .06 or 0)
    n.box:SetBorder(T.white, on and .05 or 0)
    n.label:SetFontObject(T.Font(on and "NavActive" or "Nav"))
    local c = on and T.gold or T.muted
    n.icon:SetVertexColor(c[1], c[2], c[3], 1)
  end
  for k, p in pairs(f.pages) do p:SetShown(k == key) end
  Options:Refresh()
end

local function statusText()
  local cnt = (ns.Database:GetManifest().counts or {})
  local found = ns.Prices:Available()
  local names = {}
  for _, k in ipairs(found) do names[#names + 1] = L["PROVIDER_" .. k] end
  local prices = (not ns.db.priceShow or ns.db.priceProvider == "off") and L.STATUS_PRICES_OFF
    or (#names > 0 and table.concat(names, " + ") or L.PROVIDER_NONE)
  if not ns.db.enabled then return L.STATUS_PAUSED, L.STATUS_PRICES:format(prices) end
  local n = cnt.allNpcs or 0
  if type(BreakUpLargeNumbers) == "function" then n = BreakUpLargeNumbers(n) end
  return L.STATUS_READY:format(tostring(n)), L.STATUS_PRICES:format(prices)
end

function Options:Build()
  if self.frame then return self.frame end
  T.InitFonts()
  local f = CreateFrame("Frame", ns.Brand.frameName, UIParent)
  self.frame = f
  f:SetSize(W, H)
  f:SetPoint("CENTER")
  f:SetFrameStrata("DIALOG")
  f:SetToplevel(true)
  f:SetClampedToScreen(true)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  f:Hide()
  if UISpecialFrames then table.insert(UISpecialFrames, ns.Brand.frameName) end
  f.box = T.Box(f, 8)
  f.box:SetFill(T.window); f.box:SetBorder(T.white, .10)
  f.controls = {}

  -- header: banner art on the left, version / close / master switch / status on the right
  local banner = f:CreateTexture(nil, "ARTWORK")
  banner:SetTexture(T.media .. "DropSenseBanner")
  banner:SetSize(496, 124)
  banner:SetPoint("TOPLEFT", 10, -4)
  local close = T.CloseButton(f)
  close:SetPoint("TOPRIGHT", -14, -14)
  close:SetScript("OnClick", function() f:Hide() end)
  local ver = T.Text(f, "StatusMuted", "v" .. ns.Brand.version)
  ver:SetPoint("RIGHT", close, "LEFT", -12, 0)
  local master = T.Switch(f, L.OPT_ENABLED_SHORT, nil, getter("enabled"), function(v)
    ns.Settings:Set("enabled", v); Options:Refresh() end, 260, true)
  master:SetPoint("TOPRIGHT", -16, -54)
  f.controls[#f.controls + 1] = master
  local status = T.Text(f, "Status", "")
  status:SetPoint("TOPRIGHT", -16, -86)
  local status2 = T.Text(f, "StatusMuted", "")
  status2:SetPoint("TOPRIGHT", -16, -106)
  f.controls[#f.controls + 1] = { Refresh = function()
    local a, b = statusText()
    status:SetText(a); status2:SetText(b)
  end }
  local rule = T.Rule(f)
  rule:SetPoint("TOPLEFT", 1, -HEADER); rule:SetPoint("TOPRIGHT", -1, -HEADER); rule:SetHeight(1)

  -- sidebar with icons; hint and reset at the bottom
  local side = CreateFrame("Frame", nil, f)
  side:SetPoint("TOPLEFT", 1, -HEADER - 1)
  side:SetPoint("BOTTOMLEFT", 1, FOOTER + 1)
  side:SetWidth(SIDEBAR)
  T.Fill(side, T.sidebar)
  local sideRule = T.Rule(f)
  sideRule:SetPoint("TOPLEFT", side, "TOPRIGHT", 0, 0); sideRule:SetPoint("BOTTOMLEFT", side, "BOTTOMRIGHT", 0, 0)
  sideRule:SetWidth(1)
  f.nav, f.pages = {}, {}
  for i, n in ipairs(NAV) do
    local b = CreateFrame("Button", nil, side)
    b:SetSize(SIDEBAR - 24, 40)
    b:SetPoint("TOPLEFT", 12, -16 - (i - 1) * 46)
    b.key = n.key
    b.box = T.Box(b, 6)
    b.indicator = b:CreateTexture(nil, "ARTWORK")
    b.indicator:SetTexture("Interface\\Buttons\\WHITE8X8")
    b.indicator:SetVertexColor(T.gold[1], T.gold[2], T.gold[3], 1)
    b.indicator:SetPoint("TOPLEFT", 0, -9); b.indicator:SetPoint("BOTTOMLEFT", 0, 9); b.indicator:SetWidth(3)
    b.icon = T.Icon(b, n.icon, 18, T.muted)
    b.icon:SetPoint("LEFT", 16, 0)
    b.label = T.Text(b, "Nav", n.text)
    b.label:SetPoint("LEFT", 44, 0)
    b:SetScript("OnClick", function() selectPage(f, n.key) end)
    b:SetScript("OnEnter", function() if f.current ~= n.key then b.box:SetFill(T.white, .04) end end)
    b:SetScript("OnLeave", function() if f.current ~= n.key then b.box:SetFill(T.white, 0) end end)
    f.nav[i] = b

    local page = CreateFrame("Frame", nil, f)
    page:SetPoint("TOPLEFT", PAGE_X, -HEADER - 20)
    page:SetSize(PAGE_W, H - HEADER - FOOTER - 36)
    local icon = T.Icon(page, n.icon, 22, T.gold)
    icon:SetPoint("TOPLEFT", 0, -4)
    local title = T.Text(page, "PageTitle", n.text)
    title:SetPoint("LEFT", icon, "RIGHT", 12, 0)
    local sub = T.Text(page, "Sub", n.sub)
    sub:SetPoint("TOPLEFT", 34, -34)
    local prule = T.Rule(page)
    prule:SetPoint("TOPLEFT", 0, -60); prule:SetPoint("TOPRIGHT", 0, -60); prule:SetHeight(1)
    local body = CreateFrame("Frame", nil, page)
    body:SetPoint("TOPLEFT", 0, -74)
    body:SetSize(PAGE_W, H - HEADER - FOOTER - 110)
    if n.key == "prices" then
      local hs = T.Switch(page, L.OPT_PRICE_SHOW, nil, getter("priceShow"), function(v) ns.Settings:Set("priceShow", v); Options:Refresh() end, 280, true)
      hs:SetPoint("TOPRIGHT", 0, -6)
      f.controls[#f.controls + 1] = hs
    end
    pages[n.key](body, f)
    f.pages[n.key] = page
  end
  local reset = T.Button(side, L.RESET, SIDEBAR - 32, "danger", 30)
  reset:SetPoint("BOTTOMLEFT", 16, 16)
  reset:SetScript("OnClick", function(self)
    if self.armed then
      self.armed = nil
      self:SetText(L.RESET)
      ns.Settings:Reset()
      ns.Minimap:Refresh()
      Options:Refresh()
      ns.Print(L.MSG_RESET_DONE)
    else
      self.armed = true
      self:SetText(L.RESET_CONFIRM)
    end
  end)
  reset:HookScript("OnLeave", function(self) self.armed = nil; self:SetText(L.RESET) end)
  local sideHint = T.Text(side, "Tiny", L.SIDEBAR_HINT)
  sideHint:SetPoint("BOTTOMLEFT", reset, "TOPLEFT", 0, 12)
  sideHint:SetWidth(SIDEBAR - 32)
  sideHint:SetWordWrap(true)
  local sideRule2 = T.Rule(side)
  sideRule2:SetPoint("BOTTOMLEFT", sideHint, "TOPLEFT", 0, 12); sideRule2:SetWidth(SIDEBAR - 32); sideRule2:SetHeight(1)

  -- footer hint
  local fr = T.Rule(f)
  fr:SetPoint("BOTTOMLEFT", 1, FOOTER); fr:SetPoint("BOTTOMRIGHT", -1, FOOTER); fr:SetHeight(1)
  local foot = T.Text(f, "Tiny", L.FOOTER_HINT)
  foot:SetPoint("BOTTOM", 0, 11)
  foot:SetJustifyH("CENTER")

  -- shift-clicking an item while the wishlist box has focus inserts its link
  if type(hooksecurefunc) == "function" and type(ChatEdit_InsertLink) == "function" then
    hooksecurefunc("ChatEdit_InsertLink", function(link)
      local box = f.wishBox
      if box and box:IsVisible() and box:HasFocus() and type(link) == "string" then box:SetText(link) end
    end)
  end
  selectPage(f, "general")
  return f
end

function Options:Refresh()
  local f = self.frame
  if not f then return end
  for _, c in ipairs(f.controls) do if c.Refresh then c:Refresh() end end
end

-- Keeps the full window on screen: scale 1 where it fits, otherwise shrink to the parent's size (never below 0.6).
local FIT_MARGIN = 40
function Options.FitScale(parentW, parentH)
  if type(parentW) ~= "number" or type(parentH) ~= "number" or parentW <= 0 or parentH <= 0 then return 1 end
  local s = math.min(1, (parentW - FIT_MARGIN) / W, (parentH - FIT_MARGIN) / H)
  return math.max(0.6, s)
end

local function fit(f)
  local p = UIParent
  if not (p and p.GetWidth and p.GetHeight) then return end
  f:SetScale(Options.FitScale(p:GetWidth(), p:GetHeight()))
end

function Options:Toggle()
  local f = self:Build()
  if f:IsShown() then f:Hide() else self:Refresh(); fit(f); f:Show() end
end

function Options:Open()
  local f = self:Build()
  self:Refresh()
  fit(f)
  f:Show()
end

-- Native entry: a small canvas with one button. Feature-tested, modern Settings first.
function Options:Init()
  local panel = CreateFrame("Frame")
  panel.name = ns.Brand.name
  local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText(ns.Brand.name)
  local desc = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  desc:SetText(L.OPT_SUBTITLE)
  local open = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  open:SetSize(220, 26)
  open:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -16)
  open:SetText(L.OPEN_OPTIONS)
  open:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel.Close then pcall(SettingsPanel.Close, SettingsPanel, true)
    elseif InterfaceOptionsFrame then InterfaceOptionsFrame:Hide() end
    Options:Open()
  end)
  self.panel = panel
  if Settings and type(Settings.RegisterCanvasLayoutCategory) == "function" and type(Settings.RegisterAddOnCategory) == "function" then
    local ok, category = pcall(Settings.RegisterCanvasLayoutCategory, panel, ns.Brand.name)
    if ok and category then
      pcall(Settings.RegisterAddOnCategory, category)
      self.category = category
      return
    end
  end
  if type(InterfaceOptions_AddCategory) == "function" then pcall(InterfaceOptions_AddCategory, panel) end
end
