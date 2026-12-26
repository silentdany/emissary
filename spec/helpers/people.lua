-- An invented faction and an invented character, for the tests of the engine:
-- the numbers are easy to follow, and no real faction is needed.
local People = {}

People.ID = 900

function People.Faction(change)
  local anna, bob = { name = "Anna", map = 1, x = 50, y = 50 }, { name = "Bob", map = 2, x = 20, y = 30 }
  local faction = {
    id = People.ID, key = "TESTERS", side = "Alliance", group = "ALLIANCE", theme = "NIGHT_ELF",
    items = { [10] = "Red Cloth", [11] = "Blue Cloth", [12] = "Grain" },
    donations = { once = { 101, 102 }, again = { 103, 104 } },
    mount = { animal = "SABER", standing = 42000, natives = { 4 }, level = { SLOW = 40, FAST = 60 }, costs = {
      { key = "APPRENTICE", spell = 501, price = 1000000, discount = "HOME" },
      { key = "JOURNEYMAN", spell = 502, price = 10000000, discount = "HOME", kind = "FAST" },
      { key = "RIDING_SABER", spell = 503, price = 1000000, discount = People.ID, foreign = true },
      { key = "SABER", item = 601, price = 2000000, discount = People.ID, kind = "FAST" },
      { key = "SABER", item = 602, price = 200000, discount = People.ID, kind = "SLOW" },
    } },
    quests = {
      -- A chain of three, then quests alone.
      [1] = { name = "First", level = 10, min = 8, zone = 1, rep = 100, start = anna, finish = bob },
      [2] = { name = "Second", level = 12, min = 8, zone = 1, rep = 0, start = bob, finish = bob, after = { 1 } },
      [3] = { name = "Third", level = 14, min = 8, zone = 2, rep = 350, start = bob, finish = anna, after = { 2 }, items = { { 10, 5 } } },
      [4] = { name = "For druids", level = 10, min = 10, zone = 1, rep = 100, classes = { "DRUID" }, start = anna, finish = anna },
      [5] = { name = "After the druids", level = 10, min = 10, zone = 1, rep = 100, start = anna, finish = anna, after = { 4 } },
      [6] = { name = "High", level = 58, min = 55, zone = 2, rep = 500, start = bob, finish = bob },
      [7] = { name = "This road", level = 20, min = 18, zone = 2, rep = 200, excludes = { 8 }, start = bob, finish = bob },
      [8] = { name = "That road", level = 20, min = 18, zone = 2, rep = 200, excludes = { 7 }, start = bob, finish = bob },
      [9] = { name = "Cradle", level = 2, min = 1, zone = 1, rep = 100, noSpill = true, start = anna, finish = anna },
      [101] = { name = "Red gift", level = 12, min = 12, rep = 150, donation = true, items = { { 10, 60 } }, start = anna, finish = anna },
      [102] = { name = "Blue gift", level = 50, min = 50, rep = 150, donation = true, items = { { 11, 60 } }, start = anna, finish = anna },
      [103] = { name = "More blue", level = 50, min = 50, rep = 50, donation = true, repeatable = true, after = { 101, 102 },
        items = { { 11, 20 } }, start = anna, finish = anna },
      [104] = { name = "Grain", level = 50, min = 47, rep = 50, donation = true, repeatable = true, items = { { 12, 10 } }, start = anna, finish = anna },
    },
  }
  for key, value in pairs(change or {}) do faction[key] = value end
  return faction
end

local function set(list)
  local out = {}
  for _, id in ipairs(list or {}) do out[id] = true end
  return out
end

-- The `c` of the pure files, without any game. Lists of ids for done, log,
-- ready and spells; { id = number } for bags and standings.
function People.Character(o)
  o = o or {}
  local done, log, ready, spells = set(o.done), set(o.log), set(o.ready), set(o.spells)
  return {
    level = o.level or 60, race = o.race or 1, class = o.class or "ROGUE", side = "Alliance",
    diplomat = o.diplomat or 0, bartering = o.bartering or 0, map = o.map or 1, x = o.x or 0.5, y = o.y or 0.5, width = 1000, height = 1000,
    standing = function(id) return (o.standings or {})[id] or 0 end,
    knows = function(id) return spells[id] or false end,
    count = function(id) return (o.bags or {})[id] or 0 end,
    onQuest = function(id) return log[id] or false end,
    ready = function(id) return ready[id] or false end,
    skill = function(line) return (o.skills or {})[line] or 0 end,
    done = function(id) return done[id] or false end,
  }
end

return People
