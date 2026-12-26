-- The Warsong Outriders. Fields and sources: docs/DATA.md. Its other quests: WarsongQuests.lua.
-- Warsong Gulch, for the Horde. The battles themselves pay, and we do not count them:
-- only the quests, then the marks they give, three by three.
local MARK = 20558

local herald = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }

Emissary.Factions.Add({
  id = 889, key = "WARSONG", side = "Horde", theme = "GULCH", shelf = "BATTLES", icon = "Interface\\Icons\\Achievement_BG_winWSG",
  items = { [MARK] = "Warsong Gulch Mark of Honor" },
  donations = { once = {}, again = { 8435 }, bound = true, aside = "BATTLES", icon = "Interface\\Icons\\INV_Misc_Rune_07" },
  quests = {
    [8435] = { name = "Battle of Warsong Gulch", level = 60, min = 60, zone = herald.map, rep = 100, donation = true, repeatable = true,
      items = { { MARK, 3 } }, start = herald, finish = herald, any = { 8368, 8426, 8427, 8428, 8429, 8430 } },
  },
})
