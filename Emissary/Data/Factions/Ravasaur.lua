-- The Ravasaur Trainers. Fields and sources: docs/DATA.md.
-- The Horde's answer to the Wintersaber Trainers, in Un'Goro. Players speak of two more
-- quests, later on: no number of a quest yet, so we do not plan them.
local UNGORO = 1449

local morvek = { name = "Mor'vek" } -- nobody wrote down where they stand

Emissary.Factions.Add({
  id = 630, key = "RAVASAUR", side = "Horde", theme = "KALIMDOR", shelf = "NEW", icon = "Interface\\Icons\\Ability_Hunter_Pet_Raptor",
  items = { [264360] = "Dimetrodon Meat", [264361] = "Pterrordax Meat" },
  rounds = { 94399 },
  quests = {
    [94399] = { name = "Ravasaur Provisions", level = 60, min = 58, zone = UNGORO, rep = 50, repeatable = true,
      items = { { 264360, 5 }, { 264361, 5 } }, start = morvek, finish = morvek },
  },
})
