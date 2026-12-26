-- The Stormpike Guard. Fields and sources: docs/DATA.md. Its other quests: StormpikeQuests.lua.
-- Alterac Valley, for the Alliance. The battles themselves pay, and we do not count them:
-- only the quests, then the marks they give, three by three.
local MARK = 20560

local herald = { name = "Alliance Brigadier General", map = 1453, x = 81.1, y = 38.2 }

Emissary.Factions.Add({
  id = 730, key = "STORMPIKE", side = "Alliance", theme = "BATTLE", shelf = "BATTLES", icon = "Interface\\Icons\\Achievement_BG_winAV",
  items = { [MARK] = "Alterac Valley Mark of Honor" },
  donations = { once = {}, again = { 8383 }, bound = true, aside = "BATTLES", icon = "Interface\\Icons\\INV_Jewelry_Necklace_21" },
  quests = {
    [8383] = { name = "Remember Alterac Valley!", level = 60, min = 51, zone = herald.map, rep = 100, donation = true, repeatable = true,
      items = { { MARK, 3 } }, start = herald, finish = herald, after = { 8375 } },
  },
})
