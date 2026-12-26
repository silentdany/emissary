-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(509, {
  [20558] = "Warsong Gulch Mark of Honor",
  [20559] = "Arathi Basin Mark of Honor",
  [20560] = "Alterac Valley Mark of Honor",
}, {
  [8114] = { name = "Control Four Bases", level = 60, min = 50, zone = 1417, rep = 200, side = "Alliance", start = { name = "Field Marshal Oslight", map = 1417, x = 45.9, y = 45.6 }, finish = { name = "Field Marshal Oslight", map = 1417, x = 45.9, y = 45.6 }, standing = { 509, 3000 } },
  [8115] = { name = "Control Five Bases", level = 60, min = 50, zone = 1417, rep = 200, side = "Alliance", start = { name = "Field Marshal Oslight", map = 1417, x = 45.9, y = 45.6 }, finish = { name = "Field Marshal Oslight", map = 1417, x = 45.9, y = 45.6 }, standing = { 509, 42000 } },
  [8260] = { name = "Arathor Basic Care Package", level = 34, min = 25, max = 34, zone = 1417, rep = 10, side = "Alliance", start = { name = "Samuel Hawke", map = 1417, x = 46, y = 45.2 }, finish = { name = "Samuel Hawke", map = 1417, x = 46, y = 45.2 }, excludes = { 8261, 8262 }, standing = { 509, 3000 } },
  [8261] = { name = "Arathor Standard Care Package", level = 44, min = 35, max = 44, zone = 1417, rep = 10, side = "Alliance", start = { name = "Samuel Hawke", map = 1417, x = 46, y = 45.2 }, finish = { name = "Samuel Hawke", map = 1417, x = 46, y = 45.2 }, excludes = { 8260, 8262 }, standing = { 509, 3000 } },
  [8262] = { name = "Arathor Advanced Care Package", level = 60, min = 45, zone = 1417, rep = 10, side = "Alliance", start = { name = "Samuel Hawke", map = 1417, x = 46, y = 45.2 }, finish = { name = "Samuel Hawke", map = 1417, x = 46, y = 45.2 }, excludes = { 8260, 8261 }, standing = { 509, 3000 } },
  [8371] = { name = "Concerted Efforts", level = 60, min = 51, zone = 1453, rep = 150, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, items = { { 20560, 3 }, { 20559, 3 }, { 20558, 3 } } },
  [8374] = { name = "Claiming Arathi Basin", level = 29, min = 20, max = 29, zone = 1453, rep = 100, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.3 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.3 }, items = { { 20559, 3 } } },
  [8393] = { name = "Claiming Arathi Basin", level = 39, min = 30, max = 39, zone = 1417, rep = 150, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1417, x = 45.7, y = 45.8 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, items = { { 20559, 3 } } },
  [8394] = { name = "Claiming Arathi Basin", level = 49, min = 40, max = 49, zone = 1455, rep = 150, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1455, x = 69.8, y = 90.2 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, items = { { 20559, 3 } } },
  [8395] = { name = "Claiming Arathi Basin", level = 59, min = 50, max = 59, zone = 1455, rep = 150, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1455, x = 69.8, y = 89.4 }, finish = { name = "Alliance Brigadier General", map = 1455, x = 69.9, y = 90.4 }, items = { { 20559, 3 } } },
  [8396] = { name = "Claiming Arathi Basin", level = 60, min = 60, zone = 1453, rep = 100, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, items = { { 20559, 3 } } },
})
