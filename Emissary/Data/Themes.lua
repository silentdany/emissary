-- The look of a people, from the images of the client: nothing is drawn by us.
-- painting and crest are cut in squares by the game (columns, rows; tile when
-- they are not of 256 pixels; no columns when in one piece). view is the part of
-- the painting we show, in its own pixels, and sky what is seen through its holes.
-- tall is the height of a piece that is not a square. A crest may be an icon:
-- a theme without any is lent to several factions, each with its own icon.
local E = Emissary

local CREDITS = "Interface\\Glues\\Credits\\"
local PLACES = "Interface\\Glues\\Models\\" -- behind the characters, when we create one
local LOADING = "Interface\\Glues\\LoadingScreens\\"
local FOREVER = "Interface\\Glues\\LoadingScreens\\Camelot160\\Main\\"
-- The recent loading screens: 2992 by 1684, empty above and below. Those of
-- Forever are of this kind.
local function wide(file, top)
  return { file = file, tile = 2992, tall = 1684, view = { 0, top, 2992, top + 612 } }
end
-- The older ones: 4 by 3, stored as a square.
local function square(file, top, tile)
  tile = tile or 2048
  return { file = file, tile = tile, view = { 0, top, tile, top + math.floor(tile * 0.273) } }
end
local BOTH = "Interface\\WorldStateFrame\\ColumnIcon-FlagCapture2"

