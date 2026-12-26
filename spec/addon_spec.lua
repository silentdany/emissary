-- The whole add-on in the fake client: it loads, opens, and answers clicks.
local Stub = require("helpers.wow_stub")
local People = require("helpers.people")

local stub, E
local function start(options)
  options = options or {}
  options.character = { faction = options.real and 69 or People.ID }
  stub = Stub.New(options)
  E = stub:Load(function(addon) addon.Factions.Add(People.Faction()) end)
  return E
end

local function shown(list)
  local out = {}
  for _, row in ipairs(list.rows) do
    if row:IsShown() then out[#out + 1] = row.name:GetText() end
  end
  return table.concat(out, ", ")
end

after_each(function()
  assert.are.same({}, stub.errors)
  assert.are.same({}, stub.printed)
end)

describe("The window", function()
  it("opens with /emissary and closes with it", function()
    start()
    _G.SlashCmdList.EMISSARY("")
    assert.is_true(E.Window.frame:IsShown())
    _G.SlashCmdList.EMISSARY(" ")
    assert.is_false(E.Window.frame:IsShown())
  end)

  it("draws every page for every filter, plan and mount, in both languages", function()
    for _, locale in ipairs({ "enUS", "frFR" }) do
      for _, level in ipairs({ 1, 30, 60 }) do
        for _, faction in ipairs({ 69, 72, 47, 54, People.ID, 76, 81, 68, 530 }) do
          local horde = E and faction ~= People.ID and E.Factions.Get(faction).side == "Horde"
          start({ side = horde and "Horde" or nil, race = horde and 2 or nil, locale = locale, level = level, map = 1, x = 0.5, y = 0.5,
            standings = { [69] = 3100, [72] = 9000 } })
          _G.EmissaryCharDB.faction = faction
          E.Window.Open()
          for _, filter in ipairs(E.Quests.FILTERS) do stub:Click(E.QuestPage.filters[filter]) end
          E.Window.Open("PLAN")
          for _, id in ipairs(E.Strategy.LIST) do stub:Click(E.PlanPage.choices[id]) end
          E.Window.Open("GIFTS")
          E.Window.Open("MOUNT")
          for _, id in ipairs(E.Mount.LIST) do stub:Click(E.MountPage.kinds[id]) end
          assert.are.same({}, stub.errors)
        end
      end
    end
  end)

  it("lists the quests and shows the one we click", function()
    start({ map = 1, x = 0.5, y = 0.5 })
    E.Window.Open("QUESTS")
    assert.are.equal("Cradle, First, This road, That road, High, Third", shown(E.QuestPage.list))
    stub:Click(E.QuestPage.list.rows[6])
    assert.are.equal("Third", E.QuestPage.title:GetText())
    assert.are.equal("First: Second", E.QuestPage.state:GetText())
    assert.are.equal("0 / 5 Red Cloth", E.QuestPage.bring:GetText())
    assert.are.equal("[10] First, [12] Second, [14] Third", shown(E.QuestPage.chain))
  end)

  it("follows a quest handed in", function()
    start({ map = 1 })
    E.Window.Open("QUESTS")
    stub.done[1] = true
    stub:Fire("QUEST_TURNED_IN", 1)
    stub:Advance(1)
    assert.is_nil(shown(E.QuestPage.list):find("First"))
  end)

  it("puts the waypoint of the game on the giver", function()
    start({ map = 1 })
    E.QuestPage.Open(1)
    stub:Click(E.QuestPage.go)
    assert.are.same({ map = 1, x = 0.5, y = 0.5 }, stub.waypoint)
    assert.are.equal(1, stub.opened)
    stub.combat, stub.opened = true, nil
    stub:Click(E.QuestPage.go)
    assert.is_nil(stub.opened) -- the map is protected in combat
  end)

  it("aims for the flag we click", function()
    start({ standings = { [People.ID] = 3100 } })
    E.Window.Open()
    stub:Click(E.Window.frame.strip.flags[2].button)
    assert.are.equal(9000, _G.EmissaryCharDB.target)
    assert.are.equal("5,900 points left to Honored", E.Window.frame.state:GetText())
  end)

  it("turns from one faction to the next", function()
    start({ real = true })
    E.Window.Open()
    local before = E.Window.frame.title:GetText()
    _G.EmissaryCharDB.faction = People.ID
    E.Window.Rebuild()
    assert.are_not.equal(before, E.Window.frame.title:GetText())
  end)

  it("follows a capital of our side, on the map too", function()
    start({ side = "Horde", race = 2, level = 60, real = true })
    assert.are.equal("ORGRIMMAR", E.Points.Faction().key)
    assert.is_true(#E.Points.On(1454) > 0)
    assert.are.same({}, E.Points.On(1457))
    E.Window.Open()
    assert.are.equal(E.Names.Faction(E.Factions.Get(76)), E.Window.frame.title:GetText())
  end)

  it("tells a character of no side that this is not for them", function()
    start({ side = "Neutral" })
    E.Window.Open()
    assert.are.equal(E.L.WRONG_SIDE, E.Window.frame.state:GetText())
  end)
end)

describe("The plan page", function()
  it("sends us to the quests of another capital", function()
    start({ real = true, standings = { [69] = 3100 } })
    E.Window.Open("PLAN")
    local share
    for _, step in ipairs(E.Strategy.Build("CHEAP", E.Factions.Get(69), E.Character.Read(), 42000, _G.EmissaryDB.config.spillover).steps) do
      share = share or step.kind == "SHARE" and step
    end
    E.PlanPage.Go(share)
    assert.are.same({ share.faction.id, "QUESTS" }, { _G.EmissaryCharDB.faction, E.Window.page })
  end)
end)

describe("The donations page", function()
  it("reads a price in silver, with a dot or a comma", function()
    start()
    assert.are.equal(750, E.DonationPage.ReadPrice("7.5"))
    assert.are.equal(750, E.DonationPage.ReadPrice("7,5"))
    for _, text in ipairs({ "", "abc", "0", "-3" }) do assert.is_nil(E.DonationPage.ReadPrice(text)) end
  end)

  it("counts the cloth of the real Darnassus", function()
    start({ real = true, standings = { [69] = 3100 }, bags = { [14047] = 100 } })
    E.Window.Open("GIFTS")
    local rows = E.DonationPage.rows
    assert.are.equal("Wool Cloth", rows[1].name:GetText())
    -- 42000 - 3100 - 600 = 38300, 50 at a time, 20 by 20.
    assert.are.equal("15,320", rows[5].NEED:GetText())
    assert.are.equal("60", rows[4].OWN:GetText())
    assert.are.equal("40", rows[5].OWN:GetText())
  end)
end)

describe("The mount page", function()
  it("adds the prices of the real Darnassus, less what Honored gives", function()
    start({ real = true, standings = { [69] = 42000, [72] = 9000 }, spells = { [33388] = true }, money = 10 })
    E.Window.Open("MOUNT")
    -- (1000 + 100 + 200) less ten percent
    assert.are.equal("1,170g left to pay", E.MountPage.left:GetText())
  end)
end)

describe("The maps", function()
  it("mark the givers of the map we look at, together when they stand together", function()
    start({ map = 2 })
    stub.looking = 1
    _G.WorldMapFrame:Show()
    assert.are.equal(1, #E.WorldMap.markers)
    assert.are.equal(2, #E.WorldMap.markers[1].point.entries)
    E.WorldMap.markers[1].scripts.OnEnter()
    assert.are.equal("Anna", stub.tooltip[1])
    _G.SlashCmdList.EMISSARY("map")
    assert.is_false(E.WorldMap.markers[1]:IsShown())
  end)

  it("follow us on the minimap, and stop the timer elsewhere", function()
    start({ map = 1, x = 0.5, y = 0.5 })
    assert.is_true(E.MiniMap.markers[1]:IsShown())
    stub.x = 0.9
    stub:Advance(1)
    assert.is_false(E.MiniMap.markers[1]:IsShown())
    stub.map = 7
    stub:Fire("ZONE_CHANGED_NEW_AREA")
    stub:Advance(1)
    assert.is_nil(E.MiniMap.ticker)
  end)
end)

describe("The mini-panel", function()
  it("shows the nearest quest, and opens it", function()
    start({ map = 1, x = 0.5, y = 0.6 })
    _G.SlashCmdList.EMISSARY("mini")
    local frame = E.MiniPanel.frame
    assert.are.equal("Cradle", frame.quest:GetText())
    assert.are.equal("100 yards from here", frame.where:GetText())
    stub:Click(frame.next)
    assert.are.equal(9, E.QuestPage.selected)
    _G.SlashCmdList.EMISSARY("mini")
    assert.is_nil(E.MiniPanel.ticker)
  end)
end)

describe("The settings", function()
  it("keep what was saved, and add what is new", function()
    stub = Stub.New({ account = { config = { sound = false } }, character = { target = 9000 } })
    E = stub:Load()
    assert.is_false(_G.EmissaryDB.config.sound)
    assert.is_true(_G.EmissaryDB.config.worldMap)
    assert.are.equal(9000, _G.EmissaryCharDB.target)
  end)

  it("work with a client that knows nothing", function()
    stub = Stub.New()
    E = stub:Load()
    for _, name in ipairs({ "C_Traits", "C_Reputation", "C_Minimap", "C_SuperTrack", "C_CVar" }) do _G[name] = nil end
    E.Character.Changed()
    E.Window.Open("QUESTS")
    for _, page in ipairs({ "PLAN", "GIFTS", "MOUNT" }) do E.Window.Open(page) end
  end)
end)

describe("The points seen in the game", function()
  -- Quests 1 and 2 of People.Faction pay what the tables say until seen.
  local function handIn(...)
    for _, id in ipairs({ ... }) do
      stub.done[id] = true
      stub:Fire("QUEST_TURNED_IN", id)
    end
  end
  local function gain(points)
    stub.standings[People.ID] = stub.standings[People.ID] + points
    stub:Fire("UPDATE_FACTION")
  end
  local function begin(options)
    options = options or {}
    options.map, options.standings = 1, { [People.ID] = 1000 }
    start(options)
    stub:Advance(5)
    return E.Factions.Get(People.ID).quests
  end

  it("replace the expected ones", function()
    local quests = begin()
    handIn(1)
    gain(75)
    stub:Advance(5)
    assert.are.equal(75, quests[1].rep)
    assert.is_true(quests[1].seen)
    assert.are.equal(75, _G.EmissaryDB.seen[1][People.ID])
  end)

  it("forget the talent", function()
    local quests = begin({ legacy = { [1225485] = 5 } })
    assert.are.equal(5, E.Character.Read().diplomat)
    handIn(1)
    gain(82) -- 75 and ten percent
    stub:Advance(5)
    assert.are.equal(75, quests[1].rep)
  end)

  it("teach nothing when two quests are handed in together, or when the sum is odd", function()
    begin()
    handIn(1, 2)
    gain(150)
    stub:Advance(5)
    assert.are.same({}, _G.EmissaryDB.seen)
    handIn(3)
    gain(37)
    stub:Advance(5)
    assert.are.same({}, _G.EmissaryDB.seen)
  end)

  it("tell whether the other capitals had their part", function()
    local quests = begin({})
    for _, id in ipairs({ 69, 72, 47, 54 }) do stub.standings[id] = 100 end
    stub:Fire("UPDATE_FACTION")
    stub:Advance(5)
    handIn(1)
    gain(75)
    stub:Advance(5)
    assert.is_false(_G.EmissaryDB.shared[1])
    assert.is_true(quests[1].noSpill)
    handIn(3)
    for _, id in ipairs({ 69, 72, 47, 54 }) do stub.standings[id] = 137 end
    gain(150)
    stub:Advance(5)
    assert.is_true(_G.EmissaryDB.shared[3])
    assert.is_nil(quests[3].noSpill)
  end)

  it("say nothing of the sharing once the other capitals are Exalted", function()
    begin({})
    for _, id in ipairs({ 69, 72, 47, 54 }) do stub.standings[id] = 42999 end
    stub:Fire("UPDATE_FACTION")
    stub:Advance(5)
    handIn(1)
    gain(75)
    stub:Advance(5)
    assert.is_nil(_G.EmissaryDB.shared[1])
  end)

  it("wait for points that come late", function()
    begin()
    stub:Fire("UPDATE_FACTION")
    stub:Advance(1.4)
    handIn(1)
    stub:Advance(1)
    gain(75)
    stub:Advance(5)
    assert.are.equal(75, _G.EmissaryDB.seen[1][People.ID])
  end)
end)
