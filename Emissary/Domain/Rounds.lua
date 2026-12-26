-- Rounds: a few quests that can be done again and again, all of them each
-- time. More of them open as the standing grows. Pure.
local E = Emissary

local Rounds = {}
E.Rounds = Rounds

-- The level from which the rounds can start.
function Rounds.Level(faction)
  local level = 60
  for _, id in ipairs(faction.rounds) do level = math.min(level, faction.quests[id].min) end
  return level
end

-- Those open at a standing, what one round of them is worth, and the standing
-- where the next one opens.
local function open(faction, c, points)
  local entries, each, next = {}, 0, nil
  for _, id in ipairs(faction.rounds) do
    local quest = faction.quests[id]
    local from = quest.standing and quest.standing[2] or -math.huge
    if E.Quests.Status(faction, quest, c) ~= "NEVER" then
      if points >= from then
        local gain = E.Standing.Gain(quest.rep, c.diplomat)
        entries[#entries + 1], each = { quest = quest, points = gain }, each + gain
      else
        next = math.min(next or from, from)
      end
    end
  end
  return entries, each, next
end

-- From `points` to `target`: { steps, points }. A step is the same round, done
-- `times` times: { kind = "ROUND", entries, times, points, to }.
function Rounds.Plan(faction, c, points, target)
  local plan = { steps = {}, points = points }
  while plan.points < target do
    local entries, each, next = open(faction, c, plan.points)
    if each <= 0 then break end
    local to = math.min(target, next or target)
    local times = math.ceil((to - plan.points) / each)
    plan.steps[#plan.steps + 1] = { kind = "ROUND", entries = entries, times = times, points = times * each, to = to }
    plan.points = plan.points + times * each
  end
  return plan
end

-- What these steps ask for: { quests, items = { { id, need, own, missing } }, kills = { { id, need } } }.
function Rounds.Needs(steps, c)
  local out, seen = { quests = 0, items = {}, kills = {} }, {}
  local function add(list, id, count)
    if not seen[id] then
      seen[id] = { id = id, need = 0 }
      list[#list + 1] = seen[id]
    end
    seen[id].need = seen[id].need + count
  end
  for _, step in ipairs(steps) do
    if step.kind == "ROUND" then
      out.quests = out.quests + step.times * #step.entries
      for _, entry in ipairs(step.entries) do
        for _, item in ipairs(entry.quest.items or {}) do add(out.items, item[1], item[2] * step.times) end
        for _, kill in ipairs(entry.quest.kills or {}) do add(out.kills, kill[1], kill[2] * step.times) end
      end
    end
  end
  for _, item in ipairs(out.items) do
    item.own = c.count(item.id)
    item.missing = math.max(0, item.need - item.own)
  end
  return out
end
