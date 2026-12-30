-- The plan: three ways to the standing we want, step by step.
local E = Emissary
local L = E.L
local Theme = E.Theme

local PlanPage = {}
E.PlanPage = PlanPage
E.Window.pages.PLAN = PlanPage

local ROW, LIST, PAPER = 34, 436, 464

local function makeRow(row)
  Theme.Fill(row, 0, 0, row.width, ROW - 2, { 0, 0, 0, 0.42 }, { layer = "BACKGROUND" })
  Theme.Image(row, 0, 0, row.width, ROW - 2, { file = "Interface\\QuestFrame\\UI-QuestLogTitleHighlight", layer = "HIGHLIGHT",
    add = true, color = { 0.78, 0.60, 1.00 } }):SetAlpha(0.6)
  row.number = Theme.Text(row, "GameFontNormalSmall", 2, 10, 22, 12, { align = "CENTER", color = Theme.GRAY })
  row.icon = Theme.Icon(row, 28, 3, 26)
  row.name = Theme.Text(row, "GameFontNormal", 62, 3, row.width - 130, 14, { color = Theme.WHITE, line = true })
  row.what = Theme.Text(row, "GameFontNormalSmall", 62, 18, row.width - 130, 12, { color = Theme.GRAY, line = true })
  row.gain = Theme.Text(row, "GameFontNormal", row.width - 66, 9, 58, 14, { align = "RIGHT", color = Theme.GOLD })
  row:SetScript("OnClick", function() PlanPage.Go(row.item) end)
end

