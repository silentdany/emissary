-- What the mount of a faction costs this character. Pure. Prices and spells
-- come from the data of the faction.
local E = Emissary

local Mount = {
  DISCOUNT = 10,  -- percent, from Honored
  BARTERING = 5,  -- percent by rank of the Legacy talent: items only, never training
  LIST = { "SLOW", "FAST" },
}
E.Mount = Mount

-- Who gives a discount on this cost, and do we have it?
local function discount(cost, c)
  local from = cost.discount == "HOME" and E.Factions.Home(c.race) or cost.discount
  return from, from ~= nil and c.standing(from) >= E.Standing.HONORED
end

-- { lines, total, left, standing }: every cost, what is already paid, and what
-- is still to be paid. `kind` is SLOW or FAST.
function Mount.Cost(faction, c, kind)
  local mount = faction.mount
  if not mount then return nil end
  local native = false
  for _, race in ipairs(mount.natives) do native = native or race == c.race end
  local result = { lines = {}, total = 0, left = 0, native = native, level = mount.level[kind],
    missing = native and 0 or E.Standing.Missing(c.standing(faction.id), mount.standing) }
  for _, cost in ipairs(mount.costs) do
    -- Those of the race ride their own animals without another skill.
    if (not cost.kind or cost.kind == kind) and not (native and cost.foreign) then
      local from, cheaper = discount(cost, c)
      local percent = 100 - (cheaper and Mount.DISCOUNT or 0)
      local price = cost.price * percent / 100
      -- Two discounts follow each other, as two auras do.
      if cost.item then price = price * (100 - Mount.BARTERING * (c.bartering or 0)) / 100 end
      price = math.floor(price)
      local paid = cost.spell ~= nil and c.knows(cost.spell)
      local line = { cost = cost, price = price, full = cost.price, paid = paid, from = from, cheaper = cheaper }
      result.lines[#result.lines + 1] = line
      result.total = result.total + price
      if not paid then result.left = result.left + price end
    end
  end
  return result
end
