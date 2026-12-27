-- Our markers on the minimap: the quests within sight. The timer runs only in
-- a zone that has some.
local E = Emissary
local Safe = E.Safe

local MiniMap = { SIZE = 14, EVERY = 0.1, markers = {}, points = {} }
E.MiniMap = MiniMap

-- Turns yards, to the east and to the north, into pixels. Nil when the marker is
-- out of the circle. `facing` is given when the minimap turns with us: it grows
-- to the left from the north, and what is ahead of us goes to the top.
function MiniMap.Offset(dx, dy, facing, sight, radius)
  if facing then
    local sin, cos = math.sin(facing), math.cos(facing)
    dx, dy = dx * cos + dy * sin, dy * cos - dx * sin
  end
  local x, y = dx / sight * radius, dy / sight * radius
  if x * x + y * y > (radius * 0.95) ^ 2 then return nil end
  return x, y
end

local function move()
  local x, y = Safe.Position(MiniMap.map)
  local width, height = Safe.MapSize(MiniMap.map)
  local sight = Safe.Number(C_Minimap and C_Minimap.GetViewRadius)
  local facing = Safe.Read(C_CVar and C_CVar.GetCVarBool, "rotateMinimap") == true and Safe.Facing() or nil
  local radius = Minimap:GetWidth() / 2
  for i, point in ipairs(MiniMap.points) do
    local marker, px, py = MiniMap.markers[i], nil, nil
    if x and width and sight and sight > 0 then
      px, py = MiniMap.Offset((point.x - x) * width, (y - point.y) * height, facing, sight, radius)
    end
    if px then
      marker:ClearAllPoints()
      marker:SetPoint("CENTER", Minimap, "CENTER", px, py)
    end
    marker:SetShown(px ~= nil)
  end
end
MiniMap.Move = move

function MiniMap.Refresh()
  if not E.ready then return end
  MiniMap.map = Safe.Map()
  MiniMap.points = EmissaryDB.config.miniMap and E.Points.On(MiniMap.map) or {}
  for i, point in ipairs(MiniMap.points) do
    local marker = MiniMap.markers[i]
    if not marker then
      marker = E.Points.Marker(Minimap, MiniMap.SIZE)
      marker:SetFrameLevel(Minimap:GetFrameLevel() + 6)
      MiniMap.markers[i] = marker
    end
    marker.Set(point)
  end
  for i = #MiniMap.points + 1, #MiniMap.markers do MiniMap.markers[i]:Hide() end
  if #MiniMap.points > 0 then
    MiniMap.ticker = MiniMap.ticker or C_Timer.NewTicker(MiniMap.EVERY, move)
    move()
  elseif MiniMap.ticker then
    MiniMap.ticker:Cancel()
    MiniMap.ticker = nil
  end
end

E:On("EMISSARY_READY", MiniMap.Refresh)
E:On("EMISSARY_CHANGED", MiniMap.Refresh)
