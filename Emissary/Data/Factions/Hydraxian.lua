-- The Hydraxian Waterlords. Fields and sources: docs/DATA.md.
-- Their quests need the Molten Core, which Forever does not have. What is left:
-- the elementals of Silithus, which pay until Honored.
-- Places and points of the creatures: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0.
Emissary.Factions.Add({
  id = 749, key = "HYDRAXIAN", theme = "DEPTHS", shelf = "WORLD", icon = "Interface\\Icons\\Spell_Frost_SummonWaterElemental",
  items = {},
  hunt = { points = 5, cap = 9000, prey = "ELEMENTAL", camps = { { map = 1451, x = 24.4, y = 17.1, level = 55, top = 58 } } },
  quests = {},
})
