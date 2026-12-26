-- What a quest brings to the other factions of the same group. Pure.
--
-- Files of the client 1.60.1 (table Faction): each capital passes on 25% of
-- what it earns, and takes from the others up to Exalted. The rate and the cap
-- stay in the settings, in case the game shows something else. The quests of
-- the starting zones pass nothing on: their data carry noSpill.
local E = Emissary

local Spillover = {}
E.Spillover = Spillover

local GROUPS = {
  ALLIANCE = { 72, 47, 54, 69 },
  HORDE = { 76, 530, 81, 68 },
}

function Spillover.Group(faction)
  return GROUPS[faction.group] or {}
end

-- Points of a quest of `faction` for `target`, another faction of the group.
-- `standing` is ours with the target.
function Spillover.Gain(faction, quest, target, standing, c, rules)
  if quest.rep <= 0 or quest.noSpill or target == faction.id then return 0 end
  if standing >= rules.cap then return 0 end
  for _, id in ipairs(Spillover.Group(faction)) do
    if id == target then
      return math.min(E.Standing.Gain(quest.rep * rules.rate, c.diplomat), rules.cap - standing)
    end
  end
  return 0
end
