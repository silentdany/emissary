-- Darkspear Trolls. Fields and sources: docs/DATA.md. Its other quests: DarkspearQuests.lua.
local Capital = Emissary.Capital

local items = {}
for id, name in pairs(Capital.CLOTH) do items[id] = name end

Emissary.Factions.Add({
  id = 530, key = "DARKSPEAR", side = "Horde", group = "HORDE", theme = "TROLL",
  items = items,
  donations = { once = { 7833, 7834, 7835, 7836 }, again = { 7837 } },
  mount = Capital.Mount({
    animal = "RAPTOR", faction = 530, races = { 8 }, spell = 10861, icon = "Interface\\Icons\\Ability_Mount_Raptor",
    trainer = { name = "Xar'Ti", map = 1411, x = 55.2, y = 75.5 },
    seller = { name = "Zjolnir", map = 1411, x = 55.2, y = 75.6 }, slow = 8588, fast = 18788,
  }),
  quests = Capital.Donations({ name = "Vehena", map = 1454, x = 37.7, y = 87.9 }, { 7833, 7834, 7835, 7836, 7837 }),
})
