local Stub = require("helpers.wow_stub")

describe("Locales", function()
  local E
  before_each(function() E = Stub.Pure("Locales/enUS.lua", "Locales/frFR.lua") end)

  it("translates every key, and has no extra one", function()
    for key in pairs(E.Locales.enUS) do assert.is_truthy(E.Locales.frFR[key], "missing in frFR: " .. key) end
    for key in pairs(E.Locales.frFR) do assert.is_truthy(E.Locales.enUS[key], "unknown in enUS: " .. key) end
  end)

  it("uses UPPER_SNAKE_CASE keys and the same placeholders, in the same order", function()
    local function holes(text)
      local out = {}
      for kind in text:gsub("%%%%", ""):gmatch("%%([sd])") do out[#out + 1] = kind end
      return table.concat(out)
    end
    for key, text in pairs(E.Locales.enUS) do
      assert.is_truthy(key:match("^[A-Z][A-Z0-9_]*$"), key)
      assert.are.equal(holes(text), holes(E.Locales.frFR[key]), key)
    end
  end)

  it("has every key the code asks for, and no forgotten one", function()
    local code = {}
    for path in io.popen("find Emissary -name '*.lua' -not -path '*/Locales/*'"):lines() do
      local file = assert(io.open(path))
      code[#code + 1] = file:read("*a")
      file:close()
    end
    code = table.concat(code, "\n")
    local prefixes = {}
    for prefix in code:gmatch('L%["([A-Z_]+_)" ?%.%.') do prefixes[prefix] = true end
    for key in code:gmatch("%f[%w]L%.([A-Z][A-Z0-9_]+)") do assert.is_truthy(E.Locales.enUS[key], "not written: " .. key) end
    for key in pairs(E.Locales.enUS) do
      local used = code:find("L%." .. key .. "%f[^%w_]") ~= nil
      for prefix in pairs(prefixes) do used = used or key:sub(1, #prefix) == prefix end
      assert.is_true(used, "never used: " .. key)
    end
  end)

  it("falls back to English, then to the key", function()
    _G.GetLocale = function() return "deDE" end
    dofile("Emissary/Locales/Locale.lua")
    assert.are.equal("Quests", E.L.TAB_QUESTS)
    assert.are.equal("NOT_A_KEY", E.L.NOT_A_KEY)
  end)
end)
