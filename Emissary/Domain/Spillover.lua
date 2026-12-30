-- What a quest brings to the other factions of the same group. Pure.
--
-- Files of the client 1.60.1 (table Faction): each capital passes on 25% of
-- what it earns, and takes from the others up to Exalted. The rate and the cap
-- stay in the settings, in case the game shows something else. The cities of
-- the Steamwheedle Cartel do the same with 50%. The quests of
-- the starting zones, and those that pay several capitals at once, pass
-- nothing on: their data carry noSpill.
local E = Emissary

local Spillover = {}
E.Spillover = Spillover

local GROUPS = {
  ALLIANCE = { 72, 47, 54, 69 },
  HORDE = { 76, 530, 81, 68 },
  CARTEL = { 21, 470, 369, 577, 2827 },
}
local RATES = { CARTEL = 0.5 }

function Spillover.Group(faction)
  return GROUPS[faction.group] or {}
end

-- The part of its points that goes to each of the others.
function Spillover.Rate(faction, rules)
  return RATES[faction.group] or rules.rate
end

-- Points of a quest of `faction` for `target`, another faction of the group.
-- `standing` is ours with the target. What a city takes at home is not shared,
-- what it takes in a battle is (seen in the game).
function Spillover.Gain(faction, quest, target, standing, c, rules)
  local gift = quest.donation and not quest.battle
  if quest.rep <= 0 or quest.noSpill or gift or target == faction.id then return 0 end
  if standing >= rules.cap then return 0 end
  for _, id in ipairs(Spillover.Group(faction)) do
    if id == target then
      return math.min(E.Standing.Gain(quest.rep * Spillover.Rate(faction, rules), c.diplomat), rules.cap - standing)
    end
  end
  return 0
end

-- What the quests of the other cities still hold for this faction, one entry
-- by city, the richest first: { faction, entries, points }. A quest that
-- pays us directly is ours already, and one that pays two others counts once.
function Spillover.List(faction, c, filter, rules)
  local out, met = {}, {}
  local standing = c.standing(faction.id)
  for _, id in ipairs(Spillover.Group(faction)) do
    local other = E.Factions.Get(id)
    if other and id ~= faction.id then
      local share = { faction = other, entries = {}, points = 0 }
      for _, entry in ipairs(E.Quests.List(other, c, filter)) do
        local ours = faction.quests[entry.quest.id]
        local points = Spillover.Gain(other, entry.quest, faction.id, standing, c, rules)
        if points > 0 and not met[entry.quest.id] and not (ours and ours.rep > 0) then
          met[entry.quest.id] = true
          share.entries[#share.entries + 1] = entry
          share.points = share.points + points
        end
      end
      if #share.entries > 0 then out[#out + 1] = share end
    end
  end
  table.sort(out, function(a, b)
    if a.points ~= b.points then return a.points > b.points end
    return a.faction.id < b.faction.id
  end)
  return out
end
