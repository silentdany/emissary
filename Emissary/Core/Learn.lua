-- The points of a quest come from tables: here we look at what the game really
-- gives. One quest handed in, one change of standing: the change is its reward.
-- Anything less clear teaches nothing. The same look tells whether the quest was
-- shared with the other capitals.
local E = Emissary

local Learn = { DELAY = 1.5 }
E.Learn = Learn

local known = {}     -- faction -> standing once all is quiet
local handed = {}    -- quests handed in since then: { id, look }
local waiting, late = false, false

-- What was seen replaces what was expected.
function Learn.Apply()
  E.Notebook.Apply()
  for id, byFaction in pairs(EmissaryDB.seen) do
    for faction, points in pairs(type(byFaction) == "table" and byFaction or {}) do
      local data = E.Factions.Get(faction)
      local quest = data and data.quests[id]
      if quest and type(points) == "number" then quest.rep, quest.seen = points, true end
    end
  end
  for id, shared in pairs(EmissaryDB.shared) do
    for _, data in ipairs(E.Factions.list) do
      if data.quests[id] then data.quests[id].noSpill = not shared or nil end
    end
  end
end

-- `moved` is what each faction gained with this quest. Those it pays directly
-- say nothing, nor one that has all it can take, nor those of the other side.
local function share(id, moved)
  local group, others, shared
  for _, data in ipairs(E.Factions.list) do
    local quest = data.quests[id]
    local counts = quest and quest.rep > 0 and (quest.battle or not quest.donation)
    if counts and (moved[data.id] or 0) > 0 then group = group or data.group end
  end
  if not group then return end
  for _, data in ipairs(E.Factions.list) do
    local quest = data.quests[id]
    local paid = quest and quest.rep > 0
    if data.group == group and not paid and moved[data.id] and known[data.id] < EmissaryDB.config.spillover.cap then
      others, shared = true, shared or moved[data.id] > 0
    end
  end
  if others then EmissaryDB.shared[id] = shared end
end

-- The reputations of the game, and those we plan.
local function watched()
  local out = {}
  for id in pairs(E.Reputations) do out[id] = true end
  for _, faction in ipairs(E.Factions.list) do out[faction.id] = true end
  return out
end

local wait

local function settle()
  waiting = false
  -- Handed in while we waited: its points may still be on their way.
  if late then
    late = false
    return wait()
  end
  local quests = handed
  handed = {}
  local diplomat = E.Character.Read().diplomat
  local moved = {}
  for id in pairs(watched()) do
    local before, now = known[id], E.Safe.Standing(id)
    known[id] = now
    if before and now then moved[id] = now - before end
  end
  local only = #quests == 1 and quests[1]
  for _, faction in ipairs(E.Factions.list) do
    local quest, gained = only and faction.quests[only.id], moved[faction.id] or 0
    if quest and quest.rep > 0 and gained > 0 then
      local points = E.Standing.Reward(gained, diplomat)
      if points then
        EmissaryDB.seen[quest.id] = EmissaryDB.seen[quest.id] or {}
        EmissaryDB.seen[quest.id][faction.id] = points
      end
    end
  end
  if only then
    E.Notebook.Keep(only.id, only.look, moved, diplomat)
    E.Notebook.Apply() -- a quest just found tells who shares, too
    share(only.id, moved)
  end
  Learn.Apply()
  if #quests > 0 then E.Character.Changed() end
end

function wait()
  if waiting or not E.ready then return end
  waiting = true
  C_Timer.After(Learn.DELAY, settle)
end

E:On("EMISSARY_READY", function()
  Learn.Apply()
  wait()
end)
E:On("UPDATE_FACTION", wait)
E:On("QUEST_TURNED_IN", function(_, id)
  id = E.Safe.Value(id)
  if not (id and E.ready) then return end
  handed[#handed + 1] = { id = id, look = E.Notebook.Look(id) }
  late = waiting
  wait()
end)
