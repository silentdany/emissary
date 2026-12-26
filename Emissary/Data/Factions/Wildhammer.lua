-- The Wildhammer Clan, the dwarves of Aerie Peak. Fields and sources: docs/DATA.md. Their other quests: WildhammerQuests.lua.
-- For the Alliance alone. Each forest troll killed pays, to the end.
-- Places and points of the creatures: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0.
local HINTERLANDS, NECKLACE = 1425, 9259

local fraggar = { name = "Fraggar Thundermantle", map = HINTERLANDS, x = 14.8, y = 44.5 }

Emissary.Factions.Add({
  id = 471, key = "WILDHAMMER", side = "Alliance", theme = "EASTERN", shelf = "WORLD", icon = "Interface\\Icons\\Ability_Mount_Gryphon_01",
  items = { [NECKLACE] = "Troll Tribal Necklace" },
  donations = { once = {}, again = { 2881 }, icon = "Interface\\Icons\\INV_Jewelry_Necklace_08" },
  hunt = {
    points = 10, cap = 42000, prey = "FOREST_TROLL",
    camps = { -- from the weakest to the strongest
      { map = 1417, x = 67.6, y = 77.7, level = 32, top = 36 },
      { map = HINTERLANDS, x = 27.6, y = 58.0, level = 40, top = 43 },
      { map = HINTERLANDS, x = 46.5, y = 66.1, level = 44, top = 47 },
      { map = HINTERLANDS, x = 69.3, y = 46.8, level = 46, top = 47 },
    },
  },
  quests = {
    [2881] = { name = "Troll Necklace Bounty", level = 45, min = 40, zone = HINTERLANDS, rep = 25, side = "Alliance", donation = true,
      repeatable = true, items = { { NECKLACE, 5 } }, start = fraggar, finish = fraggar, after = { 2880 } },
  },
})
