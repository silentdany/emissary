-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: the tier of Classic, at the rate of table QuestFactionReward of the client. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(2827, {
  [8170] = "Rugged Leather",
  [12241] = "Collected Dragon Egg",
  [12283] = "Broodling Essence",
  [12284] = "Draco-Incarcinatrix 900",
  [12286] = "Eggscilloscope Prototype",
  [12287] = "Collectronic Module",
  [12438] = "Tinkee's Letter",
  [12444] = "Uncracked Chillwind Horn",
  [12445] = "Felnok's Package",
  [14048] = "Bolt of Runecloth",
  [14341] = "Rune Thread",
  [18240] = "Ogre Tannin",
  [18956] = "Miniaturization Residue",
  [18958] = "Water Elemental Core",
}, {
  [4726] = { name = "Broodling Essence", level = 52, min = 50, zone = 1428, rep = 100, noSpill = true, start = { name = "Tinkee Steamboil", map = 1428, x = 65.3, y = 24 }, finish = { name = "Tinkee Steamboil", map = 1428, x = 65.3, y = 24.1 }, items = { { 12283, 8 }, { 12284, 1 } } },
  [4734] = { name = "Egg Freezing", level = 60, min = 57, zone = 1428, rep = 0, kind = "RAID", start = { name = "Tinkee Steamboil", map = 1428, x = 65.3, y = 24 }, finish = { name = "Tinkee Steamboil", map = 1428, x = 65.3, y = 24.1 }, after = { 4810 }, items = { { 12286, 1 } } },
  [4735] = { name = "Egg Collection", level = 60, min = 57, zone = 1428, rep = 150, noSpill = true, kind = "RAID", start = { name = "Tinkee Steamboil", map = 1428, x = 65.3, y = 24.1 }, finish = { name = "Tinkee Steamboil", map = 1428, x = 65.3, y = 24.1 }, after = { 4734 }, items = { { 12241, 8 }, { 12287, 1 } } },
  [4808] = { name = "Felnok Steelspring", level = 54, min = 50, zone = 1428, rep = 0, start = { name = "Tinkee Steamboil", map = 1428, x = 65.3, y = 24.1 }, finish = { name = "Felnok Steelspring", map = 1452, x = 61.6, y = 38.6 }, after = { 4726 }, items = { { 12438, 1 } } },
  [4809] = { name = "Chillwind Horns", level = 54, min = 50, zone = 1452, rep = 0, start = { name = "Felnok Steelspring", map = 1452, x = 61.6, y = 38.6 }, finish = { name = "Felnok Steelspring", map = 1452, x = 61.6, y = 38.6 }, after = { 4808 }, items = { { 12444, 8 } } },
  [4810] = { name = "Return to Tinkee", level = 54, min = 50, zone = 1452, rep = 0, start = { name = "Felnok Steelspring", map = 1452, x = 61.6, y = 38.6 }, finish = { name = "Tinkee Steamboil", map = 1428, x = 65.3, y = 24.1 }, after = { 4809 }, items = { { 12445, 1 } } },
  [5518] = { name = "The Gordok Ogre Suit", level = 60, min = 56, rep = 100, noSpill = true, kind = "DUNGEON", start = { name = "Knot Thimblejack" }, finish = { name = "Knot Thimblejack" }, items = { { 14048, 4 }, { 8170, 8 }, { 14341, 2 }, { 18240, 1 } } },
  [7003] = { name = "Zapped Giants", level = 48, min = 45, zone = 1444, rep = 150, noSpill = true, start = { name = "Zorbin Fandazzle", map = 1444, x = 44.8, y = 43.4 }, finish = { name = "Zorbin Fandazzle", map = 1444, x = 44.8, y = 43.4 }, items = { { 18956, 15 } } },
  [7721] = { name = "Fuel for the Zapping", level = 48, min = 45, zone = 1444, rep = 150, noSpill = true, start = { name = "Zorbin Fandazzle", map = 1444, x = 44.8, y = 43.4 }, finish = { name = "Zorbin Fandazzle", map = 1444, x = 44.8, y = 43.4 }, items = { { 18958, 10 } } },
})
