-- Timbermaw Hold. Fields and sources: docs/DATA.md. Its other quests: TimbermawQuests.lua.
-- The last furbolgs with a clear mind, open to both sides once they trust us:
-- we start Hostile. They want the other furbolgs dead. Each one killed pays
-- until Revered; the feathers and beads they wear pay to the end.
-- Places and points of the creatures: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0.
local ID, FELWOOD, WINTERSPRING = 576, 1448, 1452
local FEATHER, BEADS = 21377, 21383

local nafien = { name = "Nafien", map = FELWOOD, x = 64.8, y = 8.1 }
local salfa = { name = "Salfa", map = WINTERSPRING, x = 27.7, y = 34.5 }

local function trophies(name, level, min, item, who, before)
  return { name = name, level = level, min = min, rep = 50, donation = true, repeatable = true,
    items = { { item, 5 } }, start = who, finish = who, any = { before } }
end

Emissary.Factions.Add({
  id = ID, key = "TIMBERMAW", theme = "TIMBERMAW",
  items = { [FEATHER] = "Deadwood Headdress Feather", [BEADS] = "Winterfall Spirit Beads" },
  donations = { once = {}, again = { 8467, 8469 }, bound = true, aside = "KILLS", icon = "Interface\\Icons\\INV_Feather_13" },
  hunt = {
    points = 5, cap = 21000, prey = "FURBOLG",
    camps = { -- from the weakest to the strongest
      { map = FELWOOD, x = 47.9, y = 90.9, level = 48, top = 50 },
      { map = FELWOOD, x = 62.1, y = 8.9, level = 53, top = 55 },
      { map = WINTERSPRING, x = 32.4, y = 36.7, level = 53, top = 56 },
      { map = WINTERSPRING, x = 67.1, y = 37.1, level = 55, top = 58 },
    },
  },
  quests = {
    [8467] = trophies("Feathers for Nafien", 55, 45, FEATHER, nafien, 8461),
    [8469] = trophies("Beads for Salfa", 56, 50, BEADS, salfa, 8464),
  },
})
