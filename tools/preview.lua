-- Draws the window as a web page, from the fake client of the tests: a look at
-- the layout and at texts that do not fit, without the game.
--
--   lua5.1 tools/preview.lua [art folder] [catalogue] [locale] > preview.html
--
-- The art is Blizzard's and never committed: without the folder, plain colors.
-- tools/preview_art.py fills it. Open the page through a local web server, or the
-- browser hides the tinted images. The catalogue is a folder with the tables
-- Item, Items_enUS, Items_frFR (ItemSparse in each language) and
-- ManifestInterfaceData of the client: it names the rewards and their icons.
-- With a locale, that one alone: both may be drawn at the same time.
package.path = "./?.lua;./spec/?.lua;" .. package.path
local Stub = require("helpers.wow_stub")
local People = require("helpers.people")
local art = arg[1]

local FONTS = { GameFontNormal = 12, GameFontHighlight = 12, GameFontNormalSmall = 10, QuestTitleFont = 18 }
local ICONS = {
  [2592] = "Interface\\Icons\\INV_Fabric_Wool_01", [4306] = "Interface\\Icons\\INV_Fabric_Silk_01",
  [4338] = "Interface\\Icons\\INV_Fabric_Mageweave_01", [14047] = "Interface\\Icons\\INV_Fabric_PurpleFire_01",
  [5665] = "Interface\\Icons\\Ability_Mount_BlackDireWolf", [18796] = "Interface\\Icons\\Ability_Mount_BlackDireWolf",
  [15277] = "Interface\\Icons\\Ability_Mount_Kodo_03", [18795] = "Interface\\Icons\\Ability_Mount_Kodo_03",
  [13331] = "Interface\\Icons\\Ability_Mount_Undeadhorse", [18791] = "Interface\\Icons\\Ability_Mount_Undeadhorse",
  [8588] = "Interface\\Icons\\Ability_Mount_Raptor", [18788] = "Interface\\Icons\\Ability_Mount_Raptor",
  [5656] = "Interface\\Icons\\Ability_Mount_RidingHorse", [18777] = "Interface\\Icons\\Ability_Mount_RidingHorse",
  [5872] = "Interface\\Icons\\Ability_Mount_MountainRam", [18786] = "Interface\\Icons\\Ability_Mount_MountainRam",
  [8595] = "Interface\\Icons\\Ability_Mount_MechaStrider", [18772] = "Interface\\Icons\\Ability_Mount_MechaStrider",
  [12840] = "Interface\\Icons\\INV_Jewelry_Talisman_14", [12841] = "Interface\\Icons\\INV_Jewelry_Talisman_13",
  [12843] = "Interface\\Icons\\INV_Jewelry_Talisman_12", [12844] = "Interface\\Icons\\INV_Jewelry_Talisman_08",
  [21377] = "Interface\\Icons\\INV_Feather_13", [21383] = "Interface\\Icons\\INV_Jewelry_Amulet_05",
  [18766] = "Interface\\Icons\\Ability_Mount_WhiteTiger",
  [20404] = "Interface\\ICONS\\INV_MISC_NOTE_06",
  [18332] = "Interface\\ICONS\\INV_Misc_Book_02", [18333] = "Interface\\ICONS\\INV_Misc_Book_04",
  [18334] = "Interface\\ICONS\\INV_Misc_Book_11", [18335] = "Interface\\ICONS\\INV_Misc_Gem_02",
  [14344] = "Interface\\ICONS\\INV_Enchant_ShardBrilliantLarge", [12938] = "Interface\\ICONS\\INV_Potion_33",
  [12753] = "Interface\\ICONS\\INV_Misc_ShadowEgg", [12735] = "Interface\\ICONS\\INV_Misc_Pelt_Boar_Ruin_03",
  [11404] = "Interface\\ICONS\\INV_Misc_Eye_01", [15994] = "Interface\\ICONS\\INV_Gizmo_04",
  [16885] = "Interface\\ICONS\\INV_Box_03", [9259] = "Interface\\ICONS\\INV_Jewelry_Necklace_09",
  [18956] = "Interface\\ICONS\\INV_Enchant_DustSoul", [18958] = "Interface\\ICONS\\INV_Stone_02",
  [20558] = "Interface\\ICONS\\INV_Misc_Rune_07", [20559] = "Interface\\ICONS\\INV_Jewelry_Amulet_07",
  [20560] = "Interface\\ICONS\\INV_Jewelry_Necklace_21",
  [258771] = "Interface\\ICONS\\INV_Misc_Ear_NightElf_01", [263439] = "Interface\\ICONS\\INV_Jewelcrafting_DragonsEye02",
  [264360] = "Interface\\ICONS\\INV_Misc_Food_14", [264361] = "Interface\\ICONS\\INV_Misc_Food_14",
  [274895] = "Interface\\ICONS\\INV_Misc_Rune_14", [274964] = "Interface\\ICONS\\INV_Elemental_Primal_Mana",
  [13086] = "Interface\\Icons\\Ability_Mount_WhiteTiger", [8629] = "Interface\\Icons\\Ability_Mount_BlackPanther",
}
local MAPS = {
  frFR = { "Teldrassil", "Berceau-de-l'Hiver",
    [1411] = "Durotar", [1412] = "Mulgore", [1413] = "Les Tarides", [1416] = "Montagnes d'Alterac", [1417] = "Hautes-terres d'Arathi",
    [1418] = "Terres ingrates", [1419] = "Terres foudroyées", [1420] = "Clairières de Tirisfal",
    [1421] = "Forêt des Pins argentés", [1422] = "Maleterres de l’ouest",
    [1423] = "Maleterres de l'est", [1424] = "Contreforts de Hautebrande", [1425] = "Les Hinterlands",
    [1426] = "Dun Morogh", [1427] = "Gorge des Vents brûlants",
    [1428] = "Steppes ardentes", [1429] = "Forêt d'Elwynn", [1431] = "Bois de la Pénombre", [1432] = "Loch Modan", [1433] = "Les Carmines",
    [1434] = "Vallée de Strangleronce", [1435] = "Marais des Chagrins", [1436] = "Marche de l'Ouest", [1437] = "Les Paluns", [1438] = "Teldrassil",
    [2482] = "Mont Hyjal", [2521] = "Île de Zéphras", [2548] = "Rives Claires", [2652] = "Shen’dralas",
    [1439] = "Sombrivage", [1440] = "Orneval", [1441] = "Mille pointes", [1442] = "Les Serres-Rocheuses", [1443] = "Désolace",
    [1444] = "Féralas", [1445] = "Marécage d'Âprefange", [1446] = "Tanaris", [1447] = "Azshara", [1448] = "Gangrebois",
    [1430] = "Défilé de Deuillevent", [1449] = "Cratère d'Un'Goro", [1450] = "Reflet-de-Lune", [1451] = "Silithus",
    [1452] = "Berceau-de-l’Hiver", [1453] = "Hurlevent", [1454] = "Orgrimmar", [1455] = "Forgefer", [1456] = "Thunder Bluff",
    [1457] = "Darnassus", [1458] = "Fossoyeuse", [1459] = "Vallée d'Alterac" },
  enUS = { "Teldrassil", "Winterspring",
    [1411] = "Durotar", [1412] = "Mulgore", [1413] = "The Barrens", [1416] = "Alterac Mountains", [1417] = "Arathi Highlands",
    [1418] = "Badlands", [1419] = "Blasted Lands", [1420] = "Tirisfal Glades", [1421] = "Silverpine Forest", [1422] = "Western Plaguelands",
    [1423] = "Eastern Plaguelands", [1424] = "Hillsbrad Foothills", [1425] = "The Hinterlands", [1426] = "Dun Morogh", [1427] = "Searing Gorge",
    [1428] = "Burning Steppes", [1429] = "Elwynn Forest", [1431] = "Duskwood", [1432] = "Loch Modan", [1433] = "Redridge Mountains",
    [1434] = "Stranglethorn Vale", [1435] = "Swamp of Sorrows", [1436] = "Westfall", [1437] = "Wetlands", [1438] = "Teldrassil",
    [2482] = "Mount Hyjal", [2521] = "Zephras Isle", [2548] = "Riverglades", [2652] = "Shen'dralas",
    [1439] = "Darkshore", [1440] = "Ashenvale", [1441] = "Thousand Needles", [1442] = "Stonetalon Mountains", [1443] = "Desolace",
    [1444] = "Feralas", [1445] = "Dustwallow Marsh", [1446] = "Tanaris", [1447] = "Azshara", [1448] = "Felwood",
    [1430] = "Deadwind Pass", [1449] = "Un'Goro Crater", [1450] = "Moonglade", [1451] = "Silithus",
    [1452] = "Winterspring", [1453] = "Stormwind City", [1454] = "Orgrimmar", [1455] = "Ironforge", [1456] = "Thunder Bluff",
    [1457] = "Darnassus", [1458] = "Undercity", [1459] = "Alterac Valley" },
}
local ITEMS = { frFR = { [2592] = "Etoffe de laine", [4306] = "Etoffe de soie", [4338] = "Etoffe de tisse-mage", [14047] = "Etoffe runique",
  [11040] = "Fibre d'aurore",
    [12622] = "Viande de Croc acéré", [12623] = "Viande de Noroît", [12840] = "Pierre du Fléau des serviteurs", [12841] = "Pierre du Fléau des envahisseurs",
  [12843] = "Pierre du Fléau des corrupteurs", [12844] = "Marque de valeur de l'Aube d'argent",
    [21377] = "Coiffure de plumes mort-bois", [21383] = "Perles d'esprit tombe-hiver",
  [20404] = "Texte du crépuscule crypté", [18332] = "Libram de rapidité",
  [18333] = "Libram de focalisation", [18334] = "Libram de protection", [18335] = "Diamant noir parfait",
  [14344] = "Grand éclat brillant", [12938] = "Sang des héros", [12753] = "Peau des ombres",
  [12735] = "Couture d'Abomination effilochée", [11404] = "Oeil de chauve-souris maléfique", [15994] = "Rouage en thorium",
  [16885] = "Coffret lourd", [9259] = "Collier tribal troll", [18956] = "Résidus de miniaturisation",
  [18958] = "Noyau d'élémentaire d'eau", [20558] = "Marque d'honneur du goulet des Chanteguerres",
  [20559] = "Marque d'honneur du bassin d'Arathi", [20560] = "Marque d'honneur de la vallée d'Alterac",
  [258771] = "Oreille de sectateur al'aketh", [263439] = "Perles tribales mort-bois", [264360] = "Viande de dimeurtrodon",
  [264361] = "Viande de pterreurdactyle", [274895] = "Marque d'honneur des îles des Sombrelances", [274964] = "Granule de magie instable",
} }

