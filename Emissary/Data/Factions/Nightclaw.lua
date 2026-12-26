-- The Nightclaw Druids. Fields and sources: docs/DATA.md. Its other quests: NightclawQuests.lua.
-- Druids of the Shadowgale Forest, on Zephras Isle. The ears of the Al'Aketh pay to the end.
local EAR = 258771

local vayn = { name = "Vayn Moongaze", map = 2521, x = 63.8, y = 36.1 }

Emissary.Factions.Add({
  id = 2758, key = "NIGHTCLAW", theme = "ZEPHRAS", shelf = "NEW", icon = "Interface\\Icons\\Ability_Druid_CatForm",
  items = { [EAR] = "Al'Aketh Cultist's Ear" },
  donations = { once = {}, again = { 93459 }, bound = true, icon = "Interface\\Icons\\INV_Misc_Ear_NightElf_01" },
  quests = {
    [93459] = { name = "More Al'Aketh Ears", level = 13, min = 8, zone = vayn.map, rep = 200, donation = true, repeatable = true,
      items = { { EAR, 10 } }, start = vayn, finish = vayn, after = { 93165 } },
  },
})
