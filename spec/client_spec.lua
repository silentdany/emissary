-- Our code against Blizzard's description of the real client, one file per
-- build (tools/client_api.lua writes them). Replaces "does this function
-- exist?" tests in game.
local Used = require("tools.used_api")

local builds = {}
for path in io.popen("ls spec/data/client_*.lua"):lines() do builds[path:match("client_(.+)%.lua")] = dofile(path) end

describe("The client", function()
  for build, client in pairs(builds) do
    it(build .. " has everything we use", function()
      for _, dir in ipairs({ "Emissary", "tests/EmissaryProbe" }) do
        for kind, names in pairs(Used.Scan(dir)) do
          for name, path in pairs(kind == "own" and {} or names) do
            assert.is_truthy(client[kind][name], ("%s (%s) is unknown: run tools/client_api.lua"):format(name, path))
          end
        end
      end
    end)
  end

  it("lends us no red button, no version of an image, and we ship no image", function()
    local used = Used.Scan("Emissary")
    for name in pairs(used.art) do
      assert.is_nil(name:lower():find("redbutton") or name:find("^UIPanel") or name:find("Template$"), name)
      assert.is_nil(name:find("^atlas:") and (name:find("%-c60") or name:find("%-2x$")), name)
    end
    assert.are.same({}, used.own)
  end)

  it("may hide some values: only Safe.lua reads them", function()
    for _, client in pairs(builds) do
      for _, path in ipairs(Used.Files("Emissary")) do
        local code = Used.Read(path)
        for name, info in pairs(path:find("Safe.lua", 1, true) and {} or client.functions) do
          if type(info) == "table" and info.secret then
            assert.is_nil(code:find("%f[%w_]" .. name:gsub("%.", "%%.") .. "%s*%("), path .. " calls " .. name .. " directly")
          end
        end
      end
    end
  end)
end)
