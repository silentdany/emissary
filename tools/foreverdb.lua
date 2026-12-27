-- Writes the quest list of a faction from the add-on of ForeverDB.net
-- (GPL-3.0, credit required: docs/DATA.md).
--
--   lua5.1 tools/foreverdb.lua <ForeverDB/Data> Darnassus Darnassus > Emissary/Data/Factions/DarnassusQuests.lua
--   lua5.1 tools/foreverdb.lua <ForeverDB/Data> "Gnomeregan Exiles" Gnomeregan > Emissary/Data/Factions/GnomereganQuests.lua
--
--   lua5.1 tools/foreverdb.lua <ForeverDB/Data> "Argent Dawn" ArgentDawn > Emissary/Data/Factions/ArgentDawnQuests.lua
--   lua5.1 tools/foreverdb.lua <ForeverDB/Data> "Timbermaw Hold" Timbermaw > Emissary/Data/Factions/TimbermawQuests.lua
--
-- The others the same way: "Booty Bay" BootyBay, "Cenarion Circle" CenarionCircle,
-- "Shen'dralar" Shendralar, "Gelkis Clan Centaur" Gelkis, "The Defilers" Defilers…
--
-- First the name of the faction in ForeverDB, then that of our own file: its
-- quests are left alone.
-- Their files are run without any access to Lua's functions: they only fill a table.
--
-- A fourth argument, the file of tools/questlog.py: what each quest pays in
-- Forever. It wins over the points of Classic, and it brings the new quests.
local folder, NAME = arg[1], arg[2]

-- Done in Forever by a character who never did the quest said to come first (the
-- probe, E08): that one only shows the way.
local FREE = { [8234] = true }

-- Two druid quests of the same name: CMaNGOS gives each the side of the other. Who
-- gives them, and the quests that follow, say otherwise.
local SWAPPED = { [26] = 27, [27] = 26 }

local ours
Emissary = { Factions = { Add = function(faction) ours = faction end } }
dofile("Emissary/Data/Capitals.lua")
dofile("Emissary/Data/Cartel.lua")
dofile("Emissary/Data/Factions/" .. arg[3] .. ".lua")

local db = {}
for _, file in ipairs({ "QuestGuide", "QuestForever", "QuestClassic", "QuestQuestie" }) do
  local text = assert(io.open(folder .. "/" .. file .. ".lua")):read("*a")
  text = text:match("%[=====%[\n(.-)%]=====%]") or text -- since December 2026 their data wait inside a string
  local run = assert(loadstring(text, "=" .. file))
  setfenv(run, {})
  run("ForeverDB", db)
end
local build = assert(io.open(folder .. "/QuestGuide.lua")):read("*l"):match("build (%d[%d%.]*%d)")

-- ForeverDB keeps the points of Classic. The game stores a tier, and table
-- QuestFactionReward of the client 1.60.1 gives its points in Forever. 20, 50
-- and 100 are no tier of Classic: they are already right.
-- So is 200. What fits no tier (60, one quest) is left out: we do not guess.
local TIERS = { [1] = 1, [5] = 5, [20] = 20, [200] = 200, [10] = 10,
  [25] = 25, [75] = 50, [150] = 75, [250] = 100, [350] = 150, [500] = 200, [50] = 50, [100] = 100 }

-- Quests of a holiday are not something to plan. ForeverDB files most of them
-- under "Seasonal", not these: Children's Week, Hallow's End, Harvest Festival,
-- the Lunar Festival.
local HOLIDAY = { [1468] = true, [1658] = true, [8149] = true, [8870] = true, [8871] = true, [8872] = true, [8873] = true,
  [8874] = true, [8875] = true }

