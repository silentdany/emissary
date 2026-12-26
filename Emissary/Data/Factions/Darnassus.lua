-- Darnassus. Fields and sources: docs/DATA.md. Its other quests: DarnassusQuests.lua.
local Capital = Emissary.Capital
local DARNASSUS = 1457

local quests = Capital.Donations({ name = "Raedon Duskstriker", map = DARNASSUS, x = 63.2, y = 22.4 }, { 7792, 7798, 7799, 7800, 7801 })
quests[3803] = { name = "Morrowgrain to Darnassus", level = 55, min = 47, zone = DARNASSUS, rep = 50, donation = true, repeatable = true,
  items = { { 11040, 10 } }, after = { 3785 } }

local items = { [11040] = "Morrowgrain" }
for id, name in pairs(Capital.CLOTH) do items[id] = name end

Emissary.Factions.Add({
  id = 69, key = "DARNASSUS", side = "Alliance", group = "ALLIANCE", theme = "NIGHT_ELF",
  items = items,
  donations = { once = { 7792, 7798, 7799, 7800 }, again = { 7801, 3803 } },
  mount = Capital.Mount({
    animal = "SABER", faction = 69, races = { 4 }, spell = 828, icon = "Interface\\Icons\\Ability_Mount_WhiteTiger",
    trainer = { name = "Jartsam", map = DARNASSUS, x = 38.6, y = 16.0 },
    seller = { name = "Lelanai", map = DARNASSUS, x = 38.6, y = 15.6 }, slow = 8629, fast = 18766,
  }),
  quests = quests,
})
