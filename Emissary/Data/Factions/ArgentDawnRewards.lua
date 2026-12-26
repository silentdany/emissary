-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71619. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Derived from their Data/NPCs.lua, Items.lua and Gear.lua, and from table ItemSparse of the client. Written by
-- tools/rewards.lua: do not edit by hand.
-- luacheck: max line length 999
Emissary.Factions.AddRewards(529, {
  [10856] = { name = "Argent Quartermaster Hasana", map = 1420, x = 83.2, y = 68.1 },
  [10857] = { name = "Argent Quartermaster Lightspark", map = 1422, x = 42.9, y = 83.8 },
  [11536] = { name = "Quartermaster Miranda Breechlock", map = 1423, x = 71.7, y = 50.2 },
}, {
  { item = 13724, name = "Enriched Manna Biscuit", at = 3000, level = 45, quality = 1, price = 6000, stack = 5, by = { 10856, 10857, 11536 } },
  { item = 13482, name = "Recipe: Transmute Air to Fire", at = 9000, quality = 2, price = 15000, skill = { 171, 275 }, by = { 10856, 10857, 11536 } },
  { item = 22014, name = "Hallowed Brazier", at = 9000, quality = 1, price = 1333333, by = { 10856, 10857, 11536 } },
  { item = 19328, name = "Pattern: Dawn Treaders", at = 9000, quality = 1, price = 22000, skill = { 165, 265 }, by = { 10856, 10857, 11536 } },
  { item = 19216, name = "Pattern: Argent Boots", at = 9000, quality = 1, price = 22000, skill = { 197, 255 }, by = { 10856, 10857, 11536 } },
  { item = 19203, name = "Plans: Girdle of the Dawn", at = 9000, quality = 1, price = 22000, skill = { 164, 265 }, by = { 10856, 10857, 11536 } },
  { item = 19442, name = "Formula: Powerful Anti-Venom", at = 9000, quality = 1, price = 100000, skill = { 129, 300 }, by = { 10856, 10857, 11536 } },
  { item = 19446, name = "Formula: Enchant Bracer - Mana Regeneration", at = 9000, quality = 1, price = 30000, skill = { 333, 290 }, by = { 10856, 10857, 11536 } },
  { item = 18171, name = "Arcane Mantle of the Dawn", at = 21000, quality = 2, price = 100000, by = { 10857, 11536 }, note = "RANK" },
  { item = 18169, name = "Flame Mantle of the Dawn", at = 21000, quality = 2, price = 100000, by = { 10857, 11536 }, note = "RANK" },
  { item = 18170, name = "Frost Mantle of the Dawn", at = 21000, quality = 2, price = 100000, by = { 10857, 11536 }, note = "RANK" },
  { item = 18172, name = "Nature Mantle of the Dawn", at = 21000, quality = 2, price = 100000, by = { 10857, 11536 }, note = "RANK" },
  { item = 18173, name = "Shadow Mantle of the Dawn", at = 21000, quality = 2, price = 100000, by = { 10857, 11536 }, note = "RANK" },
  { item = 13810, name = "Blessed Sunfruit", at = 21000, level = 45, quality = 1, price = 6000, stack = 5, by = { 10856, 10857, 11536 } },
  { item = 13813, name = "Blessed Sunfruit Juice", at = 21000, level = 45, quality = 1, price = 6000, stack = 5, by = { 10856, 10857, 11536 } },
  { item = 19329, name = "Pattern: Golden Mantle of the Dawn", at = 21000, quality = 1, price = 40000, skill = { 165, 295 }, by = { 10856, 10857, 11536 } },
  { item = 19217, name = "Pattern: Argent Shoulders", at = 21000, quality = 1, price = 40000, skill = { 197, 290 }, by = { 10856, 10857, 11536 } },
  { item = 19205, name = "Plans: Gloves of the Dawn", at = 21000, quality = 1, price = 40000, skill = { 164, 300 }, by = { 10856, 10857, 11536 } },
  { item = 19447, name = "Formula: Enchant Bracer - Healing", at = 21000, quality = 1, price = 60000, skill = { 333, 300 }, by = { 10856, 10857, 11536 } },
  { item = 18182, name = "Chromatic Mantle of the Dawn", at = 42000, quality = 2, quest = { 5524, "Chromatic Mantle of the Dawn" }, note = "RANK" },
})
