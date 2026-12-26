-- Stormwind. Fields and sources: docs/DATA.md. Its other quests: StormwindQuests.lua.
local Capital = Emissary.Capital

local items = {}
for id, name in pairs(Capital.CLOTH) do items[id] = name end

Emissary.Factions.Add({
  id = 72, key = "STORMWIND", side = "Alliance", group = "ALLIANCE", theme = "HUMAN",
  items = items,
  donations = { once = { 7791, 7793, 7794, 7795 }, again = { 7796 } },
  mount = Capital.Mount({
    animal = "HORSE", faction = 72, races = { 1 }, spell = 824, icon = "Interface\\Icons\\Ability_Mount_RidingHorse",
    trainer = { name = "Randal Hunter", map = 1429, x = 84.3, y = 65.0 },
    seller = { name = "Katie Hunter", map = 1429, x = 84.1, y = 65.4 }, slow = 5656, fast = 18777,
  }),
  quests = Capital.Donations({ name = "Clavicus Knavingham", map = 1453, x = 53.9, y = 81.7 }, { 7791, 7793, 7794, 7795, 7796 }),
})
