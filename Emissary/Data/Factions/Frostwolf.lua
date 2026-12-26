-- The Frostwolf Clan. Fields and sources: docs/DATA.md. Its other quests: FrostwolfQuests.lua.
-- Alterac Valley, for the Horde. The battles themselves pay, and we do not count them:
-- only the quests, then the marks they give, three by three.
local MARK = 20560

local herald = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }

Emissary.Factions.Add({
  id = 729, key = "FROSTWOLF", side = "Horde", theme = "BATTLE", shelf = "BATTLES", icon = "Interface\\Icons\\Achievement_BG_winAV",
  items = { [MARK] = "Alterac Valley Mark of Honor" },
  donations = { once = {}, again = { 8387 }, bound = true, aside = "BATTLES", icon = "Interface\\Icons\\INV_Jewelry_Necklace_21" },
  quests = {
    [8387] = { name = "Invaders of Alterac Valley", level = 60, min = 51, zone = herald.map, rep = 100, donation = true, repeatable = true,
      items = { { MARK, 3 } }, start = herald, finish = herald, after = { 8369 } },
  },
})
