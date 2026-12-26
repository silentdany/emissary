-- Thunder Bluff. Fields and sources: docs/DATA.md. Its other quests: ThunderBluffQuests.lua.
local Capital = Emissary.Capital
local THUNDER_BLUFF = 1456

local quests = Capital.Donations({ name = "Rumstag Proudstrider", map = THUNDER_BLUFF, x = 43.0, y = 42.7 }, { 7820, 7821, 7822, 7823, 7825 })
local bashana = { name = "Bashana Runetotem", map = THUNDER_BLUFF, x = 70.9, y = 33.8 }
quests[3804] = { name = "Morrowgrain to Thunder Bluff", level = 55, min = 47, zone = THUNDER_BLUFF, rep = 50, donation = true,
  repeatable = true, items = { { 11040, 10 } }, start = bashana, finish = bashana, after = { 3786 } }

local items = { [11040] = "Morrowgrain" }
for id, name in pairs(Capital.CLOTH) do items[id] = name end

Emissary.Factions.Add({
  id = 81, key = "THUNDER_BLUFF", side = "Horde", group = "HORDE", theme = "TAUREN",
  items = items,
  donations = { once = { 7820, 7821, 7822, 7823 }, again = { 7825, 3804 } },
  mount = Capital.Mount({
    animal = "KODO", faction = 81, races = { 6 }, spell = 18995, icon = "Interface\\Icons\\Ability_Mount_Kodo_03",
    trainer = { name = "Kar Stormsinger", map = 1412, x = 46.8, y = 61.9 },
    seller = { name = "Harb Clawhoof", map = 1412, x = 46.7, y = 62.0 }, slow = 15277, fast = 18795,
  }),
  quests = quests,
})
