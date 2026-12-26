-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(729, {
  [17422] = "Armor Scraps",
  [17690] = "Frostwolf Insignia Rank 1",
  [17850] = "Frostwolf Banner",
  [17905] = "Frostwolf Insignia Rank 2",
  [17906] = "Frostwolf Insignia Rank 3",
  [17907] = "Frostwolf Insignia Rank 4",
  [17908] = "Frostwolf Insignia Rank 5",
  [20558] = "Warsong Gulch Mark of Honor",
  [20559] = "Arathi Basin Mark of Honor",
  [20560] = "Alterac Valley Mark of Honor",
}, {
  [7101] = { name = "Towers and Bunkers", level = 60, min = 51, zone = 1416, rep = 100, side = "Horde", start = { name = "Corporal Teeka Bloodsnarl", map = 1416, x = 65.5, y = 55.2 }, finish = { name = "Corporal Teeka Bloodsnarl", map = 1416, x = 65.5, y = 55.2 } },
  [7123] = { name = "Speak with our Quartermaster", level = 60, min = 51, zone = 1459, rep = 10, side = "Horde", start = { name = "Jotek", map = 1459, x = 50.8, y = 81.4 }, finish = { name = "Frostwolf Quartermaster", map = 1459, x = 46.6, y = 84.2 } },
  [7124] = { name = "Capture a Mine", level = 60, min = 51, zone = 1416, rep = 100, side = "Horde", start = { name = "Corporal Teeka Bloodsnarl", map = 1416, x = 65.5, y = 55.2 }, finish = { name = "Corporal Teeka Bloodsnarl", map = 1416, x = 65.4, y = 55.2 } },
  [7142] = { name = "The Battle for Alterac", level = 60, min = 58, zone = 1416, rep = 200, side = "Horde", start = { name = "Voggah Deathgrip", map = 1416, x = 63.7, y = 60.5 }, finish = { name = "Voggah Deathgrip", map = 1416, x = 63.7, y = 60.4 }, after = { 7222 } },
  [7161] = { name = "Proving Grounds", level = 60, min = 51, zone = 1416, rep = 100, side = "Horde", races = { 2, 5, 6, 8 }, start = { name = "Warmaster Laggrond", map = 1416, x = 62.3, y = 59.1 }, finish = { name = "Warmaster Laggrond", map = 1416, x = 62.2, y = 59 }, items = { { 17850, 1 } } },
  [7163] = { name = "Rise and Be Recognized", level = 60, min = 51, zone = 1416, rep = 100, side = "Horde", start = { name = "Warmaster Laggrond", map = 1416, x = 62.3, y = 59.1 }, finish = { name = "Warmaster Laggrond", map = 1416, x = 62.2, y = 59 }, after = { 7161 }, standing = { 729, 3000 }, items = { { 17690, 1 } } },
  [7164] = { name = "Honored Amongst the Clan", level = 60, min = 51, zone = 1416, rep = 100, side = "Horde", start = { name = "Warmaster Laggrond", map = 1416, x = 62.3, y = 59.1 }, finish = { name = "Warmaster Laggrond", map = 1416, x = 62.2, y = 59 }, after = { 7163 }, standing = { 729, 9000 }, items = { { 17905, 1 } } },
  [7165] = { name = "Earned Reverence", level = 60, min = 51, zone = 1416, rep = 150, side = "Horde", races = { 2, 5, 6, 8 }, start = { name = "Warmaster Laggrond", map = 1416, x = 62.3, y = 59.1 }, finish = { name = "Warmaster Laggrond", map = 1416, x = 62.3, y = 59 }, after = { 7164 }, standing = { 729, 21000 }, items = { { 17906, 1 } } },
  [7166] = { name = "Legendary Heroes", level = 60, min = 51, zone = 1416, rep = 200, side = "Horde", start = { name = "Warmaster Laggrond", map = 1416, x = 62.3, y = 59.1 }, finish = { name = "Warmaster Laggrond", map = 1416, x = 62.3, y = 59 }, after = { 7165 }, standing = { 729, 42000 }, items = { { 17907, 1 } } },
  [7167] = { name = "The Eye of Command", level = 60, min = 51, zone = 1416, rep = 200, side = "Horde", start = { name = "Warmaster Laggrond", map = 1416, x = 62.3, y = 59.1 }, finish = { name = "Warmaster Laggrond", map = 1416, x = 62.3, y = 59.1 }, after = { 7166 }, standing = { 729, 42999 }, items = { { 17908, 1 } } },
  [7222] = { name = "Speak with Voggah Deathgrip", level = 60, min = 51, zone = 1416, rep = 0, side = "Horde", finish = { name = "Voggah Deathgrip", map = 1416, x = 63.7, y = 60.5 } },
  [7224] = { name = "Enemy Booty", level = 60, min = 51, zone = 1459, rep = 100, side = "Horde", start = { name = "Smith Regzar", map = 1459, x = 49.5, y = 82.7 }, finish = { name = "Smith Regzar", map = 1459, x = 49.5, y = 82.7 }, items = { { 17422, 20 } } },
  [7241] = { name = "In Defense of Frostwolf", level = 60, min = 51, zone = 1454, rep = 100, side = "Horde", start = { name = "Frostwolf Ambassador Rokhstrom", map = 1454, x = 49.8, y = 71.3 }, finish = { name = "Warmaster Laggrond", map = 1416, x = 62.3, y = 59.1 } },
  [7281] = { name = "Brotherly Love", level = 60, min = 51, zone = 1459, rep = 100, side = "Horde", start = { name = "Commander Louis Philips", map = 1459, x = 50.7, y = 65.7 }, finish = { name = "Commander Louis Philips", map = 1459, x = 50.7, y = 65.7 } },
  [7302] = { name = "Fallen Sky Lords", level = 60, min = 51, zone = 1459, rep = 100, side = "Horde", start = { name = "Commander Mulfort", map = 1459, x = 49.8, y = 88.9 }, finish = { name = "Commander Mulfort", map = 1459, x = 49.8, y = 88.9 } },
  [8272] = { name = "Hero of the Frostwolf", level = 60, min = 58, zone = 1416, rep = 10, side = "Horde", start = { name = "Voggah Deathgrip", map = 1416, x = 63.7, y = 60.5 }, finish = { name = "Voggah Deathgrip", map = 1416, x = 63.7, y = 60.5 }, after = { 7142 } },
  [8367] = { name = "For Great Honor", level = 60, min = 51, zone = 1454, rep = 200, side = "Horde", start = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.6, y = 30.4 }, items = { { 20558, 3 }, { 20559, 3 }, { 20560, 3 } } },
  [8369] = { name = "Invaders of Alterac Valley", level = 60, min = 51, zone = 1454, rep = 150, side = "Horde", start = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }, finish = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.4 }, items = { { 20560, 3 } } },
})
