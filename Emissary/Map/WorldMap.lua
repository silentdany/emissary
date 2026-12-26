-- Our markers on the world map. They are our own frames laid on its canvas:
-- nothing of the game's map is replaced.
local E = Emissary

local WorldMap = { SIZE = 20, markers = {} }
E.WorldMap = WorldMap

local function place(canvas, scale)
  local width, height = canvas:GetWidth(), canvas:GetHeight()
  for _, marker in ipairs(WorldMap.markers) do
    if marker.point then
      marker:SetScale(1 / scale) -- the same size at every zoom
      marker:ClearAllPoints()
      marker:SetPoint("CENTER", canvas, "TOPLEFT", marker.point.x * width * scale, -marker.point.y * height * scale)
    end
  end
end

function WorldMap.Refresh()
  local frame = WorldMapFrame
  if not (WorldMap.hooked and E.ready and frame:IsShown()) then return end
  local canvas = frame:GetCanvas()
  local points = EmissaryDB.config.worldMap and E.Points.On(frame:GetMapID()) or {}
  for i, point in ipairs(points) do
    local marker = WorldMap.markers[i]
    if not marker then
      marker = E.Points.Marker(canvas, WorldMap.SIZE)
      marker:SetFrameLevel(canvas:GetFrameLevel() + 2100) -- above the zones and the explored parts
      WorldMap.markers[i] = marker
    end
    marker.Set(point)
    marker:Show()
  end
  for i = #points + 1, #WorldMap.markers do
    WorldMap.markers[i].point = nil
    WorldMap.markers[i]:Hide()
  end
  place(canvas, frame:GetCanvasScale())
end

function WorldMap.Hook()
  if WorldMap.hooked or not WorldMapFrame then return end
  WorldMap.hooked = true
  hooksecurefunc(WorldMapFrame, "OnMapChanged", WorldMap.Refresh)
  hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", WorldMap.Refresh)
  WorldMapFrame:HookScript("OnShow", WorldMap.Refresh)
end

E:On("EMISSARY_READY", WorldMap.Hook)
E:On("ADDON_LOADED", function(_, name)
  if name == "Blizzard_WorldMap" and E.ready then WorldMap.Hook() end
end)
E:On("EMISSARY_CHANGED", WorldMap.Refresh)
