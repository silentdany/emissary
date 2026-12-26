-- Gnomeregan Exiles. Fields and sources: docs/DATA.md. Its other quests: GnomereganQuests.lua.
local Capital = Emissary.Capital

local items = {}
for id, name in pairs(Capital.CLOTH) do items[id] = name end

Emissary.Factions.Add({
  id = 54, key = "GNOMEREGAN", side = "Alliance", group = "ALLIANCE", theme = "GNOME",
  items = items,
  donations = { once = { 7807, 7808, 7809, 7811 }, again = { 7812 } },
  mount = Capital.Mount({
    animal = "STRIDER", faction = 54, races = { 7 }, spell = 10907, icon = "Interface\\Icons\\Ability_Mount_MechaStrider",
    trainer = { name = "Binjy Featherwhistle", map = 1426, x = 49.2, y = 48.1 },
    seller = { name = "Milli Featherwhistle", map = 1426, x = 49.2, y = 48.0 }, slow = 8595, fast = 18772,
  }),
  quests = Capital.Donations({ name = "Bubulo Acerbus", map = 1455, x = 74.1, y = 48.2 }, { 7807, 7808, 7809, 7811, 7812 }),
})
