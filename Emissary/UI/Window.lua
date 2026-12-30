-- The window: the painting and the crest of a people, our reputation, and the pages.
local E = Emissary
local L = E.L
local Theme = E.Theme

local Window = {
  WIDTH = 800, HEIGHT = 612, HEADER = 172, page = "QUESTS",
  -- The room of a page, below the header.
  LEFT = 26, TOP = 196, INNER = 748, ROOM = 392,
  pages = {}, -- id -> { Build = function(frame, faction), Refresh = function(faction, c), under = the tab of a page without one }
}
E.Window = Window

local TABS = {
  { "FACTIONS", "Interface\\Icons\\Achievement_Reputation_01" }, -- when there is a choice
  { "QUESTS", "Interface\\Icons\\INV_Misc_Book_08" },
  { "PLAN", "Interface\\Icons\\INV_Misc_Map_01" },
  { "REWARDS", "Interface\\Icons\\INV_Box_02" }, -- when we know some
  { "GIFTS", "Interface\\Icons\\INV_Fabric_PurpleFire_01" }, -- when it takes some
  { "MOUNT" }, -- the animal of the faction, when it has one
}

-- The tabs share the width of the window. When there are many, those with a long
-- name take more of it.
local WIDEST, GAP, AROUND = 146, 4, 49 -- the icon and the edges, around the name

local function tabsOf(frame, faction)
  local out, ruler, free = {}, Theme.Text(frame, "GameFontNormal", 0, 0, 300, 14), Window.INNER + GAP
  ruler:Hide()
  for _, tab in ipairs(TABS) do
    local id, icon = tab[1], tab[2]
    if id == "FACTIONS" and #E.Factions.For(E.Character.Read().side) < 2 then icon = nil end
    if id == "REWARDS" and not E.Rewards.Has(faction) then icon = nil end
    if id == "MOUNT" then icon = faction.mount and faction.mount.icon end
    if id == "GIFTS" then icon = faction.donations and (faction.donations.icon or icon) end
    if icon then
      ruler:SetText(L["TAB_" .. id])
      out[#out + 1] = { id = id, icon = icon, width = math.ceil(ruler:GetStringWidth()) + AROUND }
      free = free - out[#out].width - GAP
    end
  end
  local even = #out * (WIDEST + GAP) <= Window.INNER + GAP
  for _, tab in ipairs(out) do tab.width = even and WIDEST or tab.width + math.floor(free / #out) end
  return out
end

local function pickTarget(level)
  EmissaryCharDB.target = level.from
  Theme.Sound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
  E:Fire("EMISSARY_CHANGED")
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

local function addView(frame, id)
  local view = CreateFrame("Frame", nil, frame)
  view:SetPoint("TOPLEFT", frame, "TOPLEFT", Window.LEFT, -Window.TOP)
  view:SetSize(Window.INNER, Window.ROOM)
  view:Hide()
  frame.views[id] = view
end

local function build(faction)
  local theme = E.Look(faction)
  local frame = Theme.Window(Window.WIDTH, Window.HEIGHT, theme.backdrop, function(place) EmissaryCharDB.place = place end)
  Theme.Place(frame, EmissaryCharDB.place)
  frame:SetFrameStrata("HIGH")
  header(frame, theme)
  Theme.Close(frame, Window.WIDTH - 41, 15)
  frame.tabs, frame.views = {}, {}
  local x = Window.LEFT
  for _, tab in ipairs(tabsOf(frame, faction)) do
    local id = tab.id
    frame.tabs[id] = Theme.Tab(frame, x, Window.HEIGHT - 2, tab.width, tab.icon, L["TAB_" .. id], function() Window.Open(id) end)
    x = x + tab.width + GAP
    addView(frame, id)
  end
  if E.Battle.Source(faction) then addView(frame, "BATTLE") end -- behind the donations, without a tab
  frame:SetScript("OnHide", function() Theme.Sound(SOUNDKIT.IG_QUEST_LOG_CLOSE) end)
  return frame
end

function Window.Refresh()
  local frame = Window.frame
  if not (frame and frame:IsShown()) then return end
  local faction = E.Points.Faction()
  local c = E.Character.Read()
  local points = c.standing(faction.id)
  local level, into, length = E.Standing.Of(points)
  local target = E.Standing.Goal(faction, EmissaryCharDB.target)
  local missing, goal = E.Standing.Missing(points, target), E.Standing.Of(target)
  frame.title:SetText(E.Names.Faction(faction))
  if missing > 0 then
    frame.state:SetText(L.STATE:format(E.Names.Number(missing), E.Names.Level(goal)))
  else
    frame.state:SetText(L.STATE_DONE:format(E.Names.Level(goal)))
  end
  if target < EmissaryCharDB.target then frame.state:SetText(frame.state:GetText() .. L.STATE_CAP) end
  frame.strip.Set(points, target)
  frame.strip.text:SetText(length and L.STANDING:format(E.Names.Level(level), E.Names.Number(into), E.Names.Number(length)) or E.Names.Level(level))
  -- The page we were on, unless this faction has none like it.
  local page = frame.views[Window.page] and Window.page or "QUESTS"
  local lit = Window.pages[page].under or page
  for id, tab in pairs(frame.tabs) do tab.Select(id == lit) end
  for id, view in pairs(frame.views) do
    local shown = id == page
    if shown and not view.built then
      view.built = true
      Window.pages[id].Build(view, faction)
    end
    view:SetShown(shown)
    if shown then Window.pages[id].Refresh(faction, c) end
  end
end

function Window.Open(page)
  if page == "FACTIONS" and Window.page ~= page then Window.back = Window.page end
  if page then Window.page = page end
  if not Window.frame then Window.frame = build(E.Points.Faction()) end
  if not Window.frame:IsShown() then
    Window.frame:Show()
    Theme.Sound(SOUNDKIT.IG_QUEST_LOG_OPEN)
  end
  Window.Refresh()
end

function Window.Toggle()
  if Window.frame and Window.frame:IsShown() then Window.frame:Hide() else Window.Open() end
end

-- Escape: the game closes the windows whose global names are in this list. Ours has
-- no name, so our only global answers for it. The little panel stays.
function E:IsShown() return Window.frame ~= nil and Window.frame:IsShown() end
function E:Hide() Window.frame:Hide() end
table.insert(UISpecialFrames, "Emissary")

-- Another people, another look: the window is made again, at the same place.
function Window.Rebuild()
  if Window.frame then Window.frame:Hide() end
  Window.frame = nil
  Window.Open()
  E:Fire("EMISSARY_CHANGED")
end

-- Another reputation, on the page we came from.
function Window.Follow(id)
  EmissaryCharDB.faction, Window.page = id, Window.back or "QUESTS"
  Window.Rebuild()
end

E:On("EMISSARY_CHANGED", Window.Refresh)
