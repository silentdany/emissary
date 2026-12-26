-- The quests: five ways to sort them on the left, the one we look at on the right.
local E = Emissary
local L = E.L
local Theme = E.Theme

local QuestPage = {}
E.QuestPage = QuestPage
E.Window.pages.QUESTS = QuestPage

local LIST, PAPER, PAPER_WIDTH, PAPER_HEIGHT = 436, 464, 284, 332
local ROW = 34

local GOSSIP = "Interface\\GossipFrame\\"
-- The mark of a status, and its color in the list.
QuestPage.MARKS = {
  READY = { GOSSIP .. "ActiveQuestIcon", Theme.WHITE },
  ACTIVE = { GOSSIP .. "IncompleteQuestIcon", Theme.WHITE },
  OPEN = { GOSSIP .. "AvailableQuestIcon", Theme.WHITE },
  LATER = { GOSSIP .. "AvailableQuestIcon", Theme.GRAY, true },
  LOCKED = { "Interface\\PetBattles\\PetBattle-LockIcon", Theme.GRAY },
  DONE = { "Interface\\Buttons\\UI-CheckBox-Check", Theme.GRAY },
  NEVER = { "Interface\\Buttons\\UI-GroupLoot-Pass-Up", Theme.GRAY },
}

local function mark(texture, status)
  texture:SetTexture(QuestPage.MARKS[status][1])
  texture:SetDesaturated(QuestPage.MARKS[status][3] or false)
end

-- "Level 24, Ashenvale" and how far it is when we know.
local function where(entry)
  local place = entry.place and entry.place.map or entry.quest.zone
  local text = L.LEVEL_IN:format(entry.quest.level, E.Names.Map(place))
  if entry.quest.kind then text = text .. L["KIND_" .. entry.quest.kind] end
  if entry.distance then text = text .. L.YARDS:format(E.Names.Number(entry.distance)) end
  return text
end

local function makeRow(row)
  Theme.Fill(row, 0, 0, row.width, ROW - 2, { 0, 0, 0, 0.42 }, { layer = "BACKGROUND" })
  row.chosen = Theme.Image(row, 0, 0, row.width, ROW - 2, { file = "Interface\\QuestFrame\\UI-QuestLogTitleHighlight", layer = "BORDER",
    add = true, color = { 0.78, 0.60, 1.00 } })
  Theme.Image(row, 0, 0, row.width, ROW - 2, { file = "Interface\\QuestFrame\\UI-QuestLogTitleHighlight", layer = "HIGHLIGHT",
    add = true, color = { 0.78, 0.60, 1.00 } }):SetAlpha(0.6)
  row.mark = Theme.Image(row, 6, 6, 20, 20, { level = 1 })
  row.name = Theme.Text(row, "GameFontNormal", 34, 3, row.width - 94, 14, { line = true })
  row.where = Theme.Text(row, "GameFontNormalSmall", 34, 18, row.width - 94, 12, { color = Theme.GRAY, line = true })
  row.gain = Theme.Text(row, "GameFontNormal", row.width - 58, 9, 50, 14, { align = "RIGHT", color = Theme.GOLD })
  row:SetScript("OnClick", function()
    Theme.Sound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    QuestPage.Show(row.item.quest.id)
  end)
end

local function fillRow(row, entry)
  mark(row.mark, entry.status)
  row.name:SetText(E.Names.Quest(entry.quest))
  Theme.Color(row.name, QuestPage.MARKS[entry.status][2])
  row.where:SetText(where(entry))
  row.gain:SetText(L.PLUS:format(E.Names.Number(entry.points)))
  row.chosen:SetShown(entry.quest.id == QuestPage.selected)
end

local STEP = 16

local function makeStep(row)
  row.mark = Theme.Image(row, 0, 0, 14, 14, { level = 1 })
  row.name = Theme.Text(row, "GameFontNormalSmall", 18, 2, row.width - 18, 12, { color = Theme.INK, line = true })
  row:SetScript("OnClick", function() QuestPage.Show(row.item.id) end)
end

