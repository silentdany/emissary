-- The Magram centaurs of Desolace. Fields and sources: docs/DATA.md. Their quests: MagramQuests.lua.
-- At war with the Gelkis: each Gelkis killed pays 20 points here, until Honored,
-- and costs 100 points there. We cannot please both.
-- Places and points of the creatures: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0.
Emissary.Factions.Add({
  id = 93, key = "MAGRAM", theme = "KALIMDOR", shelf = "WORLD", icon = "Interface\\Icons\\INV_Misc_Head_Centaur_01",
  items = { [254432] = "Carved Centaur Totem" },
  hunt = { points = 20, cap = 9000, prey = "GELKIS", camps = { { map = 1443, x = 37.7, y = 88.6, level = 32, top = 36 } } },
  quests = {},
})
