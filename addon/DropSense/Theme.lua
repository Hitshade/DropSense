-- Visual language shared with BuffTap's options: dark layered surfaces, rounded cards, gold accent, Inter type,
-- pill switches with round knobs, rail sliders and field-style dropdowns. All textures are DropSense's own
-- (drawn by tools/art/make_art.py); Inter ships under the SIL Open Font License (Media/Fonts/OFL-Inter.txt).
local _, ns = ...

local MEDIA = "Interface\\AddOns\\DropSense\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"

local T = {
  media = MEDIA,
  window = { .043, .047, .055, .985 }, header = { .035, .038, .045, 1 }, sidebar = { .035, .038, .045, 1 },
  card = { .067, .072, .084, 1 }, control = { .110, .118, .136, 1 }, field = { .028, .031, .038, 1 },
  border = { 1, 1, 1, .09 }, rule = { 1, 1, 1, .07 }, gold = { .91, .71, .36, 1 }, goldHi = { 1, .80, .45, 1 },
  text = { .86, .88, .91, 1 }, muted = { .55, .59, .64, 1 }, white = { 1, 1, 1, 1 }, danger = { .92, .38, .34, 1 },
  blue = { .30, .74, 1, 1 },
}
ns.Theme = T

---------------------------------------------------------------------------------------------------- fonts
local fonts = {}
local function font(key, weight, size, color, justify, flat)
  local name = "DropSenseFont" .. key
  local f = CreateFont(name)
  f:SetFont(MEDIA .. "Fonts\\Inter-" .. weight .. ".ttf", size, "")
  if not f:GetFont() then
    local file = (GameFontNormal and GameFontNormal:GetFont()) or STANDARD_TEXT_FONT
    if file then f:SetFont(file, size + 1, "") end
  end
  f:SetTextColor(color[1], color[2], color[3], color[4] or 1)
  if flat then f:SetShadowColor(0, 0, 0, 0); f:SetShadowOffset(0, 0)
  else f:SetShadowColor(0, 0, 0, .5); f:SetShadowOffset(1, -1) end
  f:SetJustifyH(justify or "LEFT")
  fonts[key] = name
  return f
end

local IDLE, DARK = { .68, .71, .76, 1 }, { .06, .065, .08, 1 }
function T.InitFonts()
  if fonts.Body then return end
  font("PageTitle", "SemiBold", 21, T.white)
  font("Title", "SemiBold", 16, T.white)
  font("Sub", "Regular", 12, T.muted)
  font("Section", "Bold", 11, T.gold)
  font("Body", "Medium", 13, T.text)
  font("Small", "Regular", 12, T.muted)
  font("Tiny", "Regular", 11, T.muted)
  font("Status", "Medium", 13, T.white, "RIGHT")
  font("StatusMuted", "Regular", 11, T.muted, "RIGHT")
  font("Value", "Medium", 12, T.text, "CENTER")
  font("Nav", "Medium", 13, IDLE)
  font("NavActive", "SemiBold", 13, T.white)
  font("Button", "Medium", 12, T.text, "CENTER")
  font("ButtonDark", "Bold", 12, DARK, "CENTER", true)
  font("Field", "Medium", 12, T.text)
end

function T.Font(key) return fonts[key] or "GameFontHighlight" end

function T.Text(parent, fontKey, text, layer)
  local fs = parent:CreateFontString(nil, layer or "OVERLAY")
  fs:SetFontObject(T.Font(fontKey))
  fs:SetJustifyH("LEFT")
  fs:SetText(text or "")
  return fs
end

---------------------------------------------------------------------------------------------------- shapes
local function tex(owner, layer, sub, file)
  local t = owner:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
  t:SetTexture(file or WHITE)
  return t
end

function T.Fill(frame, color, layer, sub)
  local t = tex(frame, layer, sub)
  t:SetAllPoints(frame)
  t:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
  return t
end

function T.Rule(parent, color)
  local t = tex(parent, "BORDER")
  color = color or T.rule
  t:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
  return t
end

-- Rounded box: four quarter-disc corners plus three fill bands, and a 1 px ring drawn on top.
local QUAD = { TL = { 0, .5, 0, .5 }, TR = { .5, 1, 0, .5 }, BL = { 0, .5, .5, 1 }, BR = { .5, 1, .5, 1 } }
local Box = {}
Box.__index = Box

