-- The data files: every faction is whole, and points at things that exist.
local Stub = require("helpers.wow_stub")

local E = Stub.Pure("Domain/Standing.lua", "Domain/Factions.lua", "Domain/Quests.lua", "Data/Themes.lua")
for path in io.popen("ls Emissary/Data/Factions/*.lua"):lines() do dofile(path) end
_G.GetLocale = function() return "enUS" end
dofile("Emissary/Locales/enUS.lua")

local function place(where, spot)
  assert.is_true(#spot.name > 0, where)
  if spot.map then
    assert.is_true(spot.x > 0 and spot.x < 100 and spot.y > 0 and spot.y < 100, where .. ": coordinates")
  end
end

describe("The data of", function()
  for _, faction in ipairs(E.Factions.list) do
    it(faction.key .. " is whole", function()
      assert.is_truthy(E.Themes[faction.theme])
      assert.is_truthy(E.Locales.enUS["FACTION_" .. faction.key])
      for id, quest in pairs(faction.quests) do
        local where = faction.key .. " " .. id
        assert.is_true(type(quest.name) == "string" and #quest.name > 0, where)
        assert.is_true(quest.min >= 1 and quest.min <= 60 and quest.level >= 1 and quest.level <= 63, where .. ": levels")
        assert.is_true(quest.rep >= 0 and quest.rep % 5 == 0, where .. ": reputation")
        for _, spot in ipairs({ quest.start, quest.finish }) do place(where, spot) end
        for _, item in ipairs(quest.items or {}) do assert.is_truthy(faction.items[item[1]], where .. ": item " .. item[1]) end
        assert.is_true(#E.Quests.Chain(faction, id) >= 1, where)
      end
    end)

    it(faction.key .. " has its donations and its mount", function()
      for _, list in pairs(faction.donations or { {} }) do
        for _, id in ipairs(list) do assert.is_true(faction.quests[id].donation, "donation " .. id) end
      end
      for _, id in ipairs(faction.donations and faction.donations.again or {}) do assert.is_true(faction.quests[id].repeatable) end
      for _, cost in ipairs(faction.mount and faction.mount.costs or {}) do
        assert.is_truthy(E.Locales.enUS["COST_" .. cost.key], cost.key)
        assert.is_true(cost.price > 0 and (cost.spell or cost.item) ~= nil and (cost.item or cost.icon) ~= nil, cost.key)
      end
    end)
  end
end)
