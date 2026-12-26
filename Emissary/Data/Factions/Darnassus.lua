-- Darnassus. Fields: docs/DATA.md.
-- Prices and spells: files of the client 1.60.1 (71619). Donations and places:
-- Dany's notes (docs/DATA.md says where each number comes from).
-- The other quests are not in yet: this file holds the donations and the mount.
local DARNASSUS = 1457
local RAEDON = { name = "Raedon Duskstriker", map = DARNASSUS, x = 63.2, y = 22.4 }
local JARTSAM = { name = "Jartsam", map = DARNASSUS, x = 38.6, y = 16.0 }
local LELANAI = { name = "Lelanai", map = DARNASSUS, x = 38.6, y = 15.6 }

local function gift(name, min, rep, item, count, after)
  return { name = name, level = 60, min = min, zone = DARNASSUS, rep = rep, donation = true,
    items = { { item, count } }, start = RAEDON, finish = RAEDON, after = after }
end

local more = gift("Additional Runecloth", 50, 50, 14047, 20, { 7800 })
more.repeatable = true

Emissary.Factions.Add({
  id = 69, key = "DARNASSUS", side = "Alliance", group = "ALLIANCE", theme = "NIGHT_ELF",
  items = { [2592] = "Wool Cloth", [4306] = "Silk Cloth", [4338] = "Mageweave Cloth", [14047] = "Runecloth", [11040] = "Morrowgrain" },
  donations = { once = { 7792, 7798, 7799, 7800 }, again = { 7801, 3803 } },
  mount = {
    standing = 42000, natives = { 4 }, level = { SLOW = 40, FAST = 60 },
    costs = { -- copper
      { key = "APPRENTICE", spell = 33388, price = 1000000, discount = "HOME", icon = "Interface\\Icons\\Spell_Nature_Swiftness" },
      { key = "JOURNEYMAN", spell = 33391, price = 10000000, discount = "HOME", kind = "FAST",
        icon = "Interface\\Icons\\Ability_Mount_Charger" },
      { key = "TIGER_RIDING", spell = 828, price = 1000000, discount = 69, foreign = true, place = JARTSAM,
        icon = "Interface\\Icons\\Ability_Mount_WhiteTiger" },
      { key = "SABER", item = 8629, price = 200000, discount = 69, kind = "SLOW", place = LELANAI },
      { key = "SABER", item = 18766, price = 2000000, discount = 69, kind = "FAST", place = LELANAI },
    },
  },
  quests = {
    [7792] = gift("A Donation of Wool", 12, 150, 2592, 60),
    [7798] = gift("A Donation of Silk", 26, 150, 4306, 60),
    [7799] = gift("A Donation of Mageweave", 40, 150, 4338, 60),
    [7800] = gift("A Donation of Runecloth", 50, 150, 14047, 60, { 7792, 7798, 7799 }),
    [7801] = more,
    [3803] = { name = "Morrowgrain to Darnassus", level = 55, min = 47, zone = DARNASSUS, rep = 50, donation = true, repeatable = true,
      items = { { 11040, 10 } }, after = { 3785 } },
  },
})
