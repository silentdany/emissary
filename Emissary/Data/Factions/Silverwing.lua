-- The Silverwing Sentinels. Fields and sources: docs/DATA.md. Its other quests: SilverwingQuests.lua.
-- Warsong Gulch, for the Alliance. The battles themselves pay, and we do not count them:
-- only the quests, then the marks they give, three by three.
local MARK = 20558

local herald = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }

Emissary.Factions.Add({
  id = 890, key = "SILVERWING", side = "Alliance", theme = "GULCH", shelf = "BATTLES", icon = "Interface\\Icons\\Achievement_BG_winWSG",
  items = { [MARK] = "Warsong Gulch Mark of Honor" },
  donations = { once = {}, again = { 8408 }, bound = true, aside = "BATTLES", icon = "Interface\\Icons\\INV_Misc_Rune_07" },
  quests = {
    [8408] = { name = "Fight for Warsong Gulch", level = 60, min = 60, zone = herald.map, rep = 100, donation = true, repeatable = true,
      items = { { MARK, 3 } }, start = herald, finish = herald, any = { 8372, 8399, 8400, 8401, 8402, 8403 } },
  },
})
