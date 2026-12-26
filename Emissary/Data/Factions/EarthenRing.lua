-- The Earthen Ring. Fields and sources: docs/DATA.md. Its other quests: EarthenRingQuests.lua.
-- Shamans and druids of the Horde. The motes are taken until Honored, and the game
-- stops this reputation at 12,500 points.
local MOTE = 274964

local nuara = { name = "Nuara Tremorhoof", map = 1412, x = 33.5, y = 22.6 }

Emissary.Factions.Add({
  id = 2787, key = "EARTHEN_RING", side = "Horde", theme = "KALIMDOR", shelf = "NEW",
  icon = "Interface\\Icons\\Spell_Nature_EarthElemental_Totem", cap = 12500,
  items = { [MOTE] = "Mote of Unstable Magic" },
  donations = { once = {}, again = { 98476 }, bound = true, icon = "Interface\\Icons\\INV_Elemental_Primal_Mana" },
  quests = {
    [98476] = { name = "More Unstable Magic", level = 58, min = 48, zone = nuara.map, rep = 150, donation = true, repeatable = true,
      items = { { MOTE, 5 } }, start = nuara, finish = nuara, after = { 98477 }, below = 9000 },
  },
})
