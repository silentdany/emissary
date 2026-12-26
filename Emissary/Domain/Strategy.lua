-- Three ways to the same standing. Pure.
--   LEVELING  the quests of our level, zone by zone, while we grow
--   FAST      level 60, gold is no object: only donations
--   CHEAP     level 60, time is no object: every quest left, then donations
--   ROUNDS    the only way of a faction whose quests are always the same ones
--   HUNT      the only way of a faction that pays for each creature killed:
--             every quest left, the hunt, then what the creatures wore
--   FOLLOW    nobody we may quote says what this faction pays: no plan, but
--             the notebook lists its quests as we hand them in
-- Each answers { steps, points, target, reached }. A step is
--   { kind = "ZONE", map, entries, points },  { kind = "GIFT", gift, points }
--   { kind = "ROUND", ... } (Domain/Rounds.lua),  { kind = "HUNT", ... } (Domain/Hunt.lua)
--   or { kind = "SHARE", faction, entries, points }: the quests of another
--   city, for the part that comes to us (Domain/Spillover.lua)
local E = Emissary

local Strategy = { LIST = { "LEVELING", "CHEAP", "FAST" }, MAX_LEVEL = 60 }
E.Strategy = Strategy

-- Gifts bound to the one who finds them cannot be bought: nothing to hurry.
function Strategy.For(faction)
  if faction.rounds then return { "ROUNDS" } end
  if faction.hunt then return { "HUNT" } end
  if not faction.donations and not E.Quests.Known(faction) then return { "FOLLOW" } end
  return faction.donations and not faction.donations.bound and Strategy.LIST or { "LEVELING", "CHEAP" }
end

