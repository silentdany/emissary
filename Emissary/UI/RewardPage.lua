-- The rewards: what each standing opens on the left, the item we look at on
-- the right.
local E = Emissary
local L = E.L
local Theme = E.Theme

local RewardPage = {}
E.RewardPage = RewardPage
E.Window.pages.REWARDS = RewardPage

local LIST, PAPER, PAPER_WIDTH, PAPER_HEIGHT = 436, 464, 284, 332
local ROW = 34
local SHINE = "Interface\\QuestFrame\\UI-QuestLogTitleHighlight"
local CHECK = "Interface\\Buttons\\UI-CheckBox-Check"
local UNKNOWN = "Interface\\Icons\\INV_Misc_QuestionMark"

local function money(reward)
  local price = E.Names.Money(reward.price)
  return reward.stack and L.REWARD_STACK:format(price, reward.stack) or price
end

-- "Level 48, Leather, Shoulder", in the words of the game.
local function kind(reward)
  local parts = {}
  if reward.level then parts[1] = L.REWARD_LEVEL:format(reward.level) end
  for _, word in ipairs(E.Names.ItemKind(reward.item)) do parts[#parts + 1] = word end
  return table.concat(parts, ", ")
end

local function makeRow(row)
  row.back = Theme.Fill(row, 0, 0, row.width, ROW - 2, { 0, 0, 0, 0.42 }, { layer = "BACKGROUND" })
  row.chosen = Theme.Image(row, 0, 0, row.width, ROW - 2, { file = SHINE, layer = "BORDER", add = true, color = { 0.78, 0.60, 1.00 } })
  row.shine = Theme.Image(row, 0, 0, row.width, ROW - 2, { file = SHINE, layer = "HIGHLIGHT", add = true, color = { 0.78, 0.60, 1.00 } })
  row.shine:SetAlpha(0.6)
  row.icon = Theme.Icon(row, 4, 4, 24, UNKNOWN)
  row.name = Theme.Text(row, "GameFontNormal", 36, 3, row.width - 150, 14, { line = true })
  row.what = Theme.Text(row, "GameFontNormalSmall", 36, 18, row.width - 150, 12, { color = Theme.GRAY, line = true })
  row.price = Theme.Text(row, "GameFontNormalSmall", row.width - 112, 10, 104, 12, { align = "RIGHT", color = Theme.GOLD, line = true })
  -- What is paid in tokens: how many, and their icon.
  row.cost = Theme.Text(row, "GameFontNormalSmall", row.width - 134, 10, 104, 12, { align = "RIGHT", color = Theme.GOLD, line = true })
  row.token = Theme.Icon(row, row.width - 26, 7, 18, UNKNOWN)
  row.check = Theme.Image(row, 20, 14, 18, 18, { file = CHECK, level = 3 })
  -- The title of a standing.
  row.title = Theme.Text(row, "GameFontNormal", 6, 12, 200, 14, { color = Theme.GOLD, line = true })
  row.left = Theme.Text(row, "GameFontNormalSmall", row.width - 210, 14, 202, 12, { align = "RIGHT", line = true })
  Theme.Tooltip(row, function(tip) if row.item.reward then tip:SetItemByID(row.item.reward.item) end end)
  row:SetScript("OnClick", function()
    if not row.item.reward then return end
    Theme.Sound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    RewardPage.Show(row.item.reward)
  end)
end

local function fillRow(row, line)
  local reward = line.reward
  for _, part in ipairs({ "back", "shine", "icon", "name", "what", "price" }) do row[part]:SetShown(reward ~= nil) end
  for _, part in ipairs({ "cost", "token" }) do row[part]:SetShown(reward ~= nil and reward.cost ~= nil) end
  row.title:SetShown(reward == nil)
  row.left:SetShown(reward == nil)
  row.chosen:SetShown(reward ~= nil and reward == RewardPage.selected)
  row.check:SetShown(reward ~= nil and RewardPage.c.count(reward.item) > 0)
  if not reward then
    row.title:SetText(E.Names.Standing(line.at))
    row.left:SetText(line.missing > 0 and L.REWARD_LEFT:format(E.Names.Number(line.missing)) or L.REWARD_REACHED)
    Theme.Color(row.left, line.missing > 0 and Theme.GRAY or Theme.WHITE)
    return
  end
  row.icon:SetTexture(E.Names.ItemIcon(reward.item) or UNKNOWN)
  row.icon:SetDesaturated(RewardPage.c.standing(RewardPage.faction.id) < E.Rewards.Asks(RewardPage.faction, reward, RewardPage.c))
  row.name:SetWidth(row.width - (reward.cost and 100 or 150)) -- a count of tokens is short, the names of recipes are long
  row.name:SetText(E.Names.Item(reward.item, RewardPage.faction))
  Theme.Color(row.name, E.Names.ItemColor(reward) or Theme.WHITE)
  row.what:SetText(kind(reward))
  row.price:SetText(reward.price and money(reward) or reward.quest and L.REWARD_BY_QUEST or "")
  if reward.cost then
    row.cost:SetText(E.Names.Number(reward.cost[2]))
    row.token:SetTexture(E.Names.ItemIcon(reward.cost[1]) or UNKNOWN)
  end
end

function RewardPage.Build(view)
  RewardPage.filters = {}
  for i, id in ipairs(E.Rewards.FILTERS) do
    RewardPage.filters[id] = Theme.Button(view, (i - 1) * 212, 0, 204, L["REWARDS_" .. id], function()
      EmissaryCharDB.rewards = id
      RewardPage.Refresh(RewardPage.faction, E.Character.Read(), true)
    end)
  end
  RewardPage.list = Theme.List(view, 0, 44, LIST, 9 * ROW, ROW, makeRow, fillRow)
  RewardPage.empty = Theme.Text(view, "GameFontNormal", 40, 160, LIST - 80, 80, { align = "CENTER", text = L.REWARDS_EMPTY })
  RewardPage.count = Theme.Text(view, "GameFontNormalSmall", 4, 44 + 9 * ROW + 8, LIST, 14, { color = Theme.GRAY })

  local paper = Theme.Parchment(view, PAPER, 48, PAPER_WIDTH, PAPER_HEIGHT)
  RewardPage.paper = paper
  local width = PAPER_WIDTH - 40
  local function text(font, color) return Theme.Text(paper, font, 16, 0, width, 0, { color = color }) end
  RewardPage.title, RewardPage.state = text("QuestTitleFont", Theme.INK), text("GameFontNormal", Theme.RED)
  RewardPage.about = text("GameFontNormal", Theme.INK)
  RewardPage.fromLabel, RewardPage.from = text("GameFontNormalSmall", Theme.FADED), text("GameFontNormal", Theme.INK)
  RewardPage.note = text("GameFontNormalSmall", Theme.FADED)
  RewardPage.flow = Theme.Flow(paper, 16)
  RewardPage.go = Theme.Button(paper, 52, PAPER_HEIGHT - 38, 180, L.SHOW_ON_MAP, function() E.Points.Go(RewardPage.place) end)
end

-- What we still need, in a line each.
local function state(faction, reward, c)
  local lines, asks = {}, E.Rewards.Asks(faction, reward, c)
  local missing = asks - c.standing(faction.id)
  if missing > 0 then
    lines[1] = L.REWARD_ASKS:format(E.Names.Standing(asks), E.Names.Number(missing))
  elseif asks == 0 then
    lines[1] = L.REWARD_NATIVE
  else
    lines[1] = L.REWARD_READY:format(E.Names.Standing(asks))
  end
  if (reward.level or 1) > c.level then lines[2] = L.STATUS_LATER:format(reward.level) end
  if reward.skill and c.skill(reward.skill[1]) < reward.skill[2] then
    lines[#lines + 1] = L.STATUS_SKILL:format(E.Names.Skill(reward.skill[1]), reward.skill[2])
  end
  return table.concat(lines, "\n")
end

local function about(reward)
  local lines = { kind(reward) }
  if reward.price then
    lines[#lines + 1] = L.REWARD_PRICE:format(money(reward))
  elseif reward.cost then
    local token, count = reward.cost[1], reward.cost[2]
    lines[#lines + 1] = L.REWARD_COST:format(E.Names.Number(count), E.Names.Item(token, RewardPage.faction),
      E.Names.Number(RewardPage.c.count(token)))
  elseif reward.by then
    lines[#lines + 1] = L.REWARD_NO_PRICE
  end
  return table.concat(lines, "\n")
end

function RewardPage.Detail()
  local faction, c, reward = RewardPage.faction, RewardPage.c, RewardPage.selected
  RewardPage.paper:SetShown(reward ~= nil)
  if not reward then return end
  local flow, Put = RewardPage.flow, RewardPage.flow.Put
  local sellers, from = E.Rewards.Sellers(faction, reward, c), {}
  for i, seller in ipairs(sellers) do from[i] = E.Names.Place(seller) end
  local label = #sellers > 1 and L.REWARD_SELLERS or #sellers == 1 and L.REWARD_SELLER or nil
  if reward.quest then
    from[1], label = E.Names.Quest({ id = reward.quest[1], name = reward.quest[2] }), L.REWARD_QUEST
  end
  flow.Start(14)
  Put(RewardPage.title, E.Names.Item(reward.item, faction))
  Put(RewardPage.state, state(faction, reward, c), 3)
  Put(RewardPage.about, about(reward), 6)
  Put(RewardPage.fromLabel, label, 8)
  Put(RewardPage.from, table.concat(from, "\n"), 1)
  Put(RewardPage.note, reward.note and L["REWARD_NOTE_" .. reward.note] or nil, 8)
  RewardPage.place = sellers[1]
  RewardPage.go:SetShown(sellers[1] ~= nil and sellers[1].map ~= nil)
end

function RewardPage.Show(reward)
  RewardPage.selected = reward
  RewardPage.list.Set(RewardPage.lines, true)
  RewardPage.Detail()
end

function RewardPage.Refresh(faction, c, top)
  local filter = EmissaryCharDB.rewards
  local moved = RewardPage.shown ~= faction.id
  local count, kept
  RewardPage.shown, RewardPage.faction, RewardPage.c = faction.id, faction, c
  RewardPage.lines, count = E.Rewards.List(faction, c, filter)
  for _, line in ipairs(RewardPage.lines) do kept = kept or line.reward ~= nil and line.reward == RewardPage.selected end
  if not kept then RewardPage.selected = RewardPage.lines[2] and RewardPage.lines[2].reward end
  for id, button in pairs(RewardPage.filters) do button.Select(id == filter) end
  RewardPage.list.Set(RewardPage.lines, not (top or moved))
  RewardPage.empty:SetShown(count == 0)
  RewardPage.count:SetText(L.REWARDS_COUNT:format(count, #faction.rewards))
  RewardPage.Detail()
end
