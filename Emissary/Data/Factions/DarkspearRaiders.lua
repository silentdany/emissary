-- The Darkspear Raiders. Fields and sources: docs/DATA.md. Its other quests: DarkspearRaidersQuests.lua.
-- The Darkspear Islands, for the Horde. The battles themselves may pay, and we do not count
-- them: only the quests, then the marks they give, three by three.
local MARK = 274895

local herald = { name = "Horde Warbringer", map = 1454, x = 80.5, y = 30.6 }

Emissary.Factions.Add({
  id = 2798, key = "RAIDERS", side = "Horde", theme = "KALIMDOR", shelf = "NEW", icon = "Interface\\Icons\\INV_Misc_Head_Troll_01",
  items = { [MARK] = "Darkspear Islands Mark of Honor" },
  donations = { once = {}, again = { 98894 }, bound = true, aside = "BATTLES", icon = "Interface\\Icons\\INV_Misc_Rune_14" },
  quests = {
    [98894] = { name = "Conflict at Darkspear Islands", level = 60, min = 60, zone = herald.map, rep = 100, donation = true, repeatable = true,
      items = { { MARK, 3 } }, start = herald, finish = herald, any = { 98887, 98889, 98891, 98893 } },
  },
})