-- Quests grouped by the map of the one who gives them.
local function zones(entries)
  local out, byMap = {}, {}
  for _, entry in ipairs(entries) do
    local map = entry.place and entry.place.map or entry.quest.zone or 0
    local zone = byMap[map]
    if not zone then
      zone = { kind = "ZONE", map = map, entries = {}, points = 0, level = 99 }
      byMap[map] = zone
      out[#out + 1] = zone
    end
    zone.entries[#zone.entries + 1] = entry
    zone.points = zone.points + entry.points
    zone.level = math.min(zone.level, entry.quest.level)
  end
  return out
end

local function addGifts(result, faction, c)
  local plan = E.Donations.Plan(faction, c, result.points, result.target)
  for _, gift in ipairs(plan.once) do
    result.steps[#result.steps + 1] = { kind = "GIFT", gift = gift, points = gift.points }
  end
  if plan.again then result.steps[#result.steps + 1] = { kind = "GIFT", gift = plan.again, points = plan.again.points } end
  result.points, result.gifts = plan.points, plan
end

-- Quests count until the target is reached: the rest is not needed.
local function addZones(result, list)
  for _, zone in ipairs(list) do
    if result.points >= result.target then return end
    result.steps[#result.steps + 1] = zone
    result.points = result.points + zone.points
  end
end

-- The quests of a list that come first and open others of it.
local function openers(entries)
  local listed, wanted, out = {}, {}, {}
  for _, entry in ipairs(entries) do listed[entry.quest.id] = true end
  for _, entry in ipairs(entries) do
    local first = true
    for _, id in ipairs(E.Quests.Before(entry.quest)) do
      if listed[id] then first, wanted[id] = false, true end
    end
    out[entry.quest.id] = first
  end
  for id, first in pairs(out) do out[id] = first and wanted[id] or nil end
  return out
end

-- Every quest left, the zones that pay the most first: the fewer trips the better.
local function addRichest(result, faction, c, entries)
  local list = zones(entries or E.Quests.List(faction, c, "TODO"))
  -- In a part of the chain, the zone that opens the rest goes before.
  local open = openers(entries or {})
  for _, zone in ipairs(list) do
    for _, entry in ipairs(zone.entries) do zone.opens = zone.opens or open[entry.quest.id] or false end
  end
  table.sort(list, function(a, b)
    if a.opens ~= b.opens then return a.opens end
    if a.points ~= b.points then return a.points > b.points end
    return a.map < b.map
  end)
  addZones(result, list)
end

-- Then what the other cities pass on, one step for each.
local function addShares(result, faction, c, filter)
  for _, share in ipairs(result.rules and E.Spillover.List(faction, c, filter, result.rules) or {}) do
    if result.points >= result.target then return end
    share.kind = "SHARE"
    result.steps[#result.steps + 1] = share
    result.points = result.points + share.points
  end
end

local function addHunt(result, faction, c, target)
  local step = E.Hunt.Step(faction, c, result.points, target)
  if not step then return false end
  result.steps[#result.steps + 1] = step
  result.points = result.points + step.points
  return true
end

-- When most quests wait for a standing the hunt leads to (`opens`): those we may
-- take, then the hunt up to what the next ones ask for, and so on. Those of a profession we do not
-- have are not for us.
local function addQuestsAndHunt(result, faction, c)
  local left = {}
  for _, entry in ipairs(E.Quests.List(faction, c, "TODO")) do
    if E.Quests.InTrade(entry.quest, c) then left[#left + 1] = entry end
  end
  while #left > 0 and result.points < result.target do
    local now, later, next = {}, {}, nil
    for _, entry in ipairs(left) do
      local gate = E.Quests.Gate(faction, entry.quest, c)
      if gate and gate > result.points then
        later[#later + 1], next = entry, math.min(next or gate, gate)
      else
        now[#now + 1] = entry
      end
    end
    if #now > 0 then
      addRichest(result, faction, c, now)
    elseif not addHunt(result, faction, c, math.min(next, result.target)) then
      return addRichest(result, faction, c, later) -- the hunt does not go that far
    end
    left = later
  end
end

local BUILD = {
  -- Our zone first, then the zones whose quests are the lowest: they are the
  -- ones we will outgrow. What the quests cannot give is left to donations.
  LEVELING = function(result, faction, c)
    local list = zones(E.Quests.List(faction, c, "LEVEL"))
    table.sort(list, function(a, b)
      if (a.map == c.map) ~= (b.map == c.map) then return a.map == c.map end
      if a.level ~= b.level then return a.level < b.level end
      return a.map < b.map
    end)
    addZones(result, list)
    result.later = 0 -- points of the quests that will open while we grow
    for _, entry in ipairs(E.Quests.List(faction, c, "TODO")) do result.later = result.later + entry.points end
    for _, step in ipairs(result.steps) do result.later = result.later - step.points end
    addShares(result, faction, c, "LEVEL")
  end,
  FAST = addGifts,
  FOLLOW = function() end,
  ROUNDS = function(result, faction, c)
    local plan = E.Rounds.Plan(faction, c, result.points, result.target)
    result.steps, result.points = plan.steps, plan.points
  end,
  HUNT = function(result, faction, c)
    if faction.hunt.opens then addQuestsAndHunt(result, faction, c) else addRichest(result, faction, c) end
    addHunt(result, faction, c, result.target)
    addGifts(result, faction, c)
  end,
  CHEAP = function(result, faction, c)
    addRichest(result, faction, c)
    addShares(result, faction, c, "TODO")
    addGifts(result, faction, c)
  end,
}

-- The level a plan counts on, when it does.
function Strategy.Level(id, faction)
  if id == "LEVELING" or id == "FOLLOW" then return nil end
  if id == "HUNT" then return E.Quests.Level(faction) end
  return id == "ROUNDS" and E.Rounds.Level(faction) or Strategy.MAX_LEVEL
end

-- `rules` is the sharing between cities, left out when it must not count.
function Strategy.Build(id, faction, c, target, rules)
  local result = { id = id, steps = {}, points = c.standing(faction.id), target = target, rules = rules }
  if result.points < target then BUILD[id](result, faction, c) end
  result.reached = result.points >= target
  return result
end
