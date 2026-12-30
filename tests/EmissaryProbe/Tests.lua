-- The questions only the live game can answer. tools/probe_report.lua holds
-- their answers, under the same numbers.
local _, P = ...
local E = Emissary
local Read, First, Log = P.Read, P.First, P.Log

---------------------------------------------------------------------------
-- E03: what Emissary reads of the character, beside what the game says
---------------------------------------------------------------------------

-- The rank of a Legacy talent, or nil when the tree does not hold it.
local function talent(spell)
  local config = C_Traits and First(C_Traits.GetConfigIDBySystemID, 45)
  local info = config and First(C_Traits.GetConfigInfo, config)
  for _, tree in ipairs(type(info) == "table" and info.treeIDs or {}) do
    for _, id in ipairs(First(C_Traits.GetTreeNodes, tree) or {}) do
      local node = First(C_Traits.GetNodeInfo, config, id)
      for _, entry in ipairs(type(node) == "table" and node.entryIDs or {}) do
        local about = First(C_Traits.GetEntryInfo, config, entry)
        local definition = type(about) == "table" and about.definitionID and First(C_Traits.GetDefinitionInfo, about.definitionID)
        if type(definition) == "table" and definition.spellID == spell then return P.Describe(node.activeRank) end
      end
    end
  end
end