-- What the client says of the rewards, when we have its tables.
local KINDS = {}
local SLOTS = {
  enUS = { [1] = "Head", [2] = "Neck", [3] = "Shoulder", [6] = "Waist", [7] = "Legs", [8] = "Feet", [9] = "Wrist", [10] = "Hands", [11] = "Finger",
    [12] = "Trinket", [16] = "Back", [19] = "Tabard", [23] = "Held In Off-hand" },
  frFR = { [1] = "Tête", [2] = "Cou", [3] = "Épaule", [6] = "Taille", [7] = "Jambes", [8] = "Pieds", [9] = "Poignets", [10] = "Mains", [11] = "Doigt",
    [12] = "Bijou", [16] = "Dos", [19] = "Tabard", [23] = "Tenu(e) en main gauche" },
}
local WORDS_OF = {
  enUS = { [2] = { [0] = "One-Handed Axes", "Two-Handed Axes", "Bows", "Guns", "One-Handed Maces", "Two-Handed Maces", "Polearms", "One-Handed Swords",
    "Two-Handed Swords", [10] = "Staves", [13] = "Fist Weapons", [15] = "Daggers", [18] = "Crossbows", [19] = "Wands" },
    [4] = { "Cloth", "Leather", "Mail", "Plate", "Cosmetic", [6] = "Shields" },
    [9] = { "Leatherworking", "Tailoring", "Engineering", "Blacksmithing", "Cooking", "Alchemy", "First Aid", "Enchanting" } },
  frFR = { [2] = { [0] = "Haches à une main", "Haches à deux mains", "Arcs", "Armes à feu", "Masses à une main", "Masses à deux mains", "Armes d'hast",
    "Epées à une main", "Epées à deux mains", [10] = "Bâtons", [13] = "Armes de pugilat", [15] = "Dagues", [18] = "Arbalètes", [19] = "Baguettes" },
    [4] = { "Tissu", "Cuir", "Mailles", "Plaques", "Cosmétique", [6] = "Boucliers" },
    [9] = { "Travail du cuir", "Couture", "Ingénierie", "Forge", "Cuisine", "Alchimie", "Secourisme", "Enchantement" } },
}

