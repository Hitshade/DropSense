-- Minimap button through LibDataBroker + LibDBIcon (embedded, optional at runtime).
local _, ns = ...
local L = ns.L

local Minimap = {}
ns.Minimap = Minimap

function Minimap:Init()
  local stub = LibStub
  local ldb = stub and stub("LibDataBroker-1.1", true)
  local icon = stub and stub("LibDBIcon-1.0", true)
  if not (ldb and icon) then return end
  self.icon = icon
  self.launcher = ldb:NewDataObject(ns.Brand.name, {
    type = "launcher",
    text = ns.Brand.name,
    icon = ns.Brand.icon,
    OnClick = function(_, button)
      if button == "RightButton" then
        ns.Settings:Set("enabled", not ns.db.enabled)
        ns.Options:Refresh()
        ns.Print(ns.db.enabled and L.STATE_ON or L.STATE_OFF)
      else
        ns.Options:Toggle()
      end
    end,
    OnTooltipShow = function(tt)
      if not tt or not tt.AddLine then return end
      tt:AddLine(ns.Brand.name .. " " .. ns.Brand.version, 0.91, 0.71, 0.36)
      tt:AddLine(ns.db.enabled and L.STATE_ON or L.STATE_OFF, 1, 1, 1)
      tt:AddLine(L.MINIMAP_TIP_LEFT, 0.7, 0.7, 0.7)
      tt:AddLine(L.MINIMAP_TIP_RIGHT, 0.7, 0.7, 0.7)
    end,
  })
  icon:Register(ns.Brand.name, self.launcher, ns.db.minimap)
end

function Minimap:SetShown(show)
  ns.db.minimap.hide = not show
  if self.icon then
    if show then self.icon:Show(ns.Brand.name) else self.icon:Hide(ns.Brand.name) end
  end
  ns.Options:Refresh()
end

function Minimap:Refresh()
  if not self.icon then return end
  -- after a settings reset the saved table is new; point LibDBIcon at it again
  if self.icon.Refresh then self.icon:Refresh(ns.Brand.name, ns.db.minimap) end
end