E.Themes = {
  NIGHT_ELF = {
    painting = { file = CREDITS .. "Darnasis", columns = 3, rows = 2, view = { 0, 165, 640, 290 } },
    crest = { file = CREDITS .. "Nightelfcrest", columns = 2, rows = 2 },
    backdrop = "Artifacts-Druid-BG",
    flag = "Interface\\WorldStateFrame\\AllianceFlag",
    icon = "Interface\\Icons\\Achievement_Zone_Darnassus",
    bar = { 0.47, 0.27, 0.66 },
    glow = { 0.78, 0.66, 1.00 },
  },
  HUMAN = {
    painting = { file = PLACES .. "UI_Human\\HU_0", columns = 3, rows = 2, tile = 512, view = { 0, 196, 1536, 510 },
      sky = PLACES .. "UI_Human\\Large_Human_Background_Sky_01" },
    crest = { file = CREDITS .. "Acrest", columns = 2, rows = 2 },
    backdrop = "Artifacts-Shaman-BG",
    flag = "Interface\\WorldStateFrame\\AllianceFlag",
    icon = "Interface\\Icons\\Spell_Arcane_TeleportStormWind",
    bar = { 0.20, 0.40, 0.75 },
    glow = { 0.55, 0.75, 1.00 },
  },
  DWARF = {
    painting = { file = PLACES .. "UI_Dwarf\\UI_dwarf_BG0", columns = 3, rows = 2, tile = 512, view = { 0, 196, 1536, 510 } },
    crest = { file = CREDITS .. "DwarfCrest", columns = 2, rows = 2 },
    backdrop = "Artifacts-Warrior-BG",
    flag = "Interface\\WorldStateFrame\\AllianceFlag",
    icon = "Interface\\Icons\\Achievement_Zone_Ironforge",
    bar = { 0.72, 0.36, 0.14 },
    glow = { 1.00, 0.75, 0.45 },
  },
  GNOME = { -- the first column of the painting is only a glow: we start after it
    painting = { file = PLACES .. "UI_Gnome\\UI_Gnome_BG0", columns = 3, rows = 2, tile = 2048,
      view = { 2048, 1010, 6144, 1848 } },
    crest = { icon = "Interface\\Icons\\Inv_Misc_Tournaments_Symbol_Gnome" },
    backdrop = "Artifacts-Priest-BG",
    flag = "Interface\\WorldStateFrame\\AllianceFlag",
    icon = "Interface\\Icons\\Inv_Misc_Tournaments_Symbol_Gnome",
    bar = { 0.10, 0.55, 0.58 },
    glow = { 0.55, 0.95, 1.00 },
  },
  ORC = {
    painting = { file = PLACES .. "UI_Horde\\Horde_0", columns = 3, rows = 2, tile = 512, view = { 0, 210, 1536, 524 },
      sky = PLACES .. "UI_Orc\\mm_orc_sky_01" },
    crest = { file = CREDITS .. "Orcshield", columns = 2, rows = 2 },
    backdrop = "Artifacts-Rogue-BG",
    flag = "Interface\\WorldStateFrame\\HordeFlag",
    icon = "Interface\\Icons\\Spell_Arcane_TeleportOrgrimmar",
    bar = { 0.62, 0.13, 0.08 },
    glow = { 1.00, 0.55, 0.40 },
  },
  TAUREN = {
    painting = { file = PLACES .. "UI_Tauren\\UI_Tauren_0", columns = 3, rows = 2, tile = 512, view = { 0, 300, 1536, 614 },
      sky = PLACES .. "UI_Tauren\\UI_TaurenSky" },
    crest = { file = CREDITS .. "Taurencrest", columns = 2, rows = 2 },
    backdrop = "Artifacts-Paladin-BG",
    flag = "Interface\\WorldStateFrame\\HordeFlag",
    icon = "Interface\\Icons\\Spell_Arcane_TeleportThunderBluff",
    bar = { 0.58, 0.40, 0.16 },
    glow = { 1.00, 0.85, 0.55 },
  },
  FORSAKEN = {
    painting = { file = CREDITS .. "TirisfallGlades", columns = 3, rows = 2, view = { 0, 110, 640, 241 } },
    crest = { file = CREDITS .. "ForsakenCrest", columns = 2, rows = 2 },
    backdrop = "Artifacts-Warlock-BG",
    flag = "Interface\\WorldStateFrame\\HordeFlag",
    icon = "Interface\\Icons\\Spell_Arcane_TeleportUnderCity",
    bar = { 0.16, 0.45, 0.30 },
    glow = { 0.60, 1.00, 0.75 },
  },
  TROLL = {
    painting = { file = CREDITS .. "TrollFacade", columns = 4, rows = 2, view = { 0, 236, 740, 387 } },
    crest = { file = CREDITS .. "TrollBanner", columns = 2, rows = 2 },
    backdrop = "Artifacts-Hunter-BG",
    flag = "Interface\\WorldStateFrame\\HordeFlag",
    icon = "Interface\\Icons\\Inv_Misc_Tournaments_Symbol_Troll",
    bar = { 0.10, 0.45, 0.48 },
    glow = { 0.55, 0.95, 0.90 },
  },
  ARGENT = { -- Stratholme in flames, a loading screen of the game: 4 by 3, stored as a square
    painting = { file = "Interface\\Glues\\LoadingScreens\\LoadScreenStrathome", tile = 2048,
      view = { 0, 660, 2048, 1219 } },
    crest = { icon = "Interface\\Icons\\Achievement_Reputation_ArgentChampion" },
    backdrop = "Artifacts-MageArcane-BG",
    flag = "Interface\\WorldStateFrame\\ColumnIcon-FlagCapture2",
    icon = "Interface\\Icons\\Achievement_Reputation_ArgentChampion",
    bar = { 0.60, 0.50, 0.20 },
    glow = { 1.00, 0.92, 0.60 },
  },
  WINTERSABER = { -- the forest of Hyjal, next to Winterspring: a loading screen, stored as a square
    painting = { file = "Interface\\Glues\\LoadingScreens\\LoadScreenHyjal", tile = 2048,
      view = { 0, 620, 2048, 1179 } },
    crest = { icon = "Interface\\Icons\\Ability_Mount_WhiteTiger" },
    backdrop = "Artifacts-Druid-BG",
    flag = "Interface\\WorldStateFrame\\AllianceFlag",
    icon = "Interface\\Icons\\Ability_Mount_WhiteTiger",
    bar = { 0.30, 0.50, 0.66 },
    glow = { 0.75, 0.92, 1.00 },
  },
  TIMBERMAW = { -- Felwood, spelled as the game does. The right of the painting is empty.
    painting = { file = CREDITS .. "Fellwood", columns = 3, rows = 2, view = { 0, 215, 656, 349 } },
    crest = { icon = "Interface\\Icons\\Achievement_Reputation_timbermaw" },
    backdrop = "Artifacts-Hunter-BG",
    flag = "Interface\\WorldStateFrame\\ColumnIcon-FlagCapture2",
    icon = "Interface\\Icons\\Achievement_Reputation_timbermaw",
    bar = { 0.36, 0.52, 0.16 },
    glow = { 0.80, 1.00, 0.55 },
  },
  SEA = {
    painting = wide(LOADING .. "Expansion09\\Main\\LoadScreen_MapPirate", 520),
    backdrop = "Artifacts-Rogue-BG", flag = BOTH, bar = { 0.55, 0.42, 0.14 }, glow = { 1.00, 0.86, 0.50 },
  },
  HYJAL = {
    painting = square(LOADING .. "LoadScreenHyjal", 620),
    backdrop = "Artifacts-Druid-BG", flag = BOTH, bar = { 0.18, 0.50, 0.28 }, glow = { 0.65, 1.00, 0.75 },
  },
  FORGE = {
    painting = square(LOADING .. "LoadScreenBlackrockDepths", 700),
    backdrop = "Artifacts-Warrior-BG", flag = BOTH, bar = { 0.72, 0.32, 0.10 }, glow = { 1.00, 0.70, 0.40 },
  },
  DIRE_MAUL = {
    painting = square(LOADING .. "LoadScreenDireMaul", 700),
    backdrop = "Artifacts-MageArcane-BG", flag = BOTH, bar = { 0.48, 0.28, 0.62 }, glow = { 0.85, 0.70, 1.00 },
  },
  MANOR = {
    painting = square(LOADING .. "LoadScreenShadowfangKeep", 760),
    backdrop = "Artifacts-Rogue-BG", flag = BOTH, bar = { 0.25, 0.38, 0.48 }, glow = { 0.65, 0.85, 1.00 },
  },
  FAIR = {
    painting = square(LOADING .. "LoadScreenDarkmoonIsland", 400, 1024),
    backdrop = "Artifacts-Warlock-BG", flag = BOTH, bar = { 0.55, 0.20, 0.55 }, glow = { 1.00, 0.65, 1.00 },
  },
  DEPTHS = {
    painting = square(LOADING .. "LoadScreenBlackfathomDeeps", 760),
    backdrop = "Artifacts-Shaman-BG", flag = BOTH, bar = { 0.12, 0.45, 0.60 }, glow = { 0.55, 0.92, 1.00 },
  },
  BATTLE = {
    painting = square(LOADING .. "LoadScreenPvpBattleground", 640),
    backdrop = "Artifacts-Warrior-BG", flag = BOTH, bar = { 0.58, 0.30, 0.18 }, glow = { 1.00, 0.78, 0.55 },
  },
  GULCH = {
    painting = square(LOADING .. "LoadScreenWarsongGulch", 640),
    backdrop = "Artifacts-Hunter-BG", flag = BOTH, bar = { 0.40, 0.42, 0.16 }, glow = { 0.92, 0.95, 0.55 },
  },
  KALIMDOR = {
    painting = wide(FOREVER .. "LoadScreen_Camelot_Kalimdor", 500),
    backdrop = "Artifacts-Paladin-BG", flag = BOTH, bar = { 0.62, 0.24, 0.12 }, glow = { 1.00, 0.68, 0.52 },
  },
  EASTERN = {
    painting = wide(FOREVER .. "LoadScreen_Camelot_EasternKingdom", 420),
    backdrop = "Artifacts-Shaman-BG", flag = BOTH, bar = { 0.18, 0.36, 0.70 }, glow = { 0.60, 0.80, 1.00 },
  },
  WILDS = {
    painting = wide(FOREVER .. "LoadScreen_Camelot_Excavation", 560),
    backdrop = "Artifacts-Hunter-BG", flag = BOTH, bar = { 0.60, 0.40, 0.12 }, glow = { 1.00, 0.85, 0.50 },
  },
  DALARAN = {
    painting = wide(FOREVER .. "LoadScreen_Camelot_Dalaran", 330),
    backdrop = "Artifacts-MageArcane-BG", flag = BOTH, bar = { 0.52, 0.24, 0.58 }, glow = { 0.95, 0.72, 1.00 },
  },
  ZEPHRAS = {
    painting = wide(FOREVER .. "LoadScreen_Camelot_ZephrasIsle", 420),
    backdrop = "Artifacts-Priest-BG", flag = BOTH, bar = { 0.14, 0.50, 0.55 }, glow = { 0.68, 1.00, 0.95 },
  },
}

