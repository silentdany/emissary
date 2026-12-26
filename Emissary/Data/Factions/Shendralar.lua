-- The Shen'dralar. Fields and sources: docs/DATA.md. Its other quests: ShendralarQuests.lua.
-- The library of Dire Maul, open to both sides. After the book of our class, only
-- the librams pay again, and each one takes rare things along.
local LYDROS = { name = "Lorekeeper Lydros" }
local DIAMOND, SHARD, HEROES, SHADOW, STITCHING = 18335, 14344, 12938, 12753, 12735

local function libram(name, items)
  return { name = name, level = 60, min = 54, rep = 200, kind = "DUNGEON", donation = true, repeatable = true, items = items,
    start = LYDROS, finish = LYDROS, any = { 7481, 7482 } }
end

Emissary.Factions.Add({
  id = 809, key = "SHENDRALAR", theme = "DIRE_MAUL", shelf = "WORLD", icon = "Interface\\Icons\\INV_Misc_Book_11",
  items = { [18332] = "Libram of Rapidity", [18333] = "Libram of Focus", [18334] = "Libram of Protection",
    [DIAMOND] = "Pristine Black Diamond", [SHARD] = "Large Brilliant Shard", [HEROES] = "Blood of Heroes",
    [SHADOW] = "Skin of Shadow", [STITCHING] = "Frayed Abomination Stitching" },
  donations = { once = {}, again = { 7485, 7483, 7484 }, bound = true, icon = "Interface\\Icons\\INV_Misc_Book_13" },
  quests = {
    [7483] = libram("Libram of Rapidity", { { 18332, 1 }, { DIAMOND, 1 }, { SHARD, 2 }, { HEROES, 2 } }),
    [7484] = libram("Libram of Focus", { { 18333, 1 }, { DIAMOND, 1 }, { SHARD, 4 }, { SHADOW, 2 } }),
    [7485] = libram("Libram of Protection", { { 18334, 1 }, { DIAMOND, 1 }, { SHARD, 2 }, { STITCHING, 1 } }),
  },
})
