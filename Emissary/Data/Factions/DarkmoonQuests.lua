-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(909, {
  [19338] = "Free Ticket Voucher",
  [19423] = "Sayge's Fortune #23",
  [19424] = "Sayge's Fortune #24",
  [19452] = "Sayge's Fortune #27",
}, {
  [7905] = { name = "The Darkmoon Faire", level = 60, min = 6, zone = 1455, rep = 50, side = "Alliance", start = { name = "Melnan Darkstone", map = 1455, x = 30.1, y = 70.4 }, finish = { name = "Gelvas Grimegate", map = 1429, x = 41.6, y = 68.9 }, items = { { 19338, 1 } } },
  [7926] = { name = "The Darkmoon Faire", level = 60, min = 6, zone = 1454, rep = 50, side = "Horde", start = { name = "Kruban Darkblade", map = 1454, x = 51.8, y = 67.2 }, finish = { name = "Gelvas Grimegate", map = 1412, x = 38.1, y = 44.7 }, items = { { 19338, 1 } } },
  [7937] = { name = "Your Fortune Awaits You...", level = 60, min = 10, zone = 1429, rep = 50, start = { name = "Sayge's Fortune #23" }, finish = { name = "Mysterious Eastvale Haystack", map = 1429, x = 84.8, y = 64.4, object = true }, items = { { 19423, 1 } } },
  [7938] = { name = "Your Fortune Awaits You...", level = 60, min = 10, rep = 50, start = { name = "Sayge's Fortune #24" }, finish = { name = "Mysterious Deadmines Chest", object = true }, items = { { 19424, 1 } } },
  [7945] = { name = "Your Fortune Awaits You...", level = 60, min = 10, zone = 1412, rep = 50, start = { name = "Sayge's Fortune #27" }, finish = { name = "Mysterious Tree Stump", map = 1412, x = 36.2, y = 64.5, object = true }, items = { { 19452, 1 } } },
})
