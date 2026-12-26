-- The reputations we can follow: all of them at once, and one click to choose.
local E = Emissary
local L = E.L
local Theme = E.Theme

local FactionPage = { cards = {} }
E.FactionPage = FactionPage
E.Window.pages.FACTIONS = FactionPage

local ROW, GAP, ICON, BAR = 48, 12, 34, 150

local function makeCard(row, x, width)
  local card = CreateFrame("Button", nil, row)
  card:SetPoint("TOPLEFT", row, "TOPLEFT", x, 0)
  card:SetSize(width, ROW - 4)
  Theme.Fill(card, 0, 0, width, ROW - 4, { 0, 0, 0, 0.42 }, { layer = "BACKGROUND" })
  local light = { file = "Interface\\QuestFrame\\UI-QuestLogTitleHighlight", layer = "BORDER", add = true, color = { 0.78, 0.60, 1.00 } }
  card.chosen = Theme.Image(card, 0, 0, width, ROW - 4, light)
  light.layer = "HIGHLIGHT"
  Theme.Image(card, 0, 0, width, ROW - 4, light):SetAlpha(0.6)
  card.icon = Theme.Icon(card, 5, 5, ICON)
  card.name = Theme.Text(card, "GameFontNormal", 48, 7, width - 128, 14, { line = true })
  card.state = Theme.Text(card, "GameFontNormalSmall", 48, 26, 100, 12, { color = Theme.GRAY, line = true })
  Theme.Fill(card, 150, 30, BAR, 5, { 0, 0, 0, 0.6 }, { layer = "BORDER" })
  card.bar = Theme.Fill(card, 150, 30, BAR, 5, Theme.EDGE)
  card.left = Theme.Text(card, "GameFontNormal", width - 74, 7, 66, 14, { align = "RIGHT", color = Theme.PALE })
  card.check = Theme.Image(card, width - 28, 4, 20, 20, { file = "Interface\\Buttons\\UI-CheckBox-Check" })
  card:SetScript("OnClick", function() E.Window.Follow(card.faction.id) end)
  return card
end

local function fillCard(card, faction)
  card:SetShown(faction ~= nil)
  card.faction = faction
  if not faction then return end
  local theme, points = E.Look(faction), FactionPage.c.standing(faction.id)
  local missing = E.Standing.Missing(points, E.Standing.Goal(faction, EmissaryCharDB.target))
  local chosen = faction.id == FactionPage.faction.id
  card.icon:SetTexture(theme.icon)
  card.name:SetText(E.Names.Faction(faction))
  Theme.Color(card.name, chosen and Theme.GOLD or Theme.WHITE)
  card.chosen:SetShown(chosen)
  card.state:SetText(E.Names.Level((E.Standing.Of(points))))
  local share = math.max(0, math.min(1, points / E.Standing.EXALTED))
  card.bar:SetSize(math.max(1, share * BAR), 5)
  card.bar:SetColorTexture(theme.glow[1], theme.glow[2], theme.glow[3])
  card.bar:SetShown(share > 0)
  card.left:SetText(missing > 0 and E.Names.Number(missing) or "")
  card.check:SetShown(missing <= 0)
end

-- A row holds the title of a group, or two reputations.
local function makeRow(row)
  row.title = Theme.Text(row, "GameFontNormal", 4, 22, 400, 14, { color = Theme.GOLD })
  row.goal = Theme.Text(row, "GameFontNormalSmall", row.width - 304, 24, 296, 12, { align = "RIGHT", color = Theme.GRAY })
  local width = (row.width - GAP) / 2
  row.cards = { makeCard(row, 0, width), makeCard(row, width + GAP, width) }
  row:EnableMouse(false)
end

local function fillRow(row, item)
  row.title:SetText(item.title or "")
  row.goal:SetText(item.goal or "")
  for i, card in ipairs(row.cards) do fillCard(card, item[i]) end
end

-- The cities in the order of their files, the others by name. A faction may name
-- its shelf.
local SHELVES = { "CAPITALS", "CARTEL", "WORLD", "BATTLES", "NEW" }
local ORDERED = { CAPITALS = true, CARTEL = true }

function FactionPage.Rows(list, goal)
  local shelves, rows = {}, {}
  for _, shelf in ipairs(SHELVES) do shelves[shelf] = {} end
  for _, faction in ipairs(list) do table.insert(shelves[faction.shelf or faction.group and "CAPITALS" or "WORLD"], faction) end
  local function group(title, factions)
    if #factions == 0 then return end
    rows[#rows + 1] = { title = title, goal = #rows == 0 and L.FACTIONS_GOAL:format(goal) or nil }
    for i = 1, #factions, 2 do rows[#rows + 1] = { factions[i], factions[i + 1] } end
  end
  for _, shelf in ipairs(SHELVES) do
    if not ORDERED[shelf] then
      table.sort(shelves[shelf], function(a, b) return E.Names.Faction(a) < E.Names.Faction(b) end)
    end
    group(L["FACTIONS_" .. shelf], shelves[shelf])
  end
  return rows
end

function FactionPage.Build(view)
  FactionPage.list = Theme.List(view, 0, -8, 748, 8 * ROW, ROW, makeRow, fillRow)
end

function FactionPage.Refresh(faction, c)
  FactionPage.faction, FactionPage.c = faction, c
  local goal = E.Names.Level((E.Standing.Of(EmissaryCharDB.target)))
  FactionPage.list.Set(FactionPage.Rows(E.Factions.For(c.side), goal), true)
end
