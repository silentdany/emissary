-- The Wintersaber Trainers. Fields and sources: docs/DATA.md.
-- One elf in the snow, three quests, again and again, and a saber at the end.
-- Data: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0, quests 4970, 5201 and
-- 5981, at the rate of Forever. ForeverDB.net only has the first one.
local ID, WINTERSPRING = 589, 1452
local WHITE_TIGER = "Interface\\Icons\\Ability_Mount_WhiteTiger"

local rivern = { name = "Rivern Frostwind", map = WINTERSPRING, x = 49.9, y = 9.8 }

local function task(name, quest)
  quest.name, quest.level, quest.min, quest.zone, quest.rep = name, 60, 58, WINTERSPRING, 50
  quest.repeatable, quest.start, quest.finish = true, rivern, rivern
  return quest
end

Emissary.Factions.Add({
  id = ID, key = "WINTERSABER", side = "Alliance", theme = "WINTERSABER",
  items = { [12622] = "Shardtooth Meat", [12623] = "Chillwind Meat" },
  rounds = { 4970, 5201, 5981 },
  mount = {
    animal = "FROSTSABER", icon = WHITE_TIGER, standing = 42000, natives = {}, level = { FAST = 60 },
    costs = {
      { key = "APPRENTICE", spell = 33388, price = 1000000, discount = "HOME", icon = "Interface\\Icons\\Spell_Nature_Swiftness" },
      { key = "JOURNEYMAN", spell = 33391, price = 10000000, discount = "HOME", icon = "Interface\\Icons\\Ability_Mount_Charger" },
      { key = "FROSTSABER", item = 13086, price = 2000000, discount = ID, place = rivern },
    },
  },
  quests = {
    [4970] = task("Frostsaber Provisions", { items = { { 12622, 5 }, { 12623, 5 } } }),
    [5201] = task("Winterfall Intrusion", { kills = { { 7439, 5 }, { 7438, 5 } }, standing = { ID, 1500 } }),
    [5981] = task("Rampaging Giants", { kills = { { 7428, 4 }, { 7429, 4 } }, standing = { ID, 9000 }, kind = "GROUP" }),
  },
})
