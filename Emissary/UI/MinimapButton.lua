-- The button on the minimap: left click for the window, right click for the panel.
local E = Emissary
local L = E.L

local MinimapButton = {}
E.MinimapButton = MinimapButton

local function place(button)
  local angle = math.rad(EmissaryDB.config.minimap.angle)
  local radius = Minimap:GetWidth() / 2 + 6
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function follow(button)
  local x, y = GetCursorPosition()
  local scale = Minimap:GetEffectiveScale()
  local cx, cy = Minimap:GetCenter()
  EmissaryDB.config.minimap.angle = math.floor(math.deg(math.atan2(y / scale - cy, x / scale - cx)))
  place(button)
end

local function create()
  local button = CreateFrame("Button", nil, Minimap)
  button:SetSize(31, 31)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  local icon = button:CreateTexture(nil, "BACKGROUND")
  icon:SetSize(20, 20)
  icon:SetPoint("CENTER", button, "CENTER", 0, 0)
  icon:SetTexture("Interface\\Icons\\Achievement_Zone_Darnassus")
  icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  button:RegisterForDrag("LeftButton")
  button:SetScript("OnClick", function(_, mouse)
    if mouse == "RightButton" then E.MiniPanel.Toggle() else E.Window.Toggle() end
  end)
  -- Only while the button is being dragged.
  button:SetScript("OnDragStart", function() button:SetScript("OnUpdate", follow) end)
  button:SetScript("OnDragStop", function() button:SetScript("OnUpdate", nil) end)
  E.Theme.Tooltip(button, function(tip)
    tip:SetText(L.ADDON_NAME)
    tip:AddLine(L.BUTTON_LEFT, 1, 1, 1)
    tip:AddLine(L.BUTTON_RIGHT, 1, 1, 1)
  end)
  place(button)
  return button
end

function MinimapButton.Refresh()
  local hidden = EmissaryDB.config.minimap.hide
  if not hidden then MinimapButton.button = MinimapButton.button or create() end
  if MinimapButton.button then MinimapButton.button:SetShown(not hidden) end
end

function MinimapButton.Toggle()
  local config = EmissaryDB.config.minimap
  config.hide = not config.hide
  MinimapButton.Refresh()
end

E:On("EMISSARY_READY", MinimapButton.Refresh)
