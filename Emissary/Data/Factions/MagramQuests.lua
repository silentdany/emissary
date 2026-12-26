-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: players' guides (docs/DATA.md, "The clans of centaurs"). Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(93, {
  [3855] = "Massive Iron Axe",
  [4392] = "Advanced Target Dummy",
  [6083] = "Broken Tears",
  [13459] = "Greater Shadow Protection Potion",
}, {
  [1367] = { name = "Magram Alliance", level = 33, min = 30, zone = 1443, rep = 250, side = "Horde", start = { name = "Gurda Wildmane", map = 1443, x = 56.3, y = 59.6 }, finish = { name = "Warug", map = 1443, x = 75, y = 68.1 } },
  [1369] = { name = "Broken Tears", level = 33, min = 30, zone = 1443, rep = 500, start = { name = "Warug", map = 1443, x = 75, y = 68.1 }, finish = { name = "Warug", map = 1443, x = 75, y = 68.1 }, any = { 1367, 1386 }, items = { { 6083, 3 } } },
  [1371] = { name = "Gizmo for Warug", level = 35, min = 30, zone = 1443, rep = 1000, start = { name = "Warug", map = 1443, x = 75, y = 68.1 }, finish = { name = "Warug", map = 1443, x = 74.9, y = 68.1 }, after = { 1369 }, skill = { 202, 1 }, items = { { 4392, 1 } } },
  [1385] = { name = "Brutal Politics", level = 35, min = 30, zone = 1443, rep = 250, side = "Alliance", start = { name = "Captain Pentigast", map = 1443, x = 66.7, y = 11 }, finish = { name = "Warug", map = 1443, x = 75, y = 68.1 } },
  [1386] = { name = "Assault on the Kolkar", level = 32, min = 30, zone = 1443, rep = 500, side = "Alliance", start = { name = "Warug", map = 1443, x = 75, y = 68.1 }, finish = { name = "Warug", map = 1443, x = 75, y = 68.1 }, after = { 1385 } },
  [92743] = { name = "A Conqueror's Crown", level = 40, min = 30, zone = 1443, rep = 1000, start = { name = "Warug", map = 1443, x = 75, y = 68.1 }, finish = { name = "Warug", map = 1443, x = 75, y = 68.1 }, after = { 1369 } },
  [92754] = { name = "A New Need for Shadow Protection", level = 35, min = 30, zone = 1443, rep = 1000, start = { name = "Mirda", map = 1443, x = 70.5, y = 70.4 }, finish = { name = "Mirda", map = 1443, x = 70.5, y = 70.4 }, after = { 1369 }, skill = { 171, 1 }, items = { { 13459, 3 } } },
  [92818] = { name = "Big, No, MASSIVE Iron Axes", level = 35, min = 30, zone = 1443, rep = 1000, start = { name = "Grolkar", map = 1443, x = 69.8, y = 77.8 }, finish = { name = "Grolkar", map = 1443, x = 69.8, y = 77.8 }, after = { 1369 }, skill = { 164, 1 }, items = { { 3855, 2 } } },
  [92841] = { name = "Valley of Bones", level = 40, min = 35, zone = 1443, rep = 125, start = { name = "Warug", map = 1443, x = 75, y = 68.1 }, finish = { name = "Orgrul", map = 2652, x = 35.7, y = 12.7 }, after = { 92743 }, standing = { 93, 9000 } },
  [92844] = { name = "Mountain of Bones", level = 42, min = 35, zone = 2652, rep = 500, start = { name = "Orgrul", map = 2652, x = 35.7, y = 12.7 }, finish = { name = "Orgrul", map = 2652, x = 35.7, y = 12.8 }, after = { 92841 } },
  [92846] = { name = "Outcast Necromancers", level = 40, min = 35, zone = 2652, rep = 500, start = { name = "Orgrul", map = 2652, x = 35.7, y = 12.7 }, finish = { name = "Orgrul", map = 2652, x = 35.7, y = 12.8 }, after = { 92841 } },
  [92847] = { name = "Corrupting Tears", level = 42, min = 35, zone = 2652, rep = 500, start = { name = "Orgrul", map = 2652, x = 35.7, y = 12.8 }, finish = { name = "Orgrul", map = 2652, x = 35.8, y = 12.9 }, after = { 92844, 92846 } },
  [92873] = { name = "Proof of Concept", level = 41, min = 35, zone = 2652, rep = 500, start = { name = "Orgrul", map = 2652, x = 35.8, y = 12.9 }, finish = { name = "Orgrul", map = 2652, x = 35.7, y = 12.9 }, after = { 92847 } },
  [92893] = { name = "No Mercy for the Weak", level = 42, min = 35, zone = 2652, rep = 500, start = { name = "Orgrul", map = 2652, x = 35.7, y = 12.9 }, finish = { name = "Orgrul", map = 2652, x = 35.7, y = 12.9 }, after = { 92873 } },
  [92894] = { name = "Bone Raising", level = 40, min = 35, zone = 2652, rep = 500, start = { name = "Orgrul", map = 2652, x = 35.7, y = 12.9 }, finish = { name = "Orgrul", map = 2652, x = 35.7, y = 12.9 }, after = { 92873 } },
  [93066] = { name = "Bristleback Retreat", level = 43, min = 35, zone = 2652, rep = 500, start = { name = "Orgrul", map = 2652, x = 35.7, y = 12.9 }, finish = { name = "Hagiak", map = 2652, x = 59.1, y = 53.8 }, after = { 92893, 92894 } },
  [93072] = { name = "Long-Term Solutions", level = 43, min = 35, zone = 2652, rep = 500, start = { name = "Hagiak", map = 2652, x = 59.2, y = 54 }, finish = { name = "Hagiak", map = 2652, x = 59.2, y = 54 }, after = { 93066 } },
  [93129] = { name = "Threat of Starvation", level = 43, min = 35, zone = 2652, rep = 500, start = { name = "Hagiak", map = 2652, x = 59.2, y = 54 }, finish = { name = "Hagiak", map = 2652, x = 59.2, y = 54 }, after = { 93066 } },
  [93188] = { name = "Return to Orgrul", level = 43, min = 35, zone = 2652, rep = 500, start = { name = "Hagiak", map = 2652, x = 59.2, y = 54 }, finish = { name = "Orgrul", map = 2652, x = 35.7, y = 12.9 }, after = { 93072, 93129 } },
  [93196] = { name = "Khan Jehn", level = 42, min = 35, zone = 2652, rep = 6000, start = { name = "Orgrul", map = 2652, x = 35.7, y = 12.9 }, finish = { name = "Khan Jehn", map = 1443, x = 73.8, y = 73.9 }, after = { 93188 } },
})
