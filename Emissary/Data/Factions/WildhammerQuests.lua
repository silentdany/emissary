-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(471, {
  [3348] = "Giant Crocolisk Skin",
  [3397] = "Young Crocolisk Skin",
  [6257] = "Roc Gizzard",
  [6258] = "Ironfur Liver",
  [6259] = "Groddoc Liver",
  [9259] = "Troll Tribal Necklace",
  [9468] = "Sharpbeak's Feather",
  [9471] = "Nekrum's Medallion",
}, {
  [471] = { name = "Apprentice's Duties", level = 26, min = 18, zone = 1437, rep = 0, side = "Alliance", start = { name = "James Halloran", map = 1437, x = 8.5, y = 55.8 }, finish = { name = "James Halloran", map = 1437, x = 8.6, y = 55.7 }, after = { 484 }, items = { { 3348, 6 } } },
  [484] = { name = "Young Crocolisk Skins", level = 22, min = 18, zone = 1437, rep = 0, side = "Alliance", start = { name = "James Halloran", map = 1437, x = 8.6, y = 55.7 }, finish = { name = "James Halloran", map = 1437, x = 8.6, y = 55.8 }, standing = { 47, 9000 }, items = { { 3397, 4 } } },
  [1448] = { name = "In Search of The Temple", level = 43, min = 38, zone = 1453, rep = 0, side = "Alliance", kind = "GROUP", start = { name = "Brohann Caskbelly", map = 1453, x = 69.4, y = 40.6 }, finish = { name = "Brohann Caskbelly", map = 1453, x = 69.4, y = 40.6 } },
  [1449] = { name = "To The Hinterlands", level = 43, min = 38, zone = 1453, rep = 0, side = "Alliance", start = { name = "Brohann Caskbelly", map = 1453, x = 69.4, y = 40.6 }, finish = { name = "Falstad Wildhammer", map = 1425, x = 11.8, y = 46.8 }, after = { 1448 } },
  [1450] = { name = "Gryphon Master Talonaxe", level = 43, min = 38, zone = 1425, rep = 0, side = "Alliance", start = { name = "Falstad Wildhammer", map = 1425, x = 11.8, y = 46.8 }, finish = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 }, after = { 1449 } },
  [1451] = { name = "Rhapsody Shindigger", level = 43, min = 38, zone = 1425, rep = 0, side = "Alliance", start = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 }, finish = { name = "Rhapsody Shindigger", map = 1425, x = 26.9, y = 48.5 }, after = { 1450 } },
  [1452] = { name = "Rhapsody's Kalimdor Kocktail", level = 43, min = 38, zone = 1425, rep = 100, side = "Alliance", start = { name = "Rhapsody Shindigger", map = 1425, x = 26.9, y = 48.5 }, finish = { name = "Rhapsody Shindigger", map = 1425, x = 26.9, y = 48.5 }, after = { 1451 }, items = { { 6257, 3 }, { 6258, 3 }, { 6259, 3 } } },
  [2877] = { name = "Skulk Rock Clean-up", level = 48, min = 40, zone = 1425, rep = 100, side = "Alliance", start = { name = "Fraggar Thundermantle", map = 1425, x = 14.8, y = 44.5 }, finish = { name = "Fraggar Thundermantle", map = 1425, x = 14.8, y = 44.5 } },
  [2880] = { name = "Troll Necklace Bounty", level = 45, min = 40, zone = 1425, rep = 100, side = "Alliance", start = { name = "Fraggar Thundermantle", map = 1425, x = 14.8, y = 44.5 }, finish = { name = "Fraggar Thundermantle", map = 1425, x = 14.8, y = 44.5 }, items = { { 9259, 5 } } },
  [2988] = { name = "Witherbark Cages", level = 45, min = 40, zone = 1425, rep = 100, side = "Alliance", start = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 }, finish = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 } },
  [2989] = { name = "The Altar of Zul", level = 48, min = 40, zone = 1425, rep = 100, side = "Alliance", start = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 }, finish = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 }, after = { 2988 } },
  [2990] = { name = "Thadius Grimshade", level = 47, min = 40, zone = 1425, rep = 50, side = "Alliance", start = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 }, finish = { name = "Thadius Grimshade", map = 1419, x = 67, y = 19.4 }, after = { 2989 }, items = { { 9468, 1 } } },
  [2991] = { name = "Nekrum's Medallion", level = 47, min = 40, zone = 1419, rep = 150, side = "Alliance", kind = "DUNGEON", start = { name = "Thadius Grimshade", map = 1419, x = 67, y = 19.4 }, finish = { name = "Thadius Grimshade", map = 1419, x = 67, y = 19.4 }, after = { 2990 }, items = { { 9471, 1 } } },
  [2992] = { name = "The Divination", level = 47, min = 40, zone = 1419, rep = 25, side = "Alliance", start = { name = "Thadius Grimshade", map = 1419, x = 67, y = 19.4 }, finish = { name = "Thadius Grimshade", map = 1419, x = 67, y = 19.4 }, after = { 2991 } },
  [2993] = { name = "Return to the Hinterlands", level = 47, min = 40, zone = 1419, rep = 50, side = "Alliance", kind = "GROUP", start = { name = "Thadius Grimshade", map = 1419, x = 67, y = 19.4 }, finish = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 }, after = { 2992 } },
  [2994] = { name = "Saving Sharpbeak", level = 51, min = 40, zone = 1425, rep = 200, side = "Alliance", kind = "GROUP", start = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 }, finish = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 }, after = { 2993 } },
  [86615] = { name = "Treaty Obligations", level = 41, min = 40, zone = 1425, rep = 100, side = "Alliance", start = { name = "Tove Redstone", map = 1425, x = 11.9, y = 46.8 }, finish = { name = "Tove Redstone", map = 1425, x = 11.9, y = 46.8 } },
  [86616] = { name = "Repurposed Totems", level = 48, min = 45, zone = 1425, rep = 100, side = "Alliance", start = { name = "Farseer Maret Firetend", map = 1425, x = 14.4, y = 42.6 }, finish = { name = "Farseer Maret Firetend", map = 1425, x = 14.4, y = 42.7 } },
  [86620] = { name = "Fledgling Rescue", level = 41, min = 40, zone = 1425, rep = 100, side = "Alliance", start = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 }, finish = { name = "Gryphon Master Talonaxe", map = 1425, x = 9.8, y = 44.5 }, after = { 2989 } },
  [98072] = { name = "Crocs of the Sky", level = 27, min = 19, zone = 1437, rep = 0, side = "Alliance", start = { name = "James Halloran", map = 1437, x = 8.6, y = 55.7 }, finish = { name = "James Halloran", map = 1437, x = 8.5, y = 55.8 }, after = { 471 } },
  [98223] = { name = "Old Habits", level = 31, min = 23, zone = 1437, rep = 0, side = "Alliance", start = { name = "Tattered Spellbook", map = 1437, x = 53.5, y = 54.5, object = true }, finish = { name = "Captain Stoutfist", map = 1437, x = 9.9, y = 57.4 } },
  [98230] = { name = "This Land Was Their Land", level = 29, min = 22, zone = 1437, rep = 10, side = "Alliance", start = { name = "Captain Stoutfist", map = 1437, x = 9.9, y = 57.4 }, finish = { name = "Howin Kindfeather", map = 1437, x = 49.3, y = 42 }, after = { 98223 } },
  [98240] = { name = "Crimson Crate Delivery", level = 29, min = 19, zone = 1437, rep = 0, side = "Alliance", start = { name = "James Halloran", map = 1437, x = 8.5, y = 55.8 }, finish = { name = "Howin Kindfeather", map = 1437, x = 49.3, y = 42 }, after = { 98072 } },
  [98245] = { name = "Razormaw Needling", level = 29, min = 21, zone = 1437, rep = 100, side = "Alliance", start = { name = "Howin Kindfeather", map = 1437, x = 49.4, y = 42 }, finish = { name = "Howin Kindfeather", map = 1437, x = 49.4, y = 42.1 }, after = { 98240 } },
  [98246] = { name = "Trying Times", level = 29, min = 21, zone = 1437, rep = 100, side = "Alliance", start = { name = "Howin Kindfeather", map = 1437, x = 49.4, y = 42 }, finish = { name = "Howin Kindfeather", map = 1437, x = 49.4, y = 42 } },
  [98291] = { name = "Death to the Dragonmaw", level = 30, min = 22, zone = 1437, rep = 100, side = "Alliance", start = { name = "Howin Kindfeather", map = 1437, x = 49.4, y = 42 }, finish = { name = "Howin Kindfeather", map = 1437, x = 49.4, y = 42.1 }, after = { 98246 } },
  [98293] = { name = "Forced Disarmament", level = 30, min = 22, zone = 1437, rep = 100, side = "Alliance", start = { name = "Dragonmaw Armaments", map = 1437, x = 58.8, y = 45.2, object = true }, finish = { name = "Captain Stoutfist", map = 1437, x = 9.9, y = 57.4 } },
  [98297] = { name = "Stopping the Cycle", level = 34, min = 24, zone = 1437, rep = 150, side = "Alliance", start = { name = "Howin Kindfeather", map = 1437, x = 49.4, y = 42.1 }, finish = { name = "Howin Kindfeather", map = 1437, x = 49.4, y = 42.1 }, after = { 98291 } },
})
