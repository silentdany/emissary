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

  -- One test by language: they may run at the same time (busted --filter).
  for _, locale in ipairs({ "enUS", "frFR" }) do
    it("draws every page for every filter, plan and mount, in " .. locale, function()
      start()
      local all, first = {}, { [69] = true, [72] = true, [47] = true, [54] = true, [529] = true, [589] = true, [576] = true,
        [People.ID] = true, [76] = true, [81] = true, [68] = true, [530] = true }
      for i, faction in ipairs(E.Factions.list) do all[i] = faction.id end
      for _, level in ipairs({ 1, 30, 60 }) do
        for _, faction in ipairs(all) do
          local horde = faction ~= People.ID and E.Factions.Get(faction).side == "Horde"
          -- The later ones only twice: low in one language, high in the other.
          if first[faction] or locale == "enUS" and level == 30 or locale == "frFR" and level == 60 then
            start({ side = horde and "Horde" or nil, race = horde and 2 or nil, locale = locale, level = level, map = 1, x = 0.5, y = 0.5,
              standings = { [69] = 3100, [72] = 9000 } })
            _G.EmissaryCharDB.faction = faction
            E.Window.Open()
            for _, filter in ipairs(E.Quests.FILTERS) do stub:Click(E.QuestPage.filters[filter]) end
            E.Window.Open("PLAN")
            for _, choice in pairs(E.PlanPage.choices) do stub:Click(choice) end
            E.Window.Open("GIFTS")
            E.Window.Open("FACTIONS")
            E.Window.Open("MOUNT")
            for _, kind in pairs(E.Window.frame.tabs.MOUNT and E.MountPage.kinds or {}) do stub:Click(kind) end
            E.Window.Open("REWARDS")
            for _, button in pairs(E.Window.frame.tabs.REWARDS and E.RewardPage.filters or {}) do stub:Click(button) end
            assert.are.same({}, stub.errors)
          end
        end
      end
    end)
  end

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

  it("shows an object as a thing to click, once its chain is done", function()
    local function bag(done)
      start({ real = true, race = 4, level = 55, map = 1447, done = done })
      _G.EmissaryCharDB.faction = 69
      for _, point in ipairs(E.Points.On(1447)) do
        if point.name == "Saria's Knapsack" then return point end
      end
    end
    assert.is_nil(bag({}))
    local point = bag({ [88821] = true, [88917] = true, [88884] = true, [89037] = true, [89038] = true, [89053] = true })
    assert.are.equal("CLICK", point.kind)
    E.Points.Tooltip(_G.UIParent, point)
    assert.are.equal("Object to click", stub.tooltip[2])
    assert.are.equal("Saria's Knapsack (object to click)", (E.Names.Place(E.Factions.Get(69).quests[89470].start):match("^[^\n]+")))
  end)

  it("gives a character of no side the faction that takes everybody", function()
    start({ side = "Neutral", real = true })
    E.Window.Open()
    assert.are.equal("Argent Dawn", E.Window.frame.title:GetText())
  end)

  it("has no page for what a faction has not, and comes back to the one we were on", function()
    start({ real = true, standings = { [529] = 200 } })
    E.Window.Open("MOUNT")
    E.Window.Follow(529)
    assert.is_nil(E.Window.frame.tabs.MOUNT)
    assert.is_true(E.Window.frame.views.QUESTS:IsShown())
    E.Window.Follow(589)
    assert.is_nil(E.Window.frame.tabs.GIFTS)
  end)
end)

