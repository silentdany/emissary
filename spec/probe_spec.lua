-- The test add-on, beside the real Emissary in the fake client: it must ask
-- nothing, print nothing, survive a hostile client, and its file must answer.
local Stub = require("helpers.wow_stub")
local Report = require("tools.probe_report")

local ENV, stub, E = {}, nil, nil
local function set(name, value)
  if ENV[name] == nil then ENV[name] = { old = rawget(_G, name) } end
  _G[name] = value
end
local function returns(...)
  local values = { ... }
  return function() return unpack(values) end
end

local ALL = { [69] = 3100, [72] = 3100, [47] = 3100, [54] = 3100, [2740] = 0 }

local function start(options)
  options = options or {}
  options.map, options.x, options.y = options.map or 1457, options.x or 0.632, options.y or 0.224
  if not options.standings then
    options.standings = {}
    for id, value in pairs(ALL) do options.standings[id] = value end
  end
  options.character = options.character or { faction = 69 }
  stub = Stub.New(options)
  stub.handled = {}
  set("EmissaryProbeDB", options.probe)
  set("GetBuildInfo", returns("1.60.1", "71619", "Dec 20 2026", 16001))
  set("GetServerTime", returns(1790000000))
  set("GetTime", function() return stub.now end)
  set("debugprofilestop", returns(3))
  set("debugstack", function() return stub.stack or "" end)
  set("IsInInstance", function() return stub.instance or false end)
  set("UnitIsDeadOrGhost", returns(false))
  set("GetProfessions", returns(1))
  set("GetProfessionInfo", returns("Skinning", 1, 300, 300, 0, 0, 393))
  local handler = function(err) stub.handled[#stub.handled + 1] = err end
  set("geterrorhandler", function() return handler end)
  set("seterrorhandler", function(fn) handler = fn end)
  set("C_GossipInfo", { GetAvailableQuests = function() return stub.gossip or {} end })
  set("C_Spell", { GetSpellName = function(id) return "Spell " .. id end })
  set("GetNumTrainerServices", function() return #(stub.lessons or {}) end)
  set("GetTrainerServiceInfo", function(i) return stub.lessons[i][1], "available", 1, 40 end)
  set("GetTrainerServiceCost", function(i) return stub.lessons[i][2], false end)
  set("GetMerchantNumItems", function() return #(stub.goods or {}) end)
  set("GetMerchantItemID", function(i) return stub.goods[i][1] end)
  set("C_MerchantFrame", { GetItemInfo = function(i) return { price = stub.goods[i][2] } end })
  E = stub:Load()
  _G.geterrorhandler = function() return handler end
  if options.before then options.before() end
  stub:LoadProbe()
  stub:Fire("PLAYER_LOGIN")
  stub:Advance(5)
  return stub
end

after_each(function()
  assert.are.same({}, stub.printed)
  for name, kept in pairs(ENV) do _G[name] = kept.old end
  ENV = {}
end)

local function rows(id)
  local out = {}
  for _, row in ipairs(_G.EmissaryProbeDB.results) do if row.test == id then out[#out + 1] = row end end
  return out
end

-- The answer to a question, and its detail.
local function answer(question)
  for _, line in ipairs(Report.Answers(_G.EmissaryProbeDB)) do
    if line[2] == question then return line[3], line[4] end
  end
  error("no such question: " .. question)
end

local function noProbeError()
  for _, row in ipairs(_G.EmissaryProbeDB.results) do assert.is_nil(row.err, row.test .. ": " .. tostring(row.err)) end
end

-- A quest of Darnassus that anyone may take at once, and shares its points.
local function anyQuest()
  local data, c, best = E.Factions.Get(69), E.Character.Read(), nil
  for id, quest in pairs(data.quests) do
    local pays = 0
    for _, other in ipairs({ 69, 72, 47, 54 }) do
      local same = E.Factions.Get(other).quests[id]
      if same and same.rep > 0 then pays = pays + 1 end
    end
    if quest.rep == 100 and pays == 1 and not quest.noSpill and not quest.donation and quest.start and quest.start.map
      and E.Quests.Status(data, quest, c) == "OPEN" and (not best or id < best) then best = id end
  end
  return best, data.quests[best]
end

local function handIn(id, points)
  stub.done[id] = true
  stub:Fire("QUEST_TURNED_IN", id, 0, 0)
  stub:Advance(0.5)
  for faction, gained in pairs(points) do stub.standings[faction] = stub.standings[faction] + gained end
  stub:Fire("UPDATE_FACTION")
  stub:Advance(8)
end

describe("The probe", function()
  it("runs by itself, once, and leaves the player's choices alone", function()
    start({ character = { faction = 47, filter = "ALL", strategy = "FAST", mount = "SLOW" } })
    stub:Advance(600)
    noProbeError()
    assert.are.equal(1, #rows("E03"))
    assert.are.equal(1, #rows("E04"))
    assert.are.equal(#E.Factions.For("Alliance"), #rows("E12"))
    local count = #_G.EmissaryProbeDB.results
    stub:Advance(200)
    assert.are.equal(count, #_G.EmissaryProbeDB.results)
    local saved = _G.EmissaryCharDB
    assert.are.same({ 47, "ALL", "FAST", "SLOW" }, { saved.faction, saved.filter, saved.strategy, saved.mount })
    assert.is_true(_G.EmissaryDB.config.sound)
    assert.are.same({}, stub.sounds)
    assert.is_nil(E.Window.frame)
    E.Window.Open()
    assert.is_true(E.Window.frame:IsShown())
    assert.are.equal("YES", (answer("Pages drawn without an error")))
    assert.are.equal("YES", (answer("Character read")))
    assert.are.equal("YES", (answer("Every text fits")))
    assert.are.equal("YES", (answer("No Lua error")))
  end)

  it("waits for a quiet moment, and for the window to be closed", function()
    start()
    stub.combat = true
    stub:Advance(100)
    assert.are.equal(0, #rows("E03"))
    stub.combat = nil
    E.Window.Open()
    stub:Advance(100)
    assert.are.equal(1, #rows("E03"))
    assert.are.equal(0, #rows("E12"))
    assert.is_true(E.Window.frame:IsShown())
    E.Window.Toggle()
    stub:Advance(600)
    assert.are.equal(#E.Factions.For("Alliance"), #rows("E12"))
  end)

  it("asks again after an update, and keeps what it knew", function()
    start()
    stub:Advance(200)
    local db = _G.EmissaryProbeDB
    db.key = "older"
    start({ probe = db })
    stub:Advance(200)
    assert.are.equal(2, #rows("E03"))
    assert.are.equal("YES", (answer("File read back")))
  end)

  it("tells a page that breaks and a text that is cut", function()
    start({ before = function()
      local refresh = E.Window.pages.MOUNT.Refresh
      E.Window.pages.MOUNT.Refresh = function(faction, c)
        if faction.id == 72 then error("boom") end
        refresh(faction, c)
        E.MountPage.left.IsTruncated = function() return true end
      end
    end })
    stub:Advance(200)
    local said, detail = answer("Pages drawn without an error")
    assert.are.equal("MIXED", said)
    assert.is_truthy(detail:find("72: MOUNT FAST .-boom"))
    said, detail = answer("Every text fits")
    assert.are_not.equal("YES", said)
    assert.is_truthy(detail:find("69 enUS: MOUNT FAST"))
    assert.is_nil(E.Window.frame)
  end)

  it("compares the points of a quest with those we expect", function()
    start()
    local id = anyQuest()
    handIn(id, { [69] = 100, [72] = 25, [47] = 25, [54] = 25 })
    noProbeError()
    assert.are.equal("YES", (answer("Points of a quest as expected")))
    assert.are.equal("YES", (answer("Part of the other capitals as expected")))
    assert.are.equal("YES", (answer("Points kept by Emissary")))
    assert.are.equal("YES", (answer("Points come within the wait of Emissary")))
    assert.are.equal("YES", (answer("Quest marked done at once")))
  end)

  it("says which quest pays something else", function()
    start()
    local id = anyQuest()
    handIn(id, { [69] = 75 })
    local said, detail = answer("Points of a quest as expected")
    assert.are.equal("NO", said)
    assert.is_truthy(detail:find("quest " .. id .. ": expected 47=25 54=25 69=100 72=25, came 69=75", 1, true))
    assert.are.equal("NO", (answer("Part of the other capitals as expected")))
  end)

  it("keeps a quest that no list holds", function()
    start()
    stub.shown = { id = 95001, guid = "Creature-0-1461-0-52-31146-000136DF91", name = "Mira" }
    stub.gossip = { { questID = 95001, title = "A new road", questLevel = 12, repeatable = false } }
    stub:Fire("GOSSIP_SHOW")
    assert.are.equal("A new road", _G.EmissaryProbeDB.quests[95001].title)
    assert.are.equal("Mira", _G.EmissaryProbeDB.quests[95001].name)
    handIn(95001, { [2740] = 75 })
    local said, detail = answer("Quests of no list that pay")
    assert.are.equal("1", said)
    assert.are.equal("95001: 2740=75", detail)
  end)

  it("checks a quest offered: open, given where we say, by someone we can read", function()
    start()
    local id, quest = anyQuest()
    stub.map, stub.x, stub.y = quest.start.map, quest.start.x / 100 + 0.01, quest.start.y / 100
    E.Character.Changed()
    stub.shown = { id = id, guid = "Creature-0-1461-0-52-31146-000136DF91", name = "Mira" }
    stub:Fire("QUEST_DETAIL")
    noProbeError()
    assert.are.equal("YES", (answer("A quest offered is one we call open")))
    assert.are.equal("YES", (answer("People where our lists put them")))
    assert.are.equal("YES", (answer("Giver readable when offered")))
  end)

  it("finds a quest we call open that its giver does not offer", function()
    start({ race = 4, level = 55, map = 1447, x = 0.118, y = 0.783 })
    stub.gossip = { { questID = 88807, title = "Slay the Spitelash", questLevel = 48, repeatable = false } }
    stub:Fire("GOSSIP_SHOW")
    stub:Fire("GOSSIP_SHOW")
    noProbeError()
    local said, detail = answer("Quests we call open, offered by who gives them")
    assert.are.equal("NO", said)
    assert.is_truthy(detail:find("0 of 1", 1, true) and detail:find("88812 Reclaiming Ravencrest", 1, true))
    assert.is_nil(detail:find("88813", 1, true)) -- it waits for another
  end)

  it("finds the done quests that our lists forbid", function()
    start({ before = function()
      E.Factions.AddQuests(69, {}, { [95002] = { name = "Druids", level = 1, min = 1, rep = 10, classes = { "DRUID" } } })
      stub.done[95002] = true
      E.Character.Changed()
    end })
    stub:Advance(100)
    local said, detail = answer("Quests already done, all allowed by our lists")
    assert.are.equal("NO", said)
    assert.is_truthy(detail:find("95002 NEVER", 1, true))
  end)

  it("tells apart the quest of the other side, marked done with ours", function()
    start({ before = function()
      E.Factions.AddQuests(609, {}, {
        [95003] = { name = "Same words", level = 1, min = 1, rep = 10, side = "Alliance" },
        [95004] = { name = "Same words", level = 1, min = 1, rep = 10, side = "Horde" },
      })
      stub.done[95003], stub.done[95004] = true, true
      E.Character.Changed()
    end })
    stub:Advance(100)
    assert.are.equal("YES", (answer("Quests already done, all allowed by our lists")))
    local said, detail = answer("Quests of the other side marked done with ours")
    assert.are.equal("1", said)
    assert.is_truthy(detail:find("95004 with 95003", 1, true))
  end)

  it("calls open the quest that follows the one just handed in", function()
    start({ before = function()
      E.Factions.AddQuests(69, {}, {
        [95005] = { name = "First", level = 1, min = 1, rep = 10 },
        [95006] = { name = "Second", level = 1, min = 1, rep = 10, after = { 95005 } },
      })
    end })
    stub:Fire("QUEST_TURNED_IN", 95005, 0, 0) -- the game does not call it done yet
    stub.shown = { id = 95006, guid = "Creature-0-1461-0-52-31146-000136DF91", name = "Mira" }
    stub:Fire("QUEST_DETAIL")
    noProbeError()
    assert.are.equal("YES", (answer("A quest offered is one we call open")))
  end)

  it("forgets what an older version drew", function()
    local cut = { { test = "E12", ok = true, addon = "0.1.0", data = { faction = 69, locale = "frFR", pages = { ["PLAN FAST"] = { cut = { "long" } } } } },
      { test = "E12", ok = true, addon = "0.2.0", data = { faction = 69, locale = "frFR", pages = { ["PLAN FAST"] = {} } } } }
    for _, row in ipairs(Report.Answers({ sessions = 1, results = cut })) do
      if row[2] == "Every text fits" then assert.are.equal("YES", row[3]) end
    end
  end)

  it("reads the prices, with the discount", function()
    start({ standings = { [69] = 9000, [72] = 3100, [47] = 3100, [54] = 3100 } })
    local costs, lesson, animal = E.Factions.Get(69).mount.costs, nil, nil
    for _, cost in ipairs(costs) do
      if cost.spell and cost.discount == 69 then lesson = cost end
      if cost.item then animal = cost end
    end
    stub.lessons = { { "Spell " .. lesson.spell, lesson.price * 0.9 } }
    stub.goods = { { 1, 5 }, { animal.item, animal.price } }
    stub:Fire("TRAINER_SHOW")
    stub:Fire("MERCHANT_SHOW")
    stub:Advance(2)
    noProbeError()
    assert.are.equal("YES", (answer("Price of the lessons")))
    assert.are.equal("NO", (answer("Price of the animals"))) -- no discount given: we are wrong
  end)

  it("compares what a seller of rewards sells with our lists", function()
    start({ standings = { [529] = 9000 }, factions = { [529] = "Argent Dawn" } })
    local dawn = E.Factions.Get(529)
    set("ITEM_REQ_REPUTATION", "Requires %s - %s")
    set("UnitGUID", function(unit) return unit == "npc" and "Creature-0-1-1-1-10857-0000000000" or nil end)
    set("UnitName", function() return "Seller" end)
    stub.goods, stub.asks = {}, {}
    for _, reward in ipairs(dawn.rewards) do
      if reward.by and reward.by[#reward.by - 1] == 10857 then
        stub.goods[#stub.goods + 1] = { reward.item, reward.price and reward.price * 0.9, reward.stack or 1 }
        stub.asks[#stub.goods] = "Requires Argent Dawn - " .. E.Names.Standing(reward.at)
      end
    end
    set("C_MerchantFrame", { GetItemInfo = function(i) return { price = stub.goods[i][2], stackCount = stub.goods[i][3] } end })
    set("C_TooltipInfo", { GetMerchantItem = function(i) return { lines = { { leftText = "An item" }, { leftText = stub.asks[i] } } } end })
    stub:Fire("MERCHANT_SHOW")
    stub:Advance(2)
    noProbeError()
    assert.are.equal("YES", (answer("Rewards sold where our lists say")))
    assert.are.equal("YES", (answer("Standing of the rewards")))
    assert.are.equal("YES", (answer("Price of the rewards")))
    assert.are.equal("NOT SEEN", (answer("Rewards that our lists do not hold")))
    -- Another seller, whom nobody knows.
    set("UnitGUID", function(unit) return unit == "npc" and "Creature-0-1-1-1-4242-0000000000" or nil end)
    stub.goods, stub.asks = { { 5, 100, 1 }, { 6, 100, 1 } }, { "Requires Argent Dawn - Exalted", "Nothing" }
    stub:Fire("MERCHANT_SHOW")
    stub:Advance(2)
    local known, detail = answer("Rewards that our lists do not hold")
    assert.are.equal("1", known)
    assert.are.equal("5 (seller 4242, faction 529, 42000 points, 100 copper for 1)", detail)
    -- A mistake of ours is told.
    set("UnitGUID", function(unit) return unit == "npc" and "Creature-0-1-1-1-11536-0000000000" or nil end)
    stub.goods, stub.asks = { { 13482, 15000, 1 }, { 19216, 22000, 1 }, { 19203, 1, 1 } }, { "Requires Argent Dawn - Friendly" }
    stub:Fire("MERCHANT_SHOW")
    stub:Advance(2)
    noProbeError()
    assert.are.equal("MIXED", (answer("Rewards sold where our lists say")))
    assert.is_truthy(select(2, answer("Standing of the rewards")):find("13482 asks for 3000, we say 9000", 1, true))
    assert.is_truthy(select(2, answer("Price of the rewards")):find("seller 11536: 19203 costs 1 for 1, we say 22000 for 1", 1, true))
  end)

  it("compares what a seller asks for in tokens", function()
    start({ standings = { [92] = 9000 } })
    set("UnitGUID", function(unit) return unit == "npc" and "Creature-0-1-1-1-253140-0000000000" or nil end)
    set("UnitName", function() return "Molkar" end)
    stub.goods = {}
    for _, reward in ipairs(E.Factions.Get(92).rewards) do
      if reward.cost then stub.goods[#stub.goods + 1] = { reward.item, 0, 1, reward.cost[2] } end
    end
    set("GetMerchantItemCostInfo", function() return 1 end)
    set("GetMerchantItemCostItem", function(i) return 1, stub.goods[i][4], "|cff|Hitem:254432::::|h[Totem]|h|r" end)
    set("C_MerchantFrame", { GetItemInfo = function(i) return { price = stub.goods[i][2], stackCount = 1 } end })
    stub:Fire("MERCHANT_SHOW")
    stub:Advance(2)
    noProbeError()
    assert.are.equal("YES", (answer("Rewards sold where our lists say")))
    assert.are.equal("YES", (answer("Price of the rewards")))
    -- Another count, seen later.
    _G.EmissaryProbeDB.results[#_G.EmissaryProbeDB.results].data.costs[274491][1] = { 254432, 20 }
    assert.is_truthy(select(2, answer("Price of the rewards")):find("274491 costs 20 of 254432, we say 15 of 254432", 1, true))
  end)

  it("tells what a valor token is worth", function()
    start({ standings = { [529] = 200 } })
    stub.bags[12844] = 3
    stub:Fire("BAG_UPDATE_DELAYED")
    stub:Advance(3)
    assert.are.equal("NOT SEEN", (answer("Points of a token used")))
    stub.bags[12844], stub.standings[529] = 2, 225
    stub:Fire("UPDATE_FACTION")
    stub:Fire("BAG_UPDATE_DELAYED")
    stub:Advance(3)
    noProbeError()
    assert.are.equal("YES", (answer("Points of a token used")))
    stub.bags[12844], stub.standings[529] = 1, 252
    stub:Fire("BAG_UPDATE_DELAYED")
    stub:Advance(3)
    local said, detail = answer("Points of a token used")
    assert.are.equal("MIXED", said)
    assert.is_truthy(detail:find("27 points, we say 25", 1, true))
  end)

  it("tells what a creature pays when it dies", function()
    start({ standings = { [576] = -3650 } })
    local dead, target = false, "Creature-0-1-1-1-7153-0000000001"
    set("UnitGUID", function(unit) return unit == "target" and target or nil end)
    set("UnitIsDead", function() return dead end)
    set("UnitLevel", function(unit) return unit == "target" and 48 or 52 end)
    set("IsInGroup", returns(false))
    local function kill(id, points, still)
      dead, target = not still, "Creature-0-1-1-1-" .. id .. "-0000000001"
      stub.standings[576] = stub.standings[576] + points
      stub:Fire("UPDATE_FACTION")
      stub:Advance(3)
    end
    kill(7153, 5, true) -- still alive: something else paid
    assert.are.equal("NOT SEEN", (answer("Points of a creature we hunt")))
    kill(7153, 5)
    kill(7153, 5) -- once is enough
    noProbeError()
    assert.are.equal(1, #rows("E14"))
    assert.are.equal("YES", (answer("Points of a creature we hunt")))
    kill(7154, 3)
    local said, detail = answer("Points of a creature we hunt")
    assert.are.equal("MIXED", said)
    assert.is_truthy(detail:find("creature 7154 (level 48, we are 52): 576=3", 1, true), detail)
    -- A quest handed in at the same moment says nothing of the creature.
    stub:Fire("QUEST_TURNED_IN", 8460)
    kill(7155, 155)
    assert.are.equal(2, #rows("E14"))
  end)

  it("asks the game about the repeated gifts", function()
    start()
    stub:Advance(200)
    stub:Fire("QUEST_DATA_LOAD_RESULT", 7819, true)
    stub:Fire("QUEST_DATA_LOAD_RESULT", 7825, false)
    stub:Fire("QUEST_DATA_LOAD_RESULT", 12, false) -- not asked by us
    local said, detail = answer("Repeated quests known by the game")
    assert.are.equal("MIXED", said)
    assert.are.equal("1 of 2. Not: 7825", detail)
  end)

  it("keeps the errors of Emissary, and hands them all on", function()
    start()
    local handler = _G.geterrorhandler()
    handler("Interface/AddOns/Emissary/UI/Window.lua:1: boom")
    handler("Interface/AddOns/Emissary/UI/Window.lua:1: boom")
    local stack = _G.debugstack
    _G.debugstack = function() return "[Interface/AddOns/EmissaryProbe/Probe.lua]:89: in function <Interface/AddOns/EmissaryProbe/Probe.lua:87>" end
    handler("Interface/AddOns/Other/File.lua:1: not ours")
    _G.debugstack = stack
    assert.are.equal(3, #stub.handled)
    local said, detail = answer("No Lua error")
    assert.are.equal("NO", said)
    assert.is_truthy(detail:find("1 errors, 2 times", 1, true))
    assert.is_truthy(Report.Markdown(_G.EmissaryProbeDB):find("Window.lua:1: boom (2 times)", 1, true))
  end)

  it("never keeps the name of a player", function()
    start()
    stub.shown = { id = 95001, guid = "Player-1461-0A1B2C3D", name = "Someone" }
    stub:Fire("QUEST_DETAIL")
    stub:Fire("QUEST_ACCEPTED", 95001)
    assert.is_nil(_G.EmissaryProbeDB.quests[95001].name)
  end)

  it("survives a client that hides everything or lacks half of it", function()
    start()
    for _, name in ipairs({ "UnitLevel", "UnitRace", "UnitClass", "UnitName", "UnitGUID", "GetQuestID", "GetMerchantItemID", "GetProfessions" }) do
      set(name, Stub.Secret)
    end
    for _, name in ipairs({ "C_GossipInfo", "C_MerchantFrame", "C_Spell", "C_Traits", "GetNumTrainerServices" }) do set(name, nil) end
    E.Character.Changed()
    for _, event in ipairs({ "GOSSIP_SHOW", "QUEST_DETAIL", "QUEST_COMPLETE", "MERCHANT_SHOW", "TRAINER_SHOW", "UPDATE_FACTION" }) do stub:Fire(event) end
    for _, event in ipairs({ "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_DATA_LOAD_RESULT" }) do stub:Fire(event, Stub.Secret(), Stub.Secret()) end
    stub:Advance(200)
    noProbeError()
    assert.are.equal("NO", (answer("Giver readable when offered")))
  end)

  it("looks at what a gift takes from the other clan", function()
    start({ level = 60, standings = { [92] = 9000, [93] = 0 } })
    stub:Advance(20)
    handIn(92812, { [92] = 750, [93] = -3750 })
    noProbeError()
    assert.are.equal("YES", (answer("Points of a quest as expected")))
    assert.are.equal("YES", (answer("What a gift takes from another faction, as expected")))
    assert.are.equal("NOT SEEN", (answer("Part of the other capitals as expected")))
  end)

  it("writes a report even when nothing was seen", function()
    start()
    local text = Report.Markdown(_G.EmissaryProbeDB)
    assert.is_truthy(text:find("| E05 | Points of a quest as expected | NOT SEEN |", 1, true))
  end)
end)
