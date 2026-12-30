-- The engine, without the game: quests, donations, plans, mount.
local Stub = require("helpers.wow_stub")
local People = require("helpers.people")

local E, faction
local function names(entries)
  local out = {}
  for i, entry in ipairs(entries) do out[i] = (entry.quest or entry).name end
  return table.concat(out, ", ")
end

before_each(function()
  E = Stub.Pure("Domain/Standing.lua", "Domain/Factions.lua", "Domain/Quests.lua", "Domain/Spillover.lua",
    "Domain/Donations.lua", "Domain/Battle.lua", "Domain/Strategy.lua", "Domain/Mount.lua", "Domain/Rewards.lua")
  faction = People.Faction()
  E.Factions.Add(faction)
end)

describe("Standing", function()
  it("finds the level, the points into it and its length", function()
    local level, into, length = E.Standing.Of(3100)
    assert.are.same({ "FRIENDLY", 100, 6000 }, { level.key, into, length })
    level, into, length = E.Standing.Of(42000)
    assert.are.same({ "EXALTED", 0 }, { level.key, into })
    assert.is_nil(length)
    assert.are.equal("UNFRIENDLY", E.Standing.Of(-1).key)
  end)

  it("adds the talent, two percent by rank, rounded down", function()
    assert.are.equal(100, E.Standing.Gain(100, 0))
    assert.are.equal(110, E.Standing.Gain(100, 5))
    assert.are.equal(76, E.Standing.Gain(75, 1))
  end)
end)

describe("The goal", function()
  it("is no higher than where the game stops the reputation", function()
    assert.are.equal(42000, E.Standing.Goal({}, 42000))
    assert.are.equal(9000, E.Standing.Goal({ cap = 12500 }, 42000))
    assert.are.equal(3000, E.Standing.Goal({ cap = 12500 }, 3000))
  end)
end)

describe("The reward behind the points", function()
  it("is found with or without the talent", function()
    for _, points in ipairs(E.Standing.TIERS) do
      for rank = 0, 5 do assert.are.equal(points, E.Standing.Reward(E.Standing.Gain(points, rank), rank)) end
    end
    assert.is_nil(E.Standing.Reward(37, 0))
  end)
end)

