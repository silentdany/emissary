-- Donations: how many are left, and how much cloth. Pure.
local E = Emissary

local Donations = {}
E.Donations = Donations

-- What one hand-in is worth. `bonus` is an item it gives, used at once: we do
-- not know whether the talent counts on it, so it does not.
local function each(quest, c)
  return E.Standing.Gain(quest.rep, c.diplomat) + (quest.bonus and quest.bonus[2] or 0)
end

-- One line: the quest, how many times, points in all, items in all.
local function line(faction, quest, times, c)
  local item = quest.items[1]
  local need = item[2] * times
  local own = c.count(item[1])
  return {
    quest = quest, status = E.Quests.Status(faction, quest, c), times = times,
    points = times * each(quest, c),
    item = item[1], each = item[2], need = need, own = own, missing = math.max(0, need - own),
  }
end

-- What is left to give to go from `points` to `target`:
--   { once = lines, again = line or nil, others = lines, points = reached at the end }
-- `others` is the same distance with each other gift that can be repeated.
-- Gifts that count once come first: they pay three times as much by cloth and
-- they open the one that can be repeated.
function Donations.Plan(faction, c, points, target)
  local plan = { once = {}, others = {}, points = points }
  if not faction.donations then return plan end
  for _, id in ipairs(faction.donations.once) do
    local quest = faction.quests[id]
    local status = E.Quests.Status(faction, quest, c)
    if plan.points < target and status ~= "DONE" and status ~= "NEVER" then
      local gift = line(faction, quest, 1, c)
      plan.once[#plan.once + 1] = gift
      plan.points = plan.points + gift.points
    end
  end
  if plan.points >= target then return plan end
  plan.others = Donations.Compare(faction, c, plan.points, target)
  if plan.others[1] and plan.others[1].quest.id == faction.donations.again[1] then
    plan.again = table.remove(plan.others, 1)
    plan.points = plan.points + plan.again.points
  end
  return plan
end

-- The same distance with each repeatable donation alone, to compare.
function Donations.Compare(faction, c, points, target)
  local out = {}
  for _, id in ipairs(faction.donations and faction.donations.again or {}) do
    local quest = faction.quests[id]
    local status = E.Quests.Status(faction, quest, c)
    if status ~= "NEVER" then
      out[#out + 1] = line(faction, quest, math.ceil(math.max(0, target - points) / each(quest, c)), c)
    end
  end
  return out
end

-- Items of a plan, together: { { item, need, own, missing } }, in the order met.
function Donations.Items(plan)
  local out, byItem = {}, {}
  local function add(gift)
    local entry = byItem[gift.item]
    if not entry then
      entry = { item = gift.item, need = 0, own = gift.own }
      byItem[gift.item] = entry
      out[#out + 1] = entry
    end
    entry.need = entry.need + gift.need
    entry.missing = math.max(0, entry.need - entry.own)
  end
  for _, gift in ipairs(plan.once) do add(gift) end
  if plan.again then add(plan.again) end
  return out
end

-- Copper to buy what is missing, at the prices the player typed. The second
-- result is false when a price is not known: we never invent one.
function Donations.Cost(plan, prices)
  local cost, known = 0, true
  for _, entry in ipairs(Donations.Items(plan)) do
    if entry.missing > 0 then
      if prices[entry.item] then cost = cost + entry.missing * prices[entry.item] else known = false end
    end
  end
  return cost, known
end
