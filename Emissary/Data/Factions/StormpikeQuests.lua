-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(730, {
  [17422] = "Armor Scraps",
  [17691] = "Stormpike Insignia Rank 1",
  [17849] = "Stormpike Banner",
  [17900] = "Stormpike Insignia Rank 2",
  [17901] = "Stormpike Insignia Rank 3",
  [17902] = "Stormpike Insignia Rank 4",
  [17903] = "Stormpike Insignia Rank 5",
  [20558] = "Warsong Gulch Mark of Honor",
  [20559] = "Arathi Basin Mark of Honor",
  [20560] = "Alterac Valley Mark of Honor",
}, {
  [7102] = { name = "Towers and Bunkers", level = 60, min = 51, zone = 1416, rep = 100, side = "Alliance", start = { name = "Sergeant Durgen Stormpike", map = 1416, x = 36.8, y = 77.3 }, finish = { name = "Sergeant Durgen Stormpike", map = 1416, x = 36.8, y = 77.2 } },
  [7121] = { name = "The Quartermaster", level = 60, min = 51, zone = 1459, rep = 10, side = "Alliance", start = { name = "Mountaineer Boombellow", map = 1459, x = 45.6, y = 16.7 }, finish = { name = "Stormpike Quartermaster", map = 1459, x = 43.1, y = 17.6 } },
  [7122] = { name = "Capture a Mine", level = 60, min = 51, zone = 1416, rep = 100, side = "Alliance", start = { name = "Sergeant Durgen Stormpike", map = 1416, x = 36.8, y = 77.3 }, finish = { name = "Sergeant Durgen Stormpike", map = 1416, x = 36.8, y = 77.3 } },
  [7141] = { name = "The Battle of Alterac", level = 60, min = 58, zone = 1416, rep = 200, side = "Alliance", start = { name = "Prospector Stonehewer", map = 1416, x = 40.6, y = 79.7 }, finish = { name = "Prospector Stonehewer", map = 1416, x = 40.7, y = 79.7 }, after = { 7221 } },
  [7162] = { name = "Proving Grounds", level = 60, min = 51, zone = 1416, rep = 100, side = "Alliance", start = { name = "Lieutenant Haggerdin", map = 1416, x = 39.6, y = 81.3 }, finish = { name = "Lieutenant Haggerdin", map = 1416, x = 39.5, y = 81.1 }, items = { { 17849, 1 } } },
  [7168] = { name = "Rise and Be Recognized", level = 60, min = 51, zone = 1416, rep = 100, side = "Alliance", start = { name = "Lieutenant Haggerdin", map = 1416, x = 39.6, y = 81.3 }, finish = { name = "Lieutenant Haggerdin", map = 1416, x = 39.4, y = 81.1 }, after = { 7162 }, standing = { 730, 3000 }, items = { { 17691, 1 } } },
  [7169] = { name = "Honored Amongst the Guard", level = 60, min = 51, zone = 1416, rep = 100, side = "Alliance", start = { name = "Lieutenant Haggerdin", map = 1416, x = 39.6, y = 81.3 }, finish = { name = "Lieutenant Haggerdin", map = 1416, x = 39.5, y = 81.4 }, after = { 7168 }, standing = { 730, 9000 }, items = { { 17900, 1 } } },
  [7170] = { name = "Earned Reverence", level = 60, min = 51, zone = 1416, rep = 150, side = "Alliance", start = { name = "Lieutenant Haggerdin", map = 1416, x = 39.6, y = 81.3 }, finish = { name = "Lieutenant Haggerdin", map = 1416, x = 39.5, y = 81.3 }, after = { 7169 }, standing = { 730, 21000 }, items = { { 17901, 1 } } },
  [7171] = { name = "Legendary Heroes", level = 60, min = 51, zone = 1416, rep = 200, side = "Alliance", start = { name = "Lieutenant Haggerdin", map = 1416, x = 39.6, y = 81.3 }, finish = { name = "Lieutenant Haggerdin", map = 1416, x = 39.6, y = 81.3 }, after = { 7170 }, standing = { 730, 42000 }, items = { { 17902, 1 } } },
  [7172] = { name = "The Eye of Command", level = 60, min = 51, zone = 1416, rep = 200, side = "Alliance", start = { name = "Lieutenant Haggerdin", map = 1416, x = 39.6, y = 81.3 }, finish = { name = "Lieutenant Haggerdin", map = 1416, x = 39.6, y = 81.3 }, after = { 7171 }, standing = { 730, 42999 }, items = { { 17903, 1 } } },
  [7221] = { name = "Speak with Prospector Stonehewer", level = 60, min = 51, zone = 1416, rep = 0, side = "Alliance", finish = { name = "Prospector Stonehewer", map = 1416, x = 40.6, y = 79.7 } },
  [7223] = { name = "Armor Scraps", level = 60, min = 51, zone = 1459, rep = 100, side = "Alliance", start = { name = "Murgot Deepforge", map = 1459, x = 43.5, y = 15.5 }, finish = { name = "Murgot Deepforge", map = 1459, x = 43.5, y = 15.5 }, items = { { 17422, 20 } } },
  [7261] = { name = "The Sovereign Imperative", level = 60, min = 51, zone = 1455, rep = 100, side = "Alliance", start = { name = "Lieutenant Rotimer", map = 1455, x = 32.1, y = 63.5 }, finish = { name = "Lieutenant Haggerdin", map = 1416, x = 39.6, y = 81.3 } },
  [7282] = { name = "Brotherly Love", level = 60, min = 51, zone = 1459, rep = 100, side = "Alliance", start = { name = "Commander Karl Philips", map = 1459, x = 50.6, y = 31.4 }, finish = { name = "Commander Karl Philips", map = 1459, x = 50.6, y = 31.4 } },
  [7301] = { name = "Fallen Sky Lords", level = 60, min = 51, zone = 1459, rep = 100, side = "Alliance", start = { name = "Commander Duffy", map = 1459, x = 49, y = 14.6 }, finish = { name = "Commander Duffy", map = 1459, x = 49, y = 14.6 } },
  [8271] = { name = "Hero of the Stormpike", level = 60, min = 58, zone = 1416, rep = 10, side = "Alliance", start = { name = "Prospector Stonehewer", map = 1416, x = 40.6, y = 79.7 }, finish = { name = "Prospector Stonehewer", map = 1416, x = 40.7, y = 79.7 }, after = { 7141 } },
  [8371] = { name = "Concerted Efforts", level = 60, min = 51, zone = 1453, rep = 200, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, finish = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }, items = { { 20560, 3 }, { 20559, 3 }, { 20558, 3 } } },
  [8375] = { name = "Remember Alterac Valley!", level = 60, min = 51, zone = 1416, rep = 150, side = "Alliance", start = { name = "Alliance Brigadier General", map = 1416, x = 39.4, y = 82.2 }, finish = { name = "Alliance Brigadier General", map = 1416, x = 39.4, y = 82.2 }, items = { { 20560, 3 } } },
})
