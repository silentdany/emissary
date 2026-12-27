-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/QuestForever.lua, QuestClassic.lua (CMaNGOS classic-db, GPL-3.0), QuestQuestie.lua
-- (QuestieDB, GPL-3.0) and QuestGuide.lua. Written by tools/foreverdb.lua: do not edit by hand.
-- Points: players' guides and Forever Quest Log (docs/DATA.md, "The factions of Forever"). Expected, not yet seen.
-- luacheck: max line length 999
Emissary.Factions.AddQuests(2765, {
}, {
  [90647] = { name = "The Staff of the Mountain", level = 57, min = 54, zone = 2482, rep = 0, start = { name = "Ketharas", map = 2482, x = 73.3, y = 81.8 }, finish = { name = "Tiala Whitemane", map = 2482, x = 68.9, y = 50.5 } },
  [92169] = { name = "Paying Back the Pact", level = 59, min = 54, zone = 2482, rep = 150, start = { name = "Tiala Whitemane", map = 2482, x = 68.9, y = 50.5 }, finish = { name = "Tiala Whitemane", map = 2482, x = 68.9, y = 50.4 }, after = { 90647 } },
  [92833] = { name = "Ve'han's Fall", level = 60, min = 54, zone = 2482, rep = 150, start = { name = "Tiala Whitemane", map = 2482, x = 68.9, y = 50.5 }, finish = { name = "Tiala Whitemane", map = 2482, x = 68.9, y = 50.4 }, after = { 92169 } },
  [93127] = { name = "Summit Sentries", level = 60, min = 54, zone = 2482, rep = 0, start = { name = "Tiala Whitemane", map = 2482, x = 68.9, y = 50.4 }, finish = { name = "Tiala Whitemane", map = 2482, x = 68.9, y = 50.5 } },
  [93314] = { name = "The Gods of the Summit", level = 60, min = 60, rep = 200 },
  [93521] = { name = "Challenger of the Gods", level = 60, min = 57, zone = 2482, rep = 50, start = { name = "Bookshelf", map = 2482, x = 76.9, y = 35.4, object = true }, finish = { name = "Tiala Whitemane", map = 2482, x = 68.9, y = 50.4 } },
  [93848] = { name = "Work Well Done", level = 60, min = 54, zone = 2482, rep = 150, start = { name = "Tiala Whitemane", map = 2482, x = 68.9, y = 50.5 }, finish = { name = "Ketharas", map = 2482, x = 73.3, y = 81.7 }, after = { 92833 } },
  [99670] = { name = "Return to Jereman", level = 60, min = 54, zone = 2482, rep = 150, start = { name = "Tiala Whitemane", map = 2482, x = 68.9, y = 50.5 }, finish = { name = "Jereman", map = 2482, x = 41.6, y = 45.6 }, after = { 93127 } },
})
