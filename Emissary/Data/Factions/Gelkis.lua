-- The Gelkis centaurs of Desolace. Fields and sources: docs/DATA.md. Their quests: GelkisQuests.lua.
-- At war with the Magram: each Magram killed pays 20 points here, until Honored,
-- and costs 100 points there. We cannot please both.
-- Places and points of the creatures: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0.
Emissary.Factions.Add({
  id = 92, key = "GELKIS", theme = "KALIMDOR", shelf = "WORLD", icon = "Interface\\Icons\\INV_Misc_Head_Centaur_01",
  items = { [254432] = "Carved Centaur Totem" },
  hunt = { points = 20, cap = 9000, prey = "MAGRAM", camps = { { map = 1443, x = 69.6, y = 75.0, level = 32, top = 36 } } },
  quests = {},
})
