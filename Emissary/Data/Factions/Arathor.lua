-- The League of Arathor. Fields and sources: docs/DATA.md. Its other quests: ArathorQuests.lua.
-- Arathi Basin, for the Alliance. The battles themselves pay, and we do not count them:
-- only the quests, then the marks they give, three by three.
local MARK = 20559

local herald = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }

Emissary.Factions.Add({
  id = 509, key = "ARATHOR", side = "Alliance", theme = "BATTLE", shelf = "BATTLES", icon = "Interface\\Icons\\Achievement_BG_winAB",
  items = { [MARK] = "Arathi Basin Mark of Honor" },
  donations = { once = {}, again = { 8398 }, bound = true, aside = "BATTLES", icon = "Interface\\Icons\\INV_Jewelry_Amulet_07" },
  quests = {
    [8398] = { name = "Claiming Arathi Basin", level = 60, min = 60, zone = herald.map, rep = 100, donation = true, repeatable = true,
      items = { { MARK, 3 } }, start = herald, finish = herald, any = { 8374, 8393, 8394, 8395, 8396 } },
  },
})