-- Quests that need Naxxramas, Ahn'Qiraj or the invasion before Naxxramas. The
-- raids of Forever are Barrow Deeps, Hyjal Summit and Onyxia's Lair (ForeverDB,
-- Data/Raids.lua): nobody can do these.
local NO_RAID = { [8858] = true, [8859] = true, [9121] = true, [9122] = true, [9124] = true, [9126] = true, [9128] = true,
  [9131] = true, [9136] = true, [9141] = true, [9154] = true, [9257] = true,
  [8579] = true, [8733] = true, [8734] = true, [8791] = true, [8801] = true, [8802] = true, [9023] = true }

-- Marked for a raid, and nothing says what they ask for: we do not guess.
local UNCLEAR = { [8316] = true, [8376] = true, [8377] = true, [8378] = true, [8379] = true, [8380] = true, [8381] = true,
  [8382] = true }

-- Quests of the battlegrounds made for a range of levels: closed above this one
-- (CMaNGOS classic-db, quest_template.MaxLevel). ForeverDB does not keep it.
local MAX = { [7863] = 34, [7864] = 44, [7866] = 34, [7867] = 44, [8260] = 34, [8261] = 44, [8263] = 34, [8264] = 44,
  [8368] = 19, [8370] = 29, [8372] = 19, [8374] = 29, [8393] = 39, [8394] = 49, [8395] = 59, [8399] = 29, [8400] = 39,
  [8401] = 49, [8402] = 59, [8426] = 29, [8427] = 39, [8428] = 49, [8429] = 59, [8436] = 39, [8437] = 49, [8438] = 59 }

-- Purchases, paid in valor tokens: used, these are worth more points than the
-- quest gives (docs/DATA.md, "Scourgestones").
local PURCHASE = { [5504] = true, [5524] = true }

-- Open once we are Exalted: too late to help.
local TOO_LATE = { [8481] = true }

-- The text of these quests asks for Neutral, their fields do not.
local NEUTRAL = { [8470] = 576, [8471] = 576 }

-- The clans of centaurs have their own numbers in Forever, which ForeverDB does
-- not hold: those of players' guides, the same on all of them (docs/DATA.md,
-- "The clans of centaurs"). Its own list says what comes before the new quests.
local CLANS = {
  ["Gelkis Clan Centaur"] = { [1368] = 250, [1382] = 250, [1384] = 500, [1370] = 500, [1373] = 1000, [92755] = 1000, [92814] = 1000,
    [92817] = 1000, [93034] = 125, [93035] = 500, [93037] = 500, [93041] = 500, [93044] = 500, [93045] = 500, [93058] = 500,
    [93062] = 500, [93122] = 500, [93125] = 500, [93128] = 6000 },
  ["Magram Clan Centaur"] = { [1367] = 250, [1385] = 250, [1386] = 500, [1369] = 500, [92743] = 1000, [1371] = 1000, [92754] = 1000,
    [92818] = 1000, [92841] = 125, [92844] = 500, [92846] = 500, [92847] = 500, [92873] = 500, [92893] = 500, [92894] = 500,
    [93066] = 500, [93072] = 500, [93129] = 500, [93188] = 500, [93196] = 6000 },
}
-- What the same guides say these quests ask for: Honored, a profession, goods.
local HONORED = { [93034] = 92, [93125] = 92, [92841] = 93 }
local TRADE = { [92755] = 333, [92814] = 197, [92817] = 165, [92754] = 171, [92818] = 164, [1371] = 202 }
local GOODS = { [92755] = { 11135, 3, "Greater Mystic Essence" }, [92814] = { 10008, 1, "White Bandit Mask" },
  [92817] = { 5739, 1, "Barbaric Harness" }, [92754] = { 13459, 3, "Greater Shadow Protection Potion" },
  [92818] = { 3855, 2, "Massive Iron Axe" } }