function T.Box(frame, radius, layer)
  radius = radius == 6 and 6 or 8
  local b = setmetatable({ fill = {}, ring = {} }, Box)
  layer = layer or "BACKGROUND"
  for c, q in pairs(QUAD) do
    local f = tex(frame, layer, 0, MEDIA .. "UICornerFill"); f:SetTexCoord(q[1], q[2], q[3], q[4]); f:SetSize(radius, radius)
    local r = tex(frame, layer, 1, MEDIA .. "UIRing" .. radius); r:SetTexCoord(q[1], q[2], q[3], q[4]); r:SetSize(radius, radius)
    b.fill[c], b.ring[c] = f, r
  end
  for _, k in ipairs({ "top", "mid", "bottom" }) do b.fill[k] = tex(frame, layer, 0) end
  for _, k in ipairs({ "top", "bottom", "left", "right" }) do b.ring[k] = tex(frame, layer, 1) end
  local f, g = b.fill, b.ring
  for _, set in ipairs({ f, g }) do
    set.TL:SetPoint("TOPLEFT", frame, "TOPLEFT"); set.TR:SetPoint("TOPRIGHT", frame, "TOPRIGHT")
    set.BL:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT"); set.BR:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT")
  end
  f.top:SetPoint("TOPLEFT", f.TL, "TOPRIGHT"); f.top:SetPoint("BOTTOMRIGHT", f.TR, "BOTTOMLEFT")
  f.mid:SetPoint("TOPLEFT", f.TL, "BOTTOMLEFT"); f.mid:SetPoint("BOTTOMRIGHT", f.BR, "TOPRIGHT")
  f.bottom:SetPoint("TOPLEFT", f.BL, "TOPRIGHT"); f.bottom:SetPoint("BOTTOMRIGHT", f.BR, "BOTTOMLEFT")
  g.top:SetPoint("TOPLEFT", g.TL, "TOPRIGHT"); g.top:SetPoint("TOPRIGHT", g.TR, "TOPLEFT"); g.top:SetHeight(1)
  g.bottom:SetPoint("BOTTOMLEFT", g.BL, "BOTTOMRIGHT"); g.bottom:SetPoint("BOTTOMRIGHT", g.BR, "BOTTOMLEFT"); g.bottom:SetHeight(1)
  g.left:SetPoint("TOPLEFT", g.TL, "BOTTOMLEFT"); g.left:SetPoint("BOTTOMLEFT", g.BL, "TOPLEFT"); g.left:SetWidth(1)
  g.right:SetPoint("TOPRIGHT", g.TR, "BOTTOMRIGHT"); g.right:SetPoint("BOTTOMRIGHT", g.BR, "TOPRIGHT"); g.right:SetWidth(1)
  return b
end

function Box:SetFill(c, a) for _, t in pairs(self.fill) do t:SetVertexColor(c[1], c[2], c[3], a or c[4] or 1) end end
function Box:SetBorder(c, a) for _, t in pairs(self.ring) do t:SetVertexColor(c[1], c[2], c[3], a or c[4] or 1) end end

