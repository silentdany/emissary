-- What the cities of the Steamwheedle Cartel have in common: they share what they
-- earn, and one goblin of Feralas pays them all, again and again.
-- Each file of Data/Factions says which city.
local Cartel = {}
Emissary.Cartel = Cartel

local FERALAS, RESIDUE, CORE = 1444, 18956, 18958
local zorbin = { name = "Zorbin Fandazzle", map = FERALAS, x = 44.8, y = 43.4 }

local function again(name, item, count, after)
  return { name = name, level = 55, min = 45, zone = FERALAS, rep = 25, donation = true, repeatable = true,
    items = { { item, count } }, start = zorbin, finish = zorbin, after = { after } }
end

-- `city`: id, key, theme, icon.
function Cartel.Add(city)
  city.group, city.shelf = "CARTEL", "CARTEL"
  city.items = { [RESIDUE] = "Miniaturization Residue", [CORE] = "Water Elemental Core" }
  city.donations = { once = {}, again = { 7726, 7725 }, bound = true, aside = "KILLS",
    icon = "Interface\\Icons\\INV_Misc_EngGizmos_03" }
  city.quests = {
    [7725] = again("Again With the Zapped Giants", RESIDUE, 10, 7003),
    [7726] = again("Refuel for the Zapping", CORE, 6, 7721),
  }
  Emissary.Factions.Add(city)
end