-- New factions Forever Quest Log has no page for: what players' guides say, the
-- same on two of them (docs/DATA.md, "The factions of Forever").
local GUIDES = {
  ["Barkskin Burrow"] = { [93952] = 400, [93825] = 325, [94504] = 200, [93834] = 325, [96666] = 200, [93826] = 325, [95107] = 325,
    [96830] = 200, [93828] = 325, [91697] = 150, [95108] = 325, [91696] = 500, [93832] = 325, [93831] = 200, [93830] = 325,
    [95273] = 350, [93833] = 325, [93827] = 325 },
  ["Guardians of Hyjal"] = { [93521] = 50, [92169] = 150, [99670] = 150, [92833] = 150, [93848] = 150, [99600] = 200, [99602] = 200,
    [93314] = 200 },
  ["The Watchers"] = { [97267] = 1500 },
  ["Azeroth Commerce Authority"] = { [100360] = 3000, [100362] = 4000 },
  ["Durotar Supply and Logistics"] = { [100361] = 3000, [100363] = 4000 },
}
-- Craftsman's writs: the points went up after Forever Quest Log was written, and
-- the level each kind asks for (the same guides). Their own level, 60, is only a mask.
local WRITS = { [75] = { 175, 10 }, [125] = { 225, 20 }, [200] = { 300, 35 } }
local TRADERS = { ["Azeroth Commerce Authority"] = true, ["Durotar Supply and Logistics"] = true }
local BEFORE = { [100363] = { 100361 } } -- like its twin of the Alliance, 100362

-- New quests that can be done again and again: a gift or a round, never a quest of the list.
local AGAIN = { [93459] = true, [93925] = true, [94399] = true, [98476] = true, [98888] = true, [98890] = true, [98892] = true,
  [98894] = true, [98896] = true, [98898] = true, [98900] = true, [98902] = true, [99195] = true, [99200] = true }

