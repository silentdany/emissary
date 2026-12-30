-- What a battle takes again and again for the reputation of a city: what to bring,
-- to whom, what it pays. Opened from the donations.
local E = Emissary
local L = E.L
local Theme = E.Theme

local BattlePage = { rows = {}, under = "GIFTS" }
E.BattlePage = BattlePage
E.Window.pages.BATTLE = BattlePage

local ROWS, ROW, TOP = 10, 24, 34
local WHO, GAIN, TIMES = 330, 544, 620

local function makeRow(view, i)
  local row = CreateFrame("Button", nil, view)
  row:SetPoint("TOPLEFT", view, "TOPLEFT", 0, -(TOP + (i - 1) * ROW))
  row:SetSize(748, ROW - 2)
  Theme.Fill(row, 0, 0, 748, ROW - 2, { 0, 0, 0, 0.42 }, { layer = "BACKGROUND" })
  Theme.Image(row, 0, 0, 748, ROW - 2, { file = "Interface\\QuestFrame\\UI-QuestLogTitleHighlight", layer = "HIGHLIGHT",
    add = true, color = { 0.78, 0.60, 1.00 } }):SetAlpha(0.6)
  row.icon = Theme.Icon(row, 4, 1, 20)
  row.what = Theme.Text(row, "GameFontNormal", 32, 4, WHO - 40, 14, { color = Theme.WHITE, line = true })
  row.who = Theme.Text(row, "GameFontNormalSmall", WHO, 5, GAIN - WHO - 6, 12, { color = Theme.GRAY, line = true })
  row.gain = Theme.Text(row, "GameFontNormal", GAIN, 4, 60, 14, { align = "RIGHT", color = Theme.GOLD })
  row.times = Theme.Text(row, "GameFontNormal", TIMES, 4, 116, 14, { align = "RIGHT", color = Theme.PALE })
  row:SetScript("OnClick", function() E.Points.Go(row.quest.start) end)
  Theme.Tooltip(row, function(tip)
    tip:SetText(E.Names.Quest(row.quest))
    tip:AddLine(E.Names.Place(row.quest.start), 1, 1, 1, true)
    tip:AddLine(L.SHOW_ON_MAP, 0.6, 0.6, 0.6, true)
  end)
  return row
end

function BattlePage.Build(view)
  BattlePage.title = Theme.Text(view, "GameFontNormal", 4, 8, 320, 14, { color = Theme.GOLD, line = true })
  Theme.Text(view, "GameFontNormalSmall", GAIN - 30, 10, 90, 12, { align = "RIGHT", text = L.COLUMN_GAIN })
  BattlePage.goal = Theme.Text(view, "GameFontNormalSmall", TIMES - 10, 10, 126, 12, { align = "RIGHT", line = true })
  for i = 1, ROWS do BattlePage.rows[i] = makeRow(view, i) end
  local paper = Theme.Parchment(view, 12, TOP + ROWS * ROW + 12, 724, 96)
  BattlePage.how = Theme.Text(paper, "GameFontNormal", 48, 14, 270, 68, { color = Theme.INK })
  BattlePage.pays = Theme.Text(paper, "GameFontNormal", 332, 14, 232, 68, { color = Theme.INK })
  BattlePage.back = Theme.Button(paper, 576, 34, 118, L.BACK, function() E.Window.Open("GIFTS") end)
end

local function fillRow(row, line, source, c)
  local quest = line.quest
  local need = quest.items and quest.items[1]
  row.quest = quest
  row.icon:SetTexture(need and E.Names.ItemIcon(need[1]) or E.Look(source).icon)
  row.what:SetText(need and L.PLAN_ITEM:format(need[2], E.Names.Item(need[1], source)) or L["TASK_" .. quest.task])
  local who = quest.start.name
  if line.status == "LOCKED" then
    for _, id in ipairs(E.Quests.Before(quest)) do
      if source.quests[id] and not c.done(id) then who = L.STATUS_LOCKED:format(E.Names.Quest(source.quests[id])) end
    end
  end
  row.who:SetText(who)
  row.gain:SetText(L.PLUS:format(E.Names.Number(line.gain)))
  row.times:SetText(L.TIMES:format(E.Names.Number(line.times)))
end

function BattlePage.Refresh(faction, c)
  local source = E.Battle.Source(faction)
  local target = E.Standing.Goal(faction, EmissaryCharDB.target)
  local lines = E.Battle.Lines(faction, c, c.standing(faction.id), target, EmissaryDB.config.spillover)
  BattlePage.title:SetText(L.BATTLE_TITLE:format(E.Names.Map(source.battle.map)))
  BattlePage.goal:SetText(L.COLUMN_UP_TO:format(E.Names.Level((E.Standing.Of(target)))))
  for i, row in ipairs(BattlePage.rows) do
    row:SetShown(lines[i] ~= nil)
    if lines[i] then fillRow(row, lines[i], source, c) end
  end
  BattlePage.how:SetText(L.BATTLE_HOW:format(source.quests[source.battle.quests[1]].min))
  local name = E.Names.Faction(source)
  BattlePage.pays:SetText(#lines == 0 and L.BATTLE_ALONE:format(name) or (source == faction and L.BATTLE_HOME or L.BATTLE_SHARE):format(name))
end
