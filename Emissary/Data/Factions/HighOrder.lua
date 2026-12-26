-- The High Order. Fields and sources: docs/DATA.md.
-- The Skyborne of the Alliance, on Zephras Isle.
-- It takes the same cloth as the capitals, for the same points. Its other quests: HighOrderQuests.lua.
local Capital = Emissary.Capital

local items = {}
for id, name in pairs(Capital.CLOTH) do items[id] = name end

Emissary.Factions.Add({
  id = 2779, key = "HIGH_ORDER", side = "Alliance", theme = "ZEPHRAS", shelf = "NEW", icon = "Interface\\Icons\\Spell_Holy_MagicalSentry",
  items = items,
  donations = { once = { 99191, 99192, 99193, 99194 }, again = { 99195 } },
  quests = Capital.Donations({ name = "Belanaa Windveil", map = 1416, x = 11.7, y = 57.8 }, { 99191, 99192, 99193, 99194, 99195 }),
})
