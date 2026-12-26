-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(576, {
  [14047] = "Runecloth",
  [14342] = "Mooncloth",
  [20741] = "Deadwood Ritual Totem",
  [20742] = "Winterfall Ritual Totem",
}, {
  [6031] = { name = "Runecloth", level = 55, min = 50, zone = 1448, rep = 100, start = { name = "Meilosh", map = 1448, x = 65.7, y = 2.8 }, finish = { name = "Meilosh", map = 1448, x = 65.7, y = 2.8 }, standing = { 576, 3000 }, items = { { 14047, 30 } } },
  [6032] = { name = "Sacred Cloth", level = 55, min = 50, zone = 1448, rep = 100, start = { name = "Meilosh", map = 1448, x = 65.7, y = 2.8 }, finish = { name = "Meilosh", map = 1448, x = 65.7, y = 2.8 }, standing = { 576, 3000 }, skill = { 197, 290 }, items = { { 14342, 2 } } },
  [8460] = { name = "Timbermaw Ally", level = 48, min = 45, zone = 1448, rep = 150, start = { name = "Grazle", map = 1448, x = 51, y = 85 }, finish = { name = "Grazle", map = 1448, x = 51, y = 85 } },
  [8461] = { name = "Deadwood of the North", level = 55, min = 45, zone = 1448, rep = 150, start = { name = "Nafien", map = 1448, x = 64.8, y = 8.2 }, finish = { name = "Nafien", map = 1448, x = 64.8, y = 8.2 } },
  [8462] = { name = "Speak to Nafien", level = 55, min = 45, zone = 1448, rep = 25, start = { name = "Grazle", map = 1448, x = 51, y = 85 }, finish = { name = "Nafien", map = 1448, x = 64.8, y = 8.2 }, after = { 8460 } },
  [8464] = { name = "Winterfall Activity", level = 58, min = 45, zone = 1452, rep = 150, start = { name = "Salfa", map = 1452, x = 27.8, y = 34.5 }, finish = { name = "Salfa", map = 1452, x = 27.8, y = 34.5 } },
  [8465] = { name = "Speak to Salfa", level = 55, min = 45, zone = 1448, rep = 25, start = { name = "Nafien", map = 1448, x = 64.8, y = 8.2 }, finish = { name = "Salfa", map = 1452, x = 27.8, y = 34.5 }, after = { 8461 } },
  [8470] = { name = "Deadwood Ritual Totem", level = 55, min = 45, zone = 1448, rep = 150, start = { name = "Deadwood Ritual Totem" }, finish = { name = "Kernda", map = 1448, x = 65.4, y = 2.8 }, standing = { 576, 0 }, items = { { 20741, 1 } } },
  [8471] = { name = "Winterfall Ritual Totem", level = 56, min = 50, zone = 1448, rep = 150, start = { name = "Winterfall Ritual Totem" }, finish = { name = "Kernda", map = 1448, x = 65.5, y = 3.1 }, standing = { 576, 0 }, items = { { 20742, 1 } } },
})
