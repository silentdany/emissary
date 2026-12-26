-- The points of a quest come from tables: here we look at what the game really
-- gives. One quest handed in, one change of standing: the change is its reward.
-- Anything less clear teaches nothing.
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
  for _, faction in ipairs(E.Factions.list) do
    local before, now = known[faction.id], E.Safe.Standing(faction.id)
    known[faction.id] = now
    local quest = #quests == 1 and faction.quests[quests[1]]
    if quest and quest.rep > 0 and before and now and now > before then
      local points = E.Standing.Reward(now - before, diplomat)
      if points then
        EmissaryDB.seen[quest.id] = EmissaryDB.seen[quest.id] or {}
        EmissaryDB.seen[quest.id][faction.id] = points
      end
    end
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
  handed[#handed + 1] = E.Safe.Value(id)
  late = waiting
  wait()
end)
