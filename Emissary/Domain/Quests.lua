-- What a character can do with each quest, and the chains. Pure: everything
-- about the character comes in `c` (see Core/Character.lua).
local E = Emissary

local Quests = {
  -- How far above us a quest may be and still be "at our level".
  ABOVE = 3,
}
E.Quests = Quests

local function has(list, value)
  for _, item in ipairs(list) do
    if item == value then return true end
  end
  return false
end

-- Can this character ever do it?
local function allowed(quest, c)
  if quest.side and quest.side ~= c.side then return false end
  if quest.races and not has(quest.races, c.race) then return false end
  if quest.classes and not has(quest.classes, c.class) then return false end
  for _, id in ipairs(quest.excludes or {}) do
    if c.done(id) or c.onQuest(id) then return false end
  end
  return true
end

-- Do we have the profession it asks for?
function Quests.Skilled(quest, c)
  return not quest.skill or c.skill(quest.skill[1]) >= quest.skill[2]
end

-- Does the faction it asks think well enough of us?
function Quests.Welcome(quest, c)
  return not quest.standing or c.standing(quest.standing[1]) >= quest.standing[2]
end

-- Do we have the profession at all, whatever the rank?
function Quests.InTrade(quest, c)
  return not quest.skill or c.skill(quest.skill[1]) > 0
end