-- id -> the fields of its line, for a table without quotes in what we read.
local function rows(name, wanted, read)
  local file = arg[2] and io.open(arg[2] .. "/" .. name .. ".csv")
  if not file then return end
  for line in file:lines() do
    local id = tonumber(line:match("^(%d+),"))
    if id and wanted[id] then read(id, line:gsub("\r$", "")) end
  end
  file:close()
end

local function learn()
  local E = Stub.New({}):Load()
  local wanted, pictures = {}, {}
  for _, faction in ipairs(E.Factions.list) do
    for _, reward in ipairs(faction.rewards or {}) do
      wanted[reward.item] = true
      if reward.cost then wanted[reward.cost[1]] = true end
    end
    for _, id in ipairs(faction.battle and faction.battle.quests or {}) do
      for _, item in ipairs(faction.quests[id].items or {}) do wanted[item[1]] = true end
    end
  end
  rows("Item", wanted, function(id, line)
    local class, sub, slot, icon = line:match("^%d+,(%d+),(%d+),%-?%d+,(%d+),%d+,%d+,%-?%d+,(%d+)")
    KINDS[id], pictures[tonumber(icon)] = { tonumber(class), tonumber(sub), tonumber(slot), tonumber(icon) }, true
  end)
  local paths = {}
  rows("ManifestInterfaceData", pictures, function(id, line)
    local path, name = line:match("^%d+,([^,]+),(.+)%.%a+$")
    paths[id] = path .. name
  end)
  for id, kind in pairs(KINDS) do ICONS[id] = ICONS[id] or paths[kind[4]] end
  for _, locale in ipairs({ "enUS", "frFR" }) do
    ITEMS[locale] = ITEMS[locale] or {}
    rows("Items_" .. locale, wanted, function(id, line)
      -- ID, Description, Display3, Display2, Display1, Display
      local rest = line:gsub('^%d+,', "")
      rest = rest:gsub('^"[^"]*"', ""):gsub("^[^,]*,,,,", "")
      ITEMS[locale][id] = ITEMS[locale][id] or rest:match('^"(.-)"[,]') and rest:match('^"(.-)",'):gsub('""', '"') or rest:match("^([^,]+)")
    end)
  end
