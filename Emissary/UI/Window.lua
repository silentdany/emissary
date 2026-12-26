-- The window: the painting and the crest of a people, our reputation, and four pages.
local E = Emissary
local L = E.L
local Theme = E.Theme

local Window = {
  WIDTH = 800, HEIGHT = 612, HEADER = 172, page = "QUESTS",
  -- The room of a page, below the header.
  LEFT = 26, TOP = 196, INNER = 748, ROOM = 392,
  pages = {}, -- id -> { Build = function(frame), Refresh = function(faction, c) }
}
E.Window = Window

local TABS = {
  { "QUESTS", "Interface\\Icons\\INV_Misc_Book_08" },
  { "PLAN", "Interface\\Icons\\INV_Misc_Map_01" },
  { "GIFTS", "Interface\\Icons\\INV_Fabric_PurpleFire_01" },
  { "MOUNT" }, -- the animal of the faction
}

local function pickTarget(level)
  EmissaryCharDB.target = level.from
  Theme.Sound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
  E:Fire("EMISSARY_CHANGED")
end

-- The faction after this one, among those open to us.
local function turn(step)
  local list, at = E.Factions.For(E.Character.Read().side), 1
  for i, faction in ipairs(list) do
    if faction.id == EmissaryCharDB.faction then at = i end
  end
  EmissaryCharDB.faction = list[(at - 1 + step) % #list + 1].id
  Window.Rebuild()
end

local function arrow(frame, x, file, step)
  local button = CreateFrame("Button", nil, frame)
  button:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -26)
  button:SetSize(28, 28)
  Theme.Image(button, 0, 0, 28, 28, { file = file })
  button:SetScript("OnClick", function() turn(step) end)
  return button
end

local function header(frame, theme)
  local width = Window.WIDTH
  if theme.painting.sky then
    Theme.Image(frame, 14, 14, width - 28, Window.HEADER - 14, { file = theme.painting.sky, layer = "BACKGROUND", level = -6,
      coords = { 0, 1, 0.3, 0.75 } })
  end
  Theme.Tiles(frame, 14, 14, width - 28, Window.HEADER - 14, theme.painting, { layer = "BACKGROUND", level = -5 })
  -- A shade under the words.
  Theme.Fill(frame, 14, 14, width - 28, Window.HEADER - 14, { 0.05, 0.02, 0.10, 0.38 }, { layer = "BACKGROUND", level = -3 })
  Theme.Crest(frame, 14, 8, 176, theme.crest, { layer = "ARTWORK", level = 3 })
  frame.title = Theme.Text(frame, "QuestTitleFont", 206, 28, 440, 24, { color = Theme.GOLD })
  frame.state = Theme.Text(frame, "GameFontHighlight", 206, 56, 540, 14, { color = Theme.WHITE })
  frame.strip = Theme.Reputation(frame, 210, 112, 540, 24, theme, pickTarget)
  Theme.Rail(frame, Window.HEADER, width)
end

local function build(faction)
  local theme = E.Themes[faction.theme]
  local frame = Theme.Window(Window.WIDTH, Window.HEIGHT, theme.backdrop)
  frame:SetFrameStrata("HIGH")
  header(frame, theme)
  Theme.Close(frame, Window.WIDTH - 41, 15)
  if #E.Factions.For(faction.side) > 1 then
    arrow(frame, Window.WIDTH - 110, "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up", -1)
    arrow(frame, Window.WIDTH - 78, "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up", 1)
  end
  frame.tabs, frame.views = {}, {}
  for i, tab in ipairs(TABS) do
    local id = tab[1]
    local icon = tab[2] or faction.mount and faction.mount.icon or E.ZONE_ICON
    frame.tabs[id] = Theme.Tab(frame, 26 + (i - 1) * 150, Window.HEIGHT - 2, 146, icon, L["TAB_" .. id], function() Window.Open(id) end)
    local view = CreateFrame("Frame", nil, frame)
    view:SetPoint("TOPLEFT", frame, "TOPLEFT", Window.LEFT, -Window.TOP)
    view:SetSize(Window.INNER, Window.ROOM)
    view:Hide()
    frame.views[id] = view
  end
  frame:SetScript("OnHide", function() Theme.Sound(SOUNDKIT.IG_QUEST_LOG_CLOSE) end)
  return frame
end

-- The page of a faction this character cannot serve says why.
function Window.Faction()
  local faction = E.Points.Faction() or E.Factions.list[1]
  local side = E.Character.Read().side
  if E.Factions.Open(faction, side) then return faction, true end
  local other = E.Factions.For(side)[1]
  if other then EmissaryCharDB.faction = other.id end
  return other or faction, other ~= nil
end

function Window.Refresh()
  local frame = Window.frame
  if not (frame and frame:IsShown()) then return end
  local faction, open = Window.Faction()
  local c = E.Character.Read()
  local points = c.standing(faction.id)
  local level, into, length = E.Standing.Of(points)
  local missing = E.Standing.Missing(points, EmissaryCharDB.target)
  local goal = E.Standing.Of(EmissaryCharDB.target)
  frame.title:SetText(E.Names.Faction(faction))
  if not open then
    frame.state:SetText(L.WRONG_SIDE)
  elseif missing > 0 then
    frame.state:SetText(L.STATE:format(E.Names.Number(missing), E.Names.Level(goal)))
  else
    frame.state:SetText(L.STATE_DONE:format(E.Names.Level(goal)))
  end
  frame.strip.Set(points, EmissaryCharDB.target)
  frame.strip.text:SetText(length and L.STANDING:format(E.Names.Level(level), E.Names.Number(into), E.Names.Number(length)) or E.Names.Level(level))
  for id, view in pairs(frame.views) do
    local shown = id == Window.page and open
    frame.tabs[id].Select(id == Window.page)
    if shown and not view.built then
      view.built = true
      Window.pages[id].Build(view)
    end
    view:SetShown(shown)
    if shown then Window.pages[id].Refresh(faction, c) end
  end
end

function Window.Open(page)
  if page then Window.page = page end
  if not Window.frame then Window.frame = build((Window.Faction())) end
  if not Window.frame:IsShown() then
    Window.frame:Show()
    Theme.Sound(SOUNDKIT.IG_QUEST_LOG_OPEN)
  end
  Window.Refresh()
end

function Window.Toggle()
  if Window.frame and Window.frame:IsShown() then Window.frame:Hide() else Window.Open() end
end

-- Another people, another look: the window is made again.
function Window.Rebuild()
  if Window.frame then Window.frame:Hide() end
  Window.frame = nil
  Window.Open()
  E:Fire("EMISSARY_CHANGED")
end

E:On("EMISSARY_CHANGED", Window.Refresh)
