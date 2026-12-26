-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(510, {
  [20558] = "Warsong Gulch Mark of Honor",
  [20559] = "Arathi Basin Mark of Honor",
  [20560] = "Alterac Valley Mark of Honor",
}, {
  [8121] = { name = "Take Four Bases", level = 60, min = 50, zone = 1417, rep = 200, side = "Horde", start = { name = "Deathmaster Dwire", map = 1417, x = 73.3, y = 29.8 }, finish = { name = "Deathmaster Dwire", map = 1417, x = 73.3, y = 29.8 }, standing = { 510, 3000 } },
  [8122] = { name = "Take Five Bases", level = 60, min = 50, zone = 1417, rep = 200, side = "Horde", start = { name = "Deathmaster Dwire", map = 1417, x = 73.3, y = 29.8 }, finish = { name = "Deathmaster Dwire", map = 1417, x = 73.3, y = 29.8 }, standing = { 510, 42000 } },
  [8263] = { name = "Defiler's Basic Care Package", level = 34, min = 25, max = 34, zone = 1417, rep = 10, side = "Horde", start = { name = "Rutherford Twing", map = 1417, x = 73.4, y = 29.7 }, finish = { name = "Rutherford Twing", map = 1417, x = 73.4, y = 29.7 }, excludes = { 8264, 8265 }, standing = { 510, 3000 } },
  [8264] = { name = "Defiler's Standard Care Package", level = 44, min = 35, max = 44, zone = 1417, rep = 10, side = "Horde", start = { name = "Rutherford Twing", map = 1417, x = 73.4, y = 29.7 }, finish = { name = "Rutherford Twing", map = 1417, x = 73.4, y = 29.7 }, excludes = { 8263, 8265 }, standing = { 510, 3000 } },
  [8265] = { name = "Defiler's Advanced Care Package", level = 60, min = 45, zone = 1417, rep = 10, side = "Horde", start = { name = "Rutherford Twing", map = 1417, x = 73.4, y = 29.7 }, finish = { name = "Rutherford Twing", map = 1417, x = 73.4, y = 29.7 }, excludes = { 8263, 8264 }, standing = { 510, 3000 } },
  [8367] = { name = "For Great Honor", level = 60, min = 51, zone = 1454, rep = 150, side = "Horde", start = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.6, y = 30.4 }, items = { { 20558, 3 }, { 20559, 3 }, { 20560, 3 } } },
  [8370] = { name = "Conquering Arathi Basin", level = 29, min = 20, max = 29, zone = 1456, rep = 100, side = "Horde", start = { name = "Horde Warbringer", map = 1456, x = 57.9, y = 76.8 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, items = { { 20559, 3 } } },
  [8436] = { name = "Conquering Arathi Basin", level = 39, min = 30, max = 39, zone = 1417, rep = 100, side = "Horde", start = { name = "Horde Warbringer", map = 1417, x = 73.6, y = 29.2 }, finish = { name = "Horde Warbringer", map = 1417, x = 73.5, y = 29.2 }, items = { { 20559, 3 } } },
  [8437] = { name = "Conquering Arathi Basin", level = 49, min = 40, max = 49, zone = 1458, rep = 100, side = "Horde", start = { name = "Horde Warbringer", map = 1458, x = 58.2, y = 97.2 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, items = { { 20559, 3 } } },
  [8438] = { name = "Conquering Arathi Basin", level = 59, min = 50, max = 59, zone = 1454, rep = 150, side = "Horde", start = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, items = { { 20559, 3 } } },
  [8439] = { name = "Conquering Arathi Basin", level = 60, min = 60, zone = 1454, rep = 100, side = "Horde", start = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.5 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.6, y = 30.6 }, items = { { 20559, 3 } } },
})
