-- The Thorium Brotherhood. Fields and sources: docs/DATA.md. Its other quests: ThoriumBrotherhoodQuests.lua.
-- Open to both sides, no mount. Dark iron ore pays to the end. Lokhtos stands in
-- Blackrock Depths: the game has no map of the zone to show him on.
-- Quest 6642: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0.
local ID, ORE = 59, 11370

local lokhtos = { name = "Lokhtos Darkbargainer" }

Emissary.Factions.Add({
  id = ID, key = "THORIUM", theme = "FORGE", shelf = "WORLD", icon = "Interface\\Icons\\INV_Ingot_07",
  items = { [ORE] = "Dark Iron Ore" },
  donations = { once = {}, again = { 6642 }, icon = "Interface\\Icons\\INV_Ore_Mithril_01" },
  quests = {
    [6642] = { name = "Favor Amongst the Brotherhood, Dark Iron Ore", level = 60, min = 60, rep = 50, donation = true, repeatable = true,
      items = { { ORE, 10 } }, start = lokhtos, finish = lokhtos, standing = { ID, 1 } },
  },
})
