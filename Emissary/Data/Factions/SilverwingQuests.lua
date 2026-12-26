-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(890, {
  [20558] = "Warsong Gulch Mark of Honor",
  [20559] = "Arathi Basin Mark of Honor",
  [20560] = "Alterac Valley Mark of Honor",
}, {
  [7863] = { name = "Sentinel Basic Care Package", level = 34, min = 25, max = 34, zone = 1440, rep = 10, side = "Alliance", start = { name = "Illiyana Moonblaze", map = 1440, x = 61.5, y = 83.9 }, finish = { name = "Illiyana Moonblaze", map = 1440, x = 61.5, y = 83.9 }, excludes = { 7864, 7865 }, standing = { 890, 3000 } },
  [7864] = { name = "Sentinel Standard Care Package", level = 44, min = 35, max = 44, zone = 1440, rep = 10, side = "Alliance", start = { name = "Illiyana Moonblaze", map = 1440, x = 61.5, y = 83.9 }, finish = { name = "Illiyana Moonblaze", map = 1440, x = 61.5, y = 83.9 }, excludes = { 7863, 7865 }, standing = { 890, 3000 } },
  [7865] = { name = "Sentinel Advanced Care Package", level = 60, min = 45, zone = 1440, rep = 10, side = "Alliance", start = { name = "Illiyana Moonblaze", map = 1440, x = 61.5, y = 83.9 }, finish = { name = "Illiyana Moonblaze", map = 1440, x = 61.5, y = 83.9 }, excludes = { 7863, 7864 }, standing = { 890, 3000 } },
  [8371] = { name = "Concerted Efforts", level = 60, min = 51, zone = 1453, rep = 150, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, items = { { 20560, 3 }, { 20559, 3 }, { 20558, 3 } } },
  [8372] = { name = "Fight for Warsong Gulch", level = 19, min = 10, max = 19, zone = 1455, rep = 100, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1455, x = 69.7, y = 90.1 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.4 }, items = { { 20558, 3 } } },
  [8399] = { name = "Fight for Warsong Gulch", level = 29, min = 20, max = 29, zone = 1453, rep = 100, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.3 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.3 }, items = { { 20558, 3 } } },
  [8400] = { name = "Fight for Warsong Gulch", level = 39, min = 30, max = 39, zone = 1417, rep = 100, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1417, x = 45.7, y = 45.8 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, items = { { 20558, 3 } } },
  [8401] = { name = "Fight for Warsong Gulch", level = 49, min = 40, max = 49, zone = 1455, rep = 150, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1455, x = 69.8, y = 90.2 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, items = { { 20558, 3 } } },
  [8402] = { name = "Fight for Warsong Gulch", level = 59, min = 50, max = 59, zone = 1455, rep = 150, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1455, x = 69.7, y = 89.8 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, items = { { 20558, 3 } } },
  [8403] = { name = "Fight for Warsong Gulch", level = 60, min = 60, zone = 1453, rep = 100, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81, y = 38.2 }, items = { { 20558, 3 } } },
})
