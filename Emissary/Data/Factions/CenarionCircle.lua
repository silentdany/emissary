-- The Cenarion Circle. Fields and sources: docs/DATA.md. Its other quests: CenarionCircleQuests.lua.
-- Open to both sides, no mount. The Twilight's Hammer of Silithus pays a little
-- for each one killed, until Revered. The texts they carry pay to the end.
-- Places and points of the creatures, and quest 8319: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0.
local ID, SILITHUS, TEXT = 609, 1451, 20404

local bor = { name = "Bor Wildmane", map = SILITHUS, x = 48.6, y = 37.8 }

Emissary.Factions.Add({
  id = ID, key = "CENARION", theme = "HYJAL", shelf = "WORLD", icon = "Interface\\Icons\\Achievement_Reputation_GuardiansofCenarius",
  items = { [TEXT] = "Encrypted Twilight Text" },
  donations = { once = {}, again = { 8319 }, icon = "Interface\\Icons\\INV_Misc_Book_11" },
  hunt = {
    points = 5, cap = 21000, prey = "TWILIGHT",
    camps = {
      { map = SILITHUS, x = 39.4, y = 44.7, level = 58, top = 60 },
      { map = SILITHUS, x = 25.9, y = 33.6, level = 58, top = 60 },
      { map = SILITHUS, x = 18.6, y = 84.2, level = 58, top = 60 },
    },
  },
  quests = {
    [8319] = { name = "Encrypted Twilight Texts", level = 60, min = 57, zone = SILITHUS, rep = 100, donation = true, repeatable = true,
      items = { { TEXT, 10 } }, start = bor, finish = bor, after = { 8318 } },
  },
})
