-- The points of a quest come from tables: here we look at what the game really
-- gives. One quest handed in, one change of standing: the change is its reward.
-- Anything less clear teaches nothing. The same look tells whether the quest was
-- shared with the other capitals.
local E = Emissary

local Learn = { DELAY = 1.5 }
E.Learn = Learn

local known = {}     -- faction -> standing once all is quiet
local handed = {}    -- quests handed in since then
local waiting, late = false, false

-- What was seen replaces what was expected.
function Learn.Apply()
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
    if quest and quest.rep > 0 and not quest.donation and (moved[data.id] or 0) > 0 then group = group or data.group end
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
  for _, faction in ipairs(E.Factions.list) do
    local before, now = known[faction.id], E.Safe.Standing(faction.id)
    known[faction.id] = now
    if before and now then moved[faction.id] = now - before end
    local quest = #quests == 1 and faction.quests[quests[1]]
    if quest and quest.rep > 0 and before and now and now > before then
      local points = E.Standing.Reward(now - before, diplomat)
      if points then
        EmissaryDB.seen[quest.id] = EmissaryDB.seen[quest.id] or {}
        EmissaryDB.seen[quest.id][faction.id] = points
      end
    end
  end
  if #quests == 1 then share(quests[1], moved) end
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
  handed[#handed + 1] = E.Safe.Value(id)
  late = waiting
  wait()
end)
