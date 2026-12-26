-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: players' guides (docs/DATA.md, "The clans of centaurs"). Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(92, {
  [5739] = "Barbaric Harness",
  [6069] = "Crudely Dried Meat",
  [6079] = "Crude Charm",
  [6190] = "Draenethyst Shard",
  [10008] = "White Bandit Mask",
  [11135] = "Greater Mystic Essence",
}, {
  [1368] = { name = "Gelkis Alliance", level = 33, min = 30, zone = 1443, rep = 250, side = "Horde", start = { name = "Gurda Wildmane", map = 1443, x = 56.3, y = 59.6 }, finish = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.2 } },
  [1370] = { name = "Stealing Supplies", level = 35, min = 30, zone = 1443, rep = 500, start = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.2 }, finish = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.2 }, any = { 1368, 1384 }, items = { { 6069, 6 } } },
  [1373] = { name = "Ongeku", level = 37, min = 30, zone = 1443, rep = 1000, start = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.2 }, finish = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.2 }, after = { 1370 }, items = { { 6190, 1 } } },
  [1382] = { name = "Strange Alliance", level = 35, min = 30, zone = 1443, rep = 250, side = "Alliance", start = { name = "Captain Pentigast", map = 1443, x = 66.7, y = 10.9 }, finish = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.2 } },
  [1384] = { name = "Raid on the Kolkar", level = 32, min = 30, zone = 1443, rep = 500, side = "Alliance", start = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.2 }, finish = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.2 }, after = { 1382 }, items = { { 6079, 10 } } },
  [92755] = { name = "Mysterious Mysticism", level = 35, min = 30, zone = 1443, rep = 1000, start = { name = "Halea", map = 1443, x = 35.5, y = 92.1 }, finish = { name = "Halea", map = 1443, x = 35.5, y = 92.1 }, after = { 1370 }, skill = { 333, 1 }, items = { { 11135, 3 } } },
  [92814] = { name = "I Need a Tailor", level = 35, min = 30, zone = 1443, rep = 1000, start = { name = "Molkar", map = 1443, x = 35.7, y = 92.2 }, finish = { name = "Molkar", map = 1443, x = 35.7, y = 92.2 }, after = { 1370 }, skill = { 197, 1 }, items = { { 10008, 1 } } },
  [92817] = { name = "Leather Technique", level = 35, min = 30, zone = 1443, rep = 1000, start = { name = "Talra", map = 1443, x = 34.5, y = 87 }, finish = { name = "Talra", map = 1443, x = 34.5, y = 87 }, after = { 1370 }, skill = { 165, 1 }, items = { { 5739, 1 } } },
  [93034] = { name = "Valley of Bones", level = 38, min = 35, zone = 1443, rep = 125, start = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.2 }, finish = { name = "Nerlokh", map = 2652, x = 20.9, y = 22.6 }, after = { 1373 }, standing = { 92, 9000 } },
  [93035] = { name = "Ravaging Ravagers", level = 38, min = 35, zone = 2652, rep = 500, start = { name = "Nerlokh", map = 2652, x = 20.9, y = 22.6 }, finish = { name = "Nerlokh", map = 2652, x = 21, y = 22.8 }, after = { 93034 } },
  [93037] = { name = "Outing Outcasts", level = 40, min = 35, zone = 2652, rep = 500, start = { name = "Nerlokh", map = 2652, x = 20.9, y = 22.5 }, finish = { name = "Nerlokh", map = 2652, x = 21, y = 22.6 }, after = { 93034 } },
  [93041] = { name = "Facing the Truth", level = 38, min = 35, zone = 2652, rep = 500, start = { name = "Nerlokh", map = 2652, x = 20.9, y = 22.6 }, finish = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.3 }, after = { 93035, 93037 } },
  [93044] = { name = "A Cleansing Cry", level = 38, min = 35, zone = 1443, rep = 500, start = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.3 }, finish = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.3 }, after = { 93041 } },
  [93045] = { name = "Test Your Theory", level = 38, min = 35, zone = 1443, rep = 500, start = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.3 }, finish = { name = "Nerlokh", map = 2652, x = 20.8, y = 22.5 }, after = { 93044 } },
  [93058] = { name = "Saving Our Own", level = 42, min = 35, zone = 2652, rep = 500, start = { name = "Nerlokh", map = 2652, x = 20.9, y = 22.5 }, finish = { name = "Nerlokh", map = 2652, x = 20.9, y = 22.6 }, after = { 93045 } },
  [93062] = { name = "Bone Burying", level = 42, min = 35, zone = 2652, rep = 500, start = { name = "Nerlokh", map = 2652, x = 20.9, y = 22.5 }, finish = { name = "Nerlokh", map = 2652, x = 20.9, y = 22.6 }, after = { 93045 } },
  [93122] = { name = "Checking Things Out", level = 43, min = 35, zone = 2652, rep = 500, start = { name = "Nerlokh", map = 2652, x = 20.9, y = 22.6 }, finish = { name = "Nerlokh", map = 2652, x = 20.9, y = 22.6 }, after = { 93058, 93062 } },
  [93125] = { name = "Going Home", level = 43, min = 35, zone = 2652, rep = 500, start = { name = "Rokren", map = 2652, x = 34.2, y = 78 }, finish = { name = "Nerlokh", map = 2652, x = 21, y = 22.7 }, standing = { 92, 9000 } },
  [93128] = { name = "Khan Jehn", level = 42, min = 35, zone = 2652, rep = 6000, start = { name = "Nerlokh", map = 2652, x = 21.1, y = 22.8 }, finish = { name = "Uthek the Wise", map = 1443, x = 36.3, y = 79.2 }, after = { 93122 } },
})
