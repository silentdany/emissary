-- The Gelkis centaurs of Desolace. Fields and sources: docs/DATA.md. Their quests: GelkisQuests.lua.
-- At war with the Magram: each Magram killed pays 20 points here, until Honored,
-- and costs 100 points there. We cannot please both.
-- Places and points of the creatures: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0.
-- Totems, which every centaur carries, pay to the end. Who takes them: ForeverDB.net
-- (https://foreverdb.net), GPL-3.0. What they pay: players' guides, for the client does not say it.
local ID, OTHER, DESOLACE, TOTEM = 92, 93, 1443, 254432

local molkar = { name = "Molkar", map = DESOLACE, x = 35.6, y = 92.2 }
local pentigast = { name = "Captain Pentigast", map = DESOLACE, x = 66.7, y = 10.9 }
local gurda = { name = "Gurda Wildmane", map = DESOLACE, x = 56.3, y = 59.6 }

-- Each side has its own two quests before the clan takes totems. Only one clan
-- can be bought.
local function first(side, who)
  return { name = "Carved Centaur Totems", level = 40, min = 30, zone = DESOLACE, rep = 0, side = side, items = { { TOTEM, 5 } },
    start = who, finish = who }
end
local function friendship(side, who, after, other)
  return { name = "Buying Friendship: Gelkis", level = 45, min = 30, zone = DESOLACE, rep = 3000, side = side, after = { after },
    excludes = { other }, start = who, finish = molkar }
end

Emissary.Factions.Add({
  id = ID, key = "GELKIS", theme = "KALIMDOR", shelf = "WORLD", icon = "Interface\\Icons\\INV_Misc_Head_Centaur_01",
  items = { [TOTEM] = "Carved Centaur Totem" },
  donations = { once = {}, again = { 92812 }, aside = "KILLS", icon = "Interface\\Icons\\Trade_Archaeology_Vrykul_RuneStick" },
  hunt = { points = 20, cap = 9000, opens = true, prey = "MAGRAM", camps = { { map = DESOLACE, x = 69.6, y = 75.0, level = 32, top = 36 } } },
  quests = {
    [93224] = first("Alliance", pentigast),
    [93225] = first("Horde", gurda),
    [93227] = friendship("Alliance", pentigast, 93224, 93226),
    [94873] = friendship("Horde", gurda, 93225, 94872),
    [92812] = { name = "Economic Warfare", level = 60, min = 1, rep = 750, donation = true, repeatable = true, items = { { TOTEM, 5 } },
      start = molkar, finish = molkar, any = { 93227, 94873 }, standing = { ID, 3000 }, loses = { OTHER, 3750 } },
  },
})
