-- The Theramore Expeditionary Force. Fields and sources: docs/DATA.md. Its other quests: TheramoreQuests.lua.
-- The Darkspear Islands, for the Alliance. The battles themselves may pay, and we do not count
-- them: only the quests, then the marks they give, three by three.
local MARK = 274895

local herald = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }

Emissary.Factions.Add({
  id = 2799, key = "THERAMORE", side = "Alliance", theme = "EASTERN", shelf = "NEW", icon = "Interface\\Icons\\INV_BannerPVP_02",
  items = { [MARK] = "Darkspear Islands Mark of Honor" },
  donations = { once = {}, again = { 98902 }, bound = true, aside = "BATTLES", icon = "Interface\\Icons\\INV_Misc_Rune_14" },
  quests = {
    [98902] = { name = "Darkspear Islands Clash", level = 60, min = 60, zone = herald.map, rep = 100, donation = true, repeatable = true,
      items = { { MARK, 3 } }, start = herald, finish = herald, any = { 98895, 98897, 98899, 98901 } },
  },
})
