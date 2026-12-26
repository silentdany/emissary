-- The Bloodsail Buccaneers. Fields and sources: docs/DATA.md. Their quest: BloodsailQuests.lua.
-- The pirates who want Booty Bay. We start Hated. They pay for each of its
-- bruisers, until Revered, and the whole Cartel makes us pay for it.
-- Places and points of the creatures: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0.
Emissary.Factions.Add({
  id = 87, key = "BLOODSAIL", theme = "SEA", shelf = "WORLD", icon = "Interface\\Icons\\INV_Misc_Bandana_01",
  items = {},
  hunt = { points = 25, cap = 21000, prey = "BRUISER", camps = { { map = 1434, x = 27.7, y = 76.0, level = 57, top = 57 } } },
  quests = {},
})
