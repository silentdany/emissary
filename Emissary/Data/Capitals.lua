-- What the capitals of both sides have in common: the same four gifts of
-- cloth, then runecloth again and again, and the same two lessons of riding.
-- Each file of Data/Factions says who, where and which quests.
local Capital = {}
Emissary.Capital = Capital

local WOOL, SILK, MAGEWEAVE, RUNECLOTH = 2592, 4306, 4338, 14047

Capital.CLOTH = { [WOOL] = "Wool Cloth", [SILK] = "Silk Cloth", [MAGEWEAVE] = "Mageweave Cloth", [RUNECLOTH] = "Runecloth" }

-- `ids`: wool, silk, mageweave, runecloth, runecloth again.
function Capital.Donations(person, ids)
  local quests = {}
  local function gift(index, name, min, rep, item, count, after)
    quests[ids[index]] = { name = name, level = 60, min = min, zone = person.map, rep = rep, donation = true,
      items = { { item, count } }, start = person, finish = person, after = after }
  end
  gift(1, "A Donation of Wool", 12, 150, WOOL, 60)
  gift(2, "A Donation of Silk", 26, 150, SILK, 60)
  gift(3, "A Donation of Mageweave", 40, 150, MAGEWEAVE, 60)
  gift(4, "A Donation of Runecloth", 50, 150, RUNECLOTH, 60, { ids[1], ids[2], ids[3] })
  gift(5, "Additional Runecloth", 50, 50, RUNECLOTH, 20, { ids[4] })
  quests[ids[5]].repeatable = true
  return quests
end

-- Alterac Valley: what each side hands in there, again and again, as long as the
-- battle lasts. All of it pays one capital, Ironforge or Orgrimmar, and the
-- others through the sharing (Domain/Battle.lua). Sources: docs/DATA.md.
local VALLEY = 1459

-- A hand-in: number, name, who takes it, x, y, points, item, count, item name.
local HANDINS = {
  Alliance = { first = 7223,
    { 7386, "Crystal Cluster", "Arch Druid Renferal", 43.9, 12.6, 50, 17423, 5, "Storm Crystal" },
    { 5892, "Irondeep Supplies", "Stormpike Quartermaster", 43.1, 17.6, 25, 17522, 10, "Irondeep Supplies" },
    { 6982, "Coldtooth Supplies", "Stormpike Quartermaster", 43.1, 17.6, 25, 17542, 10, "Coldtooth Supplies" },
    { 6881, "Ivus the Forest Lord", "Arch Druid Renferal", 43.9, 12.6, 10, 17423, 1, "Storm Crystal" },
    { 6942, "Call of Air - Slidore's Fleet", "Wing Commander Slidore", 43.0, 18.2, 10, 17502, 1, "Frostwolf Soldier's Medal" },
    { 6941, "Call of Air - Vipore's Fleet", "Wing Commander Vipore", 43.3, 18.6, 10, 17503, 1, "Frostwolf Lieutenant's Medal" },
    { 6943, "Call of Air - Ichman's Fleet", "Wing Commander Ichman", 42.8, 18.0, 10, 17504, 1, "Frostwolf Commander's Medal" },
    { 7026, "Ram Riding Harnesses", "Stormpike Ram Rider Commander", 42.1, 17.2, 10, 17643, 1, "Frostwolf Hide" },
    { 7027, "Empty Stables", "Stormpike Stable Master", 42.5, 16.8, 10, task = "RAM" },
    { 6781, "More Armor Scraps", "Murgot Deepforge", 43.5, 15.5, 10, 17422, 20, "Armor Scraps" },
  },
  Horde = { first = 7224,
    { 7385, "A Gallon of Blood", "Primalist Thurloga", 50.1, 85.1, 50, 17306, 5, "Stormpike Soldier's Blood" },
    { 5893, "Coldtooth Supplies", "Frostwolf Quartermaster", 46.6, 84.2, 25, 17542, 10, "Coldtooth Supplies" },
    { 6985, "Irondeep Supplies", "Frostwolf Quartermaster", 46.6, 84.2, 25, 17522, 10, "Irondeep Supplies" },
    { 6801, "Lokholar the Ice Lord", "Primalist Thurloga", 50.1, 85.1, 10, 17306, 1, "Stormpike Soldier's Blood" },
    { 6825, "Call of Air - Guse's Fleet", "Wing Commander Guse", 49.9, 85.6, 10, 17326, 1, "Stormpike Soldier's Flesh" },
    { 6826, "Call of Air - Jeztor's Fleet", "Wing Commander Jeztor", 49.9, 85.6, 10, 17327, 1, "Stormpike Lieutenant's Flesh" },
    { 6827, "Call of Air - Mulverick's Fleet", "Wing Commander Mulverick", 49.8, 85.9, 10, 17328, 1,
      "Stormpike Commander's Flesh" },
    { 7002, "Ram Hide Harnesses", "Frostwolf Wolf Rider Commander", 57.0, 82.8, 10, 17642, 1, "Alterac Ram Hide" },
    { 7001, "Empty Stables", "Frostwolf Stable Master", 57.2, 82.5, 10, task = "WOLF" },
    { 6741, "More Booty!", "Smith Regzar", 49.5, 82.7, 10, 17422, 20, "Armor Scraps" },
  },
}

-- Adds them to the capital they pay, before Factions.Add.
function Capital.Battle(faction)
  local list = HANDINS[faction.side]
  faction.battle = { map = VALLEY, quests = {} }
  for i, o in ipairs(list) do
    local id, item = o[1], o[7]
    local person = { name = o[3], map = VALLEY, x = o[4], y = o[5] }
    faction.battle.quests[i] = id
    faction.quests[id] = { name = o[2], level = o[6] == 25 and 55 or 60, min = 51, zone = VALLEY, rep = o[6],
      donation = true, repeatable = true, battle = true, start = person, finish = person,
      items = item and { { item, o[8] } } or nil, task = o.task,
      after = i == #list and { list.first } or nil } -- the scraps: their first quest opens them
    if item then faction.items[item] = o[9] end
  end
  return faction
end

-- The mount: two lessons any trainer gives, the one of the animal, then the
-- animal. `o`: animal, faction, races, spell, icon, trainer, seller, slow, fast.
-- Copper. No file of the client holds the price of a lesson: `unsure` says so.
function Capital.Mount(o)
  return {
    animal = o.animal, icon = o.icon, standing = 42000, natives = o.races, level = { SLOW = 40, FAST = 60 },
    costs = {
      { key = "APPRENTICE", spell = 33388, price = 1000000, discount = "HOME",
        icon = "Interface\\Icons\\Spell_Nature_Swiftness" },
      { key = "JOURNEYMAN", spell = 33391, price = 10000000, discount = "HOME", kind = "FAST",
        icon = "Interface\\Icons\\Ability_Mount_Charger" },
      { key = "RIDING_" .. o.animal, spell = o.spell, price = 1000000, unsure = true, discount = o.faction, foreign = true,
        place = o.trainer, icon = o.icon },
      { key = o.animal, item = o.slow, price = 200000, discount = o.faction, kind = "SLOW", place = o.seller },
      { key = o.animal, item = o.fast, price = 2000000, discount = o.faction, kind = "FAST", place = o.seller },
    },
  }
end
