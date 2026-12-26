-- What a faction sells or gives at each standing, and what of it suits a
-- character. Pure: no game function.
local E = Emissary

local Rewards = { FILTERS = { "MINE", "ALL" } }
E.Rewards = Rewards

-- What a class may hold and wear, by the numbers of the client. The two of
-- `armor` are the heaviest below level 40, then from 40. `more` are shields (6),
-- librams (7), idols (8) and totems (9).
local KITS = {
  WARRIOR = { weapon = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 13, 15, 16, 18 }, armor = { 3, 4 }, more = { 6 } },
  PALADIN = { weapon = { 0, 1, 4, 5, 6, 7, 8 }, armor = { 3, 4 }, more = { 6, 7 } },
  HUNTER = { weapon = { 0, 1, 2, 3, 6, 7, 8, 10, 13, 15, 16, 18 }, armor = { 2, 3 } },
  ROGUE = { weapon = { 0, 2, 3, 4, 7, 13, 15, 16, 18 }, armor = { 2, 2 } },
  PRIEST = { weapon = { 4, 10, 15, 19 }, armor = { 1, 1 } },
  SHAMAN = { weapon = { 0, 1, 4, 5, 10, 13, 15 }, armor = { 2, 3 }, more = { 6, 9 } },
  MAGE = { weapon = { 7, 10, 15, 19 }, armor = { 1, 1 } },
  WARLOCK = { weapon = { 7, 10, 15, 19 }, armor = { 1, 1 } },
  DRUID = { weapon = { 4, 5, 6, 10, 13, 15 }, armor = { 2, 2 }, more = { 8 } },
}
Rewards.KITS = KITS

local function has(list, value)
  for _, entry in ipairs(list or {}) do if entry == value then return true end end
  return false
end

function Rewards.Has(faction)
  return faction.rewards ~= nil and #faction.rewards > 0
end

-- Of cloth, leather, mail and plate, a class keeps the heaviest it may wear at
-- the level of the item.
function Rewards.Suits(reward, c)
  if reward.classes and not has(reward.classes, c.class) then return false end
  if reward.skill and c.skill(reward.skill[1]) == 0 then return false end
  local kit = KITS[c.class]
  if not kit then return true end
  if reward.weapon then return has(kit.weapon, reward.weapon) end
  if reward.armor and reward.armor <= 4 then return reward.armor == kit.armor[(reward.level or 1) >= 40 and 2 or 1] end
  return not reward.armor or has(kit.more, reward.armor)
end

-- The standing it asks of this character: the people of a mount need none.
function Rewards.Asks(faction, reward, c)
  if reward.mount and faction.mount and has(faction.mount.natives, c.race) then return 0 end
  return reward.at
end

-- The same item is sold for several levels: the best one we may use, or the
-- next one we will.
local function better(reward, other, level)
  local mine, its = reward.level or 1, other.level or 1
  if (mine <= level) ~= (its <= level) then return mine <= level end
  if mine <= level then return mine > its end
  return mine < its
end

-- { { at, missing, count }, { reward }, { reward }, { at, ... } ... }: a title
-- for each standing, then its rewards. And how many rewards there are.
function Rewards.List(faction, c, filter)
  local out, total, title = {}, 0, nil
  local best, points = {}, c.standing(faction.id)
  local mine = filter == "MINE"
  for _, reward in ipairs(mine and faction.rewards or {}) do
    local key = reward.name .. reward.at
    if Rewards.Suits(reward, c) and (not best[key] or better(reward, best[key], c.level)) then best[key] = reward end
  end
  for _, reward in ipairs(faction.rewards) do
    if not mine or best[reward.name .. reward.at] == reward then
      if not title or title.at ~= reward.at then
        title = { at = reward.at, missing = math.max(0, reward.at - points), count = 0 }
        out[#out + 1] = title
      end
      out[#out + 1] = { reward = reward }
      title.count, total = title.count + 1, total + 1
    end
  end
  return out, total
end

-- Who sells it: those of our map first.
function Rewards.Sellers(faction, reward, c)
  local near, far = {}, {}
  for _, id in ipairs(reward.by or {}) do
    local seller = faction.sellers[id]
    local list = seller.map == c.map and near or far
    list[#list + 1] = seller
  end
  for _, seller in ipairs(far) do near[#near + 1] = seller end
  return near
end
