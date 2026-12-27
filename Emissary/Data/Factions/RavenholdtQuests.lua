-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(349, {
  [17125] = "Seal of Ravenholdt",
  [19775] = "Sealed Azure Bag",
  [20022] = "Azure Key",
  [20023] = "Encoded Fragment",
}, {
  [6681] = { name = "The Manor, Ravenholdt", level = 24, min = 24, zone = 1416, rep = 100, classes = { "ROGUE" }, start = { name = "Elegant Letter" }, finish = { name = "Fahrad", map = 1416, x = 84.5, y = 80.3 }, items = { { 17125, 1 } } },
  [8233] = { name = "A Simple Request", level = 52, min = 50, zone = 1458, rep = 10, classes = { "ROGUE" }, start = { name = "Miles Dexter", map = 1458, x = 85, y = 71.2 }, finish = { name = "Lord Jorach Ravenholdt", map = 1416, x = 86.1, y = 79.1 } },
  [8234] = { name = "Sealed Azure Bag", level = 52, min = 50, zone = 1416, rep = 100, classes = { "ROGUE" }, start = { name = "Lord Jorach Ravenholdt", map = 1416, x = 86.1, y = 79 }, finish = { name = "Archmage Xylem", map = 1447, x = 29.4, y = 40.4 }, items = { { 19775, 1 } } },
  [8235] = { name = "Encoded Fragments", level = 52, min = 50, zone = 1447, rep = 100, classes = { "ROGUE" }, start = { name = "Archmage Xylem", map = 1447, x = 29.4, y = 40.4 }, finish = { name = "Archmage Xylem", map = 1447, x = 29.3, y = 40.2 }, after = { 8234 }, items = { { 20023, 10 } } },
  [8236] = { name = "The Azure Key", level = 52, min = 50, zone = 1447, rep = 150, classes = { "ROGUE" }, kind = "DUNGEON", start = { name = "Archmage Xylem", map = 1447, x = 29.3, y = 40.2 }, finish = { name = "Lord Jorach Ravenholdt", map = 1416, x = 86.1, y = 79.1 }, after = { 8235 }, items = { { 20022, 1 } } },
  [96779] = { name = "Syndicate Sabotage", level = 24, min = 24, zone = 1416, rep = 100, classes = { "ROGUE" }, start = { name = "Myrokos Silentform", map = 1416, x = 85, y = 80.4 }, finish = { name = "Myrokos Silentform", map = 1416, x = 85, y = 80.4 } },
  [96781] = { name = "What's the Big Idea?", level = 36, min = 24, zone = 1416, rep = 100, classes = { "ROGUE" }, start = { name = "Myrokos Silentform", map = 1416, x = 85, y = 80.4 }, finish = { name = "Myrokos Silentform", map = 1416, x = 85, y = 80.4 } },
  [96782] = { name = "Covert Extraction", level = 36, min = 24, zone = 1416, rep = 100, side = "Alliance", classes = { "ROGUE" }, start = { name = "Myrokos Silentform", map = 1416, x = 85, y = 80.4 }, finish = { name = "Myrokos Silentform", map = 1416, x = 85, y = 80.4 }, after = { 96781 } },
  [96783] = { name = "A Way In", level = 36, min = 24, zone = 1416, rep = 0, classes = { "ROGUE" }, start = { name = "Myrokos Silentform", map = 1416, x = 85, y = 80.4 }, finish = { name = "Syndicate Footlocker", map = 1417, x = 32.3, y = 26.5, object = true } },
  [96784] = { name = "Master of Disguise", level = 36, min = 24, zone = 1417, rep = 0, classes = { "ROGUE" }, start = { name = "Syndicate Footlocker", map = 1417, x = 32.3, y = 26.5, object = true }, finish = { name = "Anastasia Miller", map = 1417, x = 26.8, y = 64.1 }, after = { 96783 } },
  [96785] = { name = "Ain't No Telling", level = 36, min = 24, zone = 1417, rep = 0, classes = { "ROGUE" }, start = { name = "Anastasia Miller", map = 1417, x = 26.8, y = 64.1 }, finish = { name = "Anastasia Miller", map = 1417, x = 26.8, y = 64.1 }, after = { 96784 } },
  [96786] = { name = "The Syndicate Sting", level = 36, min = 24, zone = 1417, rep = 300, classes = { "ROGUE" }, start = { name = "Anastasia Miller", map = 1417, x = 26.8, y = 63.7 }, finish = { name = "Myrokos Silentform", map = 1416, x = 85, y = 80.4 }, after = { 96785 } },
})