local function fillStep(row, quest)
  mark(row.mark, E.Quests.Status(QuestPage.faction, quest, QuestPage.c))
  row.name:SetText(L.STEP:format(quest.level, E.Names.Quest(quest)))
  Theme.Color(row.name, quest.id == QuestPage.selected and Theme.RED or Theme.INK)
end

function QuestPage.Build(view)
  QuestPage.filters = {}
  for i, id in ipairs(E.Quests.FILTERS) do
    QuestPage.filters[id] = Theme.Button(view, (i - 1) * 151, 0, 144, L["FILTER_" .. id], function()
      EmissaryCharDB.filter, QuestPage.selected = id, nil
      QuestPage.Refresh(QuestPage.faction, E.Character.Read(), true)
    end)
  end
  QuestPage.list = Theme.List(view, 0, 44, LIST, 9 * ROW, ROW, makeRow, fillRow)
  QuestPage.empty = Theme.Text(view, "GameFontNormal", 40, 160, LIST - 80, 80, { align = "CENTER" })
  QuestPage.count = Theme.Text(view, "GameFontNormalSmall", 4, 44 + 9 * ROW + 8, LIST, 14, { color = Theme.GRAY })

  local paper = Theme.Parchment(view, PAPER, 48, PAPER_WIDTH, PAPER_HEIGHT)
  QuestPage.paper = paper
  local width = PAPER_WIDTH - 40
  local function text(font, color) return Theme.Text(paper, font, 16, 0, width, 0, { color = color }) end
  QuestPage.title, QuestPage.state = text("QuestTitleFont", Theme.INK), text("GameFontNormal", Theme.RED)
  QuestPage.reward = text("GameFontNormal", Theme.INK)
  QuestPage.fromLabel, QuestPage.from = text("GameFontNormalSmall", Theme.FADED), text("GameFontNormal", Theme.INK)
  QuestPage.toLabel, QuestPage.to = text("GameFontNormalSmall", Theme.FADED), text("GameFontNormal", Theme.INK)
  QuestPage.bring = text("GameFontNormal", Theme.INK)
  QuestPage.chainLabel = text("GameFontNormalSmall", Theme.FADED)
  QuestPage.flow = Theme.Flow(paper, 16)
  QuestPage.chain = Theme.List(paper, 16, 0, width, 4 * STEP, STEP, makeStep, fillStep)
  QuestPage.go = Theme.Button(paper, 52, PAPER_HEIGHT - 38, 180, L.SHOW_ON_MAP, function() E.Points.Go(QuestPage.place) end)
end

-- Why a quest cannot be taken now, in a few words.
local function reason(faction, quest, status, c)
  if status == "LATER" then return L.STATUS_LATER:format(quest.min) end
  if status == "LOCKED" then
    if not E.Quests.Skilled(quest, c) then
      return L.STATUS_SKILL:format(E.Safe.SkillName(quest.skill[1]) or L["SKILL_" .. quest.skill[1]], quest.skill[2])
    end
    for _, id in ipairs(E.Quests.Before(quest)) do
      local before = faction.quests[id]
      if before and not c.done(id) then return L.STATUS_LOCKED:format(E.Names.Quest(before)) end
    end
    if not E.Quests.Welcome(quest, c) then
      local id, points = quest.standing[1], quest.standing[2]
      local level, into = E.Standing.Of(points)
      local name = E.Names.Level(level)
      if into > 0 then name = L.LEVEL_AND:format(name, E.Names.Number(into)) end
      return L.STATUS_STANDING:format(name, E.Safe.FactionName(id) or E.Reputations[id])
    end
    return L.STATUS_LOCKED_SOON
  end
  return L["STATUS_" .. status]
end

