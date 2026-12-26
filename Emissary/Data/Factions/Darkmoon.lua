-- The Darkmoon Faire. Fields and sources: docs/DATA.md. Its other quests: DarkmoonQuests.lua.
-- It comes and goes, in Elwynn Forest and in Mulgore: no place to send anyone.
-- Bat eyes are taken up to a point, thorium widgets from there on.
-- Quest 7942: CMaNGOS classic-db (https://github.com/cmangos/classic-db), GPL-3.0.
local ID, EYE, WIDGET, TURN = 909, 11404, 15994, 5500

local yebb, rinling = { name = "Yebb Neblegear" }, { name = "Rinling" }

local function show(name, item, count, who)
  return { name = name, level = 60, min = 40, rep = 100, donation = true, repeatable = true, items = { { item, count } },
    start = who, finish = who }
end

local eyes, widgets = show("Evil Bat Eyes", EYE, 10, yebb), show("More Thorium Widgets", WIDGET, 6, rinling)
eyes.below, widgets.standing = TURN, { ID, TURN }

Emissary.Factions.Add({
  id = ID, key = "DARKMOON", theme = "FAIR", shelf = "WORLD", icon = "Interface\\Icons\\INV_Misc_Ticket_Darkmoon_01",
  items = { [EYE] = "Evil Bat Eye", [WIDGET] = "Thorium Widget" },
  donations = { once = {}, again = { 7942, 7903 }, icon = "Interface\\Icons\\INV_Misc_Ticket_Darkmoon_01" },
  quests = { [7903] = eyes, [7942] = widgets },
})
