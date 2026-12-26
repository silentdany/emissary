-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: the tier of Classic, at the rate of table QuestFactionReward of the client. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(349, {
  [17125] = "Seal of Ravenholdt",
  [19775] = "Sealed Azure Bag",
  [20022] = "Azure Key",
  [20023] = "Encoded Fragment",
}, {
  [6681] = { name = "The Manor, Ravenholdt", level = 24, min = 24, zone = 1416, rep = 100, classes = { "ROGUE" }, start = { name = "Elegant Letter" }, finish = { name = "Fahrad", map = 1416, x = 84.5, y = 80.3 }, items = { { 17125, 1 } } },
  [8233] = { name = "A Simple Request", level = 52, min = 50, zone = 1458, rep = 10, classes = { "ROGUE" }, start = { name = "Miles Dexter", map = 1458, x = 85, y = 71.2 }, finish = { name = "Lord Jorach Ravenholdt", map = 1416, x = 86.1, y = 79.1 } },
  [8234] = { name = "Sealed Azure Bag", level = 52, min = 50, zone = 1416, rep = 100, classes = { "ROGUE" }, start = { name = "Lord Jorach Ravenholdt", map = 1416, x = 86.1, y = 79 }, finish = { name = "Archmage Xylem", map = 1447, x = 29.4, y = 40.4 }, after = { 8233 }, items = { { 19775, 1 } } },
  [8235] = { name = "Encoded Fragments", level = 52, min = 50, zone = 1447, rep = 100, classes = { "ROGUE" }, start = { name = "Archmage Xylem", map = 1447, x = 29.4, y = 40.4 }, finish = { name = "Archmage Xylem", map = 1447, x = 29.3, y = 40.2 }, after = { 8234 }, items = { { 20023, 10 } } },
  [8236] = { name = "The Azure Key", level = 52, min = 50, zone = 1447, rep = 150, classes = { "ROGUE" }, kind = "DUNGEON", start = { name = "Archmage Xylem", map = 1447, x = 29.3, y = 40.2 }, finish = { name = "Lord Jorach Ravenholdt", map = 1416, x = 86.1, y = 79.1 }, after = { 8235 }, items = { { 20022, 1 } } },
})