end

local function kinds(locale)
  local out = {}
  for id, kind in pairs(KINDS) do
    local class, sub, slot = kind[1], kind[2], kind[3]
    local name = slot == 16 and "INVTYPE_CLOAK" or "INVTYPE_" .. slot
    _G[name] = SLOTS[locale][slot] or ""
    out[id] = { "", (WORDS_OF[locale][class] or {})[sub] or "", name, class, sub }
  end
  return out
end

-- Where we start with those that do not start at 0, and what the game says of one.
local STARTS = { [21] = 500, [2827] = 500, [92] = 2000, [93] = 2000, [87] = -6500, [2747] = -3400 }
local WORDS = {
  enUS = { [2740] = "Here stand the words of the game about this faction, in a sentence or two, as its own window shows them." },
  frFR = { [2740] = "Ici se tiennent les mots du jeu sur cette faction, en une phrase ou deux, comme les montre sa propre fenêtre." },
}

local out = {}
local function css(c, a) return ("rgba(%d,%d,%d,%s)"):format(c[1] * 255, c[2] * 255, c[3] * 255, a or c[4] or 1) end
local function image(name, fallback)
  return art and ("url('%s/%s.png') 0 0/100%% 100%%"):format(art, name) or fallback
end

-- An image of the game: <art folder>/art/<name in lower case>.png, with what the
-- code does to it (part, color, gray, light).
local function texture(look, w, h)
  local name = (look.Atlas or look.Texture)[1]:match("[^\\]+$"):lower()
  local url = ("url('%s/art/%s.png')"):format(art, name)
  local c = look.TexCoord or { 0, 1, 0, 1 }
  local sx, sy = c[2] - c[1], c[4] - c[3]
  local place = ("%dpx %dpx/%dpx %dpx no-repeat"):format(-c[1] / sx * w, -c[3] / sy * h, w / sx, h / sy)
  local gray = look.Desaturated and look.Desaturated[1]
  -- The color multiplies the image, cut to its shape. Gray comes first, as in game.
  local style = ("background:%s %s;"):format(url, place)
  if gray then
    style = ("background:linear-gradient(#000,#000),%s %s;background-blend-mode:saturation;-webkit-mask:%s %s;"):format(url, place, url, place)
  end
  if look.VertexColor then
    local top = css(look.VertexColor)
    style = ("background:linear-gradient(%s,%s)%s,%s %s;background-blend-mode:multiply%s;-webkit-mask:%s %s;"):format(top, top,
      gray and ",linear-gradient(#000,#000)" or "", url, place, gray and ",saturation" or "", url, place)
  end
  if look.BlendMode then style = style .. "mix-blend-mode:plus-lighter;" end
  return style
