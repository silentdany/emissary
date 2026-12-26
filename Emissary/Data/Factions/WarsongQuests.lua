-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(889, {
  [20558] = "Warsong Gulch Mark of Honor",
  [20559] = "Arathi Basin Mark of Honor",
  [20560] = "Alterac Valley Mark of Honor",
}, {
  [7866] = { name = "Outrider Basic Care Package", level = 34, min = 25, max = 34, zone = 1413, rep = 10, side = "Horde", start = { name = "Kelm Hargunth", map = 1413, x = 46.6, y = 8.4 }, finish = { name = "Kelm Hargunth", map = 1413, x = 46.6, y = 8.4 }, excludes = { 7867, 7868 }, standing = { 889, 3000 } },
  [7867] = { name = "Outrider Standard Care Package", level = 44, min = 35, max = 44, zone = 1413, rep = 10, side = "Horde", start = { name = "Kelm Hargunth", map = 1413, x = 46.6, y = 8.4 }, finish = { name = "Kelm Hargunth", map = 1413, x = 46.6, y = 8.4 }, excludes = { 7866, 7868 }, standing = { 889, 3000 } },
  [7868] = { name = "Outrider Advanced Care Package", level = 60, min = 45, zone = 1413, rep = 10, side = "Horde", start = { name = "Kelm Hargunth", map = 1413, x = 46.6, y = 8.4 }, finish = { name = "Kelm Hargunth", map = 1413, x = 46.6, y = 8.4 }, excludes = { 7866, 7867 }, standing = { 889, 3000 } },
  [8367] = { name = "For Great Honor", level = 60, min = 51, zone = 1454, rep = 150, side = "Horde", start = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.6, y = 30.4 }, items = { { 20558, 3 }, { 20559, 3 }, { 20560, 3 } } },
  [8368] = { name = "Battle of Warsong Gulch", level = 19, min = 10, max = 19, zone = 1458, rep = 100, side = "Horde", start = { name = "Horde Warbringer", map = 1458, x = 58.2, y = 97.6 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.5 }, items = { { 20558, 3 } } },
  [8426] = { name = "Battle of Warsong Gulch", level = 29, min = 20, max = 29, zone = 1456, rep = 100, side = "Horde", start = { name = "Horde Warbringer", map = 1456, x = 57.9, y = 76.8 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.6, y = 30.6 }, items = { { 20558, 3 } } },
  [8427] = { name = "Battle of Warsong Gulch", level = 39, min = 30, max = 39, zone = 1416, rep = 100, side = "Horde", start = { name = "Horde Warbringer", map = 1416, x = 63, y = 59.8 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, items = { { 20558, 3 } } },
  [8428] = { name = "Battle of Warsong Gulch", level = 49, min = 40, max = 49, zone = 1413, rep = 100, side = "Horde", start = { name = "Horde Warbringer", map = 1413, x = 64.8, y = 35.1 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, items = { { 20558, 3 } } },
  [8429] = { name = "Battle of Warsong Gulch", level = 59, min = 50, max = 59, zone = 1454, rep = 100, side = "Horde", start = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, items = { { 20558, 3 } } },
  [8430] = { name = "Battle of Warsong Gulch", level = 60, min = 60, zone = 1454, rep = 100, side = "Horde", start = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, items = { { 20558, 3 } } },
})
