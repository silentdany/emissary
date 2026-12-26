-- Ravenholdt. Fields and sources: docs/DATA.md. Its other quests: RavenholdtQuests.lua.
-- A guild of rogues: nobody else is given a quest. The junkboxes we pick from the
-- pockets of the strongest pay to the end.
local BOX = 16885

local fahrad = { name = "Fahrad", map = 1416, x = 84.5, y = 80.3 }

Emissary.Factions.Add({
  id = 349, key = "RAVENHOLDT", theme = "MANOR", shelf = "WORLD", icon = "Interface\\Icons\\Ability_Stealth",
  items = { [BOX] = "Heavy Junkbox" },
  donations = { once = {}, again = { 8249 }, icon = "Interface\\Icons\\INV_Box_03" },
  quests = {
    [8249] = { name = "Junkboxes Needed", level = 60, min = 50, zone = 1416, rep = 50, classes = { "ROGUE" }, donation = true,
      repeatable = true, items = { { BOX, 5 } }, start = fahrad, finish = fahrad },
  },
})
