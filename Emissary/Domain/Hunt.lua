-- Hunting: creatures that pay a little each, up to a standing, and what they
-- wear, which pays to the end (the donations). So the best plan is to hunt up
-- to that standing, keep everything they drop, and give it afterwards. Pure.
local E = Emissary

local Hunt = {}
E.Hunt = Hunt

-- Where to go: the strongest of the camps we can face, on our map when two are
-- as good. Below all of them, the weakest.
function Hunt.Camp(faction, c)
  local best
  for _, camp in ipairs(faction.hunt.camps) do
    if not best or camp.level <= c.level and (camp.level > best.level or camp.level == best.level and camp.map == c.map) then
      best = camp
    end
  end
  return best
end

-- Killing what is far below us may pay less: the game does not say how much.
local FAR = 8
function Hunt.Low(camp, c)
  return c.level - camp.top > FAR
end

-- From `points` to `target`, or as far as hunting goes: one step
-- { kind = "HUNT", camp, kills, each, points, to }. Nil when it brings nothing more.
function Hunt.Step(faction, c, points, target)
  local to = math.min(faction.hunt.cap, target)
  if points >= to then return nil end
  local each = E.Standing.Gain(faction.hunt.points, c.diplomat)
  local kills = math.ceil((to - points) / each)
  return { kind = "HUNT", camp = Hunt.Camp(faction, c), kills = kills, each = each, points = kills * each, to = to }
end