local function bring(quest, faction, c)
  local lines = {}
  for i, item in ipairs(quest.items or {}) do
    lines[i] = L.BRING:format(E.Names.Number(math.min(c.count(item[1]), item[2])), item[2], E.Names.Item(item[1], faction))
  end
  for _, kill in ipairs(quest.kills or {}) do lines[#lines + 1] = L.KILL:format(kill[2], L["CREATURE_" .. kill[1]]) end
  return table.concat(lines, "\n")
end

-- The parchment on the right.
function QuestPage.Detail()
  local faction, c, quest = QuestPage.faction, QuestPage.c, QuestPage.faction.quests[QuestPage.selected or 0]
  QuestPage.paper:SetShown(quest ~= nil)
  if not quest then return end
  local status = E.Quests.Status(faction, quest, c)
  local points = E.Standing.Gain(quest.rep, c.diplomat)
  local flow, Put = QuestPage.flow, QuestPage.flow.Put
  flow.Start(14)
  Put(QuestPage.title, E.Names.Quest(quest))
  Put(QuestPage.state, reason(faction, quest, status, c), 3)
  local reward = quest.rep > 0 and L.REWARD:format(E.Names.Number(points), E.Names.Faction(faction)) or L.REWARD_NONE
  if quest.rep > 0 and not quest.seen and not quest.donation then reward = reward .. L.EXPECTED end
  Put(QuestPage.reward, reward .. "\n" .. L.LEVELS:format(quest.level, quest.min), 5)
  local same = quest.start and quest.finish and quest.start.name == quest.finish.name
  Put(QuestPage.fromLabel, same and L.GIVER_AND_TAKER or L.GIVER, 7)
  Put(QuestPage.from, E.Names.Place(quest.start), 1)
  Put(QuestPage.toLabel, not same and L.TAKER or nil, 5)
  Put(QuestPage.to, not same and E.Names.Place(quest.finish) or nil, 1)
  Put(QuestPage.bring, bring(quest, faction, c), 6)
  local chain = E.Quests.Chain(faction, quest.id)
  Put(QuestPage.chainLabel, #chain > 1 and L.CHAIN:format(#chain) or nil, 7)
  -- What is left of the page goes to the chain.
  QuestPage.chain:SetShown(#chain > 1)
  if #chain > 1 then
    QuestPage.chain.Room(flow.y + 3, PAPER_HEIGHT - 44)
    QuestPage.chain.Set(chain)
    for i, step in ipairs(chain) do
      if step.id == quest.id then QuestPage.chain.Scroll((1 - i) / 3) end
    end
  end
  QuestPage.place = E.Quests.Place(quest, status)
  QuestPage.go:SetShown(QuestPage.place ~= nil and QuestPage.place.map ~= nil)
end

function QuestPage.Show(id)
  QuestPage.selected = id
  QuestPage.list.Set(QuestPage.entries, true)
  QuestPage.Detail()
end

function QuestPage.Refresh(faction, c, top)
  local filter = EmissaryCharDB.filter
  local moved = QuestPage.shown ~= faction.id .. filter
  QuestPage.shown = faction.id .. filter
  QuestPage.faction, QuestPage.c = faction, c
  QuestPage.entries = E.Quests.List(faction, c, filter)
  if not faction.quests[QuestPage.selected or 0] or moved and not QuestPage.kept then
    QuestPage.selected = QuestPage.entries[1] and QuestPage.entries[1].quest.id
  end
  QuestPage.kept = nil
  for id, button in pairs(QuestPage.filters) do button.Select(id == filter) end
  QuestPage.list.Set(QuestPage.entries, not (top or moved))
  local empty = E.Quests.Known(faction) and L["EMPTY_" .. filter] or E.Names.Silence(faction)
  QuestPage.empty:SetText(#QuestPage.entries == 0 and empty or "")
  local progress, points = E.Quests.Progress(faction, c), 0
  for _, entry in ipairs(QuestPage.entries) do points = points + entry.points end
  QuestPage.count:SetText(progress.total > 0
    and L.COUNT:format(#QuestPage.entries, E.Names.Number(points), progress.done, progress.total)
    or faction.rounds and L.COUNT_ROUNDS or "")
  QuestPage.Detail()
end

-- From another page or the mini-panel: this quest, whatever the filter hides.
function QuestPage.Open(id)
  QuestPage.selected, QuestPage.kept = id, true
  E.Window.Open("QUESTS")
end