describe("A quest", function()
  local function status(id, options) return E.Quests.Status(faction, faction.quests[id], People.Character(options)) end

  it("follows the character", function()
    assert.are.equal("OPEN", status(1))
    assert.are.equal("LATER", status(1, { level = 7 }))
    assert.are.equal("ACTIVE", status(1, { log = { 1 } }))
    assert.are.equal("READY", status(1, { log = { 1 }, ready = { 1 } }))
    assert.are.equal("DONE", status(1, { done = { 1 } }))
    assert.are.equal("LOCKED", status(3, { done = { 1 } }))
    assert.are.equal("OPEN", status(3, { done = { 1, 2 } }))
  end)

  it("is closed to the other classes, and so is what follows it", function()
    assert.are.equal("NEVER", status(4))
    assert.are.equal("NEVER", status(5))
    assert.are.equal("OPEN", status(4, { class = "DRUID" }))
    assert.are.equal("LOCKED", status(5, { class = "DRUID" }))
  end)

  it("opens after any one of several quests, or with the right profession", function()
    faction.quests[3].after, faction.quests[3].any = nil, { 1, 2 }
    assert.are.equal("LOCKED", status(3))
    assert.are.equal("OPEN", status(3, { done = { 2 } }))
    faction.quests[1].skill = { 171, 20 }
    assert.are.equal("LOCKED", status(1, { skills = { [171] = 19 } }))
    assert.are.equal("OPEN", status(1, { skills = { [171] = 20 } }))
  end)

  it("closes when the other road was taken", function()
    assert.are.equal("NEVER", status(8, { done = { 7 } }))
    assert.are.equal("NEVER", status(8, { log = { 7 } }))
    assert.are.equal("OPEN", status(8))
  end)

  -- "That road" only sends us to the one who gives "This road".
  it("closes when the one it leads to is ours, but stays while it is in the log itself", function()
    assert.are.equal("OPEN", status(8))
    assert.are.equal("NEVER", status(8, { done = { 7 } }))
    assert.are.equal("ACTIVE", status(8, { log = { 7, 8 } }))
  end)

  it("stays open after a donation that repeats", function()
    assert.are.equal("OPEN", status(104, { done = { 104 } }))
  end)

  it("survives a loop in the data", function()
    faction.quests[1].after = { 3 }
    assert.are.equal("LOCKED", status(1))
    assert.are.equal(3, #E.Quests.Chain(faction, 1))
  end)
end)

describe("The list", function()
  local function list(filter, options) return names(E.Quests.List(faction, People.Character(options), filter)) end

  it("sorts what is open first, by level, and leaves donations and empty steps out", function()
    assert.are.equal("Cradle, First, This road, That road, High, Third", list("TODO"))
  end)

  it("keeps what suits our level", function()
    assert.are.equal("Cradle, First", list("LEVEL", { level = 10 }))
    assert.are.equal("", list("LEVEL", { level = 6, done = { 9 } }))
  end)

  it("puts the nearest first in our zone", function()
    faction.quests[9].start = { name = "Far", map = 1, x = 90, y = 90 }
    local entries = E.Quests.List(faction, People.Character({ x = 0.5, y = 0.4 }), "HERE")
    assert.are.equal("First, Cradle", names(entries))
    assert.are.equal(100, math.floor(entries[1].distance + 0.5))
  end)

  it("sends us to the one who takes a quest once it is done", function()
    assert.are.equal("Cradle", list("HERE", { map = 1, log = { 1 }, ready = { 1 } }))
    assert.is_truthy(list("HERE", { map = 2, log = { 1 }, ready = { 1 } }):find("First"))
  end)

  it("counts how far we are", function()
    local p = E.Quests.Progress(faction, People.Character({ done = { 1, 9 }, diplomat = 5 }))
    assert.are.same({ done = 2, total = 6, left = 385 + 550 + 220 + 220 }, p)
  end)

  it("gives the whole chain from any step", function()
    for id = 1, 3 do assert.are.equal("First, Second, Third", names(E.Quests.Chain(faction, id))) end
    assert.are.equal("Cradle", names(E.Quests.Chain(faction, 9)))
  end)
end)

describe("Spillover", function()
  local rules = { rate = 0.25, cap = 42000 }
  local function gain(id, target, standing) return E.Spillover.Gain(faction, faction.quests[id], target, standing or 0, People.Character(), rules) end

  it("passes a quarter to the capitals of the same side", function()
    assert.are.equal(25, gain(1, 72))
    assert.are.equal(0, gain(1, 76))
  end)

  it("passes half to the cities of the Cartel, whatever the settings", function()
    local city = { id = 21, group = "CARTEL", quests = {} }
    assert.are.equal(50, E.Spillover.Gain(city, faction.quests[1], 2827, 0, People.Character(), rules))
    assert.are.equal(0, E.Spillover.Gain(city, faction.quests[1], 72, 0, People.Character(), rules))
  end)

  it("passes nothing from the starting zones, nor over the cap", function()
    assert.are.equal(0, gain(9, 72))
    assert.are.equal(0, gain(1, 72, 42000))
    assert.are.equal(10, gain(1, 72, 41990))
  end)
end)

describe("What the other capitals pass on", function()
  local rules = { rate = 0.25, cap = 42000 }
  local ours = People.Faction({ id = 69 })
  for id, quest in pairs(ours.quests) do quest.id = id end
  before_each(function()
    E.Factions.Add({ id = 72, key = "NEAR", side = "Alliance", group = "ALLIANCE", quests = {
      [301] = { name = "Theirs", level = 20, min = 10, rep = 100 }, [302] = { name = "Cradle", level = 5, min = 1, rep = 100, noSpill = true },
      [1] = { name = "First", level = 10, min = 8, rep = 100 } } })
    E.Factions.Add({ id = 47, key = "FAR", side = "Alliance", group = "ALLIANCE", quests = {
      [301] = { name = "Theirs", level = 20, min = 10, rep = 100 }, [303] = { name = "More", level = 20, min = 10, rep = 200 } } })
  end)

  it("counts each quest once, and never one of ours", function()
    local shares = E.Spillover.List(ours, People.Character(), "TODO", rules)
    assert.are.same({ 2, 47, 50, 1, 72, 25 }, { #shares, shares[1].faction.id, shares[1].points, #shares[1].entries,
      shares[2].faction.id, shares[2].points })
  end)

  it("comes after our quests and before the cloth, when the plan is given the rules", function()
    local plan = E.Strategy.Build("CHEAP", ours, People.Character(), 42000, rules)
    local kinds, last = {}, nil
    for _, step in ipairs(plan.steps) do
      if step.kind ~= last then kinds[#kinds + 1], last = step.kind, step.kind end
    end
    assert.are.equal("ZONE SHARE GIFT", table.concat(kinds, " "))
    for _, step in ipairs(E.Strategy.Build("CHEAP", ours, People.Character(), 42000).steps) do assert.are_not.equal("SHARE", step.kind) end
  end)
end)

describe("The donations", function()
  it("take what counts once first, then repeat", function()
    local plan = E.Donations.Plan(faction, People.Character(), 0, 1000)
    assert.are.equal("Red gift, Blue gift", names(plan.once))
    assert.are.equal(14, plan.again.times)
    assert.are.equal(1000, plan.points)
    assert.are.equal(60 + 14 * 20, E.Donations.Items(plan)[2].need)
  end)

  it("count what we hold and what we gave", function()
    local c = People.Character({ done = { 101 }, bags = { [11] = 100 } })
    local items = E.Donations.Items(E.Donations.Plan(faction, c, 0, 1000))
    assert.are.same({ { item = 11, need = 400, own = 100, missing = 300 } }, items)
  end)

  it("never invent a price", function()
    local plan = E.Donations.Plan(faction, People.Character(), 0, 300)
    local cost, known = E.Donations.Cost(plan, { [10] = 100 })
    assert.are.same({ 6000, false }, { cost, known })
    cost, known = E.Donations.Cost(plan, { [10] = 100, [11] = 200 })
    assert.are.same({ 18000, true }, { cost, known })
  end)

  it("compare with the other donation alone", function()
    local lines = E.Donations.Compare(faction, People.Character({ diplomat = 5 }), 0, 1100)
    assert.are.same({ 400, 200 }, { lines[1].need, lines[2].need })
  end)
end)

describe("A gift with a limit", function()
  local ours, c
  local function show(rep, item, change)
    local quest = { name = "Gift " .. item, level = 60, min = 1, rep = rep, donation = true, repeatable = true, items = { { item, 5 } } }
    for key, value in pairs(change) do quest[key] = value end
    return quest
  end
  before_each(function()
    ours = People.Faction({ id = 910, group = false, donations = { once = {}, again = { 2, 1 } }, quests = {
      [1] = show(100, 21, { below = 5500 }), [2] = show(100, 22, { standing = { 910, 5500 } }) } })
    for id, quest in pairs(ours.quests) do quest.id = id end
  end)
  local function plan(points, target)
    c = People.Character({ standings = { [910] = points } })
    return E.Donations.Plan(ours, c, points, target)
  end

  it("goes up to the standing where the best one is taken", function()
    local p = plan(0, 42000)
    assert.are.same({ 1, 21, 55, 22, 365, 0 }, { #p.once, p.once[1].item, p.once[1].times, p.again.item, p.again.times, #p.others })
    assert.is_true(p.points >= 42000)
  end)

  it("does alone for a near target", function()
    local p = plan(0, 3000)
    assert.are.same({ 1, 30, 3000 }, { #p.once, p.once[1].times, p.points })
    assert.is_nil(p.again)
  end)

  it("is refused once we are known", function()
    local p = plan(6000, 9000)
    assert.are.same({ 0, 30 }, { #p.once, p.again.times })
    assert.are.equal("NEVER", E.Quests.Status(ours, ours.quests[1], c))
  end)

  it("may take several items at once", function()
    ours.quests[2].items = { { 22, 1 }, { 23, 2 } }
    local p = E.Donations.Plan(ours, People.Character({ standings = { [910] = 6000 }, bags = { [23] = 10 } }), 6000, 7000)
    assert.are.same({ { item = 22, need = 10, own = 0, missing = 10 }, { item = 23, need = 20, own = 10, missing = 10 } }, E.Donations.Items(p))
  end)
end)

describe("A quest for a range of levels", function()
  it("closes above it, unless it is already in the log", function()
    faction.quests[4].classes, faction.quests[4].max = nil, 19
    local function at(level, log) return E.Quests.Status(faction, faction.quests[4], People.Character({ level = level, log = log })) end
    assert.are.same({ "LATER", "OPEN", "NEVER", "ACTIVE" }, { at(9), at(19), at(20), at(20, { 4 }) })
  end)
end)

describe("A plan", function()
  local function build(id, options, target)
    return E.Strategy.Build(id, faction, People.Character(options), target or 42000)
  end

  it("at the lowest price takes every quest left, then cloth", function()
    local plan = build("CHEAP")
    assert.are.equal("ZONE", plan.steps[1].kind)
    assert.are.equal(2, plan.steps[1].map) -- 500 + 200 + 200 + 350: the richest
    assert.are.equal("GIFT", plan.steps[#plan.steps].kind)
    assert.is_true(plan.reached)
    assert.is_true(plan.points >= 42000)
  end)

  it("in a hurry takes cloth alone", function()
    for _, step in ipairs(build("FAST").steps) do assert.are.equal("GIFT", step.kind) end
  end)

  it("while leveling starts with our zone, and says what comes later", function()
    local plan = build("LEVELING", { level = 20, map = 1 })
    assert.are.equal(1, plan.steps[1].map)
    assert.is_false(plan.reached)
    assert.are.equal(500 + 350, plan.later)
  end)

  it("stops once we are there", function()
    assert.are.equal(0, #build("CHEAP", { standings = { [People.ID] = 42000 } }).steps)
    assert.are.equal(1, #build("CHEAP", {}, 500).steps)
  end)
end)

describe("The rewards", function()
  local shop = { id = People.ID, mount = { natives = { 4 } }, sellers = { [1] = { name = "Ann", map = 1 }, [2] = { name = "Ben", map = 2 } }, rewards = {
    { item = 1, name = "Boots", at = 3000, level = 28, armor = 2 },
    { item = 2, name = "Greaves", at = 3000, level = 28, armor = 3 },
    { item = 3, name = "Blade", at = 9000, level = 58, weapon = 7, by = { 1, 2 } },
    { item = 4, name = "Blade", at = 9000, level = 48, weapon = 7 },
    { item = 5, name = "Blade", at = 9000, level = 38, weapon = 7 },
    { item = 6, name = "Pattern", at = 9000, skill = { 197, 250 } },
    { item = 7, name = "Tabard", at = 42000 },
    { item = 8, name = "Saber", at = 42000, mount = true },
    { item = 9, name = "Idol", at = 42000, armor = 8 },
    { item = 10, name = "Token", at = 42000, classes = { "MAGE" } },
  } }
  local function list(options, filter)
    local out = {}
    for _, line in ipairs((E.Rewards.List(shop, People.Character(options), filter))) do
      out[#out + 1] = line.reward and tostring(line.reward.item) or ("[%d %d %d]"):format(line.at, line.missing, line.count)
    end
    return table.concat(out, " ")
  end

  it("come under the standing they ask for", function()
    assert.are.equal("[3000 0 2] 1 2 [9000 5000 4] 3 4 5 6 [42000 38000 4] 7 8 9 10", list({ standings = { [People.ID] = 4000 } }, "ALL"))
  end)

  it("keep what the class wears, and the best one for the level", function()
    assert.are.equal("[3000 3000 1] 1 [9000 9000 1] 4 [42000 42000 2] 7 8", list({ class = "ROGUE", level = 50 }, "MINE"))
    assert.are.equal("[3000 3000 1] 2 [9000 9000 1] 5 [42000 42000 2] 7 8", list({ class = "WARRIOR", level = 20 }, "MINE"))
    assert.are.equal("[3000 3000 1] 1 [42000 42000 3] 7 8 9", list({ class = "DRUID" }, "MINE"))
    assert.are.equal("[9000 9000 2] 3 6 [42000 42000 3] 7 8 10", list({ class = "MAGE", skills = { [197] = 1 } }, "MINE"))
  end)

  it("ask nothing of the people of the mount", function()
    assert.are.equal(0, E.Rewards.Asks(shop, shop.rewards[8], People.Character({ race = 4 })))
    assert.are.equal(42000, E.Rewards.Asks(shop, shop.rewards[8], People.Character({ race = 1 })))
    assert.are.equal(42000, E.Rewards.Asks(shop, shop.rewards[7], People.Character({ race = 4 })))
  end)

  it("send us to the seller of our map first", function()
    assert.are.equal("Ben", E.Rewards.Sellers(shop, shop.rewards[3], People.Character({ map = 2 }))[1].name)
    assert.are.equal("Ann", E.Rewards.Sellers(shop, shop.rewards[3], People.Character({ map = 3 }))[1].name)
    assert.are.same({}, E.Rewards.Sellers(shop, shop.rewards[7], People.Character({})))
  end)
end)

describe("The mount", function()
  it("costs what the trainers ask, less ten percent from Honored", function()
    local cost = E.Mount.Cost(faction, People.Character(), "FAST")
    assert.are.same({ 4, 14000000, 14000000, 42000 }, { #cost.lines, cost.total, cost.left, cost.missing })
    cost = E.Mount.Cost(faction, People.Character({ standings = { [72] = 9000, [People.ID] = 42000 }, spells = { 501 } }), "FAST")
    assert.are.same({ 12600000, 11700000, 0 }, { cost.total, cost.left, cost.missing })
  end)

  it("counts Bartering on the animal, never on the training", function()
    local cost = E.Mount.Cost(faction, People.Character({ bartering = 2 }), "SLOW")
    assert.are.same({ 1000000, 1000000, 180000 }, { cost.lines[1].price, cost.lines[2].price, cost.lines[3].price })
  end)

  it("asks nothing more of those of the race", function()
    local cost = E.Mount.Cost(faction, People.Character({ race = 4 }), "FAST")
    assert.are.same({ true, 0, 3 }, { cost.native, cost.missing, #cost.lines })
  end)
end)

describe("The hand-ins of a battle", function()
  local RULES = { rate = 0.25, cap = 42000 }
  local home, other
  before_each(function()
    local who = { name = "Quartermaster", map = 5, x = 1, y = 1 }
    local function gift(name, rep, more)
      local quest = { name = name, level = 60, min = 51, zone = 5, rep = rep, donation = true, repeatable = true, battle = true, start = who, finish = who }
      for key, value in pairs(more or {}) do quest[key] = value end
      return quest
    end
    -- Two capitals of the Alliance: the battle pays the first one.
    home = People.Faction({ id = 47, key = "HOME", battle = { map = 5, quests = { 201, 202, 203 } }, quests = {
      [201] = gift("Supplies", 25), [202] = gift("Tame", 10), [203] = gift("Scraps", 10, { after = { 204 } }),
      [204] = { name = "First scraps", level = 60, min = 51, zone = 5, rep = 100, start = who, finish = who } } })
    other = People.Faction({ id = 69, key = "OTHER", quests = {} })
    E.Factions.Add(home)
    E.Factions.Add(other)
  end)
  local function lines(to, options, points)
    local out = {}
    for i, line in ipairs(E.Battle.Lines(to, People.Character(options), points or 0, 1000, RULES)) do
      out[i] = { line.quest.name, line.status, line.gain, line.times }
    end
    return out
  end

  it("pay one city in full, and a quarter to the others", function()
    assert.are.equal(home, E.Battle.Source(other))
    assert.is_nil(E.Battle.Source(People.Faction({ group = "NOBODY" })))
    assert.are.same({ { "Supplies", "OPEN", 25, 40 }, { "Tame", "OPEN", 10, 100 }, { "Scraps", "LOCKED", 10, 100 } }, lines(home))
    assert.are.same({ { "Supplies", "OPEN", 6.25, 160 }, { "Tame", "OPEN", 2.5, 400 }, { "Scraps", "OPEN", 2.5, 400 } }, lines(other, { done = { 204 } }))
  end)

  it("wait for their level, count the talent, and stop at the goal", function()
    assert.are.same({ "Supplies", "LATER", 27, 38 }, lines(home, { level = 50, diplomat = 5 })[1])
    assert.are.equal(0, lines(home, nil, 1000)[1][4])
  end)

  it("give the others nothing once the game showed it", function()
    for _, id in ipairs(home.battle.quests) do home.quests[id].noSpill = true end
    assert.are.same({}, lines(other))
    assert.are.equal(3, #lines(home))
  end)

  it("are in no plan and no list", function()
    assert.are.equal("First scraps", names(E.Quests.List(home, People.Character(), "TODO")))
  end)
end)