local function split(text)
  local out = {}
  for part in ((text or "") .. "|"):gmatch("([^|]*)|") do out[#out + 1] = part end
  return out
end
local function filled(...)
  for i = 1, select("#", ...) do
    local value = select(i, ...)
    if value and value ~= "" then return value end
  end
  return nil
end
local function ids(text)
  local out = {}
  for id in (text or ""):gmatch("%d+") do out[#out + 1] = tonumber(id) end
  return #out > 0 and out or nil
end
local function bits(mask)
  local out = {}
  for i = 1, 11 do
    if math.floor(mask / 2 ^ (i - 1)) % 2 == 1 then out[#out + 1] = i end
  end
  return out
end

-- The first spot of a list: base 36, map * 1e6 + x * 10 * 1e3 + y * 10.
local function spot(text)
  local value = text and tonumber(text:match("%S+") or "", 36)
  if not value then return nil end
  local map = math.floor(value / 1e6)
  local rest = value - map * 1e6
  return { map = map, x = math.floor(rest / 1000) / 10, y = rest % 1000 / 10 }
end

-- Who gives or takes, "n251001" or "o527828": the first of our sources that knows.
local function holder(id, side)
  local forever, classic, questie = split(db.qfQuests[id]), split(db.qcQuests[id]), split(db.qqQuests[id])
  if side == "s" then return filled(forever[5], questie[5], classic[10]) end
  return filled(forever[6], questie[6], classic[11])
end

-- And where: what players saw in Forever comes first.
local function person(id, side, who)
  local kind, number = (who or ""):match("^(%a)(%d+)")
  if not kind then return nil end
  number = tonumber(number)
  local seen, map = db.qfSeen[id], db.qfPoi[id]
  local place = spot(filled(seen and seen[side], map and map[side])) or {}
  local name
  if kind == "n" then
    local classic, questie = split(db.qcNpc[number]), split(db.qqNpc[number])
    name = filled(db.qfNpcNames[number], classic[1], questie[1])
    if not place.map then place = spot(filled(db.qfNpcSpots[number], questie[2], classic[2])) or {} end
  elseif kind == "o" then
    local classic, questie = split(db.qcObj[number]), split(db.qqObj[number])
    name = filled(classic[1], questie[1])
    if not place.map then place = spot(filled(questie[2], classic[2])) or {} end
  else
    name = db.qfItems[number]
    place = {} -- an item drops here and there: no place to send anyone
  end
  place.name = name
  place.object = kind == "o" and true or nil -- a thing to click, not somebody
  return name and place or nil
end

local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", [7] = "SHAMAN", [8] = "MAGE", [9] = "WARLOCK", [11] = "DRUID" }
local PEOPLES = { Alliance = { [1] = true, [3] = true, [4] = true, [7] = true }, Horde = { [2] = true, [5] = true, [6] = true, [8] = true } }
local RACES = { [77] = true, [178] = true, [255] = true, [0] = true }
local KINDS = { d = "DUNGEON", g = "GROUP", r = "RAID" }

-- The capitals of a side share what they earn, so do the cities of the Cartel
-- (docs/DATA.md, "Sharing"). Powderfuse is new: ForeverDB knows no quest of it,
-- but what pays every city pays it too.
local CITIES = ({
  ALLIANCE = { Darnassus = true, Stormwind = true, Ironforge = true, ["Gnomeregan Exiles"] = true },
  HORDE = { Orgrimmar = true, ["Thunder Bluff"] = true, Undercity = true, ["Darkspear Trolls"] = true },
  CARTEL = { ["Booty Bay"] = true, Ratchet = true, Gadgetzan = true, Everlook = true, Powderfuse = true },
})[ours.group] or {}
local CRADLES = { ["Teldrassil"] = true, ["Elwynn Forest"] = true, ["Dun Morogh"] = true,
  ["Durotar"] = true, ["Mulgore"] = true, ["Tirisfal Glades"] = true }

local items, dropped, unseen = {}, {}, {}

-- Forever Quest Log: faction -> quest -> points, and the side of each quest.
local function slug(name)
  return (name:lower():gsub("[^%w -]", ""):gsub(" ", "-"))
end
local log, sides = {}, {}
for line in arg[4] and io.lines(arg[4]) or function() end do
  local name, id, points, side = line:match("^(%S+)\t(%d+)\t(%d+)\t(%S+)")
  id = tonumber(id)
  log[name] = log[name] or {}
  log[name][id], sides[id] = tonumber(points), side
end
local function logged(name, id) return log[slug(name)] and log[slug(name)][id] end

-- A quest nobody met in Forever may only sleep in the files of the game.
local function met(id)
  return (tonumber(split(db.qfQuests[id])[7]) or 0) > 0
end

-- The steps ForeverDB confirms before a new quest, `first` being the one the quest
-- itself names. It does not say whether all of them are needed. Beside that one,
-- not those nobody was ever given ("Swift as the Wind", level 60, before a quest of
-- level 40 that the probe saw done at 52). Never one of the other side. And two of the same
-- name are the same step, given by two people: one is enough.
local function stepsBefore(id, first, side)
  local after, any, byName = {}, nil, {}
  local function add(step)
    local quest = split(db.qfQuests[step])
    local name = quest[1]
    if byName[name] then
      any = any or { byName[name] }
      any[#any + 1] = step
    else
      after[#after + 1], byName[name] = step, step
    end
  end
  if first > 0 then add(first) end
  local giver = holder(id, "s")
  for step, sure in (split(db.qgQuests[id])[12] or ""):gmatch("(%d+)(f?)") do
    step = tonumber(step)
    -- A step ForeverDB only infers counts when it ends on the very object that gives
    -- ours: "Your Final Reward" leaves us in front of Saria's Knapsack, "Ill Tidings".
    local opens = sure == "f" or giver and giver:find("^o") and holder(step, "e") == giver
    local theirs = split(db.qfQuests[step])[11]
    local other = side and theirs and theirs ~= "" and theirs ~= side
    local asleep = first > 0 and split(db.qgQuests[step])[6] == "-"
    if opens and step ~= first and not asleep and not other then add(step) end
  end
  for i = #after, 1, -1 do
    if any and after[i] == any[1] then table.remove(after, i) end
  end
  return #after > 0 and after or nil, any
end

-- What a quest pays our faction, and whether the other cities get their share:
-- the best paid earns, the others get a part of it through the game.
local function reward(id)
  if CLANS[NAME] then return CLANS[NAME][id] end
  local guide = split(db.qgQuests[id])
  local paid, best, count, logs, new, odd = {}, 0, 0, 0, true, nil
  local told = GUIDES[NAME] and GUIDES[NAME][id]
  if told and met(id) then return told end
  if told then unseen[#unseen + 1] = id end
  for faction, points in (guide[11] or ""):gmatch("(%d+):(%-?%d+)") do
    local name = db.qgS[tonumber(faction)]
    if tonumber(points) > 0 and (name == NAME or CITIES[NAME] and CITIES[name]) then
      new = false
      odd = odd or not TIERS[tonumber(points)] and points
      paid[name] = TIERS[tonumber(points)]
      best = math.max(best, paid[name] or 0)
    end
  end
  -- What pays in Forever, for each of those who share.
  local forever = {}
  for name in pairs(CITIES[NAME] and CITIES or { [NAME] = true }) do forever[name] = logged(name, id) end
  if next(forever) and not AGAIN[id] then
    local writ = TRADERS[NAME] and WRITS[forever[NAME]] -- players' guides count 150 for each side
    if new and not writ and not met(id) then
      if forever[NAME] then unseen[#unseen + 1] = id end
      return nil
    end
    paid, best = forever, 0
    for _, points in pairs(paid) do best, logs = math.max(best, points), logs + 1 end
    if writ then return writ[1] end
  elseif odd then
    dropped[#dropped + 1] = id .. " (no tier for " .. odd .. ")"
    return nil
  end
  if not CITIES[NAME] then return paid[NAME] end
  for _, points in pairs(paid) do if points == best then count = count + 1 end end
  local classic
  forever, classic = split(db.qfQuests[id]), split(db.qcQuests[id])
  local level, min = tonumber(filled(forever[2], classic[2])) or 60, tonumber(filled(classic[3])) or 60
  local cradle = CRADLES[db.qgS[tonumber(guide[1]) or 0]] and level <= 12 or min == 1 and level <= 5
  if logs > 0 then
    -- Each its own reward. Three or more names, or two that differ: the part of the
    -- others is already in the number.
    if cradle or ours.group ~= "CARTEL" and (logs >= 3 or logs == 2 and paid[NAME] ~= best) then return paid[NAME], true end
  elseif cradle then
    return paid[NAME] and best, true
  end
  if count >= 3 then return best, true end
  return paid[NAME] == best and best > 0 and best or nil, count == 2
end

local function read(id, points, alone)
  local forever, classic, questie = split(db.qfQuests[id]), split(db.qcQuests[id]), split(db.qqQuests[id])
  local name = filled(forever[1], classic[1], questie[1])
  if not name then return nil end
  local flags = classic[14] or ""
  local seasonal = db.qgS[tonumber(split(db.qgQuests[id])[1]) or 0] == "Seasonal"
  local gone = db.qcGone[id] or db.qfRemoved[id] or HOLIDAY[id] or NO_RAID[id] or UNCLEAR[id] or PURCHASE[id] or TOO_LATE[id]
  if points > 0 and (gone or seasonal or flags:find("p")) then
    dropped[#dropped + 1] = id .. " " .. name
    return nil
  end
  local whom, standing = (classic[15] or ""):match("^(%d+):(%d+)")
  whom, standing = tonumber(whom), tonumber(standing) or 0
  local quest = {
    name = name, rep = points, noSpill = points > 0 and alone or nil,
    level = tonumber(filled(forever[2], questie[2], classic[2])) or 1,
    min = math.max(1, tonumber(filled(forever[3], questie[3], classic[3])) or 1), max = MAX[id],
    start = person(id, "s", holder(id, "s")),
    finish = person(id, "e", holder(id, "e")),
    after = ids(classic[7]), any = ids(classic[8]), kind = KINDS[flags:match("[rdg]") or ""],
    standing = standing > 0 and { whom, standing } or NEUTRAL[id] and { NEUTRAL[id], 0 } or nil,
  }
  if CLANS[NAME] and not db.qcQuests[id] then quest.after = ids(split(db.qgQuests[id])[12]) end
  if not CLANS[NAME] and not db.qcQuests[id] then
    -- New in Forever: only the steps ForeverDB confirms, not those it infers.
    quest.after, quest.any = stepsBefore(id, tonumber(forever[9]) or 0, filled(forever[11]))
    quest.after = quest.after or BEFORE[id]
  end
  -- A quest that only sends us to another one is never needed: we may have
  -- taken the other one at once.
  local needed = {}
  for _, step in ipairs(quest.after or {}) do
    if db.qcQuests[id] or not tonumber(split(db.qcQuests[step])[16]) then needed[#needed + 1] = step end
  end
  quest.after = #needed > 0 and needed or nil
  if FREE[id] then quest.after = nil end
  if TRADERS[NAME] then
    for _, writ in pairs(WRITS) do if writ[1] == points then quest.min = writ[2] end end
    quest.min = math.max(quest.min, 10)
    quest.level = quest.min
  end
  quest.byItem = not quest.start and (holder(id, "s") or ""):find("^i") and true or nil
  if HONORED[id] then quest.standing = { HONORED[id], 9000 } end
  quest.zone = quest.start and quest.start.map or quest.finish and quest.finish.map
  if quest.any and #quest.any == 1 then quest.after, quest.any = quest.after or quest.any, nil end
  -- For the clans of centaurs, only what ForeverDB saw: the others guess the side.
  local people = split(db.qcQuests[SWAPPED[id] or id])
  local side = filled(people[4], forever[11], not CLANS[NAME] and questie[11] or nil)
  if side then quest.side = side == "a" and "Alliance" or side == "h" and "Horde" or nil end
  if not side and not CLANS[NAME] and sides[id] ~= "Both" then quest.side = sides[id] end
  if TRADERS[NAME] and not quest.start then quest.side = nil end -- a writ serves both
  local races = tonumber(people[6]) or 0
  if not RACES[races] then
    quest.races = {}
    for _, race in ipairs(bits(races)) do if not quest.side or PEOPLES[quest.side][race] then table.insert(quest.races, race) end end
  end
  local classes = tonumber(filled(classic[5])) or 0
  if not db.qcQuests[id] then
    classes = tonumber(filled(forever[13])) or 0
    if classes == 0 then classes = tonumber(filled(questie[9])) or 0 end
  end
  if classes > 0 then
    quest.classes = {}
    for _, class in ipairs(bits(classes)) do table.insert(quest.classes, CLASSES[class]) end
  end
  local group = classic[9] ~= "0" and db.qcExcl[tonumber(classic[9]) or 0]
  for _, other in ipairs(ids(type(group) == "string" and group or nil) or {}) do
    if other ~= id then
      quest.excludes = quest.excludes or {}
      table.insert(quest.excludes, other)
    end
  end
  -- It only sends us to the one who gives another quest: the game stops offering
  -- it once we have that one.
  local target = tonumber(classic[16])
  if target then
    quest.excludes = quest.excludes or {}
    table.insert(quest.excludes, target)
  end
  for item, count in (";" .. (classic[12] or "")):gmatch(";i(%d+):(%d+)") do
    item = tonumber(item)
    if db.qfItems[item] then
      quest.items = quest.items or {}
      table.insert(quest.items, { item, tonumber(count) })
      items[item] = db.qfItems[item]
    end
  end
  local skill, rank = (classic[13] or ""):match("^(%d+):(%d+)")
  if skill then quest.skill = { tonumber(skill), tonumber(rank) } end
  if TRADE[id] then quest.skill = { TRADE[id], 1 } end
  if GOODS[id] then quest.items, items[GOODS[id][1]] = { { GOODS[id][1], GOODS[id][2] } }, GOODS[id][3] end
  return quest
end

-- The quests that pay, then every step that leads to them.
local quests, order, queue = {}, {}, {}
local function add(id, points, alone)
  if quests[id] or ours.quests[id] then return end
  local quest = read(id, points, alone)
  if not quest then return end
  quests[id] = quest
  order[#order + 1], queue[#queue + 1] = id, quest
end
local pays, alone = {}, {}
for id in pairs(db.qgQuests) do pays[id], alone[id] = reward(id) end
for id, points in pairs(pays) do add(id, points, alone[id]) end
for _, quest in pairs(ours.quests) do queue[#queue + 1] = quest end
while #queue > 0 do
  local quest = table.remove(queue)
  for _, list in ipairs({ quest.after or {}, quest.any or {} }) do
    for _, id in ipairs(list) do add(id, pays[id] or 0, alone[id]) end
  end
end
table.sort(order)

-- A step of the other side leads us nowhere.
for i = #order, 1, -1 do
  local quest = quests[order[i]]
  if ours.side and quest.side and quest.side ~= ours.side then
    quests[order[i]] = nil
    table.remove(order, i)
  end
end
for _, id in ipairs(order) do
  for _, key in ipairs({ "after", "any" }) do
    local kept = {}
    for _, other in ipairs(quests[id][key] or {}) do
      if quests[other] or ours.quests[other] then kept[#kept + 1] = other end
    end
    quests[id][key] = #kept > 0 and kept or nil
  end
end

-- Writing it down.
local FIELDS = { "name", "level", "min", "max", "zone", "rep", "noSpill", "side", "races", "classes", "kind",
  "start", "byItem", "finish", "after", "any", "excludes", "standing", "skill", "items" }
local function write(value)
  if type(value) == "string" then return ("%q"):format(value) end
  if type(value) ~= "table" then return tostring(value) end
  local out = {}
  for _, item in ipairs(value) do out[#out + 1] = write(item) end
  for _, key in ipairs({ "map", "x", "y", "object" }) do
    if value[key] then out[#out + 1] = key .. " = " .. write(value[key]) end
  end
  if value.name then table.insert(out, 1, "name = " .. write(value.name)) end
  return "{ " .. table.concat(out, ", ") .. " }"
end

print("-- Data: ForeverDB.net (https://foreverdb.net), build " .. build .. ". Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).")
print("-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua")
print("-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.")
print(CLANS[NAME] and "-- Points: players' guides (docs/DATA.md, \"The clans of centaurs\"). Expected, not yet seen."
  or GUIDES[NAME] and "-- Points: players' guides and Forever Quest Log (docs/DATA.md, \"The factions of Forever\"). Expected, not yet seen."
  or "-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.")
print("-- luacheck: max line length 999")
print(("Emissary.Factions.AddQuests(%s, {"):format(ours.id))
local list = {}
for item in pairs(items) do list[#list + 1] = item end
table.sort(list)
for _, item in ipairs(list) do print(("  [%d] = %q,"):format(item, items[item])) end
print("}, {")
local total, paying = 0, 0
for _, id in ipairs(order) do
  local quest, parts = quests[id], {}
  for _, key in ipairs(FIELDS) do
    if quest[key] ~= nil then parts[#parts + 1] = key .. " = " .. write(quest[key]) end
  end
  print(("  [%d] = { %s },"):format(id, table.concat(parts, ", ")))
  if quest.rep > 0 then total, paying = total + quest.rep, paying + 1 end
end
print("})")
table.sort(dropped)
local noStart, noMap = {}, {}
for _, id in ipairs(order) do
  if not quests[id].start then noStart[#noStart + 1] = id elseif not quests[id].start.map then noMap[#noMap + 1] = id end
end
io.stderr:write(("%d quests pay %d points, %d steps pay nothing\nleft out: %s\nno giver: %s\nno place: %s\nnever met: %s\n"):format(
  paying, total, #order - paying, table.concat(dropped, "; "), table.concat(noStart, " "), table.concat(noMap, " "), table.concat(unseen, " ")))
