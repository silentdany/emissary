-- The Cenarion Circle. Fields and sources: docs/DATA.md. Its quests: CenarionCircleQuests.lua.
-- Open to both sides, no mount. The Twilight's Hammer of Silithus pays a little for
-- each one killed, until Revered. Nothing goes further: the game does not know the
-- hand-in of the texts they carry (8319).
-- Places and points of the creatures: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0.
local SILITHUS = 1451

Emissary.Factions.Add({
  id = 609, key = "CENARION", theme = "HYJAL", shelf = "WORLD", icon = "Interface\\Icons\\Achievement_Reputation_GuardiansofCenarius",
  items = {},
  hunt = {
    points = 5, cap = 21000, prey = "TWILIGHT",
    camps = {
      { map = SILITHUS, x = 39.4, y = 44.7, level = 58, top = 60 },
      { map = SILITHUS, x = 25.9, y = 33.6, level = 58, top = 60 },
      { map = SILITHUS, x = 18.6, y = 84.2, level = 58, top = 60 },
    },
  },
  quests = {},
})