-- The quests right before this one, whether all or one of them is needed.
function Quests.Before(quest)
  local out = {}
  for _, id in ipairs(quest.after or {}) do out[#out + 1] = id end
  for _, id in ipairs(quest.any or {}) do out[#out + 1] = id end
  return out
end

-- The standing with its own faction a quest waits for, itself or through what
-- comes before it. Nil when it asks for none.
function Quests.Gate(faction, quest, c, seen)
  seen = seen or {}
  if seen[quest.id] or c.done(quest.id) then return nil end
  seen[quest.id] = true
  local gate = quest.standing and quest.standing[1] == faction.id and quest.standing[2] or nil
  for _, id in ipairs(Quests.Before(quest)) do
    local before = faction.quests[id]
    local theirs = before and Quests.Gate(faction, before, c, seen)
    if theirs and (not gate or theirs > gate) then gate = theirs end
  end
  seen[quest.id] = nil
  return gate
end

-- The status of a quest for this character:
--   DONE    READY (to hand in)    ACTIVE (in the log)    OPEN (go and take it)
--   LATER   (level too low)       LOCKED (another quest, a profession or a standing first)
--   NEVER   (another race, class or side, a choice already made, or too late)
-- `faction` holds the quests the chain goes through.
function Quests.Status(faction, quest, c, seen)
  if not quest.repeatable and c.done(quest.id) then return "DONE" end
  if c.onQuest(quest.id) then return c.ready(quest.id) and "READY" or "ACTIVE" end -- it is ours already
  if not allowed(quest, c) then return "NEVER" end
  -- Made for a range of levels, or refused once we are known well enough.
  if quest.max and c.level > quest.max or quest.below and c.standing(faction.id) >= quest.below then return "NEVER" end
  seen = seen or {}
  if seen[quest.id] then return "LOCKED" end -- a loop in the data must not hang the game
  seen[quest.id] = true
  local locked = false
  for _, id in ipairs(quest.after or {}) do
    if not c.done(id) then
      locked = true
      local before = faction.quests[id]
      if before and Quests.Status(faction, before, c, seen) == "NEVER" then
        seen[quest.id] = nil
        return "NEVER"
      end
    end
  end
  -- One of these is enough.
  if quest.any then
    local one, possible = false, false
    for _, id in ipairs(quest.any) do
      local before = faction.quests[id]
      if c.done(id) then one = true end
      possible = possible or not before or Quests.Status(faction, before, c, seen) ~= "NEVER"
    end
    if not one and not possible then
      seen[quest.id] = nil
      return "NEVER"
    end
    locked = locked or not one
  end
  seen[quest.id] = nil
  if locked or not Quests.Skilled(quest, c) or not Quests.Welcome(quest, c) then return "LOCKED" end
  if c.level < quest.min then return "LATER" end
  return "OPEN"
end

-- Is it a quest to do now, at this level?
function Quests.AtLevel(quest, c)
  return quest.min <= c.level and quest.level <= c.level + Quests.ABOVE
end

-- Where to go for it: the one who gives it, or who takes it once it is done.
function Quests.Place(quest, status)
  if status == "READY" or status == "ACTIVE" then return quest.finish or quest.start end
  return quest.start
end

-- Yards between us and a place of our map. Nil when it is elsewhere.
function Quests.Distance(place, c)
  if not (place and place.map and place.map == c.map and c.x and c.width) then return nil end
  local dx, dy = (place.x / 100 - c.x) * c.width, (place.y / 100 - c.y) * c.height
  return math.sqrt(dx * dx + dy * dy)
end

local TODO = { READY = true, ACTIVE = true, OPEN = true, LOCKED = true, LATER = true }
local NOW = { READY = true, ACTIVE = true, OPEN = true }

local FILTERS = {
  TODO = function(entry) return TODO[entry.status] end,
  LEVEL = function(entry, c)
    return NOW[entry.status] and (entry.status == "READY" or Quests.AtLevel(entry.quest, c))
  end,
  HERE = function(entry, c)
    return NOW[entry.status] and entry.place ~= nil and entry.place.map == c.map
  end,
  DONE = function(entry) return entry.status == "DONE" end,
  ALL = function(entry) return entry.status ~= "NEVER" end,
}
Quests.FILTERS = { "TODO", "LEVEL", "HERE", "DONE", "ALL" }

local ORDER = { READY = 1, ACTIVE = 2, OPEN = 3, LATER = 4, LOCKED = 5, DONE = 6, NEVER = 7 }

local function before(a, b)
  if a.distance and b.distance and a.distance ~= b.distance then return a.distance < b.distance end
  if ORDER[a.status] ~= ORDER[b.status] then return ORDER[a.status] < ORDER[b.status] end
  if a.quest.level ~= b.quest.level then return a.quest.level < b.quest.level end
  return a.quest.id < b.quest.id
end

-- The quests of a faction that pay reputation, donations aside: those have
-- their own page. Each entry: { quest, status, place, distance, points }.
function Quests.List(faction, c, filter)
  local out = {}
  local keep = FILTERS[filter]
  for _, quest in pairs(faction.quests) do
    if quest.rep > 0 and not quest.donation then
      local status = Quests.Status(faction, quest, c)
      local place = Quests.Place(quest, status)
      local entry = { quest = quest, status = status, place = place, points = E.Standing.Gain(quest.rep, c.diplomat) }
      if keep(entry, c) then
        if filter == "HERE" then entry.distance = Quests.Distance(place, c) end
        out[#out + 1] = entry
      end
    end
  end
  table.sort(out, before)
  return out
end

-- Does the file of this faction hold more than its donations?
function Quests.Known(faction)
  for _, quest in pairs(faction.quests) do
    if quest.rep > 0 and not quest.donation then return true end
  end
  return false
end

-- The level from which all of them can be taken.
function Quests.Level(faction)
  local level = 1
  for _, quest in pairs(faction.quests) do level = math.max(level, quest.min) end
  return level
end

-- { done, total, left }: how far we are in the quests of a faction. Those that
-- can be done again have no end.
function Quests.Progress(faction, c)
  local p = { done = 0, total = 0, left = 0 }
  for _, entry in ipairs(Quests.List(faction, c, "ALL")) do
    if not entry.quest.repeatable then
      p.total = p.total + 1
      if entry.status == "DONE" then p.done = p.done + 1 else p.left = p.left + entry.points end
    end
  end
  return p
end

-- The whole chain of a quest, first step first. Several quests may share a
-- step: they follow each other, by level.
function Quests.Chain(faction, id)
  local found, queue = { [id] = true }, { id }
  local after = {}
  for _, quest in pairs(faction.quests) do
    for _, previous in ipairs(Quests.Before(quest)) do
      after[previous] = after[previous] or {}
      table.insert(after[previous], quest.id)
    end
  end
  while #queue > 0 do
    local current = table.remove(queue)
    local quest = faction.quests[current]
    for _, list in ipairs({ quest and Quests.Before(quest) or {}, after[current] or {} }) do
      for _, next in ipairs(list) do
        if not found[next] and faction.quests[next] then
          found[next] = true
          queue[#queue + 1] = next
        end
      end
    end
  end
  local depth = {}
  local function depthOf(quest, seen)
    if depth[quest.id] then return depth[quest.id] end
    if seen[quest.id] then return 0 end
    seen[quest.id] = true
    local deepest = 0
    for _, previous in ipairs(Quests.Before(quest)) do
      if found[previous] then deepest = math.max(deepest, 1 + depthOf(faction.quests[previous], seen)) end
    end
    depth[quest.id] = deepest
    return deepest
  end
  local chain = {}
  for step in pairs(found) do
    if faction.quests[step] then
      chain[#chain + 1] = faction.quests[step]
      depthOf(faction.quests[step], {})
    end
  end
  table.sort(chain, function(a, b)
    if depth[a.id] ~= depth[b.id] then return depth[a.id] < depth[b.id] end
    if a.level ~= b.level then return a.level < b.level end
    return a.id < b.id
  end)
  return chain
end