-- Horizontal capsule in three slices so the caps stay round at any width.
function T.Pill(owner, layer, sub)
  local p = { parts = {} }
  for _, k in ipairs({ "l", "m", "r" }) do p[k] = tex(owner, layer, sub, MEDIA .. "UIPill"); p.parts[#p.parts + 1] = p[k] end
  p.l:SetTexCoord(0, .25, 0, 1); p.m:SetTexCoord(.25, .75, 0, 1); p.r:SetTexCoord(.75, 1, 0, 1)
  function p:Place(anchor, x, y, w, h)
    local cap = h / 2
    w = math.max(w, h)
    self.l:ClearAllPoints(); self.l:SetPoint("LEFT", anchor, "LEFT", x, y); self.l:SetSize(cap, h)
    self.r:ClearAllPoints(); self.r:SetPoint("LEFT", anchor, "LEFT", x + w - cap, y); self.r:SetSize(cap, h)
    self.m:ClearAllPoints(); self.m:SetPoint("TOPLEFT", self.l, "TOPRIGHT"); self.m:SetPoint("BOTTOMRIGHT", self.r, "BOTTOMLEFT")
  end
  function p:Color(c, a) for _, t in ipairs(self.parts) do t:SetVertexColor(c[1], c[2], c[3], a or c[4] or 1) end end
  return p
end

function T.Icon(parent, name, size, color, layer)
  local t = tex(parent, layer or "ARTWORK", 0, MEDIA .. name)
  t:SetSize(size, size)
  color = color or T.white
  t:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
  return t
end

---------------------------------------------------------------------------------------------------- surfaces
function T.Card(parent)
  local c = CreateFrame("Frame", nil, parent)
  c.box = T.Box(c, 8)
  c.box:SetFill(T.card)
  c.box:SetBorder(T.border, .07)
  return c
end

function T.Section(parent, text)
  return T.Text(parent, "Section", text and text:upper() or "")
end

-- Button: "default", "primary" (gold, dark text) or "danger" (red outline on hover).
function T.Button(parent, text, width, variant, height)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(width or 110, height or 28)
  b.variant = variant or "default"
  b.box = T.Box(b, 6)
  local fs = b:CreateFontString(nil, "OVERLAY")
  fs:SetFontObject(T.Font(b.variant == "primary" and "ButtonDark" or "Button"))
  fs:SetPoint("CENTER")
  b:SetFontString(fs)
  b:SetText(text or "")
  function b:Paint(hover)
    if self.variant == "primary" then
      self.box:SetFill(hover and T.goldHi or T.gold); self.box:SetBorder(T.gold, 0)
    else
      self.box:SetFill(T.control, 1)
      if hover then self.box:SetBorder(self.variant == "danger" and T.danger or T.gold, .8)
      else self.box:SetBorder(T.border, .10) end
    end
  end
  b:SetScript("OnEnter", function(self) self:Paint(true) end)
  b:SetScript("OnLeave", function(self) self:Paint(false) end)
  b:Paint(false)
  return b
end

function T.CloseButton(parent)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(30, 30)
  b.box = T.Box(b, 6)
  b.box:SetFill(T.control); b.box:SetBorder(T.border, .10)
  local g = T.Icon(b, "UIClose", 14, T.text, "OVERLAY")
  g:SetPoint("CENTER")
  b:SetScript("OnEnter", function() b.box:SetBorder(T.gold, .8); g:SetVertexColor(1, 1, 1, 1) end)
  b:SetScript("OnLeave", function() b.box:SetBorder(T.border, .10); g:SetVertexColor(T.text[1], T.text[2], T.text[3], 1) end)
  return b
end

---------------------------------------------------------------------------------------------------- switch
-- Pill switch (34x18, round knob) with a label to the right, or to the left when rightAligned.
function T.Switch(parent, label, desc, get, set, width, rightAligned)
  local row = CreateFrame("Button", nil, parent)
  row:SetSize(width or 300, desc and 42 or 26)
  local holder = CreateFrame("Frame", nil, row)
  holder:SetSize(34, 18)
  if rightAligned then holder:SetPoint("TOPRIGHT", 0, -4) else holder:SetPoint("TOPLEFT", 0, -4) end
  local track = T.Pill(holder, "ARTWORK", 0)
  track:Place(holder, 0, 0, 34, 18)
  local knob = tex(holder, "OVERLAY", 0, T.media .. "UIKnob")
  knob:SetSize(16, 16)
  row.label = T.Text(row, "Body", label)
  if rightAligned then
    row.label:SetPoint("RIGHT", holder, "LEFT", -10, 0)
    row.label:SetJustifyH("RIGHT")
  else
    row.label:SetPoint("LEFT", holder, "RIGHT", 12, 0)
    row.label:SetPoint("RIGHT", row, "RIGHT", 0, 0)
  end
  row.label:SetWordWrap(false)
  if desc then
    row.desc = T.Text(row, "Small", desc)
    row.desc:SetPoint("TOPLEFT", holder, "BOTTOMLEFT", 46, -4)
    row.desc:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    row.desc:SetWordWrap(true)
  end
  function row:Refresh()
    local on = get() and true or false
    knob:ClearAllPoints()
    if on then
      track:Color(self.hover and T.goldHi or T.gold)
      knob:SetVertexColor(1, 1, 1, 1)
      knob:SetPoint("RIGHT", holder, "RIGHT", -1, 0)
    else
      track:Color(T.white, self.hover and .22 or .14)
      knob:SetVertexColor(.62, .65, .70, 1)
      knob:SetPoint("LEFT", holder, "LEFT", 1, 0)
    end
  end
  row:SetScript("OnClick", function(self) set(not get()); self:Refresh() end)
  row:SetScript("OnEnter", function(self) self.hover = true; self:Refresh() end)
  row:SetScript("OnLeave", function(self) self.hover = false; self:Refresh() end)
  row:Refresh()
  return row
end

---------------------------------------------------------------------------------------------------- field
local function editField(parent, width, height)
  local e = CreateFrame("EditBox", nil, parent)
  e:SetSize(width, height or 26)
  e:SetAutoFocus(false)
  e:SetFontObject(T.Font("Field"))
  e:SetTextInsets(8, 8, 0, 0)
  e.box = T.Box(e, 6)
  e.box:SetFill(T.field); e.box:SetBorder(T.border, .10)
  e:SetScript("OnEditFocusGained", function(self) self.box:SetBorder(T.gold, .9) end)
  e:SetScript("OnEditFocusLost", function(self) self.box:SetBorder(T.border, .10) end)
  e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  return e
end
T.EditField = editField

---------------------------------------------------------------------------------------------------- slider
-- Label | value field | rail with gold fill and round thumb. Values are shown and typed in display units
-- (toDisplay/fromDisplay convert to the stored setting).
function T.Slider(parent, opts)
  local row = CreateFrame("Frame", nil, parent)
  row:SetSize(opts.width or 560, 30)
  row.label = T.Text(row, "Body", opts.label)
  row.label:SetPoint("LEFT", 0, 0)
  local toD = opts.toDisplay or function(v) return v end
  local fromD = opts.fromDisplay or function(v) return v end
  local lo, hi, step = opts.min, opts.max, opts.step or 1
  local scale = opts.trackScale
  local trackLo, trackHi, trackStep = lo, hi, step
  if scale then trackLo, trackHi, trackStep = 0, 1000, 1 end
  local edit = editField(row, opts.editWidth or 64, 26)
  edit:SetPoint("LEFT", opts.labelWidth or 210, 0)
  edit:SetJustifyH("CENTER")
  edit:SetTextInsets(6, 6, 0, 0)
  -- The unit sits outside the field, in its own column, so it can never overlap the number.
  local gap = 16
  if opts.unit then
    local u = T.Text(row, "Small", opts.unit)
    u:SetPoint("LEFT", edit, "RIGHT", 8, 0)
    u:SetJustifyH("LEFT")
    u:SetWidth(40)
    row.unit = u
    gap = 56
  end
  local track = CreateFrame("Slider", nil, row)
  track:SetPoint("LEFT", edit, "RIGHT", gap, 0)
  track:SetPoint("RIGHT", row, "RIGHT", -4, 0)
  track:SetHeight(18)
  track:SetOrientation("HORIZONTAL")
  track:SetMinMaxValues(trackLo, trackHi)
  track:SetValueStep(trackStep)
  if track.SetObeyStepOnDrag then track:SetObeyStepOnDrag(true) end
  local rail, fill = T.Pill(track, "BACKGROUND", 0), T.Pill(track, "ARTWORK", 0)
  rail:Color(T.white, .10); fill:Color(T.gold)
  local thumb = tex(track, "OVERLAY", 0, T.media .. "UIKnob")
  thumb:SetSize(16, 16)
  thumb:SetVertexColor(T.gold[1], T.gold[2], T.gold[3], 1)
  track:SetThumbTexture(thumb)
  local function clamp(v)
    v = math.floor((v - lo) / step + .5) * step + lo
    if v < lo then v = lo elseif v > hi then v = hi end
    return v
  end
  local function paint(v)
    local w = track:GetWidth()
    w = (type(w) == "number" and w > 16) and w or 200
    rail:Place(track, 0, 0, w, 4)
    local position = scale and scale.toTrack(v) or v
    fill:Place(track, 0, 0, 8 + (w - 16) * math.max(0, math.min(1, (position - trackLo) / (trackHi - trackLo))), 4)
  end
  local function fmt(v)
    if opts.format then return opts.format(v) end
    return (v == math.floor(v)) and tostring(v) or ("%.1f"):format(v)
  end
  if opts.displayText then
    row.readout = T.Text(edit, "Field", "")
    row.readout:SetPoint("CENTER")
    edit:HookScript("OnEditFocusGained", function(self)
      row.readout:Hide()
      self:SetText(fmt(toD(opts.get())))
      self:HighlightText()
    end)
    edit:HookScript("OnEditFocusLost", function() row:Refresh() end)
  end
  local function showValue(v)
    if edit:HasFocus() then return end
    if opts.displayText then
      edit:SetText("")
      row.readout:SetText(opts.displayText(v))
      row.readout:Show()
    else
      edit:SetText(fmt(v))
    end
  end
  local syncing = false
  function row:Refresh()
    local v = toD(opts.get())
    if type(v) ~= "number" then v = lo end
    syncing = true
    track:SetValue(scale and scale.toTrack(v) or v)
    syncing = false
    showValue(v)
    paint(v)
  end
  track:SetScript("OnValueChanged", function(_, v)
    if syncing or type(v) ~= "number" then return end
    v = clamp(scale and scale.fromTrack(v) or v)
    opts.set(fromD(v))
    showValue(v)
    paint(v)
  end)
  track:SetScript("OnSizeChanged", function() row:Refresh() end)
  edit:SetScript("OnEnterPressed", function(self)
    local text = self:GetText() or ""
    local v
    if opts.parse then v = opts.parse(text) else v = tonumber(text:match("[%d%.]+")) end
    if v then opts.set(fromD(clamp(v))) end
    self:ClearFocus()
    row:Refresh()
  end)
  edit:SetScript("OnEscapePressed", function(self) self:ClearFocus(); row:Refresh() end)
  row.edit, row.track = edit, track
  row:Refresh()
  return row
end

---------------------------------------------------------------------------------------------------- dropdown
-- Field-style dropdown: current choice, chevron, gold outline while open, menu below.
function T.Dropdown(parent, opts)
  local row = CreateFrame("Frame", nil, parent)
  row:SetSize(opts.width or 560, 30)
  row.label = T.Text(row, "Body", opts.label)
  row.label:SetPoint("LEFT", 0, 0)
  local field = CreateFrame("Button", nil, row)
  field:SetPoint("LEFT", opts.labelWidth or 210, 0)
  field:SetSize(opts.fieldWidth or 240, 28)
  field.box = T.Box(field, 6)
  field.box:SetFill(T.field); field.box:SetBorder(T.border, .10)
  local text = T.Text(field, "Field", "")
  text:SetPoint("LEFT", 12, 0)
  local chev = T.Icon(field, "UIChevron", 14, T.muted, "OVERLAY")
  chev:SetPoint("RIGHT", -10, 0)
  local menu = CreateFrame("Frame", nil, field)
  menu:SetFrameStrata("FULLSCREEN_DIALOG")
  menu:SetPoint("TOPLEFT", field, "BOTTOMLEFT", 0, -4)
  menu:SetSize(opts.fieldWidth or 240, #opts.values * 26 + 8)
  menu.box = T.Box(menu, 6)
  menu.box:SetFill(T.control); menu.box:SetBorder(T.gold, .5)
  menu:EnableMouse(true)
  menu:Hide()
  local items = {}
  for i, key in ipairs(opts.values) do
    local b = CreateFrame("Button", nil, menu)
    b:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 26)
    b:SetSize((opts.fieldWidth or 240) - 8, 26)
    b.hl = T.Fill(b, T.white, "BACKGROUND"); b.hl:SetVertexColor(1, 1, 1, 0)
    b.text = T.Text(b, "Field", opts.labels[key] or key)
    b.text:SetPoint("LEFT", 8, 0)
    b.mark = T.Icon(b, "UISparkle", 12, T.gold, "OVERLAY")
    b.mark:SetPoint("RIGHT", -8, 0)
    b:SetScript("OnEnter", function() b.hl:SetVertexColor(1, 1, 1, .06) end)
    b:SetScript("OnLeave", function() b.hl:SetVertexColor(1, 1, 1, 0) end)
    b:SetScript("OnClick", function() opts.set(key); menu:Hide(); row:Refresh() end)
    b.key = key
    items[i] = b
  end
  menu:SetScript("OnHide", function() field.box:SetBorder(T.border, .10) end)
  field:SetScript("OnClick", function()
    if menu:IsShown() then menu:Hide() else menu:Show(); field.box:SetBorder(T.gold, .9) end
  end)
  field:SetScript("OnEnter", function() if not menu:IsShown() then field.box:SetBorder(T.gold, .6) end end)
  field:SetScript("OnLeave", function() if not menu:IsShown() then field.box:SetBorder(T.border, .10) end end)
  function row:Refresh()
    local cur = opts.get()
    text:SetText(opts.labels[cur] or tostring(cur))
    for _, b in ipairs(items) do b.mark:SetShown(b.key == cur) end
  end
  row.menu, row.items, row.field = menu, items, field
  row:Refresh()
  return row
end
