-- Barkskin Burrow. Fields and sources: docs/DATA.md. Its other quests: BarkskinQuests.lua.
-- Furbolgs of Mount Hyjal. We start Hostile. The beads of the Deadwood, next door, pay to the end.
local BEADS = 263439

local brerufa = { name = "Brerufa", map = 2482, x = 20.6, y = 71.6 }

Emissary.Factions.Add({
  id = 2747, key = "BARKSKIN", theme = "HYJAL", shelf = "NEW", icon = "Interface\\Icons\\INV_10_Misc_WinterpeltFurbolg_Totem",
  items = { [BEADS] = "Deadwood Tribal Beads" },
  donations = { once = {}, again = { 93925 }, bound = true, icon = "Interface\\Icons\\INV_Jewelcrafting_DragonsEye02" },
  quests = {
    [93925] = { name = "Beads for Brerufa", level = 57, min = 54, zone = brerufa.map, rep = 150, donation = true, repeatable = true,
      items = { { BEADS, 8 } }, start = brerufa, finish = brerufa, after = { 93952 } },
  },
})
