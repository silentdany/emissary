-- The little panel that stays open while we play: our reputation, what is
-- left, and the nearest quest.
local E = Emissary
local L = E.L
local Theme = E.Theme

local MiniPanel = { WIDTH = 268, HEIGHT = 104, EVERY = 2 }
E.MiniPanel = MiniPanel

local function moved(frame)
  local point, _, relative, x, y = frame:GetPoint(1)
  EmissaryCharDB.mini.place = { point, relative, x, y }
end

local function build(faction)
  local theme = E.Themes[faction.theme]
  local frame = Theme.Window(MiniPanel.WIDTH, MiniPanel.HEIGHT, theme.backdrop, moved)
  local place = EmissaryCharDB.mini.place
  frame:ClearAllPoints()
  if type(place) == "table" then
    frame:SetPoint(place[1], UIParent, place[2], place[3], place[4])
  else
    frame:SetPoint("RIGHT", UIParent, "RIGHT", -60, 60)
  end
  Theme.Tiles(frame, 14, 12, 46, 46, theme.crest, { layer = "ARTWORK", level = 3 })
  frame.title = Theme.Text(frame, "GameFontNormal", 64, 16, 168, 14, { color = Theme.GOLD, line = true })
  frame.state = Theme.Text(frame, "GameFontNormalSmall", 64, 32, 184, 12, { color = Theme.WHITE, line = true })
  frame.strip = Theme.Reputation(frame, 68, 48, 176, 8, theme)
  frame.next = CreateFrame("Button", nil, frame)
  frame.next:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -64)
  frame.next:SetSize(MiniPanel.WIDTH - 32, 28)
  frame.icon = Theme.Image(frame.next, 0, 4, 18, 18, { level = 1 })
  frame.quest = Theme.Text(frame.next, "GameFontNormalSmall", 24, 1, MiniPanel.WIDTH - 58, 12, { color = Theme.WHITE, line = true })
  frame.where = Theme.Text(frame.next, "GameFontNormalSmall", 24, 14, MiniPanel.WIDTH - 58, 12, { color = Theme.GRAY, line = true })
  frame.next:SetScript("OnClick", function()
    if frame.entry then E.QuestPage.Open(frame.entry.quest.id) else E.Window.Open() end
  end)
  local close = Theme.Close(frame, MiniPanel.WIDTH - 34, 10)
  close:SetScale(0.8)
  close:SetScript("OnClick", MiniPanel.Toggle)
  return frame
end

-- The nearest quest of our zone, else the first one at our level.
function MiniPanel.Next(faction, c)
  return E.Quests.List(faction, c, "HERE")[1] or E.Quests.List(faction, c, "LEVEL")[1]
end

function MiniPanel.Refresh()
  if not E.ready then return end
  local faction, open = E.Window.Faction()
  local shown = EmissaryCharDB.mini.shown and open
  if not shown then
    if MiniPanel.frame then MiniPanel.frame:Hide() end
    if MiniPanel.ticker then
      MiniPanel.ticker:Cancel()
      MiniPanel.ticker = nil
    end
    return
  end
  if MiniPanel.faction ~= faction.id then
    if MiniPanel.frame then MiniPanel.frame:Hide() end
    MiniPanel.frame, MiniPanel.faction = build(faction), faction.id
  end
  MiniPanel.frame:Show()
  -- We walk: the nearest quest changes without any event.
  MiniPanel.ticker = MiniPanel.ticker or C_Timer.NewTicker(MiniPanel.EVERY, MiniPanel.Refresh)
  local frame, c = MiniPanel.frame, E.Character.Read()
  local points, target = c.standing(faction.id), EmissaryCharDB.target
  local missing = E.Standing.Missing(points, target)
  local goal = E.Names.Level((E.Standing.Of(target)))
  frame.title:SetText(E.Names.Faction(faction))
  frame.state:SetText(missing > 0 and L.STATE:format(E.Names.Number(missing), goal) or L.STATE_DONE:format(goal))
  frame.strip.Set(points, target)
  local entry = MiniPanel.Next(faction, c)
  frame.entry = entry
  frame.icon:SetShown(entry ~= nil)
  if entry then
    frame.icon:SetTexture(E.QuestPage.MARKS[entry.status][1])
    frame.quest:SetText(E.Names.Quest(entry.quest))
    local map = entry.place and entry.place.map or entry.quest.zone
    frame.where:SetText(entry.distance and L.NEAR:format(E.Names.Number(entry.distance)) or E.Names.Map(map))
  else
    frame.quest:SetText(L.MINI_NONE)
    frame.where:SetText("")
  end
end

function MiniPanel.Toggle()
  EmissaryCharDB.mini.shown = not EmissaryCharDB.mini.shown
  MiniPanel.Refresh()
end

E:On("EMISSARY_READY", MiniPanel.Refresh)
E:On("EMISSARY_CHANGED", MiniPanel.Refresh)
