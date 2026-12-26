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
local folder, NAME = arg[1], arg[2]

-- Done in Forever by a character who never did the quest said to come first (the
-- probe, E08): that one only shows the way.
local FREE = { [8234] = true }

local ours
Emissary = { Factions = { Add = function(faction) ours = faction end } }
dofile("Emissary/Data/Capitals.lua")
dofile("Emissary/Data/Cartel.lua")
dofile("Emissary/Data/Factions/" .. arg[3] .. ".lua")

local db = {}
for _, file in ipairs({ "QuestGuide", "QuestForever", "QuestClassic", "QuestQuestie" }) do
  local run = assert(loadfile(folder .. "/" .. file .. ".lua"))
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

-- Who gives or takes, and where: what players saw in Forever comes first.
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

local items, dropped = {}, {}

-- What a quest pays our faction, and whether the other cities get their share:
-- the best paid earns, the others get a part of it through the game.
local function reward(id)
  if CLANS[NAME] then return CLANS[NAME][id] end
  local guide = split(db.qgQuests[id])
  local paid, best, count = {}, 0, 0
  for faction, points in (guide[11] or ""):gmatch("(%d+):(%-?%d+)") do
    local name = db.qgS[tonumber(faction)]
    if tonumber(points) > 0 and (name == NAME or CITIES[NAME] and CITIES[name]) then
      if not TIERS[tonumber(points)] then
        if name == NAME then dropped[#dropped + 1] = id .. " (no tier for " .. points .. ")" end
        return nil
      end
      paid[name] = TIERS[tonumber(points)]
      best = math.max(best, paid[name])
    end
  end
  if not CITIES[NAME] then return paid[NAME] end
  for _, points in pairs(paid) do if points == best then count = count + 1 end end
  local forever, classic = split(db.qfQuests[id]), split(db.qcQuests[id])
  local level, min = tonumber(filled(forever[2], classic[2])) or 60, tonumber(filled(classic[3])) or 60
  local cradle = CRADLES[db.qgS[tonumber(guide[1]) or 0]] and level <= 12 or min == 1 and level <= 5
  if cradle then return paid[NAME] and best, true end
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
    start = person(id, "s", filled(forever[5], questie[5], classic[10])),
    finish = person(id, "e", filled(forever[6], questie[6], classic[11])),
    after = ids(classic[7]), any = ids(classic[8]), kind = KINDS[flags:match("[rdg]") or ""],
    standing = standing > 0 and { whom, standing } or NEUTRAL[id] and { NEUTRAL[id], 0 } or nil,
  }
  if CLANS[NAME] and not db.qcQuests[id] then quest.after = ids(split(db.qgQuests[id])[12]) end
  if FREE[id] then quest.after = nil end
  if HONORED[id] then quest.standing = { HONORED[id], 9000 } end
  quest.zone = quest.start and quest.start.map or quest.finish and quest.finish.map
  if quest.any and #quest.any == 1 then quest.after, quest.any = quest.after or quest.any, nil end
  local side = filled(classic[4], forever[11])
  if side then quest.side = side == "a" and "Alliance" or side == "h" and "Horde" or nil end
  local races = tonumber(classic[6]) or 0
  if not RACES[races] then
    quest.races = {}
    for _, race in ipairs(bits(races)) do if not quest.side or PEOPLES[quest.side][race] then table.insert(quest.races, race) end end
  end
  local classes = tonumber(filled(classic[5])) or 0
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
  "start", "finish", "after", "any", "excludes", "standing", "skill", "items" }
local function write(value)
  if type(value) == "string" then return ("%q"):format(value) end
  if type(value) ~= "table" then return tostring(value) end
  local out = {}
  for _, item in ipairs(value) do out[#out + 1] = write(item) end
  for _, key in ipairs({ "map", "x", "y" }) do
    if value[key] then out[#out + 1] = key .. " = " .. write(value[key]) end
  end
  if value.name then table.insert(out, 1, "name = " .. write(value.name)) end
  return "{ " .. table.concat(out, ", ") .. " }"
end

print("-- Data: ForeverDB.net (https://foreverdb.net), build " .. build .. ". Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).")
print("-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua")
print("-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.")
print(CLANS[NAME] and "-- Points: players' guides (docs/DATA.md, \"The clans of centaurs\"). Expected, not yet seen."
  or "-- Points: the tier of Classic, at the rate of table QuestFactionReward of the client. Expected, not yet seen.")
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
io.stderr:write(("%d quests pay %d points, %d steps pay nothing\nleft out: %s\nno giver: %s\nno place: %s\n"):format(
  paying, total, #order - paying, table.concat(dropped, "; "), table.concat(noStart, " "), table.concat(noMap, " ")))