P.Auto("E03", { each = true }, function()
  local c = E.Character.Read()
  local skills = {}
  for _, index in ipairs(Read(GetProfessions)) do
    if type(index) == "number" then skills[#skills + 1] = Read(GetProfessionInfo, index)[7] end
  end
  Log("E03", true, {
    level = c.level, race = c.race, class = c.class, side = c.side, map = c.map, placed = c.x ~= nil and c.width ~= nil,
    diplomat = talent(E.Character.DIPLOMAT) or "<none>", bartering = talent(E.Character.BARTERING) or "<none>",
    legacy = Read(C_Traits and C_Traits.GetConfigIDBySystemID, 45), skills = skills,
    waypoint = Read(C_Map and C_Map.CanSetUserWaypointOnMap, c.map),
  })
end)

---------------------------------------------------------------------------
-- E04: every reputation, as the game gives it before we met the faction
---------------------------------------------------------------------------

local function standings()
  local out = {}
  for id in pairs(E.Reputations) do out[id] = E.Safe.Standing(id) end
  return out
end

P.Auto("E04", { each = true }, function()
  local known, unknown = standings(), {}
  for id in pairs(E.Reputations) do
    if not known[id] then unknown[#unknown + 1] = id end
  end
  table.sort(unknown)
  Log("E04", true, { race = E.Character.Read().race, level = E.Safe.Level(), known = known, unknown = unknown })
end)

---------------------------------------------------------------------------
-- E05: the points of a quest, those we expect and those that come
---------------------------------------------------------------------------

local WAIT = 5 -- seconds: Core/Learn.lua waits 1.5

local before, turned, waiting

local function moved(from, to)
  local out = {}
  for id, value in pairs(to) do
    if from[id] and value ~= from[id] then out[id] = value - from[id] end
  end
  return out
end

-- What our lists say this quest brings, by faction.
local function expected(id)
  local c, out = E.Character.Read(), {}
  for _, data in ipairs(E.Factions.list) do
    local quest = data.quests[id]
    if quest and quest.rep > 0 then out[data.id] = E.Standing.Gain(quest.rep, c.diplomat) end
    if quest and quest.loses then out[quest.loses[1]] = -quest.loses[2] end
  end
  for _, data in ipairs(E.Factions.list) do
    local quest = data.quests[id]
    if quest and quest.rep > 0 then
      for _, other in ipairs(E.Spillover.Group(data)) do
        local ours = E.Factions.Get(other).quests[id]
        if not (ours and ours.rep > 0) then
          local part = E.Spillover.Gain(data, quest, other, c.standing(other), c, EmissaryDB.config.spillover)
          out[other] = math.max(out[other] or 0, part)
        end
      end
    end
  end
  return out
end

local function finish()
  local now, record = standings(), turned
  turned = nil
  record.moved, before = moved(before, now), now
  local id = #record.quests == 1 and record.quests[1]
  record.kept = id and P.Describe(EmissaryDB.seen[id]) or nil
  record.shared = id and EmissaryDB.shared[id]
  record.flagged = id and P.Describe(E.Safe.QuestDone(id))
  record.found = id and EmissaryDB.found[id] ~= nil or nil
  if next(record.moved) or next(record.expected) then Log("E05", true, record) end
end

P.On("PLAYER_LOGIN", "E05", function()
  C_Timer.After(3, function() before = before or standings() end)
end)

P.On("QUEST_TURNED_IN", "E05", function(id)
  if not (P.CanUse(id) and before and E.ready) then return end
  if turned then
    table.insert(turned.quests, id)
    return
  end
  local known = false
  for _, data in ipairs(E.Factions.list) do
    local quest = data.quests[id]
    known = known or quest ~= nil and quest.seen == true
  end
  turned = { quests = { id }, at = GetTime(), expected = expected(id), early = next(moved(before, standings())) ~= nil,
    diplomat = E.Character.Read().diplomat, level = E.Safe.Level(), seenBefore = known, delays = {} }
  C_Timer.After(WAIT, finish)
end)

P.On("UPDATE_FACTION", "E05", function()
  if turned then
    if #turned.delays < 10 then table.insert(turned.delays, GetTime() - turned.at) end
  elseif before and not waiting then
    -- Kept back for a while: the points may come before the quest is handed in.
    waiting = true
    C_Timer.After(2, function()
      waiting = false
      if not turned then before = standings() end
    end)
  end
end)

---------------------------------------------------------------------------
-- E06, E07: who gives a quest, where, and could we take it as we said?
---------------------------------------------------------------------------

local met = {} -- once a session
local given = {} -- handed in this session: the game says it a moment later

-- Our own answer, as if we did not have the quest yet.
local function status(data, quest, past)
  local c = E.Character.Read()
  -- Done long ago: it may be too late for it now, and it was not then.
  if past then quest = setmetatable({ max = false, below = false, excludes = false }, { __index = quest }) end
  local free = setmetatable({
    done = function(id) return id ~= quest.id and (c.done(id) or given[id] == true) end,
    onQuest = function(id) return id ~= quest.id and c.onQuest(id) end,
  }, { __index = c })
  return E.Quests.Status(data, quest, free)
end

local function find(id)
  for _, data in ipairs(E.Factions.For(E.Safe.Side())) do
    if data.quests[id] then return data.quests[id], data end
  end
end

-- A quest no list of ours holds: enough to know it later.
local function unknown(id, info)
  local kept = EmissaryProbeDB.quests
  if kept[id] or find(id) then return end
  local kind, number, name = E.Safe.QuestGiver()
  local map = E.Safe.Map()
  local x, y = E.Safe.Position(map)
  kept[id] = { title = info.title or E.Safe.QuestTitle(id), level = info.questLevel or E.Safe.QuestLevel(id), repeatable = info.repeatable,
    kind = kind, npc = number, name = name, map = map, x = x, y = y, side = E.Safe.Side() }
end

local function offered(id, info)
  if type(id) ~= "number" or id == 0 then return end
  unknown(id, info)
  local quest, data = find(id)
  if not quest or met[id] then return end
  met[id] = true
  Log("E07", true, { quest = id, faction = data.id, status = status(data, quest), level = E.Safe.Level(), who = P.Who(),
    gift = quest.donation, title = GetLocale() == "enUS" and info.title ~= quest.name and info.title or nil })
end

P.On("GOSSIP_SHOW", "E07", function()
  for _, info in ipairs(C_GossipInfo and First(C_GossipInfo.GetAvailableQuests) or {}) do
    local plain = P.Describe(info)
    if type(plain) == "table" then offered(plain.questID, plain) end
  end
end)

-- E16: what our lists call open, and the one who gives it does not offer. The game
-- names people in the language of the player: a quest of theirs says who they are.
P.On("GOSSIP_SHOW", "E16", function()
  local offers, theirs = {}, {}
  for _, info in ipairs(C_GossipInfo and First(C_GossipInfo.GetAvailableQuests) or {}) do
    local plain = P.Describe(info)
    local id = type(plain) == "table" and plain.questID
    local quest = type(id) == "number" and find(id)
    if quest then offers[id] = true end
    if quest and quest.start and quest.start.name then theirs[quest.start.name .. (quest.start.map or "")] = true end
  end
  if not next(theirs) then return end
  local c, missing = E.Character.Read(), {}
  for _, data in ipairs(E.Factions.For(c.side)) do
    for id, quest in pairs(data.quests) do
      if quest.start and quest.start.name and theirs[quest.start.name .. (quest.start.map or "")] and not offers[id]
        and not given[id] and not quest.repeatable and not quest.donation and E.Quests.Status(data, quest, c) == "OPEN" then
        missing[id] = quest.name
      end
    end
  end
  local key = "E16"
  for _, list in ipairs({ offers, missing }) do
    local ids = {}
    for id in pairs(list) do ids[#ids + 1] = id end
    table.sort(ids)
    key = key .. " " .. table.concat(ids, ",")
  end
  if met[key] then return end
  met[key] = true
  Log("E16", next(missing) == nil, { who = P.Who(), level = c.level, missing = missing })
end)

-- The person in front of us, and how far we stand from where our list puts them.
local function person(event, id)
  local quest = find(id)
  local key = event .. id
  if met[key] then return end
  met[key] = true
  local kind, number, name = E.Safe.QuestGiver()
  local place = quest and (event == "QUEST_DETAIL" and quest.start or event == "QUEST_COMPLETE" and quest.finish) or nil
  local c = E.Character.Read()
  Log("E06", kind ~= nil, { event = event, quest = id, kind = kind, npc = number, named = name ~= nil,
    ours = quest ~= nil, map = c.map, theirs = place and place.map, yards = place and E.Quests.Distance(place, c) })
end

for _, event in ipairs({ "QUEST_DETAIL", "QUEST_COMPLETE" }) do
  P.On(event, "E06", function()
    local id = E.Safe.QuestShown()
    if not id or id == 0 then return Log("E06", false, { event = event, quest = "<none>" }) end
    if event == "QUEST_DETAIL" then offered(id, {}) end
    person(event, id)
  end)
end
for _, event in ipairs({ "QUEST_ACCEPTED", "QUEST_TURNED_IN" }) do
  P.On(event, "E06", function(id)
    if not P.CanUse(id) then return end
    if event == "QUEST_TURNED_IN" then given[id] = true end
    if find(id) then person(event, id) end
  end)
end

---------------------------------------------------------------------------
-- E08: the quests already done, which our lists would forbid
---------------------------------------------------------------------------

-- Each side has its own quest of the same name: does the game mark both when one is done?
local function twin(data, quest, c)
  if not quest.side or quest.side == c.side then return nil end
  for id, other in pairs(data.quests) do
    if other.name == quest.name and other.side == c.side and c.done(id) then return id end
  end
end

P.Auto("E08", { each = true }, function()
  local c, wrong, twins, done = E.Character.Read(), {}, {}, 0
  for _, data in ipairs(E.Factions.For(c.side)) do
    for id, quest in pairs(data.quests) do
      if c.done(id) and not quest.repeatable then
        done = done + 1
        local answer = status(data, quest, true)
        twins[id] = twin(data, quest, c)
        if not twins[id] and (answer == "NEVER" or answer == "LOCKED") then wrong[id] = answer end
      end
    end
  end
  Log("E08", next(wrong) == nil, { who = P.Who(), level = c.level, done = done, wrong = wrong, twins = twins })
end)

---------------------------------------------------------------------------
-- E09: does the game know the quests we may repeat? Their numbers are those of
-- Classic, and the tables of the client do not list repeatable quests.
---------------------------------------------------------------------------

local asked = {}

P.Auto("E09", {}, function()
  for _, data in ipairs(E.Factions.list) do
    for id, quest in pairs(data.quests) do
      if quest.repeatable then
        asked[id] = true
        Read(C_QuestLog and C_QuestLog.RequestLoadQuestByID, id)
      end
    end
  end
end)

P.On("QUEST_DATA_LOAD_RESULT", "E09", function(id, success)
  if P.CanUse(id) and asked[id] then
    EmissaryProbeDB.gifts[id] = { ok = P.Describe(success), title = E.Safe.QuestTitle(id), repeats = E.Safe.QuestRepeats(id) }
  end
end)

---------------------------------------------------------------------------
-- E10, E11: the prices of the lessons and of the animals
---------------------------------------------------------------------------

local function eachCost(fn)
  for _, data in ipairs(E.Factions.list) do
    for _, cost in ipairs(data.mount and data.mount.costs or {}) do fn(cost, data) end
  end
end

-- The standing that gives the discount on this cost.
local function giver(cost, c)
  local from = cost.discount == "HOME" and E.Factions.Home(c.race) or cost.discount
  return from and c.standing(from) or nil
end

P.On("TRAINER_SHOW", "E10", function()
  C_Timer.After(1, function()
    local c, bySpell = E.Character.Read(), {}
    eachCost(function(cost, data)
      local name = cost.spell and First(C_Spell and C_Spell.GetSpellName, cost.spell)
      if name then bySpell[name] = { cost = cost, faction = data.id } end
    end)
    for i = 1, First(GetNumTrainerServices) or 0 do
      local info = Read(GetTrainerServiceInfo, i)
      local ours = info[1] and bySpell[info[1]]
      if ours and not met["lesson" .. ours.cost.spell] then
        met["lesson" .. ours.cost.spell] = true
        Log("E10", true, { spell = ours.cost.spell, key = ours.cost.key, price = Read(GetTrainerServiceCost, i)[1], listed = ours.cost.price,
          level = info[4], state = info[2], standing = giver(ours.cost, c), unsure = ours.cost.unsure })
      end
    end
  end)
end)

P.On("MERCHANT_SHOW", "E11", function()
  local c, byItem = E.Character.Read(), {}
  eachCost(function(cost) if cost.item then byItem[cost.item] = cost end end)
  for i = 1, First(GetMerchantNumItems) or 0 do
    local item = First(GetMerchantItemID, i)
    local cost = item and byItem[item]
    if cost and not met["item" .. item] then
      met["item" .. item] = true
      local info = Read(C_MerchantFrame and C_MerchantFrame.GetItemInfo, i)[1]
      Log("E11", true, { item = item, key = cost.key, price = type(info) == "table" and info.price or "<none>", listed = cost.price,
        standing = giver(cost, c), bartering = c.bartering })
    end
  end
end)

---------------------------------------------------------------------------
-- E15: the sellers of rewards: what they sell, what it asks for, its price
---------------------------------------------------------------------------

-- The standing a line of the merchant asks for, read in its tooltip: the
-- faction (its number when it is one of ours), and the points.
local function asks(i)
  local form = _G.ITEM_REQ_REPUTATION -- "Requires %s - %s"
  local data = C_TooltipInfo and First(C_TooltipInfo.GetMerchantItem, i)
  if type(form) ~= "string" or type(data) ~= "table" then return nil end
  local pattern = "^" .. form:gsub("%%%d?%$?s", "\1"):gsub("%p", "%%%0"):gsub("\1", "(.+)") .. "$"
  for _, line in ipairs(P.CanUse(data.lines) and data.lines or {}) do
    local text = P.CanUse(line.leftText) and line.leftText
    local name, rank = nil, nil
    if type(text) == "string" then name, rank = text:match(pattern) end
    if name then
      local id, points = name, rank
      for _, faction in ipairs(E.Factions.list) do if E.Names.Faction(faction) == name then id = faction.id end end
      for _, level in ipairs(E.Standing.LEVELS) do if E.Names.Level(level) == rank then points = level.from end end
      return id, points
    end
  end
end

-- What a line of the merchant costs in tokens: { token, how many }.
local function paidIn(i)
  if (First(GetMerchantItemCostInfo, i) or 0) == 0 then return nil end
  local ok, _, count, link = pcall(GetMerchantItemCostItem, i, 1)
  if not ok or not P.CanUse(count) or not P.CanUse(link) or type(link) ~= "string" then return nil end
  return { tonumber(link:match("item:(%d+)")), count }
end

-- What our lists say this person sells: item -> reward, and for whom.
local function goodsOf(npc)
  local out, id = {}, nil
  for _, faction in ipairs(E.Factions.list) do
    for _, reward in ipairs(faction.sellers and faction.sellers[npc] and faction.rewards or {}) do
      for _, by in ipairs(reward.by or {}) do if by == npc then out[reward.item], id = reward, faction.id end end
    end
  end
  return out, id
end

P.On("MERCHANT_SHOW", "E15", function()
  C_Timer.After(1, function() -- the tooltips come a moment later
    local kind, npc, name = E.Safe.QuestGiver()
    if kind ~= "Creature" or met["seller" .. npc] then return end
    local ours, faction = goodsOf(npc)
    local c, sold, count = E.Character.Read(), {}, 0
    local row = { npc = npc, faction = faction, checked = 0, prices = {}, costs = {}, ranks = {}, missing = {}, extra = {}, bartering = c.bartering,
      standing = faction and c.standing(faction) }
    for i = 1, First(GetMerchantNumItems) or 0 do
      local item = First(GetMerchantItemID, i)
      local info = First(C_MerchantFrame and C_MerchantFrame.GetItemInfo, i)
      local price, stack = nil, nil
      if type(info) == "table" then price, stack = P.Describe(info.price), P.Describe(info.stackCount) end
      local who, at = asks(i)
      local reward = item and ours[item]
      if item then sold[item] = true end
      if reward then
        row.checked, count = row.checked + 1, count + 1
        row.prices[item] = { price, reward.price, stack, reward.stack or 1 }
        if reward.cost then row.costs[item] = { paidIn(i) or false, reward.cost } end
        if at ~= reward.at then row.ranks[item] = { at or "<none>", reward.at, reward.note } end
      elseif item and who then
        count = count + 1
        row.extra[item] = { faction = who, at = at, price = price, stack = stack, cost = paidIn(i) }
      end
    end
    if count == 0 then return end -- not a seller of rewards, or the list is not there yet
    met["seller" .. npc] = true
    for item in pairs(ours) do if not sold[item] then row.missing[#row.missing + 1] = item end end
    table.sort(row.missing)
    if not faction then row.name, row.map, row.x, row.y = name, c.map, c.x, c.y end
    Log("E15", #row.missing == 0 and next(row.ranks) == nil and next(row.extra) == nil, row)
  end)
end)

---------------------------------------------------------------------------
-- E12: every page of our side, drawn and hidden again before the next image
---------------------------------------------------------------------------

-- The texts too long for their place, in a frame and all it holds.
local function cut(frame, out)
  for _, region in ipairs({ frame:GetRegions() }) do
    if region.IsTruncated and region:IsShown() and First(region.IsTruncated, region) == true and #out < 20 then
      out[#out + 1] = P.Describe(region:GetText())
    end
  end
  for _, child in ipairs({ frame:GetChildren() }) do
    if child:IsShown() then cut(child, out) end
  end
  return out
end

-- page -> the setting that changes it, and its values.
local PAGES = {
  { "FACTIONS" }, { "QUESTS", "filter", E.Quests.FILTERS }, { "PLAN", "strategy", E.Strategy.LIST },
  { "GIFTS" }, { "BATTLE" }, { "MOUNT", "mount", E.Mount.LIST },
  { "REWARDS", "rewards", E.Rewards.FILTERS },
}

local function draw(page, setting, value)
  if setting then EmissaryCharDB[setting] = value end
  local start = debugprofilestop()
  local ok, err = pcall(E.Window.Open, page)
  local ms = debugprofilestop() - start
  local name = value and page .. " " .. value or page
  if not ok then return name, { ms = ms, err = P.CanUse(err) and tostring(err) or "<secret>" } end
  local texts = cut(E.Window.frame, {})
  return name, { ms = ms, cut = #texts > 0 and texts or nil }
end

P.Auto("E12", { times = #E.Factions.list, each = true }, function(done)
  local Window, saved, config = E.Window, EmissaryCharDB, EmissaryDB.config
  local faction = E.Factions.For(E.Safe.Side())[done + 1]
  if not faction or Window.frame and Window.frame:IsShown() then return false end
  local old = { faction = saved.faction, filter = saved.filter, strategy = saved.strategy, mount = saved.mount,
    rewards = saved.rewards }
  local page, sound = Window.page, config.sound
  local pages, fine = {}, true
  -- Another people needs another window. The next opening makes a new one.
  config.sound, saved.faction, Window.frame = false, faction.id, nil
  for _, item in ipairs(PAGES) do
    for _, value in ipairs(item[3] or { false }) do
      local name, result = draw(item[1], item[2], value or nil)
      pages[name], fine = result, fine and not result.err
    end
  end
  if Window.frame then Window.frame:Hide() end
  Window.frame, Window.page, config.sound = nil, page, sound
  for key, value in pairs(old) do saved[key] = value end
  Log("E12", fine, { faction = faction.id, locale = GetLocale(), pages = pages })
end)

---------------------------------------------------------------------------
-- E13: what an item given with a gift is worth when we use it (the valor token
-- of the Argent Dawn), and whether the Diplomat talent counts on it
---------------------------------------------------------------------------

local bonuses, had, watching = {}, {}, false

for _, data in ipairs(E.Factions.list) do
  for _, quest in pairs(data.quests) do
    if quest.bonus then bonuses[quest.bonus[1]] = { faction = data.id, listed = quest.bonus[2] } end
  end
end

-- One item less and more standing, in the same moment: we used it.
local function tokens()
  watching = false
  for item, bonus in pairs(bonuses) do
    local old, now = had[item], { count = E.Safe.Count(item), standing = E.Safe.Standing(bonus.faction) }
    had[item] = now
    if old and old.standing and now.standing and old.count - now.count == 1 and now.standing > old.standing then
      Log("E13", true, { item = item, gained = now.standing - old.standing, listed = bonus.listed, diplomat = E.Character.Read().diplomat })
    end
  end
end

for _, event in ipairs({ "BAG_UPDATE_DELAYED", "UPDATE_FACTION" }) do
  P.On(event, "E13", function()
    if watching or not E.ready then return end
    watching = true
    C_Timer.After(1.5, tokens)
  end)
end

---------------------------------------------------------------------------
-- E14: what a creature pays when it dies. No table of the client says it, and
-- the numbers of the hunts are those of Classic
---------------------------------------------------------------------------

local rest, victim, changes, handedAt, looking = nil, nil, 0, -math.huge, false

-- The creature we have just killed: our target, dead.
local function corpse()
  local guid = P.First(UnitGUID, "target")
  local kind, id = nil, nil
  if type(guid) == "string" then kind, id = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-") end
  if kind ~= "Creature" or P.First(UnitIsDead, "target") ~= true then return nil end
  return { id = tonumber(id), level = P.First(UnitLevel, "target") }
end

local function killed()
  looking = false
  local old, seen, times = rest, victim, changes
  rest, victim, changes = standings(), nil, 0
  if not (old and seen) or GetTime() - handedAt < WAIT then return end
  local gained, listed = moved(old, rest), {}
  if not next(gained) then return end
  local from = {}
  for id in pairs(gained) do
    from[id] = old[id]
    local data = E.Factions.Get(id)
    listed[id] = data and data.hunt and data.hunt.points or nil
  end
  -- Once a session for each creature, each level of ours and each reaction.
  local level = E.Safe.Level()
  local key = ("kill %s %s"):format(tostring(seen.id), tostring(level))
  local first = next(from)
  key = key .. " " .. E.Standing.Of(from[first] or 0).key
  if met[key] then return end
  met[key] = true
  Log("E14", true, { creature = seen.id, theirs = seen.level, level = level, moved = gained, from = from, listed = listed, changes = times,
    grouped = P.First(IsInGroup), diplomat = E.Character.Read().diplomat })
end

P.On("PLAYER_LOGIN", "E14", function()
  C_Timer.After(3, function() rest = rest or standings() end)
end)
P.On("QUEST_TURNED_IN", "E14", function() handedAt = GetTime() end)
P.On("UPDATE_FACTION", "E14", function()
  if not E.ready then return end
  victim, changes = victim or corpse(), changes + 1
  if looking then return end
  looking = true
  C_Timer.After(1, killed)
end)
