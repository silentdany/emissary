-- What to show on a map: the quests to take and to hand in, those of one
-- person together.
local E = Emissary

local Points = {
  ICONS = {
    TAKE = "Interface\\GossipFrame\\AvailableQuestIcon",
    GIVE = "Interface\\GossipFrame\\ActiveQuestIcon",
    -- The cog the game shows over a thing to click: a poster, a book, a bag.
    CLICK = "Interface\\CURSOR\\Interact",
  },
}
E.Points = Points

-- The faction we follow: the first of our side when the one kept is not for us.
-- There is always one: the Argent Dawn takes everybody.
function Points.Faction()
  local faction, side = E.Factions.Get(EmissaryCharDB.faction), E.Character.Read().side
  if faction and E.Factions.Open(faction, side) then return faction end
  return E.Factions.For(side)[1]
end

-- { { x, y, name, kind, entries } } for a map.
function Points.On(map)
  local faction, out, byPlace = Points.Faction(), {}, {}
  local c = E.Character.Read()
  if not map then return out end
  for _, entry in ipairs(E.Quests.List(faction, c, "TODO")) do
    local place = entry.place
    -- A quest in the log is on the map of the game already, until it is done.
    if place and place.map == map and (entry.status == "OPEN" or entry.status == "READY") then
      local key = place.x .. ":" .. place.y
      local point = byPlace[key]
      if not point then
        point = { x = place.x / 100, y = place.y / 100, name = place.name, object = place.object,
          kind = place.object and "CLICK" or "TAKE", entries = {} }
        byPlace[key] = point
        out[#out + 1] = point
      end
      if entry.status == "READY" then point.kind = "GIVE" end
      point.entries[#point.entries + 1] = entry
    end
  end
  return out
end

function Points.Tooltip(owner, point)
  local L = E.L
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  GameTooltip:SetText(point.name or L.ADDON_NAME)
  if point.object then GameTooltip:AddLine(L.OBJECT, 0.6, 0.6, 0.6) end
  for _, entry in ipairs(point.entries) do
    GameTooltip:AddDoubleLine(E.Names.Quest(entry.quest), L.POINTS:format(E.Names.Number(entry.points)), 1, 1, 1, 0.78, 0.66, 1)
  end
  GameTooltip:AddLine(E.Names.Faction(Points.Faction()), 0.6, 0.6, 0.6)
  GameTooltip:Show()
end

-- One marker: the icon of the game's quests on a soft light of our own, so
-- that it is not taken for one of the game.
function Points.Marker(parent, size)
  local marker = CreateFrame("Frame", nil, parent)
  marker:SetSize(size, size)
  local glow = marker:CreateTexture(nil, "BACKGROUND")
  glow:SetPoint("CENTER")
  glow:SetSize(size * 1.9, size * 1.9)
  glow:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  glow:SetBlendMode("ADD")
  marker.glow = glow
  marker.icon = marker:CreateTexture(nil, "ARTWORK")
  marker.icon:SetAllPoints(marker)
  marker:EnableMouse(true)
  marker:SetScript("OnEnter", function() if marker.point then Points.Tooltip(marker, marker.point) end end)
  marker:SetScript("OnLeave", function() GameTooltip:Hide() end)
  function marker.Set(point)
    marker.point = point
    marker.icon:SetTexture(Points.ICONS[point.kind])
    -- The corner of a cursor holds its arrow: only the cog.
    local edge = point.kind == "CLICK" and 0.14 or 0
    marker.icon:SetTexCoord(edge, 1 - edge, edge, 1 - edge)
    local theme = E.Look(Points.Faction())
    glow:SetVertexColor(theme.glow[1], theme.glow[2], theme.glow[3])
  end
  return marker
end

-- Puts the game's own waypoint on a place, and opens its map.
function Points.Go(place)
  if not (place and place.map) then return end
  local Read = E.Safe.Read
  if Read(C_Map.CanSetUserWaypointOnMap, place.map) then
    local point = Read(UiMapPoint and UiMapPoint.CreateFromCoordinates, place.map, place.x / 100, place.y / 100)
    if point then
      Read(C_Map.SetUserWaypoint, point)
      Read(C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint, true)
    end
  end
  Points.OpenMap(place.map)
end

-- The map is a protected window: never touched in combat.
function Points.OpenMap(map)
  if map and not E.Safe.Read(InCombatLockdown) then E.Safe.Read(C_Map.OpenWorldMap, map) end
end
