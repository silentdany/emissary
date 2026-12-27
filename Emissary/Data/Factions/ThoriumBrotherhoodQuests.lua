-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(59, {
  [12359] = "Thorium Bar",
  [18922] = "Secret Plans: Fiery Flux",
  [18946] = "Head of Overseer Maltorius",
  [18950] = "Chambermaid Pillaclencher's Pillow",
  [18959] = "Smithing Tuyere",
  [18960] = "Lookout's Spyglass",
}, {
  [7652] = { name = "A Blue Light Bargain", level = 60, min = 50, zone = 1446, rep = 100, start = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, finish = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.6 }, skill = { 164, 265 } },
  [7653] = { name = "Imperial Plate Belt", level = 60, min = 50, zone = 1446, rep = 100, start = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, finish = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.6 }, after = { 7652 }, skill = { 164, 265 }, items = { { 12359, 20 } } },
  [7654] = { name = "Imperial Plate Boots", level = 60, min = 50, zone = 1446, rep = 150, start = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, finish = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, after = { 7652 }, skill = { 164, 265 }, items = { { 12359, 40 } } },
  [7655] = { name = "Imperial Plate Bracer", level = 60, min = 50, zone = 1446, rep = 100, start = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, finish = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.6 }, after = { 7652 }, skill = { 164, 265 }, items = { { 12359, 20 } } },
  [7656] = { name = "Imperial Plate Chest", level = 60, min = 50, zone = 1446, rep = 200, start = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, finish = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, after = { 7652 }, skill = { 164, 265 }, items = { { 12359, 60 } } },
  [7657] = { name = "Imperial Plate Helm", level = 60, min = 50, zone = 1446, rep = 200, start = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, finish = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, after = { 7652 }, skill = { 164, 265 }, items = { { 12359, 50 } } },
  [7658] = { name = "Imperial Plate Leggings", level = 60, min = 50, zone = 1446, rep = 200, start = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, finish = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, after = { 7652 }, skill = { 164, 265 }, items = { { 12359, 60 } } },
  [7659] = { name = "Imperial Plate Shoulders", level = 60, min = 50, zone = 1446, rep = 100, start = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, finish = { name = "Derotain Mudsipper", map = 1446, x = 51.4, y = 28.7 }, after = { 7652 }, skill = { 164, 265 }, items = { { 12359, 20 } } },
  [7701] = { name = "WANTED: Overseer Maltorius", level = 50, min = 45, zone = 1427, rep = 100, kind = "GROUP", start = { name = "Wanted/Missing/Lost & Found", map = 1427, x = 37.6, y = 26.7, object = true }, finish = { name = "Lookout Captain Lolo Longstriker", map = 1427, x = 37.7, y = 26.7 }, items = { { 18946, 1 } } },
  [7704] = { name = "Look at the Size of It!", level = 50, min = 45, zone = 1427, rep = 100, start = { name = "Chambermaid Pillaclencher's Pillow" }, finish = { name = "Evonice Sootsmoker", map = 1427, x = 38.4, y = 27.7 }, items = { { 18950, 1 } } },
  [7722] = { name = "What the Flux?", level = 50, min = 45, zone = 1427, rep = 100, start = { name = "Master Smith Burninate", map = 1427, x = 38.6, y = 28.4 }, finish = { name = "Master Smith Burninate", map = 1427, x = 38.6, y = 28.4 }, items = { { 18922, 1 } } },
  [7723] = { name = "Curse These Fat Fingers", level = 49, min = 45, zone = 1427, rep = 100, start = { name = "Hansel Heavyhands", map = 1427, x = 38.5, y = 27.9 }, finish = { name = "Hansel Heavyhands", map = 1427, x = 38.5, y = 27.9 } },
  [7724] = { name = "Fiery Menace!", level = 49, min = 45, zone = 1427, rep = 100, start = { name = "Hansel Heavyhands", map = 1427, x = 38.5, y = 27.9 }, finish = { name = "Hansel Heavyhands", map = 1427, x = 38.5, y = 27.9 } },
  [7727] = { name = "Incendosaurs? Whateverosaur is More Like It", level = 49, min = 45, zone = 1427, rep = 100, start = { name = "Hansel Heavyhands", map = 1427, x = 38.5, y = 27.9 }, finish = { name = "Hansel Heavyhands", map = 1427, x = 38.5, y = 27.9 } },
  [7728] = { name = "STOLEN: Smithing Tuyere and Lookout's Spyglass", level = 48, min = 45, zone = 1427, rep = 100, start = { name = "Wanted/Missing/Lost & Found", map = 1427, x = 37.6, y = 26.7, object = true }, finish = { name = "Taskmaster Scrange", map = 1427, x = 38.8, y = 27.7 }, items = { { 18959, 1 }, { 18960, 1 } } },
  [7729] = { name = "JOB OPPORTUNITY: Culling the Competition", level = 48, min = 45, zone = 1427, rep = 100, start = { name = "Wanted/Missing/Lost & Found", map = 1427, x = 37.6, y = 26.7, object = true }, finish = { name = "Taskmaster Scrange", map = 1427, x = 38.9, y = 27.7 } },
})
