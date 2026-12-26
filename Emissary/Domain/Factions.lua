-- The factions we know. A faction is one file in Data/Factions, nothing else:
-- see docs/DATA.md for its fields.
local E = Emissary

local Factions = { list = {}, byId = {} }
E.Factions = Factions

function Factions.Add(faction)
  for id, quest in pairs(faction.quests) do quest.id = id end
  Factions.list[#Factions.list + 1] = faction
  Factions.byId[faction.id] = faction
end

-- The quest list of a faction, in its own file. What Factions.Add said of a
-- quest wins.
function Factions.AddQuests(id, items, quests)
  local faction = Factions.byId[id]
  for item, name in pairs(items) do faction.items[item] = faction.items[item] or name end
  for number, quest in pairs(quests) do
    if not faction.quests[number] then
      quest.id = number
      faction.quests[number] = quest
    end
  end
end

-- What it sells or gives at a standing, in its own file too (tools/rewards.lua).
function Factions.AddRewards(id, sellers, rewards)
  local faction = Factions.byId[id]
  faction.sellers, faction.rewards = sellers, rewards
  for _, reward in ipairs(rewards) do faction.items[reward.item] = faction.items[reward.item] or reward.name end
end

function Factions.Get(id)
  return Factions.byId[id]
end

-- A faction without a side is open to both.
function Factions.Open(faction, side)
  return not faction.side or faction.side == side
end

function Factions.For(side)
  local out = {}
  for _, faction in ipairs(Factions.list) do
    if Factions.Open(faction, side) then out[#out + 1] = faction end
  end
  return out
end

-- The faction of the capital of a race: it gives the discount on riding.
local HOMES = { [1] = 72, [2] = 76, [3] = 47, [4] = 69, [5] = 68, [6] = 81, [7] = 54, [8] = 530, [95] = 2779, [96] = 2778 }

function Factions.Home(race)
  return HOMES[race]
end