end

-- As in the game: images and texts by layer, then the frames inside.
local LAYERS = { BACKGROUND = 1, BORDER = 2, ARTWORK = 3, OVERLAY = 4 }

local function children(stub, frame)
  local list = {}
  for i, child in ipairs(stub.frames) do
    if child.parent == frame and child.layer ~= "HIGHLIGHT" then
      local order = child.layer and LAYERS[child.layer] * 100 + child.level or 1000
      list[#list + 1] = { child = child, order = order * 100000 + i }
    end
  end
  table.sort(list, function(a, b) return a.order < b.order end)
  for i, entry in ipairs(list) do list[i] = entry.child end
  return list
end

local function draw(stub, frame, width, height)
  if not frame.shown then return end
  local point = frame.points[1] or { "TOPLEFT", nil, "TOPLEFT", 0, 0 }
  local w, h = frame.width or width, frame.height or height
  if frame.look.AllPoints then w, h = width, height end
  local x, y = point[4] or 0, -(point[5] or 0)
  local style = ("left:%dpx;top:%dpx;width:%dpx;height:%dpx;"):format(x, y, w, h)
  local text, class = "", frame.kind
  if frame.kind == "FontString" then
    local size = FONTS[frame.font] or error("unknown font " .. tostring(frame.font))
    size = size * (frame.look.TextScale or { 1 })[1]
    style = style .. ("font-size:%gpx;color:%s;text-align:%s;"):format(size, css(frame.look.TextColor), (frame.look.JustifyH[1]):lower())
    if frame.font == "QuestTitleFont" then style = style .. "font-family:Morpheus,serif;" end
    if frame.look.ShadowOffset then style = style .. "text-shadow:none;" end
    if (frame.look.JustifyV or {})[1] == "MIDDLE" then style = style .. "display:grid;align-content:center;" end
    if frame.look.WordWrap then style = style .. "white-space:nowrap;overflow:hidden;text-overflow:ellipsis;" end
    text = tostring(frame.text or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub("\n", "<br>")
  elseif frame.kind == "Texture" and art and frame.look.Texture or frame.look.Atlas and frame.look.Atlas[1] ~= "warboard-parchment" then
    if art then style = style .. texture(frame.look, w, h) end
  elseif frame.kind == "Texture" and frame.look.Atlas then
    style = style .. "background:" .. image("parchment", "#d9c08c") .. ";"
  elseif frame.kind == "Texture" and frame.look.ColorTexture then
    style = style .. "background:" .. css(frame.look.ColorTexture) .. ";"
  elseif frame.kind == "EditBox" then
    style = style .. "color:#fff;font-size:12px;line-height:22px;"
    style = style .. "text-align:right;"
    text = frame.text or ""
  end
  if frame.look.Alpha then style = style .. ("opacity:%s;"):format(frame.look.Alpha[1]) end
  out[#out + 1] = ("<div class='%s' style=\"%s\">%s"):format(class, style, text)
  for _, child in ipairs(children(stub, frame)) do
    if frame.look.StatusBarColor and child.layer == "OVERLAY" then -- the bar itself is between its back and its text
      local range = frame.look.MinMaxValues[2]
      out[#out + 1] = ("<i style='width:%d%%;background:%s'></i>"):format(frame.look.Value[1] / range * 100, css(frame.look.StatusBarColor))
    end
    draw(stub, child, w, h)
  end
  if frame.look.NormalFontObject then -- the text of a button
    local color = frame.look.NormalFontObject[1]:find("Highlight") and "#fff" or "#ffd100"
    out[#out + 1] = ("<div class='FontString label' style='color:%s'>%s</div>"):format(color, frame.text or "")
  end
  out[#out + 1] = "</div>"
end

local function show(stub, frame, title)
  frame:Show()
  frame.points = {}
  out[#out + 1] = ("<section data-title=\"%s\" style='width:%dpx;height:%dpx'>"):format(title, frame.width, frame.height)
  draw(stub, frame)
  out[#out + 1] = "</section>"
end


-- An invented faction long enough to scroll, with long names.
local function crowd()
  local faction = People.Faction()
  for i = 1, 30 do
    faction.quests[200 + i] = { name = i % 4 == 0 and "A Very Long Name That Does Not Fit On One Line Number " .. i or "Quest " .. i, level = 10 + i,
      min = 5 + i, zone = i % 7 + 1, rep = 100, start = { name = "Someone", map = i % 7 + 1, x = 40, y = 60 },
      finish = { name = "Someone Else With A Long Name", map = 2, x = 40, y = 60 }, items = i % 5 == 0 and { { 10, 12 }, { 11, 8 } } or nil,
      after = i > 20 and { 199 + i } or nil }
  end
  faction.quests[220].after = nil
  return faction
end

local function open(locale, options)
  options.kinds = kinds(locale)
  options.locale, options.maps, options.icons, options.items = locale, MAPS[locale], ICONS, ITEMS[locale]
  local stub = Stub.New(options)
  local E = stub:Load(not options.real and function(addon) addon.Factions.Add(crowd()) end or nil)
  -- What the game would answer: the words of our own texts.
  for _, faction in ipairs(E.Factions.list) do
    options.factions[faction.id] = options.factions[faction.id] or E.Locales[locale]["FACTION_" .. faction.key]
  end
  E.Window.Open()
  return stub, E
end

learn()
for _, locale in ipairs(arg[3] and { arg[3] } or { "frFR", "enUS" }) do
  local names = { [People.ID] = "Darnassus" }
  local stub, E = open(locale, { character = { faction = People.ID }, level = 34, map = 1, x = 0.5, y = 0.6, factions = names,
    standings = { [People.ID] = 12400, [69] = 12400, [72] = 9000 }, done = { [1] = true, [9] = true }, log = { [2] = true, [202] = true },
    ready = { [2] = true }, bags = { [10] = 7 } })
  for _, filter in ipairs(E.Quests.FILTERS) do
    stub:Click(E.QuestPage.filters[filter])
    show(stub, E.Window.frame, locale .. " quests " .. filter)
  end
  stub:Click(E.QuestPage.filters.TODO)
  E.QuestPage.Show(225)
  show(stub, E.Window.frame, locale .. " quests chain")
  E.Window.Open("PLAN")
  for _, id in ipairs(E.Strategy.LIST) do
    stub:Click(E.PlanPage.choices[id])
    show(stub, E.Window.frame, locale .. " plan " .. id)
  end
  E.MiniPanel.Toggle()
  show(stub, E.MiniPanel.frame, locale .. " mini")
  stub, E = open(locale, { real = true, level = 60, map = 1457, x = 0.5, y = 0.6, money = 3000000, factions = names, spells = { [33388] = true },
    standings = { [69] = 3100, [72] = 9000, [47] = 3100, [54] = 3100, [576] = -3650 }, bags = { [14047] = 143, [2592] = 60 },
    account = { prices = { [14047] = 850 } } })
  show(stub, E.Window.frame, locale .. " real quests")
  for _, page in ipairs({ "GIFTS", "MOUNT", "REWARDS", "PLAN" }) do
    E.Window.Open(page)
    show(stub, E.Window.frame, locale .. " real " .. page)
  end
  local function capitals(list)
    for _, id in ipairs(list) do
      EmissaryCharDB.faction = id
      local faction = E.Factions.Get(id)
      for _, page in ipairs({ "FACTIONS", "QUESTS", "PLAN", "REWARDS", "GIFTS", "BATTLE", "MOUNT" }) do
        local missing = page == "BATTLE" and not E.Battle.Source(faction) or page == "GIFTS" and not faction.donations or page == "MOUNT" and not faction.mount
        if not missing then
          E.Window.page = page
          E.Window.Rebuild()
          show(stub, E.Window.frame, locale .. " " .. faction.key .. " " .. page)
        end
      end
      E.Window.Open("PLAN")
      E.PlanPage.list.Scroll(-99)
      show(stub, E.Window.frame, locale .. " " .. E.Factions.Get(id).key .. " PLAN end")
      if not E.MiniPanel.frame then E.MiniPanel.Toggle() end
      show(stub, E.MiniPanel.frame, locale .. " " .. E.Factions.Get(id).key .. " mini")
    end
  end
  capitals({ 72, 47, 54, 529, 589, 576 })
  stub, E = open(locale, { real = true, side = "Horde", race = 2, level = 60, map = 1454, x = 0.5, y = 0.6, money = 3000000, factions = names,
    spells = { [33388] = true }, standings = { [76] = 4000, [81] = 3100, [68] = 500, [530] = 3100 }, bags = { [14047] = 143, [2592] = 60 } })
  capitals({ 76, 81, 68, 530, 529 })
  -- The rewards in every way: all of them, and those of a class.
  for _, look in ipairs({ { 529, "PRIEST", 60, 9500, 1423 }, { 2799, "WARRIOR", 52, 3400, 1413 }, { 509, "ROGUE", 44, 9200, 1417 },
    { 730, "HUNTER", 60, 21500, 1416 }, { 2819, "MAGE", 60, 0, 1452 }, { 576, "DRUID", 60, 3650, 1448 }, { 59, "PALADIN", 60, 9000, 1428 },
    { 92, "ROGUE", 52, 9060, 1443 }, { 2747, "DRUID", 60, -3400, 2482 }, { 2758, "ROGUE", 52, 3000, 2521 } }) do
    stub, E = open(locale, { real = true, class = look[2], level = look[3], map = look[5], x = 0.5, y = 0.6, factions = names,
      standings = { [look[1]] = look[4] } })
    EmissaryCharDB.faction, E.Window.page = look[1], "REWARDS"
    E.Window.Rebuild()
    show(stub, E.Window.frame, ("%s %s rewards mine"):format(locale, E.Factions.Get(look[1]).key))
    stub:Click(E.RewardPage.filters.ALL)
    for _, line in ipairs(E.RewardPage.lines) do -- the longest note, and what is far down
      if line.reward and line.reward.at >= 9000 then E.RewardPage.Show(line.reward) break end
    end
    show(stub, E.Window.frame, ("%s %s rewards all"):format(locale, E.Factions.Get(look[1]).key))
    E.RewardPage.list.Scroll(-99)
    E.RewardPage.Show(E.RewardPage.lines[#E.RewardPage.lines].reward)
    show(stub, E.Window.frame, ("%s %s rewards end"):format(locale, E.Factions.Get(look[1]).key))
  end
  -- The others, of both sides: only what changes from one to the next.
  for _, id in ipairs({ 21, 2827, 609, 59, 809, 909, 349, 92, 93, 749, 471, 87, 730, 729, 890, 889, 509, 510, 2740, 2747, 2758, 2765,
    2778, 2779, 2782, 2787, 2586, 2587, 2798, 2799, 2819, 2826, 630 }) do
    local side = E.Factions.Get(id).side or "Alliance"
    stub, E = open(locale, { real = true, side = side, race = side == "Horde" and 2 or 1, class = "ROGUE", level = 60, map = 1451, x = 0.5, y = 0.6,
      factions = names, standings = { [id] = STARTS[id] or 0 }, words = WORDS[locale] })
    EmissaryCharDB.faction = id
    for _, page in ipairs(id == 21 and { "FACTIONS", "QUESTS", "PLAN", "GIFTS" } or { "QUESTS", "PLAN", "GIFTS" }) do
      if page ~= "GIFTS" or E.Factions.Get(id).donations then
        E.Window.page = page
        E.Window.Rebuild()
        show(stub, E.Window.frame, locale .. " " .. E.Factions.Get(id).key .. " " .. page)
      end
    end
  end
  -- What a night elf of level 52 finds around: Commander Truesong is new in Forever.
  for _, map in ipairs({ 1447, 1444 }) do
    stub, E = open(locale, { real = true, race = 4, class = "DRUID", level = 52, map = map, x = 0.2, y = 0.7, factions = names, standings = { [69] = 9500 } })
    stub:Click(E.QuestPage.filters.HERE)
    show(stub, E.Window.frame, ("%s here %d"):format(locale, map))
  end
  -- An object to click, at the end of a chain.
  stub, E = open(locale, { real = true, race = 4, class = "DRUID", level = 55, map = 1447, x = 0.2, y = 0.7, factions = names, standings = { [69] = 9500 } })
  E.QuestPage.Open(89470)
  show(stub, E.Window.frame, locale .. " object")
  for _, message in ipairs(stub.errors) do io.stderr:write(message, "\n") end
end

io.write([[<!doctype html><meta charset="utf-8"><style>
@font-face { font-family: Friz; src: url(']], art or ".", [[/friz.ttf'); }
@font-face { font-family: Morpheus; src: url(']], art or ".", [[/morpheus.ttf'); }
body { background: #35402f; margin: 20px; display: flex; flex-wrap: wrap; gap: 20px; font-family: Friz, serif; }
section { position: relative; flex: none; margin-bottom: 30px; background: ]], art and "none" or "#15120f", [[; }
div { position: absolute; box-sizing: border-box; line-height: 1.17; }
.FontString { text-shadow: 1px 1px 0 #0008; }
.label { inset: 0; display: grid; place-content: center; font-size: 12px; text-shadow: 1px 1px 0 #0008; }
.StatusBar { background: #0009; border: 1px solid #000; }
.StatusBar i { position: absolute; inset: 0 auto 0 0; }
</style>
]], table.concat(out, "\n"))
