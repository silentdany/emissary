-- Reputation levels and the talent that speeds them up. Pure: no game function.
-- Points are counted from Neutral, as the client does.
local E = Emissary

local Standing = {
  LEVELS = { -- reaction numbers of the game
    { id = 1, key = "HATED", from = -42000 },
    { id = 2, key = "HOSTILE", from = -6000 },
    { id = 3, key = "UNFRIENDLY", from = -3000 },
    { id = 4, key = "NEUTRAL", from = 0 },
    { id = 5, key = "FRIENDLY", from = 3000 },
    { id = 6, key = "HONORED", from = 9000 },
    { id = 7, key = "REVERED", from = 21000 },
    { id = 8, key = "EXALTED", from = 42000 },
  },
  HONORED = 9000,
  REVERED = 21000,
  EXALTED = 42000,
  DIPLOMAT = 2, -- percent by rank of the Legacy talent, 5 ranks (client files)
}
E.Standing = Standing

-- The level we are at, points into it, and its length (nil when Exalted).
function Standing.Of(points)
  local level, nextLevel = Standing.LEVELS[1], nil
  for i, candidate in ipairs(Standing.LEVELS) do
    if points >= candidate.from then level, nextLevel = candidate, Standing.LEVELS[i + 1] end
  end
  return level, points - level.from, nextLevel and nextLevel.from - level.from or nil
end

-- What a reward is worth with the talent. Rounded down: never promise more.
function Standing.Gain(points, diplomat)
  if points <= 0 then return points end
  return math.floor(points * (100 + Standing.DIPLOMAT * (diplomat or 0)) / 100)
end

-- What a quest gives in Forever, before any talent: the tiers of the client
-- 1.60.1 (table QuestFactionReward), then what a few quests set by hand.
Standing.TIERS = { 1, 5, 10, 25, 50, 75, 100, 125, 150, 175, 200, 225, 250, 300, 325, 350, 400, 500, 750, 1000,
  1500, 2000, 3000, 4000 }

-- The reward behind the points we saw come in. Nil when none explains them.
function Standing.Reward(gained, diplomat)
  for _, points in ipairs(Standing.TIERS) do
    if math.abs(points * (100 + Standing.DIPLOMAT * (diplomat or 0)) / 100 - gained) < 1 then return points end
  end
end

-- The game stops some reputations early (`cap`): no level above it is a target.
function Standing.Goal(faction, target)
  if not faction.cap or faction.cap >= target then return target end
  return (Standing.Of(faction.cap)).from
end

function Standing.Missing(points, target)
  return math.max(0, target - points)
end
