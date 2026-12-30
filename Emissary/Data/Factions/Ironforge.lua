-- Ironforge. Fields and sources: docs/DATA.md. Its other quests: IronforgeQuests.lua.
local Capital = Emissary.Capital

local items = {}
for id, name in pairs(Capital.CLOTH) do items[id] = name end

Emissary.Factions.Add(Capital.Battle({
  id = 47, key = "IRONFORGE", side = "Alliance", group = "ALLIANCE", theme = "DWARF",
  items = items,
  donations = { once = { 7802, 7803, 7804, 7805 }, again = { 7806 } },
  mount = Capital.Mount({
    animal = "RAM", faction = 47, races = { 3 }, spell = 826, icon = "Interface\\Icons\\Ability_Mount_MountainRam",
    trainer = { name = "Ultham Ironhorn", map = 1426, x = 63.9, y = 50.2 },
    seller = { name = "Veron Amberstill", map = 1426, x = 63.5, y = 50.6 }, slow = 5872, fast = 18786,
  }),
  quests = Capital.Donations({ name = "Mistina Steelshield", map = 1455, x = 43.2, y = 31.6 }, { 7802, 7803, 7804, 7805, 7806 }),
}))
