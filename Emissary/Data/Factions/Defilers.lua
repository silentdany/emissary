-- The Defilers. Fields and sources: docs/DATA.md. Its other quests: DefilersQuests.lua.
-- Arathi Basin, for the Horde. The battles themselves pay, and we do not count them:
-- only the quests, then the marks they give, three by three.
local MARK = 20559

local herald = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }

Emissary.Factions.Add({
  id = 510, key = "DEFILERS", side = "Horde", theme = "BATTLE", shelf = "BATTLES", icon = "Interface\\Icons\\Achievement_BG_winAB",
  items = { [MARK] = "Arathi Basin Mark of Honor" },
  donations = { once = {}, again = { 8443 }, bound = true, aside = "BATTLES", icon = "Interface\\Icons\\INV_Jewelry_Amulet_07" },
  quests = {
    [8443] = { name = "Conquering Arathi Basin", level = 60, min = 60, zone = herald.map, rep = 100, donation = true, repeatable = true,
      items = { { MARK, 3 } }, start = herald, finish = herald, any = { 8370, 8436, 8437, 8438, 8439 } },
  },
})