describe("The page of the rewards", function()
  local function names()
    local out = {}
    for _, row in ipairs(E.RewardPage.list.rows) do
      if row:IsShown() then out[#out + 1] = row.item.reward and row.name:GetText() or "[" .. row.title:GetText() .. ", " .. row.left:GetText() .. "]" end
    end
    return table.concat(out, ", ")
  end

  it("lists what suits us by standing, and shows the one we click", function()
    start({ real = true, class = "PRIEST", standings = { [529] = 9500 }, map = 1423, x = 0.5, y = 0.5,
      kinds = { [18171] = { "Armor", "Miscellaneous", "INVTYPE_SHOULDER", 4, 0 } } })
    _G.INVTYPE_SHOULDER = "Shoulder"
    _G.EmissaryCharDB.faction = 529
    E.Window.Open("REWARDS")
    assert.are.equal("[Friendly, You are there], Enriched Manna Biscuit, [Honored, You are there]", names():match("^.-%].-%]"))
    stub:Click(E.RewardPage.filters.ALL)
    assert.are.equal("20 rewards of 20", E.RewardPage.count:GetText())
    for _, line in ipairs(E.RewardPage.lines) do if line.reward and line.reward.item == 18171 then E.RewardPage.Show(line.reward) end end
    assert.are.equal("Asks for Revered: 11,500 points left", E.RewardPage.state:GetText())
    assert.are.equal("Shoulder\n10g, before any discount", E.RewardPage.about:GetText())
    -- The seller of our map first, and the way there.
    assert.are.equal("Quartermaster Miranda Breechlock", E.RewardPage.from:GetText():match("^[^\n]+"))
    stub:Click(E.RewardPage.go)
    assert.are.equal(1423, stub.waypoint.map)
    assert.is_truthy(E.RewardPage.note:GetText():find("Classic"))
    _G.INVTYPE_SHOULDER = nil
  end)

  it("shows the item of the game under the mouse", function()
    start({ real = true })
    E.Window.Open("REWARDS")
    E.RewardPage.list.rows[2].scripts.OnEnter()
    assert.are.same({ 18766 }, stub.tooltip)
    E.RewardPage.list.rows[1].scripts.OnEnter()
    stub:Click(E.RewardPage.list.rows[1]) -- a title: nothing happens
    assert.are.equal(18766, E.RewardPage.selected.item)
  end)

  it("counts in tokens what is not paid in coins", function()
    start({ real = true, class = "ROGUE", standings = { [92] = 9500 }, bags = { [254432] = 4 } })
    _G.EmissaryCharDB.faction = 92
    E.Window.Open("REWARDS")
    stub:Click(E.RewardPage.filters.ALL)
    local row
    for _, line in ipairs(E.RewardPage.list.rows) do if line.item and line.item.reward and line.item.reward.item == 274491 then row = line end end
    stub:Click(row)
    assert.are.equal("Honored: you are there", E.RewardPage.state:GetText():match("^[^\n]+"))
    assert.is_truthy(E.RewardPage.about:GetText():find("15 x Carved Centaur Totem (you have 4)", 1, true))
    assert.are.equal("15", row.cost:GetText())
    assert.is_true(row.token:IsShown())
    assert.is_false(E.RewardPage.list.rows[1].token:IsShown()) -- a title
    assert.is_false(E.RewardPage.list.rows[2].token:IsShown()) -- given by a quest
    assert.is_truthy(E.RewardPage.note:GetText():find("guides", 1, true))
  end)

  it("knows who needs no reputation, and what we hold", function()
    start({ real = true, race = 4, bags = { [18766] = 1 } })
    E.Window.Open("REWARDS")
    assert.are.equal("Your people need no reputation", E.RewardPage.state:GetText())
    assert.is_true(E.RewardPage.list.rows[2].check:IsShown())
    assert.is_false(E.RewardPage.list.rows[3].check:IsShown())
  end)

  it("has no tab when we know no reward, and keeps the tabs inside the window", function()
    start({ real = true, standings = { [21] = 500 } })
    for _, faction in ipairs(E.Factions.For("Alliance")) do
      _G.EmissaryCharDB.faction = faction.id
      E.Window.Rebuild()
      local tabs = E.Window.frame.tabs
      assert.are.equal(faction.rewards ~= nil, tabs.REWARDS ~= nil, faction.key)
      for id, tab in pairs(tabs) do
        assert.is_true(tab.points[1][4] + tab.width <= E.Window.LEFT + E.Window.INNER, faction.key .. " " .. id)
        assert.is_true(tab.width >= 90, faction.key .. " " .. id)
      end
    end
  end)
end)

describe("The page of the reputations", function()
  local function cards()
    local out = {}
    for _, row in ipairs(E.FactionPage.list.rows) do
      for _, card in ipairs(row:IsShown() and row.cards or {}) do
        if card:IsShown() then out[#out + 1] = card end
      end
    end
    return out
  end

  it("shows those of our side by shelf, the capitals first", function()
    start({ side = "Horde", race = 2, real = true })
    E.Window.Open("FACTIONS")
    local ids = {}
    for i, card in ipairs(cards()) do ids[i] = card.faction.id end
    assert.are.same({ 76, 81, 68, 530, 21, 470, 369, 577, 2827 }, ids)
    assert.are.equal("The capitals", E.FactionPage.list.rows[1].title:GetText())
    local titles, count = {}, 0
    for _, row in ipairs(E.FactionPage.Rows(E.Factions.For("Horde"), "Exalted")) do
      titles[#titles + 1], count = row.title, count + #row
    end
    assert.are.equal("The capitals, The Steamwheedle Cartel, The others, The battlegrounds, Not in Classic", table.concat(titles, ", "))
    assert.are.equal(#E.Factions.For("Horde"), count)
  end)

  it("follows the one we click, on the page we came from", function()
    start({ real = true, standings = { [69] = 42000, [72] = 9000, [589] = 0 } })
    E.Window.Open("MOUNT")
    stub:Click(E.Window.frame.tabs.FACTIONS)
    local found
    for _, card in ipairs(cards()) do
      if card.faction.id == 69 then assert.is_true(card.check:IsShown()) end
      if card.faction.id == 72 then
        assert.are.equal("33,000", card.left:GetText())
        found = card
      end
    end
    stub:Click(found)
    assert.are.equal(72, _G.EmissaryCharDB.faction)
    assert.is_true(E.Window.frame.views.MOUNT:IsShown())
  end)
end)

describe("The other factions", function()
  local function open(faction, page, options)
    options = options or {}
    options.level, options.real, options.standings = options.level or 60, true, options.standings or { [faction] = 0 }
    start(options)
    _G.EmissaryCharDB.faction = faction
    E.Window.Open(page)
  end
  local function rowNames(rows)
    local out = {}
    for _, row in ipairs(rows) do if row:IsShown() then out[#out + 1] = row.name:GetText() end end
    return table.concat(out, ", ")
  end

  it("says that a new one is only followed, in the words of the game", function()
    -- None of ours is in that case any more: the next one of the game may be.
    start({ level = 60, real = true, standings = { [2740] = 0 }, words = { [2740] = "The mages of Dalaran." } })
    E.Factions.Get(2740).quests = {}
    _G.EmissaryCharDB.faction = 2740
    E.Window.Open("QUESTS")
    assert.is_truthy(E.QuestPage.empty:GetText():find("^The mages of Dalaran%.\n\nNobody we may quote"))
    E.Window.Open("PLAN")
    assert.is_truthy(E.PlanPage.choices.FOLLOW)
    assert.is_nil(E.Window.frame.tabs.GIFTS)
  end)

  it("asks for all that a libram takes along", function()
    open(809, "GIFTS")
    assert.are.equal("Libram of Protection, Pristine Black Diamond, Large Brilliant Shard, Frayed Abomination Stitching", rowNames(E.DonationPage.rows))
    assert.are.equal("2 with each: Libram of Protection", E.DonationPage.rows[3].what:GetText())
    assert.are.equal("What is left to give", E.DonationPage.title:GetText())
  end)

  it("gives bat eyes, then widgets, to the Darkmoon Faire", function()
    open(909, "GIFTS")
    assert.are.equal("Evil Bat Eye, Thorium Widget", rowNames(E.DonationPage.rows))
    assert.are.equal("550", E.DonationPage.rows[1].NEED:GetText())
    assert.are.equal("2,190", E.DonationPage.rows[2].NEED:GetText())
    open(909, "GIFTS", { standings = { [909] = 5500 } })
    assert.are.equal("Thorium Widget", rowNames(E.DonationPage.rows))
  end)

  it("counts half of the quests of the other cities of the Cartel", function()
    open(2827, "PLAN", { standings = { [2827] = 500 } })
    E.PlanPage.choices.CHEAP:GetScript("OnClick")(E.PlanPage.choices.CHEAP)
    local shares = 0
    for _, step in ipairs(E.Strategy.Build("CHEAP", E.Factions.Get(2827), E.Character.Read(), 42000, _G.EmissaryDB.config.spillover).steps) do
      if step.kind == "SHARE" then shares = shares + 1 end
    end
    assert.are.equal(4, shares)
    for _, row in ipairs(E.PlanPage.list.rows) do
      if row:IsShown() and row.item.kind == "SHARE" then assert.is_truthy(row.what:GetText():find("50%% of their points")) end
    end
  end)

  it("warns before hunting those who will hate us, or what is too low for us", function()
    open(87, "PLAN", { standings = { [87] = -6500 } })
    assert.is_truthy(E.PlanPage.note:GetText():find("125 points"))
    assert.is_nil(E.PlanPage.note:GetText():find("far below"))
    open(92, "PLAN", { standings = { [92] = 2000 } })
    assert.is_truthy(E.PlanPage.note:GetText():find("far below"))
  end)
end)

describe("The totems of the centaurs", function()
  local function plan(id, options)
    options.level, options.real = options.level or 60, true
    start(options)
    _G.EmissaryCharDB.faction = id
    E.Window.Open("PLAN")
    return E.Strategy.Build("HUNT", E.Factions.Get(id), E.Character.Read(), 42000)
  end

  it("follow the quests and the hunt, up to Exalted", function()
    for id, gift in pairs({ [92] = 92812, [93] = 92811 }) do
      local steps = plan(id, { standings = { [id] = 2000 }, bags = { [254432] = 20 } }).steps
      local kinds, late = {}, 0
      for i, step in ipairs(steps) do
        kinds[i] = step.kind
        if i > 2 and step.kind == "ZONE" then late = late + step.points end
      end
      -- The Valley of Bones waits for Honored: the hunt fills the gap.
      assert.are.equal("ZONE HUNT ZONE ZONE GIFT", table.concat(kinds, " "))
      assert.are.equal(5250, steps[1].points)
      assert.are.same({ 88, 9000 }, { steps[2].kills, steps[2].to })
      assert.are.equal(id == 92 and 10625 or 11125, late)
      assert.are.same({ 1443, 2652 }, { steps[3].map, steps[4].map }) -- the quest that opens the others goes first
      local last = steps[5].gift
      assert.are.same({ gift, 30, 150, 130 }, { last.quest.id, last.times, last.need, last.missing })
      assert.is_truthy(E.PlanPage.note:GetText():find("five times as much", 1, true))
      assert.is_truthy(E.PlanPage.numbers:GetText():find("^%d+ quests"))
      assert.is_truthy(E.PlanPage.result:GetText():find("Exalted"))
    end
  end)

  it("count the quest of a profession for those who have it", function()
    local function first(skills)
      start({ level = 60, real = true, standings = { [92] = 2000 } })
      local c = setmetatable({ skill = function(id) return skills[id] or 0 end }, { __index = E.Character.Read() })
      return E.Strategy.Build("HUNT", E.Factions.Get(92), c, 42000).steps[1].points
    end
    assert.are.equal(5250, first({}))
    assert.are.equal(6250, first({ [333] = 1 }))
    assert.are.equal(8250, first({ [333] = 300, [197] = 1, [165] = 75 }))
  end)

  it("belong to one clan: the friendship of the other closes the door", function()
    plan(92, { standings = { [92] = 5000 }, done = { [93226] = true } })
    local gelkis = E.Factions.Get(92)
    assert.are.equal("NEVER", E.Quests.Status(gelkis, gelkis.quests[93227], E.Character.Read()))
    assert.are.equal("NEVER", E.Quests.Status(gelkis, gelkis.quests[92812], E.Character.Read()))
  end)

  it("are taken from Friendly on, once the friendship is bought", function()
    local function status(options)
      plan(92, options)
      return E.Quests.Status(E.Factions.Get(92), E.Factions.Get(92).quests[92812], E.Character.Read())
    end
    assert.are.equal("LOCKED", status({ standings = { [92] = 5000 } }))
    assert.are.equal("LOCKED", status({ standings = { [92] = 2900 }, done = { [93227] = true } }))
    assert.are.equal("OPEN", status({ standings = { [92] = 3000 }, done = { [93227] = true } }))
  end)

  it("have their page, with a price to type and what they cost the other clan", function()
    plan(92, { standings = { [92] = 9000 }, done = { [93227] = true, [1382] = true } })
    E.Window.Open("GIFTS")
    local row = E.DonationPage.rows[1]
    assert.are.equal("220", row.NEED:GetText())
    assert.is_true(row.price:IsShown())
    assert.is_truthy(E.DonationPage.other:GetText():find("Magram", 1, true))
  end)
end)

describe("The hunt of Timbermaw Hold", function()
  local function plan(options)
    options.level, options.real = options.level or 60, true
    start(options)
    _G.EmissaryCharDB.faction = 576
    E.Window.Open("PLAN")
    return E.Strategy.Build("HUNT", E.Factions.Get(576), E.Character.Read(), options.target or 42000)
  end
  local function last(steps, kind)
    for i = #steps, 1, -1 do if steps[i].kind == kind then return steps[i], i end end
  end

  it("goes from Hostile to Revered, then gives what the furbolgs wore", function()
    local result = plan({ standings = { [576] = -3650 }, bags = { [21377] = 100 } })
    local hunt, at = last(result.steps, "HUNT")
    assert.are.equal("Hostile  2,350 / 3,000", E.Window.frame.strip.text:GetText())
    local quests = 0
    for i = 1, at - 1 do quests = quests + result.steps[i].points end
    assert.are.equal(math.ceil((21000 + 3650 - quests) / 5), hunt.kills)
    assert.are.same({ 1452, 55 }, { hunt.camp.map, hunt.camp.level })
    assert.are.equal("GIFT", result.steps[at + 1].kind)
    assert.are.equal(420 * 5, result.steps[at + 1].gift.need)
    assert.are.equal(2000, result.steps[at + 1].gift.missing)
    assert.is_true(result.reached)
    assert.is_truthy(E.PlanPage.numbers:GetText():find("furbolgs to kill, 5 points each (expected), up to Revered", 1, true))
  end)

  it("sends us where we can win, and nowhere once it pays no more", function()
    assert.are.equal(48, last(plan({ level = 52, standings = { [576] = 0 } }).steps, "HUNT").camp.level)
    assert.are.equal(48, last(plan({ level = 20, standings = { [576] = 0 } }).steps, "HUNT").camp.level)
    assert.are.equal(1448, last(plan({ level = 54, map = 1448, standings = { [576] = 0 } }).steps, "HUNT").camp.map)
    assert.are.equal(1452, last(plan({ level = 54, map = 1452, standings = { [576] = 0 } }).steps, "HUNT").camp.map)
    assert.is_nil(last(plan({ standings = { [576] = 21000 } }).steps, "HUNT"))
    assert.are.equal(9000, last(plan({ standings = { [576] = 0 }, target = 9000 }).steps, "HUNT").to)
    E.PlanPage.Go(last(plan({ standings = { [576] = 0 } }).steps, "HUNT"))
  end)
end)

describe("The rounds of the Wintersaber Trainers", function()
  local function plan(options)
    options.level, options.real = options.level or 60, true
    start(options)
    _G.EmissaryCharDB.faction = 589
    E.Window.Open("PLAN")
    return E.Strategy.Build("ROUNDS", E.Factions.Get(589), E.Character.Read(), _G.EmissaryCharDB.target)
  end

  it("grow with the standing", function()
    local out = {}
    for i, step in ipairs(plan({ standings = { [589] = 0 } }).steps) do out[i] = { step.times, #step.entries, step.points } end
    assert.are.same({ { 30, 1, 1500 }, { 75, 2, 7500 }, { 220, 3, 33000 } }, out)
    local needs = E.Rounds.Needs(plan({ standings = { [589] = 0 }, bags = { [12622] = 25 } }).steps, E.Character.Read())
    assert.are.equal(840, needs.quests)
    assert.are.same({ id = 12622, need = 1625, own = 25, missing = 1600 }, needs.items[1])
    assert.are.same({ { id = 7439, need = 1475 }, { id = 7438, need = 1475 }, { id = 7428, need = 880 }, { id = 7429, need = 880 } }, needs.kills)
  end)

  it("open the newest quest, and stop once we are there", function()
    local steps = plan({ standings = { [589] = 1600 } }).steps
    E.PlanPage.Go(steps[2])
    assert.are.equal("Rampaging Giants", E.QuestPage.title:GetText())
    assert.are.equal("Asks for Honored (Faction589)", E.QuestPage.state:GetText())
    assert.are.equal("Kill: 4 Frostmaul Giant\nKill: 4 Frostmaul Preserver", E.QuestPage.bring:GetText())
    assert.are.equal(0, #plan({ standings = { [589] = 42000 } }).steps)
  end)

  it("sell one mount, never paid by birth", function()
    plan({ race = 4, standings = { [589] = 42000 }, spells = { [33388] = true, [33391] = true } })
    _G.EmissaryCharDB.mount = "SLOW"
    E.Window.Open("MOUNT")
    assert.are.equal("180g left to pay", E.MountPage.left:GetText())
    assert.is_nil(E.MountPage.kinds.SLOW)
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

describe("The hand-ins of Alterac Valley", function()
  local function open(id, options)
    options.real, options.level = true, 60
    start(options)
    _G.EmissaryCharDB.faction = id
    E.Window.Open("GIFTS")
  end

  it("open from the donations of a capital, and lead back", function()
    open(47, { standings = { [47] = 2000 } })
    stub:Click(E.DonationPage.battle)
    assert.are.equal("BATTLE", E.Window.page)
    local rows = E.BattlePage.rows
    assert.are.equal("5 Storm Crystal", rows[1].what:GetText())
    assert.are.equal("Arch Druid Renferal", rows[1].who:GetText())
    assert.are.equal("+50", rows[1].gain:GetText())
    assert.are.equal("800 times", rows[1].times:GetText())
    assert.are.equal("Tame an Alterac Ram", rows[9].what:GetText())
    assert.are.equal("First: Armor Scraps", rows[10].who:GetText())
    assert.is_true(E.Window.frame.views.BATTLE:IsShown())
    assert.is_false(E.Window.frame.views.GIFTS:IsShown())
    stub:Click(rows[2])
    stub:Click(E.BattlePage.back)
    assert.are.equal("GIFTS", E.Window.page)
  end)

  it("count a quarter for the others until a hand-in says no", function()
    open(69, { standings = { [69] = 3000, [47] = 3000, [72] = 3000, [54] = 3000 } })
    E.Window.Open("BATTLE")
    assert.are.equal("+12.5", E.BattlePage.rows[1].gain:GetText())
    assert.are.equal("+6.25", E.BattlePage.rows[2].gain:GetText())
    assert.are.equal("+2.5", E.BattlePage.rows[4].gain:GetText())
    for _, id in ipairs(E.Factions.Get(47).battle.quests) do _G.EmissaryDB.shared[id] = false end
    E.Learn.Apply()
    E.Window.Refresh()
    assert.is_false(E.BattlePage.rows[1]:IsShown())
    assert.is_truthy(E.BattlePage.pays:GetText():find("you saw it yourself", 1, true))
  end)

  it("teach the sharing when handed in", function()
    open(69, { standings = { [69] = 3000, [47] = 3000, [72] = 3000, [54] = 3000 } })
    stub:Advance(5)
    stub:Fire("QUEST_TURNED_IN", 5892)
    stub.standings[47] = 3025
    for _, id in ipairs({ 69, 72, 54 }) do stub.standings[id] = 3006 end
    stub:Fire("UPDATE_FACTION")
    stub:Advance(5)
    assert.is_true(_G.EmissaryDB.shared[5892])
    assert.are.equal(25, _G.EmissaryDB.seen[5892][47])
  end)

  it("are said in the plan, and nowhere for the other factions", function()
    open(47, { standings = { [47] = 2000 } })
    E.Window.Open("PLAN")
    assert.is_truthy(E.PlanPage.note:GetText():find("Not counted", 1, true))
    open(529, { standings = { [529] = 2000 } })
    assert.is_nil(E.Window.frame.views.BATTLE)
    assert.is_nil(E.DonationPage.battle)
  end)
end)

describe("The scourgestones", function()
  local function open(page, options)
    options.real, options.level = true, options.level or 60
    start(options)
    _G.EmissaryCharDB.faction, _G.EmissaryCharDB.strategy = 529, "FAST"
    E.Window.Open(page)
  end

  it("are three ways to the same place, token included, without a price", function()
    open("GIFTS", { standings = { [529] = 2000 }, bags = { [12841] = 30 }, done = { [5503] = true } })
    local rows, seen = E.DonationPage.rows, {}
    for i, row in ipairs(rows) do
      if row:IsShown() then seen[i] = row.name:GetText() .. " " .. row.NEED:GetText() .. " " .. row.OWN:GetText() end
      assert.is_false(row.price:IsShown())
    end
    -- 40,000 points, 25 for the stones and 25 for the token: 800 times.
    assert.are.same({ "Minion's Scourgestone 16,000 0", "Invader's Scourgestone 8,000 30", "Corruptor's Scourgestone 800 0" }, seen)
    assert.are.equal("800 times 20, +40,000", rows[1].what:GetText())
    assert.is_truthy(E.DonationPage.other:GetText():find("Argent Dawn Valor Token. Using it is worth 25 more", 1, true))
  end)

  it("wait for the commission", function()
    open("GIFTS", { standings = { [529] = 2000 } })
    assert.is_truthy(E.DonationPage.rows[1].what:GetText():find("First: Argent Dawn Commission", 1, true))
  end)

  it("finish the plan, which has no fast way", function()
    open("PLAN", { standings = { [529] = 200 } })
    assert.is_nil(E.PlanPage.choices.FAST)
    assert.are.equal("60: all that is left", E.PlanPage.title:GetText())
    local text = E.PlanPage.numbers:GetText()
    assert.is_truthy(text:find("Minion's Scourgestone\nor [%d,]+ Invader's Scourgestone\nor [%d,]+ Corruptor's Scourgestone$"), text)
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

describe("A minimap that turns with us", function()
  local function at(dx, dy, facing)
    local x, y = E.MiniMap.Offset(dx, dy, facing, 100, 70)
    return ("%.0f %.0f"):format(x + 0.001, y + 0.001)
  end

  it("puts at the top what is ahead of us", function()
    start()
    local west, south, east = math.pi / 2, math.pi, 3 * math.pi / 2
    assert.are.equal("0 35", at(0, 50, nil))
    assert.are.equal("0 35", at(0, 50, 0))
    assert.are.equal("0 35", at(-50, 0, west))
    assert.are.equal("0 35", at(0, -50, south))
    assert.are.equal("0 35", at(50, 0, east))
    assert.are.equal("35 0", at(0, 50, west)) -- the north, on our right
  end)
end)

describe("Escape", function()
  it("closes the window, whatever the faction, and leaves the little panel", function()
    start()
    assert.is_false(Stub.Escape()) -- nothing is open: the menu of the game may come
    _G.SlashCmdList.EMISSARY("mini")
    E.Window.Open()
    E.Window.Follow(72)
    assert.is_true(Stub.Escape())
    assert.is_false(E.Window.frame:IsShown())
    assert.is_true(E.MiniPanel.frame:IsShown())
    assert.is_false(Stub.Escape())
    E.Window.Toggle()
    assert.is_true(E.Window.frame:IsShown())
  end)
end)

describe("A window we moved", function()
  it("stays there when we follow another faction, and the next time", function()
    start()
    E.Window.Open()
    local frame = E.Window.frame
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", _G.UIParent, "TOPLEFT", 30, -40)
    frame.scripts.OnDragStop()
    E.Window.Follow(72)
    assert.are_not.equal(frame, E.Window.frame)
    assert.are.same({ "TOPLEFT", "TOPLEFT", 30, -40 }, _G.EmissaryCharDB.place)
    local point, _, relative, x, y = E.Window.frame:GetPoint(1)
    assert.are.same({ "TOPLEFT", "TOPLEFT", 30, -40 }, { point, relative, x, y })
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

describe("The notebook", function()
  local NEW, KIRIN_TOR = 95001, 2740
  local function begin(options)
    options = options or {}
    options.map, options.x, options.y, options.real = 1, 0.25, 0.5, true
    options.standings = options.standings or { [69] = 3100, [72] = 3100, [47] = 3100, [54] = 3100, [KIRIN_TOR] = 0 }
    options.quests = { [NEW] = "A new road" }
    options.questLevels = options.questLevels or { [NEW] = 12 }
    start(options)
    stub:Advance(5)
  end
  -- Taken from Mira, handed in to Oren, then the points.
  local function play(points, guid)
    stub.shown = { id = NEW, guid = guid or "Creature-0-1461-0-52-31146-000136DF91", name = "Mira" }
    stub.log[NEW] = true
    stub:Fire("QUEST_ACCEPTED", NEW)
    stub.x, stub.shown = 0.75, { id = NEW, guid = "GameObject-0-1461-0-52-777-000136DF91", name = "Oren" }
    stub:Fire("QUEST_COMPLETE")
    stub.shown, stub.x = nil, 0.8
    stub.done[NEW], stub.log[NEW] = true, nil
    stub:Fire("QUEST_TURNED_IN", NEW, 100, 0)
    for faction, gained in pairs(points) do stub.standings[faction] = stub.standings[faction] + gained end
    stub:Fire("UPDATE_FACTION")
    stub:Advance(5)
    return _G.EmissaryDB.found[NEW]
  end

  it("writes down a quest nobody knows, for a faction nobody plans", function()
    begin({ level = 60 })
    local found = play({ [KIRIN_TOR] = 75 })
    assert.are.same({
      name = "A new road", level = 12, min = 60, side = "Alliance", diplomat = 0, locale = "enUS", points = { [KIRIN_TOR] = 75 },
      start = { name = "Mira", kind = "Creature", id = 31146, map = 1, x = 25, y = 50 },
      finish = { name = "Oren", kind = "GameObject", id = 777, map = 1, x = 75, y = 50 },
    }, found)
    assert.are.same({}, stub.errors)
    assert.are.same({}, stub.printed)
    assert.are.same({}, _G.EmissaryCharDB.taken)
  end)

  it("remembers who offered it, when the window closes before the quest is ours", function()
    begin()
    stub.shown = { id = NEW, guid = "Creature-0-1461-0-52-31146-000136DF91", name = "Mira" }
    stub:Fire("QUEST_DETAIL")
    stub.shown, stub.x = nil, 0.9
    stub:Fire("QUEST_ACCEPTED", NEW)
    assert.are.same({ name = "Mira", kind = "Creature", id = 31146, map = 1, x = 25, y = 50 }, _G.EmissaryCharDB.taken[NEW].start)
    stub:Fire("QUEST_ACCEPTED", NEW + 1) -- another one, given without a window
    assert.are.same({ map = 1, x = 90, y = 50 }, _G.EmissaryCharDB.taken[NEW + 1].start)
  end)

  it("keeps what it saw when our lists learn the quest", function()
    local id
    for number, quest in pairs(E.Factions.Get(69).quests) do
      if quest.rep == 100 and not quest.donation and not quest.noSpill then id = number end
    end
    begin({ account = { found = { [id] = { name = "Known now", level = 48, min = 52, side = "Alliance", diplomat = 0, locale = "enUS",
      points = { [69] = 100, [72] = 25, [47] = 25, [54] = 25 } } } } })
    local quest = E.Factions.Get(69).quests[id]
    assert.is_true(quest.seen)
    assert.are.equal(100, quest.rep)
    assert.are_not.equal("Known now", quest.name)
    assert.is_nil((E.Factions.Get(72).quests[id] or {}).seen)
  end)

  it("adds it to the list of the capital it pays, and knows who shares", function()
    begin()
    play({ [69] = 100, [72] = 25, [47] = 25, [54] = 25 })
    local quest = E.Factions.Get(69).quests[NEW]
    assert.are.equal(100, quest.rep)
    assert.are.equal(12, quest.min) -- another character may take it earlier
    assert.is_true(quest.seen)
    assert.is_nil(quest.noSpill)
    assert.is_nil(E.Factions.Get(72).quests[NEW]) -- a quarter is only the sharing
    E.QuestPage.Open(NEW)
    assert.are.same({}, stub.errors)
  end)

  it("knows it again in the next session, for another character", function()
    begin()
    play({ [69] = 100, [72] = 0, [47] = 0, [54] = 0 })
    begin({ account = _G.EmissaryDB, level = 20 })
    local quest = E.Factions.Get(69).quests[NEW]
    assert.are.equal(100, quest.rep)
    assert.is_true(quest.noSpill)
    assert.are.equal("OPEN", E.Quests.Status(E.Factions.Get(69), quest, E.Character.Read()))
  end)

  it("takes the talent off", function()
    begin({ legacy = { [1225485] = 5 } })
    play({ [69] = 110 })
    assert.are.equal(100, E.Factions.Get(69).quests[NEW].rep)
  end)

  it("leaves out what is not sure", function()
    begin({ repeatable = { [NEW] = true } })
    assert.is_true(play({ [69] = 100 }).repeatable)
    assert.is_nil(E.Factions.Get(69).quests[NEW])
    begin()
    play({ [69] = 37 }) -- fits no tier
    assert.is_nil(E.Factions.Get(69).quests[NEW])
  end)

  it("never keeps the name of a player", function()
    begin()
    local found = play({ [KIRIN_TOR] = 75 }, "Player-1461-0A1B2C3D")
    assert.are.same({ map = 1, x = 25, y = 50 }, found.start)
  end)

  it("says nothing of a quest without points, nor of one we know", function()
    begin()
    assert.is_nil(play({}))
    local known
    for id, quest in pairs(E.Factions.Get(69).quests) do
      if quest.rep > 0 and not quest.donation then known = id end
    end
    stub:Fire("QUEST_TURNED_IN", known, 0, 0)
    for _, id in ipairs({ 69, 72 }) do stub.standings[id] = stub.standings[id] + 25 end
    stub:Fire("UPDATE_FACTION")
    stub:Advance(5)
    assert.are.same({}, _G.EmissaryDB.found)
  end)

  it("is read by the tool, which cannot be harmed", function()
    local path = os.tmpname()
    local function write(text)
      local file = assert(io.open(path, "w"))
      file:write(text)
      file:close()
    end
    local function run(arguments)
      local pipe = io.popen("lua5.1 tools/found.lua " .. arguments .. " " .. path .. " 2>&1")
      local out = pipe:read("*a")
      pipe:close()
      return out
    end
    write([[EmissaryDB = { found = { [95001] = { name = "A new road", level = 12, min = 10, side = "Horde", diplomat = 5,
      locale = "enUS", points = { [2740] = 110, [76] = 37 }, start = { name = "Mira", map = 1, x = 25, y = 50 } } } }]])
    assert.is_truthy(run(""):find("2740  Kirin Tor +1 quests +100 points"))
    assert.is_truthy(run("2740"):find('[95001] = { name = "A new road", level = 12, min = 10, zone = 1, rep = 100, side = "Horde", '
      .. 'start = { name = "Mira", map = 1, x = 25, y = 50 } },', 1, true))
    assert.is_truthy(run("76"):find("37 points fit no tier", 1, true))
    write("os.exit(0)")
    assert.is_truthy(run(""):find("attempt to index"))
    os.remove(path)
  end)
end)
