-- The data files: every faction is whole, and points at things that exist.
local Stub = require("helpers.wow_stub")
local People = require("helpers.people")

local E = Stub.Pure("Domain/Standing.lua", "Domain/Factions.lua", "Domain/Quests.lua", "Data/Themes.lua", "Domain/Spillover.lua",
  "Domain/Rewards.lua")
dofile("Emissary/Data/Capitals.lua")
dofile("Emissary/Data/Cartel.lua")
dofile("Emissary/Data/Reputations.lua")
-- A list comes after its faction, as in the TOC.
for _, file in ipairs(Stub.ReadToc("Emissary/Emissary.toc")) do if file:find("^Data/Factions/") then dofile("Emissary/" .. file) end end
_G.GetLocale = function() return "enUS" end
dofile("Emissary/Locales/enUS.lua")

local function place(where, spot)
  assert.is_true(#spot.name > 0, where)
  if spot.map then
    assert.is_true(spot.x > 0 and spot.x < 100 and spot.y > 0 and spot.y < 100, where .. ": coordinates")
  end
end

describe("The data of", function()
  for _, faction in ipairs(E.Factions.list) do
    it(faction.key .. " is whole", function()
      assert.is_truthy(E.Themes[faction.theme], faction.theme)
      assert.is_truthy(E.Themes[faction.theme].crest or faction.icon, "a crest")
      assert.is_truthy(E.Locales.enUS["FACTIONS_" .. (faction.shelf or "WORLD")], "a shelf")
      assert.is_truthy(E.Reputations[faction.id])
      assert.is_truthy(E.Locales.enUS["FACTION_" .. faction.key])
      local paid = { [0] = true, [20] = true }
      for _, points in ipairs(E.Standing.TIERS) do paid[points] = true end
      -- The clans of centaurs, from players' guides: no tier.
      if faction.key == "GELKIS" or faction.key == "MAGRAM" then
        paid[6000] = true
      end
      for id, quest in pairs(faction.quests) do
        local where = faction.key .. " " .. id
        assert.is_true(type(quest.name) == "string" and #quest.name > 0, where)
        assert.is_true(quest.min >= 1 and quest.min <= 60 and quest.level >= 1 and quest.level <= 63, where .. ": levels")
        assert.is_true(quest.min <= (quest.max or 60), where .. ": closed before it opens")
        assert.is_true(paid[quest.rep], where .. ": reputation")
        for _, spot in ipairs({ quest.start, quest.finish }) do place(where, spot) end
        for _, item in ipairs(quest.items or {}) do assert.is_truthy(faction.items[item[1]], where .. ": item " .. item[1]) end
        if quest.standing then
          assert.is_truthy(E.Reputations[quest.standing[1]], where .. ": standing")
          assert.is_true(quest.standing[2] >= 0 and quest.standing[2] < 43000, where .. ": standing")
        end
        if quest.loses then assert.is_truthy(E.Factions.Get(quest.loses[1]), where .. ": what it takes") end
        for _, kill in ipairs(quest.kills or {}) do assert.is_truthy(E.Locales.enUS["CREATURE_" .. kill[1]], where .. ": creature") end
        if quest.skill then assert.is_truthy(E.Locales.enUS["SKILL_" .. quest.skill[1]], where .. ": profession") end
        assert.is_true(#E.Quests.Chain(faction, id) >= 1, where)
      end
    end)

    it(faction.key .. " has its donations and its mount", function()
      for _, list in ipairs(faction.donations and { faction.donations.once, faction.donations.again } or {}) do
        for _, id in ipairs(list) do assert.is_true(faction.quests[id].donation, "donation " .. id) end
      end
      for _, id in ipairs(faction.donations and faction.donations.again or {}) do assert.is_true(faction.quests[id].repeatable) end
      if faction.donations and faction.donations.aside then assert.is_truthy(E.Locales.enUS["GIFTS_" .. faction.donations.aside]) end
      for _, key in ipairs(faction.mount and { faction.mount.level.SLOW and "MOUNT_SLOW_" or "MOUNT_FAST_", "MOUNT_FAST_", "MOUNT_READY_",
        #faction.mount.natives > 0 and "MOUNT_NATIVE_" or nil } or {}) do
        assert.is_truthy(E.Locales.enUS[key .. faction.mount.animal], key)
      end
      if faction.hunt then
        assert.is_truthy(E.Locales.enUS["HUNT_" .. faction.hunt.prey])
        assert.is_truthy(E.Locales.enUS["HUNT_NOTE_" .. faction.hunt.prey])
        for i, camp in ipairs(faction.hunt.camps) do
          assert.is_true(camp.x > 0 and camp.x < 100 and camp.y > 0 and camp.y < 100 and camp.level <= camp.top, "camp " .. i)
          assert.is_true(i == 1 or camp.level >= faction.hunt.camps[i - 1].level, "camp " .. i)
        end
      end
      for _, id in ipairs(faction.rounds or {}) do
        assert.is_true(faction.quests[id].repeatable and faction.quests[id].rep > 0 and not faction.quests[id].donation, "round " .. id)
      end
      for _, id in ipairs(faction.battle and faction.battle.quests or {}) do
        local quest = faction.quests[id]
        assert.is_true(quest.donation and quest.repeatable and quest.battle and quest.zone == faction.battle.map, "battle " .. id)
        assert.is_truthy(quest.items or E.Locales.enUS["TASK_" .. quest.task], "battle " .. id .. ": what to do")
        for _, before in ipairs(E.Quests.Before(quest)) do assert.is_truthy(faction.quests[before], "battle " .. id .. ": what opens it") end
      end
      for _, cost in ipairs(faction.mount and faction.mount.costs or {}) do
        assert.is_truthy(E.Locales.enUS["COST_" .. cost.key], cost.key)
        assert.is_true(cost.price > 0 and (cost.spell or cost.item) ~= nil and (cost.item or cost.icon) ~= nil, cost.key)
      end
    end)
  end
end)

describe("The rewards of", function()
  local RANKS = { [3000] = true, [9000] = true, [21000] = true, [42000] = true, [42999] = true }
  local NOTES = { SELLER = true, RANK = true, UNSEEN = true, GUIDE = true }
  for _, faction in ipairs(E.Factions.list) do
    it(faction.key .. " are whole", function()
      local seen, last, used = {}, 0, {}
      for _, reward in ipairs(faction.rewards or {}) do
        local where = faction.key .. " " .. reward.item
        assert.is_nil(seen[reward.item], where .. ": twice")
        seen[reward.item] = true
        assert.is_true(#reward.name > 0, where)
        assert.is_true(RANKS[reward.at] and reward.at >= last, where .. ": standing")
        last = reward.at
        assert.is_true((reward.level or 1) <= 60 and (reward.quality or 1) <= 5, where .. ": level or quality")
        assert.is_true(not reward.note or NOTES[reward.note], where .. ": note")
        assert.is_true(not reward.price or reward.price > 0 and reward.by ~= nil, where .. ": price")
        -- Where it comes from, or the note that nobody knows.
        assert.is_true((reward.by ~= nil or reward.quest ~= nil) ~= (reward.note == "UNSEEN"), where .. ": origin")
        for _, id in ipairs(reward.by or {}) do
          assert.is_truthy(faction.sellers[id], where .. ": seller")
          used[id] = true
        end
        if reward.cost then
          assert.is_truthy(faction.items[reward.cost[1]], where .. ": the name of its token")
          assert.is_true(reward.cost[2] > 0 and not reward.price, where .. ": cost")
        end
        -- Somebody must be able to use it: nothing is hidden from every class.
        local fits = false
        for class in pairs(E.Rewards.KITS) do fits = fits or E.Rewards.Suits(reward, { class = class, skill = function() return 300 end }) end
        assert.is_true(fits, where .. ": suits nobody")
        if reward.skill then assert.is_truthy(E.Locales.enUS["SKILL_" .. reward.skill[1]], where .. ": profession") end
        for _, class in ipairs(reward.classes or {}) do assert.is_truthy(E.Rewards.KITS[class], where .. ": class") end
      end
      for id, seller in pairs(faction.sellers or {}) do
        place(faction.key .. " " .. id, seller)
        assert.is_true(used[id], "a seller of nothing: " .. id)
      end
    end)
  end

  it("the two clans of centaurs are the same recipes, cheap at home and dear next door", function()
    local gelkis, count = {}, 0
    for _, reward in ipairs(E.Factions.Get(92).rewards) do if reward.cost then gelkis[reward.item] = reward end end
    for _, reward in ipairs(E.Factions.Get(93).rewards) do
      if reward.cost then
        local other = gelkis[reward.item]
        count = count + 1
        assert.are.equal(51000, reward.at + other.at, reward.name)
        assert.are.equal(75, reward.cost[2] + other.cost[2], reward.name)
      end
    end
    assert.are.equal(12, count)
  end)

  it("a capital are its mounts, at the price of the page of the mount", function()
    for _, id in ipairs({ 69, 72, 47, 54, 76, 81, 68, 530 }) do
      local faction, price = E.Factions.Get(id), {}
      for _, reward in ipairs(faction.rewards) do price[reward.item] = reward.mount and reward.price end
      for _, cost in ipairs(faction.mount.costs) do
        if cost.item then assert.are.equal(cost.price, price[cost.item], faction.key .. " " .. cost.item) end
      end
    end
  end)
end)

describe("A level 60 who does everything", function()
  -- Every class of every people of the side: nothing may stay shut for good.
  local PEOPLES = { Alliance = { [1] = "WARRIOR PALADIN ROGUE PRIEST MAGE WARLOCK", [3] = "WARRIOR PALADIN HUNTER ROGUE PRIEST",
    [4] = "WARRIOR HUNTER ROGUE PRIEST DRUID", [7] = "WARRIOR ROGUE MAGE WARLOCK" },
    Horde = { [2] = "WARRIOR HUNTER ROGUE SHAMAN WARLOCK", [5] = "WARRIOR ROGUE PRIEST MAGE WARLOCK",
    [6] = "WARRIOR HUNTER SHAMAN DRUID", [8] = "WARRIOR HUNTER ROGUE PRIEST SHAMAN MAGE" } }
  local SKILLS = { [164] = 300, [171] = 300, [185] = 300, [356] = 300, [393] = 300, [197] = 300, [165] = 300, [182] = 300, [202] = 300, [333] = 300 }

  for _, side in ipairs({ "Alliance", "Horde" }) do for _, faction in ipairs(E.Factions.For(side)) do
    it("opens every quest of " .. faction.key .. " made for them, " .. side, function()
    for race, classes in pairs(PEOPLES[side]) do
      for class in classes:gmatch("%u+") do
        local done, moved = {}, true
        local c = People.Character({ level = 60, race = race, class = class, skills = SKILLS })
        c.side = side
        c.standing = function() return 42999 end
        c.done = function(id) return done[id] or false end
        while moved do
          moved = false
          for id, quest in pairs(faction.quests) do
            if E.Quests.Status(faction, quest, c) == "OPEN" and not done[id] then done[id], moved = true, true end
          end
        end
        for id, quest in pairs(faction.quests) do
          assert.are_not.equal("LOCKED", E.Quests.Status(faction, quest, c), race .. " " .. class .. " " .. id .. " " .. quest.name)
        end
      end
    end
  end) end end
end)

-- A step of the other side, or a quest given to the wrong people, shuts all that follows.
describe("Every quest of a side", function()
  local PEOPLES = { Alliance = { 1, 3, 4, 7 }, Horde = { 2, 5, 6, 8 } }
  local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

  local function open(faction, quest, side)
    for _, race in ipairs(PEOPLES[side]) do
      for _, class in ipairs(CLASSES) do
        local c = People.Character({ level = quest.max or 60, race = race, class = class })
        c.side = side
        c.standing = function() return quest.below and quest.below - 1 or 0 end
        if E.Quests.Status(faction, quest, c) ~= "NEVER" then return true end
      end
    end
    return false
  end

  for _, side in ipairs({ "Alliance", "Horde" }) do
    it("can be done by somebody, " .. side, function()
      for _, faction in ipairs(E.Factions.For(side)) do
        for id, quest in pairs(faction.quests) do
          assert.is_true(quest.side ~= nil and quest.side ~= side or open(faction, quest, side), faction.key .. " " .. id .. " " .. quest.name)
        end
      end
    end)
  end

  it("is for those its giver serves: the aquatic form", function()
    local quests = E.Factions.Get(609).quests
    assert.are.same({ "Alliance", 1457 }, { quests[26].side, quests[26].start.map })
    assert.are.same({ "Horde", 1456 }, { quests[27].side, quests[27].start.map })
  end)

  it("waits only for what the game showed: a mount at level 40", function()
    assert.are.same({ 97205 }, E.Factions.Get(2779).quests[96996].after)
  end)
end)

describe("The capitals of a side", function()
  local list = {}
  for _, id in ipairs({ 69, 72, 47, 54, 76, 81, 68, 530 }) do list[id] = E.Factions.Get(id) end

  -- When two are not paid the same, the smaller number holds the part of the other already.
  it("agree on every quest that pays several of them", function()
    for id, faction in pairs(list) do
      for number, quest in pairs(faction.quests) do
        for other, their in pairs(list) do
          local twin = id < other and faction.side == their.side and quest.rep > 0 and their.quests[number]
          if twin and twin.rep > 0 then
            assert.is_true((quest.noSpill or quest.rep > twin.rep) and (twin.noSpill or twin.rep > quest.rep), number)
          end
        end
      end
    end
  end)

  it("pass a quarter on, but nothing from the cradles nor from the gifts", function()
    local c = People.Character()
    local function gain(from, id, to) return E.Spillover.Gain(list[from], list[from].quests[id], to, 0, c, { rate = 0.25, cap = 42000 }) end
    assert.are.equal(0, gain(72, 54, 69))   -- Report to Goldshire
    assert.are.equal(0, gain(72, 7795, 69)) -- A Donation of Runecloth
    assert.are.equal(37, gain(72, 387, 69)) -- Quell The Uprising, 150 points
    assert.are.equal(0, gain(76, 7824, 81)) -- A Donation of Runecloth
    local crossed = 0
    for _, quest in pairs(list[76].quests) do crossed = crossed + E.Spillover.Gain(list[76], quest, 69, 0, c, { rate = 0.25, cap = 42000 }) end
    assert.are.equal(0, crossed)            -- nothing from one side to the other
  end)
end)

-- Seen by Dany: Argos Nightwhisper on the map of Stormwind, with nothing to offer.
describe("A quest that only leads to another", function()
  local function status(id, o)
    local c = People.Character(o)
    local faction = E.Factions.Get(69)
    return E.Quests.Status(faction, faction.quests[id], c)
  end

  it("goes away once we have that one", function()
    assert.are.equal("OPEN", status(3765, { race = 4 }))
    assert.are.equal("NEVER", status(3765, { race = 4, log = { 1275 } }))
    assert.are.equal("NEVER", status(3765, { race = 4, done = { 1275 } }))
  end)

  it("is never needed by what follows", function()
    for _, faction in ipairs(E.Factions.list) do
      for id, quest in pairs(faction.quests) do
        for _, before in ipairs(quest.after or {}) do
          for _, closing in ipairs(faction.quests[before] and faction.quests[before].excludes or {}) do
            assert.are_not.equal(closing, id, faction.key .. " " .. id)
          end
        end
      end
    end
  end)
end)

describe("What is new in Forever", function()
  it("is in the lists: Commander Truesong, in Azshara", function()
    local c = People.Character({ race = 4, level = 52, map = 1447 })
    local names = {}
    for _, entry in ipairs(E.Quests.List(E.Factions.Get(69), c, "HERE")) do
      if entry.place.name == "Commander Truesong" then names[#names + 1] = entry.quest.name end
    end
    table.sort(names)
    assert.are.same({ "Preserving Eldarath", "Reclaiming Ravencrest", "Slay the Spitelash" }, names)
  end)

  it("waits for the end of the chain before the object it leaves behind", function()
    local faction, done = E.Factions.Get(69), {}
    local chain = { 88821, 88917, 88884, 89037, 89038, 89053 }
    for _, id in ipairs(chain) do
      local c = People.Character({ race = 4, level = 55, map = 1447, done = done })
      assert.are.equal("LOCKED", E.Quests.Status(faction, faction.quests[89470], c), id)
      assert.are.equal("OPEN", E.Quests.Status(faction, faction.quests[id], c), id)
      done[#done + 1] = id
    end
    local c = People.Character({ race = 4, level = 55, map = 1447, done = done })
    assert.are.equal("OPEN", E.Quests.Status(faction, faction.quests[89470], c))
  end)

  it("knows an object from somebody", function()
    local quests = E.Factions.Get(69).quests
    assert.is_true(quests[89470].start.object)
    assert.is_nil(quests[89470].finish.object)
    assert.is_true(quests[89053].finish.object)
  end)

  it("leaves no faction without a quest or a hunt", function()
    for _, faction in ipairs(E.Factions.list) do
      assert.is_truthy(faction.hunt or faction.rounds or E.Quests.Known(faction), faction.key)
    end
  end)
end)

describe("The cities of the Cartel", function()
  local IDS = { 21, 470, 369, 577, 2827 }
  local rules = { rate = 0.25, cap = 42000 }

  it("agree on every quest that pays several of them", function()
    for _, id in ipairs(IDS) do
      for number, quest in pairs(E.Factions.Get(id).quests) do
        for _, other in ipairs(IDS) do
          local twin = id < other and quest.rep > 0 and not quest.donation and E.Factions.Get(other).quests[number]
          if twin and twin.rep > 0 then
            assert.are.equal(quest.rep, twin.rep, number)
            assert.is_true(quest.noSpill and twin.noSpill, number)
          end
        end
      end
    end
  end)

  it("pass half of it on, and nothing to the capitals", function()
    local bay, c = E.Factions.Get(21), People.Character()
    local quest
    for _, other in pairs(bay.quests) do if not quest and other.rep == 100 and not other.noSpill then quest = other end end
    assert.are.equal(quest.rep / 2, E.Spillover.Gain(bay, quest, 2827, 0, c, rules))
    assert.are.equal(0, E.Spillover.Gain(bay, quest, 72, 0, c, rules))
  end)
end)
