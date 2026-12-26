-- The Argent Dawn. Fields and sources: docs/DATA.md. Its other quests: ArgentDawnQuests.lua.
-- Open to both sides, no mount. Its gifts are scourgestones, bound to the one
-- who picks them up. Each hand-in also gives a valor token, worth 25 points more
-- when used: that is the bonus.
local TOKEN, POINTS = 12844, 25

local duke = { name = "Duke Nicholas Zverenhoff", map = 1423, x = 71.6, y = 50 }

local function stones(name, item, count)
  return { name = name, level = 55, min = 50, rep = 25, bonus = { TOKEN, POINTS }, donation = true, repeatable = true,
    items = { { item, count } }, start = duke, finish = duke, any = { 5401, 5405, 5503 } }
end

Emissary.Factions.Add({
  id = 529, key = "ARGENT_DAWN", theme = "ARGENT",
  items = { [12840] = "Minion's Scourgestone", [12841] = "Invader's Scourgestone", [12843] = "Corruptor's Scourgestone",
    [TOKEN] = "Argent Dawn Valor Token" },
  donations = { once = {}, again = { 5510, 5509, 5508 }, bound = true, aside = "KILLS", icon = "Interface\\Icons\\INV_Jewelry_Talisman_14" },
  quests = {
    [5508] = stones("Corruptor's Scourgestones", 12843, 1),
    [5509] = stones("Invader's Scourgestones", 12841, 10),
    [5510] = stones("Minion's Scourgestones", 12840, 20),
  },
})
