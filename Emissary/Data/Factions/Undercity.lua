-- Undercity. Fields and sources: docs/DATA.md. Its other quests: UndercityQuests.lua.
local Capital = Emissary.Capital

local items = {}
for id, name in pairs(Capital.CLOTH) do items[id] = name end

Emissary.Factions.Add({
  id = 68, key = "UNDERCITY", side = "Horde", group = "HORDE", theme = "FORSAKEN",
  items = items,
  donations = { once = { 7813, 7814, 7817, 7818 }, again = { 7819 } },
  mount = Capital.Mount({
    animal = "SKELETON", faction = 68, races = { 5 }, spell = 10906, icon = "Interface\\Icons\\Ability_Mount_Undeadhorse",
    trainer = { name = "Velma Warnam", map = 1420, x = 60.1, y = 52.5 },
    seller = { name = "Zachariah Post", map = 1420, x = 59.9, y = 52.6 }, slow = 13331, fast = 18791,
  }),
  quests = Capital.Donations({ name = "Ralston Farnsley", map = 1458, x = 71.7, y = 29.2 }, { 7813, 7814, 7817, 7818, 7819 }),
})
