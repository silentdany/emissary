-- The Windshapers. Fields and sources: docs/DATA.md.
-- The Skyborne of the Horde, on Zephras Isle.
-- It takes the same cloth as the capitals, for the same points. Its other quests: WindshapersQuests.lua.
local Capital = Emissary.Capital

local items = {}
for id, name in pairs(Capital.CLOTH) do items[id] = name end

Emissary.Factions.Add({
  id = 2778, key = "WINDSHAPERS", side = "Horde", theme = "ZEPHRAS", shelf = "NEW", icon = "Interface\\Icons\\Spell_Nature_Cyclone",
  items = items,
  donations = { once = { 99196, 99197, 99198, 99199 }, again = { 99200 } },
  quests = Capital.Donations({ name = "Oura Stormspinner", map = 1412, x = 34.2, y = 22.4 }, { 99196, 99197, 99198, 99199, 99200 }),
})