-- What a faction looks like: its theme, under its own icon when it has one.
function E.Look(faction)
  local theme = E.Themes[faction.theme]
  if not faction.icon then return theme end
  return setmetatable({ icon = faction.icon, crest = { icon = faction.icon } }, { __index = theme })
end

-- An icon for each zone: those of the exploration achievements.
local ZONE = "Interface\\Icons\\Achievement_Zone_"
E.ZoneIcons = {
  [1411] = ZONE .. "Durotar", [1412] = ZONE .. "Mulgore_01", [1413] = ZONE .. "Barrens_01",
  [1416] = ZONE .. "AlteracMountains_01", [1417] = ZONE .. "ArathiHighlands_01", [1418] = ZONE .. "Badlands_01",
  [1419] = ZONE .. "BlastedLands_01", [1420] = ZONE .. "TirisfalGlades_01", [1421] = ZONE .. "Silverpine_01",
  [1422] = ZONE .. "WesternPlaguelands_01", [1423] = ZONE .. "EasternPlaguelands", [1424] = ZONE .. "HillsbradFoothills",
  [1425] = ZONE .. "Hinterlands_01", [1426] = ZONE .. "DunMorogh", [1427] = ZONE .. "SearingGorge_01",
  [1428] = ZONE .. "BurningSteppes_01", [1429] = ZONE .. "ElwynnForest", [1430] = ZONE .. "DeadwindPass",
  [1431] = ZONE .. "Duskwood", [1432] = ZONE .. "LochModan", [1433] = ZONE .. "RedridgeMountains",
  [1434] = ZONE .. "Stranglethorn_01", [1435] = ZONE .. "SwampSorrows_01", [1436] = ZONE .. "WestFall_01",
  [1437] = ZONE .. "Wetlands_01", [1438] = ZONE .. "Darnassus", [1439] = ZONE .. "Darkshore_01",
  [1440] = ZONE .. "Ashenvale_01", [1441] = ZONE .. "ThousandNeedles_01", [1442] = ZONE .. "Stonetalon_01",
  [1443] = ZONE .. "Desolace", [1444] = ZONE .. "Feralas", [1445] = ZONE .. "DustwallowMarsh",
  [1446] = ZONE .. "Tanaris_01", [1447] = ZONE .. "Azshara_01", [1448] = ZONE .. "Felwood",
  [1449] = ZONE .. "UnGoroCrater_01", [1450] = "Interface\\Icons\\Spell_Nature_Regeneration", [1451] = ZONE .. "Silithus_01",
  [1452] = ZONE .. "Winterspring",
  [1453] = "Interface\\Icons\\Spell_Arcane_TeleportStormWind", [1455] = ZONE .. "Ironforge", [1457] = ZONE .. "Darnassus",
  [1454] = "Interface\\Icons\\Spell_Arcane_TeleportOrgrimmar", [1456] = "Interface\\Icons\\Spell_Arcane_TeleportThunderBluff",
  [1458] = "Interface\\Icons\\Spell_Arcane_TeleportUnderCity",
}
E.ZONE_ICON = "Interface\\Icons\\INV_Misc_Map_01"
