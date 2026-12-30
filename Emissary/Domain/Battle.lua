-- What a battle takes, again and again, for the reputation of one city (`battle` in
-- its data). The other cities of its group get their part. How many a
-- battle allows depends on the player, so no plan counts it: another way. Pure.
local E = Emissary

local Battle = {}
E.Battle = Battle

-- The faction these hand-ins pay: this one, or one that shares with it.
function Battle.Source(faction)
  if faction.battle then return faction end
  for _, id in ipairs(E.Spillover.Group(faction)) do
    local other = E.Factions.Get(id)
    if other and other.battle then return other end
  end
end

-- One line for each hand-in, alone from `points` to `target`:
--   { quest, status, gain = points for this faction, times }
-- `rules` is the sharing between cities. A quarter of 10 is 2 points once, 3 another
-- time: over hundreds of hand-ins it is 2.5, so here it is not rounded.
function Battle.Lines(faction, c, points, target, rules)
  local source, out = Battle.Source(faction), {}
  for _, id in ipairs(source and source.battle.quests or {}) do
    local quest = source.quests[id]
    local status = E.Quests.Status(source, quest, c)
    local gain = E.Standing.Gain(quest.rep, c.diplomat)
    if source ~= faction then
      local shared = E.Spillover.Gain(source, quest, faction.id, 0, c, rules) > 0
      gain = shared and quest.rep * E.Spillover.Rate(source, rules) * (100 + E.Standing.DIPLOMAT * (c.diplomat or 0)) / 100 or 0
    end
    if status ~= "NEVER" and gain > 0 then
      out[#out + 1] = { quest = quest, status = status, gain = gain, times = math.ceil(math.max(0, target - points) / gain) }
    end
  end
  return out
end
