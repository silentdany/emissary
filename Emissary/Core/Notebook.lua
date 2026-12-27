-- The quests no list of ours knows: new in Forever, or of a faction we do not
-- plan yet. When one pays reputation we write down what the game showed: the
-- quest, its people, their places, the points. Of the player, only the level,
-- the side, the talent that changes the points and the language.
--
-- It serves twice: a quest that pays one of our factions joins its list at
-- once, for every character of the account, and tools/found.lua reads the
-- saved file to write a new faction.
local E = Emissary
local Safe = E.Safe

local Notebook = {}
E.Notebook = Notebook

local function percent(value)
  return value and math.floor(value * 1000 + 0.5) / 10
end

-- Who we are talking to, and where we stand. Never the name of a player, who
-- may have shared the quest.
local function person()
  local map = Safe.Map()
  local x, y = Safe.Position(map)
  local kind, id, name = Safe.QuestGiver()
  if not x and not name then return nil end
  return { name = name, kind = kind, id = id, map = x and map or nil, x = percent(x), y = percent(y) }
end

-- The window of the offer: once the quest is accepted it is closed, and nobody is
-- in front of us any more (the probe, E06).
local offer = {}
E:On("QUEST_DETAIL", function() offer = { id = Safe.QuestShown(), start = person() } end)

-- Met when the quest is taken, often long before the points: kept with the
-- character while the quest is in the log.
E:On("QUEST_ACCEPTED", function(_, id)
  id = Safe.Value(id)
  if not (id and E.ready) then return end
  local taken = EmissaryCharDB.taken
  for quest in pairs(taken) do
    if quest ~= id and not Safe.OnQuest(quest) then taken[quest] = nil end
  end
  taken[id] = { start = offer.id == id and offer.start or person(), level = Safe.Level() }
end)

-- The window of the reward: it may be closed once the quest is handed in.
local reward = {}
E:On("QUEST_COMPLETE", function() reward = { id = Safe.QuestShown(), finish = person() } end)

-- What the game says of a quest at the moment it is handed in.
function Notebook.Look(id)
  local taken = EmissaryCharDB.taken[id] or {}
  EmissaryCharDB.taken[id] = nil
  return {
    name = Safe.QuestTitle(id), level = Safe.QuestLevel(id), min = taken.level or Safe.Level(), side = Safe.Side(),
    start = taken.start, finish = reward.id == id and reward.finish or person(), repeatable = Safe.QuestRepeats(id) or nil,
  }
end

-- The factions that share with this one, itself included.
local function together(data)
  return data.group and E.Spillover.Group(data) or { data.id }
end

-- Do our lists already say what this quest pays to this faction, or to one
-- that shares with it?
local function told(id, faction)
  for _, data in ipairs(E.Factions.list) do
    local quest = data.quests[id]
    if quest and quest.rep > 0 then
      if data.id == faction then return true end
      for _, other in ipairs(together(data)) do
        if other == faction then return true end
      end
    end
  end
  return false
end

-- `moved`: faction -> points that came in, talent included.
function Notebook.Keep(id, look, moved, diplomat)
  local points
  for faction, gained in pairs(moved) do
    if gained ~= 0 and not told(id, faction) then
      points = points or {}
      points[faction] = gained
    end
  end
  if not points then return end
  local before = EmissaryDB.found[id]
  if before then
    look.start = look.start or before.start
    look.min = math.min(look.min, before.min or look.min)
  end
  look.points, look.diplomat, look.locale = points, diplomat, GetLocale()
  EmissaryDB.found[id] = look
end

-- The first level is unknown when we came late: never above that of the quest.
local function add(data, id, found)
  local level = found.level or found.min
  local place = found.start or found.finish
  E.Factions.AddQuests(data.id, {}, { [id] = {
    name = found.name, level = level, min = math.min(level, found.min), side = found.side, rep = 0,
    start = found.start, finish = found.finish, zone = place and place.map, found = true,
  } })
end

local function whole(found)
  return type(found) == "table" and type(found.points) == "table" and found.name and found.min and not found.repeatable
end

-- A found quest joins the lists of those it pays. The best paid of a group
-- earn: less than them is only the sharing.
function Notebook.Apply()
  for id, found in pairs(EmissaryDB.found) do
    for _, data in ipairs(whole(found) and E.Factions.list or {}) do
      local gained, best = found.points[data.id] or 0, 0
      for _, faction in ipairs(together(data)) do best = math.max(best, found.points[faction] or 0) end
      local rep = gained > 0 and gained == best and E.Standing.Reward(gained, found.diplomat)
      if rep then -- in our lists since then, or not: the game has the last word
        if not data.quests[id] then add(data, id, found) end
        data.quests[id].rep, data.quests[id].seen = rep, true
      end
    end
  end
end
