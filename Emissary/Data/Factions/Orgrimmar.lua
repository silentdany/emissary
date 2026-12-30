-- Orgrimmar. Fields and sources: docs/DATA.md. Its other quests: OrgrimmarQuests.lua.
local Capital = Emissary.Capital

local items = {}
for id, name in pairs(Capital.CLOTH) do items[id] = name end

Emissary.Factions.Add(Capital.Battle({
  id = 76, key = "ORGRIMMAR", side = "Horde", group = "HORDE", theme = "ORC",
  items = items,
  donations = { once = { 7826, 7827, 7831, 7824 }, again = { 7832 } },
  mount = Capital.Mount({
    animal = "WOLF", faction = 76, races = { 2 }, spell = 825, icon = "Interface\\Icons\\Ability_Mount_BlackDireWolf",
    trainer = { name = "Kildar", map = 1454, x = 69.2, y = 13.4 },
    seller = { name = "Ogunaro Wolfrunner", map = 1454, x = 69.3, y = 12.6 }, slow = 5665, fast = 18796,
  }),
  quests = Capital.Donations({ name = "Rashona Straglash", map = 1454, x = 63.6, y = 51.2 }, { 7826, 7827, 7831, 7824, 7832 }),
}))
