-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/NPCs.lua, Items.lua and Gear.lua, and from table ItemSparse of the client. Written by
-- tools/rewards.lua: do not edit by hand.
-- luacheck: max line length 999
Emissary.Factions.AddRewards(2765, {
  [255151] = { name = "Rhylin Stonethorn", map = 2482, x = 70.7, y = 51.3 },
}, {
  { item = 274379, name = "Rousing Seed Pod", at = 21000, level = 60, quality = 2, price = 100000, by = { 255151 } },
  { item = 274025, name = "Guardians of Hyjal Tabard", at = 42000, quality = 1, price = 250000, by = { 255151 } },
})
