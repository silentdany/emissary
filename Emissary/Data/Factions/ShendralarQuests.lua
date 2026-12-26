-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: Forever Quest Log (https://foreverquestlog.com, GPL-3.0), else the tier of Classic. Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(809, {
  [18261] = "Book of Incantations",
  [18299] = "Hydrospawn Essence",
  [18356] = "Garona: A Study on Stealth and Treachery",
  [18357] = "Codex of Defense",
  [18358] = "The Arcanist's Cookbook",
  [18359] = "The Light and How to Swing It",
  [18360] = "Harnessing Shadows",
  [18361] = "The Greatest Race of Hunters",
  [18362] = "Holy Bologna: What the Light Won't Tell You",
  [18363] = "Frost Shock and You",
  [18364] = "The Emerald Dream",
  [18401] = "Nostro's Compendium of Dragon Slaying",
  [18769] = "Enchanted Thorium Platemail",
  [18770] = "Enchanted Thorium Platemail",
}, {
  [7441] = { name = "Pusillin and the Elder Azj'Tordin", level = 58, min = 54, zone = 1444, rep = 200, kind = "DUNGEON", start = { name = "Azj'Tordin", map = 1444, x = 76.9, y = 37.3 }, finish = { name = "Azj'Tordin", map = 1444, x = 76.9, y = 37.3 }, items = { { 18261, 1 } } },
  [7463] = { name = "Arcane Refreshment", level = 60, min = 60, rep = 200, classes = { "MAGE" }, kind = "DUNGEON", start = { name = "Lorekeeper Lydros" }, finish = { name = "Lorekeeper Lydros" }, items = { { 18299, 1 } } },
  [7481] = { name = "Elven Legends", level = 60, min = 54, zone = 1444, rep = 0, side = "Horde", kind = "DUNGEON", start = { name = "Sage Korolusk", map = 1444, x = 74.9, y = 43.9 }, finish = { name = "Sage Korolusk", map = 1444, x = 74.8, y = 43.9 } },
  [7482] = { name = "Elven Legends", level = 60, min = 54, zone = 1444, rep = 0, side = "Alliance", kind = "DUNGEON", start = { name = "Scholar Runethorn", map = 1444, x = 31.2, y = 44.1 }, finish = { name = "Scholar Runethorn", map = 1444, x = 31.2, y = 44.1 } },
  [7498] = { name = "Garona: A Study on Stealth and Treachery", level = 60, min = 54, rep = 200, classes = { "ROGUE" }, kind = "DUNGEON", start = { name = "Garona: A Study on Stealth and Treachery" }, finish = { name = "Lorekeeper Kildrath" }, items = { { 18356, 1 } } },
  [7499] = { name = "Codex of Defense", level = 60, min = 54, rep = 200, classes = { "WARRIOR" }, kind = "DUNGEON", start = { name = "Codex of Defense" }, finish = { name = "Lorekeeper Kildrath" }, items = { { 18357, 1 } } },
  [7500] = { name = "The Arcanist's Cookbook", level = 60, min = 54, rep = 200, classes = { "MAGE" }, kind = "DUNGEON", start = { name = "The Arcanist's Cookbook" }, finish = { name = "Lorekeeper Kildrath" }, items = { { 18358, 1 } } },
  [7501] = { name = "The Light and How To Swing It", level = 60, min = 54, rep = 200, classes = { "PALADIN" }, kind = "DUNGEON", start = { name = "The Light and How to Swing It" }, finish = { name = "Lorekeeper Mykos" }, items = { { 18359, 1 } } },
  [7502] = { name = "Harnessing Shadows", level = 60, min = 54, rep = 200, classes = { "WARLOCK" }, kind = "DUNGEON", start = { name = "Harnessing Shadows" }, finish = { name = "Lorekeeper Mykos" }, items = { { 18360, 1 } } },
  [7503] = { name = "The Greatest Race of Hunters", level = 60, min = 54, rep = 200, classes = { "HUNTER" }, kind = "DUNGEON", start = { name = "The Greatest Race of Hunters" }, finish = { name = "Lorekeeper Mykos" }, items = { { 18361, 1 } } },
  [7504] = { name = "Holy Bologna: What the Light Won't Tell You", level = 60, min = 54, rep = 200, classes = { "PRIEST" }, kind = "DUNGEON", start = { name = "Holy Bologna: What the Light Won't Tell You" }, finish = { name = "Lorekeeper Javon" }, items = { { 18362, 1 } } },
  [7505] = { name = "Frost Shock and You", level = 60, min = 54, rep = 200, classes = { "SHAMAN" }, kind = "DUNGEON", start = { name = "Frost Shock and You" }, finish = { name = "Lorekeeper Javon" }, items = { { 18363, 1 } } },
  [7506] = { name = "The Emerald Dream...", level = 60, min = 54, rep = 200, classes = { "DRUID" }, kind = "DUNGEON", start = { name = "The Emerald Dream" }, finish = { name = "Lorekeeper Javon" }, items = { { 18364, 1 } } },
  [7507] = { name = "Nostro's Compendium", level = 60, min = 60, rep = 200, kind = "DUNGEON", start = { name = "Nostro's Compendium of Dragon Slaying" }, finish = { name = "Lorekeeper Lydros" }, items = { { 18401, 1 } } },
  [7649] = { name = "Enchanted Thorium Platemail: Volume I", level = 60, min = 50, rep = 200, kind = "DUNGEON", start = { name = "Enchanted Thorium Platemail" }, finish = { name = "Lorekeeper Lydros" }, skill = { 164, 300 }, items = { { 18769, 1 } } },
  [7650] = { name = "Enchanted Thorium Platemail: Volume II", level = 60, min = 50, rep = 200, kind = "DUNGEON", start = { name = "Enchanted Thorium Platemail" }, finish = { name = "Lorekeeper Lydros" }, skill = { 164, 300 }, items = { { 18770, 1 } } },
})
