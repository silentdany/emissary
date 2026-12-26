-- What the capitals of the Alliance have in common: the same four gifts of
-- cloth, then runecloth again and again, and the same two lessons of riding.
-- Each file of Data/Factions says who, where and which quests.
local Capital = {}
Emissary.Capital = Capital

local WOOL, SILK, MAGEWEAVE, RUNECLOTH = 2592, 4306, 4338, 14047

Capital.CLOTH = { [WOOL] = "Wool Cloth", [SILK] = "Silk Cloth", [MAGEWEAVE] = "Mageweave Cloth", [RUNECLOTH] = "Runecloth" }

-- `ids`: wool, silk, mageweave, runecloth, runecloth again.
function Capital.Donations(person, ids)
  local quests = {}
  local function gift(index, name, min, rep, item, count, after)
    quests[ids[index]] = { name = name, level = 60, min = min, zone = person.map, rep = rep, donation = true,
      items = { { item, count } }, start = person, finish = person, after = after }
  end
  gift(1, "A Donation of Wool", 12, 150, WOOL, 60)
  gift(2, "A Donation of Silk", 26, 150, SILK, 60)
  gift(3, "A Donation of Mageweave", 40, 150, MAGEWEAVE, 60)
  gift(4, "A Donation of Runecloth", 50, 150, RUNECLOTH, 60, { ids[1], ids[2], ids[3] })
  gift(5, "Additional Runecloth", 50, 50, RUNECLOTH, 20, { ids[4] })
  quests[ids[5]].repeatable = true
  return quests
end

-- The mount: two lessons any trainer gives, the one of the animal, then the
-- animal. `o`: animal, faction, races, spell, icon, trainer, seller, slow, fast.
-- Copper. No file of the client holds the price of a lesson: `unsure` says so.
function Capital.Mount(o)
  return {
    animal = o.animal, icon = o.icon, standing = 42000, natives = o.races, level = { SLOW = 40, FAST = 60 },
    costs = {
      { key = "APPRENTICE", spell = 33388, price = 1000000, discount = "HOME",
        icon = "Interface\\Icons\\Spell_Nature_Swiftness" },
      { key = "JOURNEYMAN", spell = 33391, price = 10000000, discount = "HOME", kind = "FAST",
        icon = "Interface\\Icons\\Ability_Mount_Charger" },
      { key = "RIDING_" .. o.animal, spell = o.spell, price = 1000000, unsure = true, discount = o.faction, foreign = true,
        place = o.trainer, icon = o.icon },
      { key = o.animal, item = o.slow, price = 200000, discount = o.faction, kind = "SLOW", place = o.seller },
      { key = o.animal, item = o.fast, price = 2000000, discount = o.faction, kind = "FAST", place = o.seller },
    },
  }
end