local function fillRow(row, step)
  row.number:SetText(step.number)
  row.gain:SetText(L.PLUS:format(E.Names.Number(step.points)))
  if step.kind == "ZONE" then
    row.icon:SetTexture(E.ZoneIcons[step.map] or E.ZONE_ICON)
    row.name:SetText(E.Names.Map(step.map))
    row.what:SetText((#step.entries == 1 and L.QUEST_ONE or L.QUESTS_MANY):format(#step.entries))
  elseif step.kind == "SHARE" then
    row.icon:SetTexture(E.Look(step.faction).icon)
    row.name:SetText(L.SHARE:format(E.Names.Faction(step.faction)))
    row.what:SetText(L.SHARE_WHAT:format(E.Names.Number(#step.entries),
      E.Spillover.Rate(step.faction, EmissaryDB.config.spillover) * 100))
  elseif step.kind == "ROUND" then
    row.icon:SetTexture(E.Look(PlanPage.faction).icon)
    row.name:SetText((step.times == 1 and L.ROUND_ONE or L.ROUNDS_MANY):format(E.Names.Number(step.times)))
    row.what:SetText((#step.entries == 1 and L.ROUND_QUEST or L.ROUND_QUESTS):format(#step.entries, E.Names.Standing(step.to)))
  elseif step.kind == "HUNT" then
    local camp = step.camp
    row.icon:SetTexture(E.ZoneIcons[camp.map] or E.ZONE_ICON)
    row.name:SetText(L["HUNT_" .. PlanPage.faction.hunt.prey]:format(E.Names.Number(step.kills)))
    row.what:SetText(L.HUNT_WHERE:format(E.Names.Map(camp.map), camp.level, camp.top))
  else
    local gift = step.gift
    row.icon:SetTexture(E.Names.ItemIcon(gift.item) or E.ZONE_ICON)
    row.name:SetText(E.Names.Quest(gift.quest))
    row.what:SetText(L.GIVE:format(E.Names.Number(gift.need), E.Names.Item(gift.item, PlanPage.faction)))
  end
end

-- A step of quests opens its first quest, that of another capital turns to it,
-- a gift opens the donations, a hunt the map.
function PlanPage.Go(step)
  if step.kind == "HUNT" then return E.Points.Go(step.camp) end
  if step.kind == "GIFT" then return E.Window.Open("GIFTS") end
  if step.kind == "SHARE" then
    EmissaryCharDB.faction, E.Window.page = step.faction.id, "QUESTS"
    return E.Window.Rebuild()
  end
  -- The last quest of a round is the one that just opened.
  E.QuestPage.Open(step.entries[step.kind == "ROUND" and #step.entries or 1].quest.id)
end

-- The name of a plan. Gifts that are not cloth ask for other words.
local function name(id, faction)
  local gifts = faction.donations
  if id == "HUNT" and not (gifts and faction.hunt.cap < E.Standing.EXALTED) then return "HUNT_ONLY" end
  if id == "ROUNDS" and #faction.rounds == 1 then return "ROUND" end
  if id == "CHEAP" and not gifts then return "CHEAP_QUESTS" end
  if gifts and #gifts.once == 0 and (id == "CHEAP" or id == "FAST") then return id .. "_GOODS" end
  return id
end

function PlanPage.Build(view, faction)
  PlanPage.choices = {}
  for i, id in ipairs(E.Strategy.For(faction)) do
    PlanPage.choices[id] = Theme.Button(view, (i - 1) * 252, 0, 244, L["STRATEGY_" .. name(id, faction)], function()
      EmissaryCharDB.strategy = id
      PlanPage.Refresh(PlanPage.faction, E.Character.Read())
    end)
  end
  PlanPage.list = Theme.List(view, 0, 44, LIST, 10 * ROW, ROW, makeRow, fillRow)
  PlanPage.empty = Theme.Text(view, "GameFontNormal", 40, 80, LIST - 80, 240, { align = "CENTER" })
  local paper = Theme.Parchment(view, PAPER, 48, 284, 332)
  local function text(font, color) return Theme.Text(paper, font, 16, 0, 244, 0, { color = color }) end
  PlanPage.title, PlanPage.intro = text("QuestTitleFont", Theme.INK), text("GameFontNormal", Theme.INK)
  PlanPage.numbers, PlanPage.result = text("GameFontNormal", Theme.INK), text("GameFontNormal", Theme.GREEN)
  PlanPage.note = text("GameFontNormalSmall", Theme.FADED)
  PlanPage.flow = Theme.Flow(paper, 16)
end

-- Rounds: how many quests in all, what to bring, what to kill.
local function rounds(plan, c)
  local needs, points = E.Rounds.Needs(plan.steps, c), 0
  if needs.quests == 0 then return "" end
  for _, step in ipairs(plan.steps) do points = points + step.points end
  local lines = { L.PLAN_QUESTS:format(E.Names.Number(needs.quests), E.Names.Number(points)) }
  local bring, kill = { L.PLAN_GATHER }, { L.PLAN_KILL }
  for _, item in ipairs(needs.items) do
    if item.missing > 0 then
      bring[#bring + 1] = L.PLAN_ITEM:format(E.Names.Number(item.missing), E.Names.Item(item.id, PlanPage.faction))
    end
  end
  for _, creature in ipairs(needs.kills) do
    kill[#kill + 1] = L.PLAN_ITEM:format(E.Names.Number(creature.need), L["CREATURE_" .. creature.id])
  end
  if #bring > 1 then lines[#lines + 1] = table.concat(bring, "\n") end
  if #kill > 1 then lines[#lines + 1] = table.concat(kill, "\n") end
  return table.concat(lines, "\n\n")
end

local function numbers(plan)
  local quests, points, others, shared, cloth, hunt, kills = 0, 0, 0, 0, {}, nil, 0
  for _, step in ipairs(plan.steps) do
    if step.kind == "ZONE" then quests, points = quests + #step.entries, points + step.points end
    if step.kind == "SHARE" then others, shared = others + #step.entries, shared + step.points end
    if step.kind == "HUNT" then hunt, kills = step, kills + step.kills end
  end
  local lines = {}
  if quests > 0 then lines[1] = (quests == 1 and L.PLAN_QUEST or L.PLAN_QUESTS):format(E.Names.Number(quests), E.Names.Number(points)) end
  if others > 0 then lines[#lines + 1] = L.PLAN_SHARED:format(E.Names.Number(others), E.Names.Number(shared)) end
  if hunt then
    lines[#lines + 1] = L.PLAN_HUNT:format(L["HUNT_" .. PlanPage.faction.hunt.prey]:format(E.Names.Number(kills)), hunt.each,
      E.Names.Level((E.Standing.Of(hunt.to))))
  end
  if plan.gifts then
    for _, entry in ipairs(E.Donations.Items(plan.gifts)) do
      if entry.missing > 0 then
        cloth[#cloth + 1] = L.PLAN_ITEM:format(E.Names.Number(entry.missing), E.Names.Item(entry.item, PlanPage.faction))
      end
    end
  end
  -- Any of them does: the others take the place of the last one.
  local again = plan.gifts and plan.gifts.again
  if #cloth > 0 and PlanPage.faction.donations.bound and not (again and again.also) then
    for _, gift in ipairs(plan.gifts.others) do
      cloth[#cloth + 1] = L.PLAN_OR:format(E.Names.Number(gift.missing), E.Names.Item(gift.item, PlanPage.faction))
    end
  end
  if #cloth > 0 then lines[#lines + 1] = L.PLAN_GATHER .. "\n" .. table.concat(cloth, "\n") end
  return table.concat(lines, "\n\n")
end

function PlanPage.Refresh(faction, c)
  local id = EmissaryCharDB.strategy
  if not PlanPage.choices[id] then id = PlanPage.choices.CHEAP and "CHEAP" or E.Strategy.For(faction)[1] end
  PlanPage.faction = faction
  local plan = E.Strategy.Build(id, faction, c, E.Standing.Goal(faction, EmissaryCharDB.target), EmissaryDB.config.spillover)
  for i, step in ipairs(plan.steps) do step.number = i end
  for key, button in pairs(PlanPage.choices) do button.Select(key == id) end
  PlanPage.list.Set(plan.steps, PlanPage.shown == id)
  PlanPage.shown = id
  local arrived = plan.reached and #plan.steps == 0
  PlanPage.empty:SetText(#plan.steps > 0 and "" or arrived and L.PLAN_ARRIVED or E.Quests.Known(faction) and L.PLAN_EMPTY or E.Names.Silence(faction))
  local goal = E.Names.Level((E.Standing.Of(plan.target)))
  local flow, Put = PlanPage.flow, PlanPage.flow.Put
  flow.Start(14)
  Put(PlanPage.title, L["STRATEGY_" .. name(id, faction)])
  Put(PlanPage.intro, L["INTRO_" .. name(id, faction)], 6)
  Put(PlanPage.numbers, id == "ROUNDS" and rounds(plan, c) or numbers(plan), 10)
  local result
  if plan.reached then
    result = L.PLAN_REACHED:format(goal)
  elseif id == "LEVELING" then
    result = L.PLAN_LATER:format(E.Names.Number(plan.later))
  else
    result = L.PLAN_SHORT:format(E.Names.Number(plan.target - plan.points), goal)
  end
  Theme.Color(PlanPage.result, plan.reached and Theme.GREEN or Theme.RED)
  Put(PlanPage.result, result, 10)
  local level = E.Strategy.Level(id, faction)
  local note = level and c.level < level and L.PLAN_FOR:format(level) or nil
  if id == "HUNT" then
    local low = E.Hunt.Low(E.Hunt.Camp(faction, c), c) and L.HUNT_LOW or note
    note = L["HUNT_NOTE_" .. faction.hunt.prey] .. (low and "\n" .. low or "")
  end
  local battle = not arrived and E.Battle.Source(faction)
  if battle then note = (note and note .. "\n" or "") .. L.PLAN_BATTLE:format(E.Names.Map(battle.battle.map)) end
  Put(PlanPage.note, note, 10)
end
