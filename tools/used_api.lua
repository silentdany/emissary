-- What our code asks from the game client: global functions, C_ functions,
-- Enum values and events, with the places that use them.
local Used = {}

-- Names of fonts, templates, atlases and textures used by the interface files.
local ART = { "^GameFont", "^Quest%w*Font", "Template$", "^UIPanel", "^Interface\\" }

local OURS = { Emissary = true, EmissaryDB = true, EmissaryCharDB = true, EmissaryProbeDB = true }

local function lines(command)
  local pipe = assert(io.popen(command))
  local out = {}
  for line in pipe:lines() do out[#out + 1] = line end
  pipe:close()
  return out
end

-- Code without comments. Strings stay: events are strings.
local function read(path)
  local file = assert(io.open(path))
  local text = file:read("*a")
  file:close()
  return (text:gsub("%-%-%[%[.-%]%]", ""):gsub("%-%-[^\n]*", ""))
end
Used.Read = read

function Used.Files(dir)
  return lines("find " .. dir .. " -name '*.lua' | sort")
end

-- { functions = { name = path }, enums = { ["Enum.X"] = path }, events = { NAME = path }, art = { ... },
--   own = { images we ship } }
function Used.Scan(dir)
  local found = { functions = {}, enums = {}, events = {}, art = {}, own = {} }
  for _, path in ipairs(Used.Files(dir)) do
    local code = read(path)
    for name in code:gmatch("%f[%w_]C_%w+%.%w+") do found.functions[name] = path end
    for name in code:gmatch("%f[%w_]Enum%.%w+%.?%w*") do found.enums[name:gsub("%.$", "")] = path end
    -- E:On("EVENT"), and lists of events given to them.
    local lists = code:gsub("[:.]On%w*%(%s*(\"[%u_]+\")", function(name) return "ipairs({ " .. name .. " })" end)
    for list in lists:gmatch("ipairs(%b())") do
      for name in list:gmatch('"([A-Z][A-Z]+_[A-Z_]+)"') do
        if name:sub(1, 9) ~= "EMISSARY_" then found.events[name] = path end
      end
    end
    -- FOLDER .. "Name", and the pictures cut in squares (Data/Themes.lua).
    for constant, folder in code:gmatch('local (%u+) = "(Interface\\\\[^"\n]+[\\_])"') do
      code = code:gsub("%f[%w]" .. constant .. ' %.%. "', function() return '"' .. folder end)
    end
    code = code:gsub('local %u+ = "Interface[^"\n]+_"', "") -- the start of a name is no image
    for text, columns, rows in code:gmatch('file = "([^"\n]+)", columns = (%d), rows = (%d)') do
      for i = 1, columns * rows do found.art[(text:gsub("\\+", "\\")) .. i] = path end
      code = code:gsub('"' .. text:gsub("%p", "%%%0") .. '"', '""')
    end
    -- The frame and the tabs of the windows are named in lists.
    for name in code:gmatch('"([!_]?ui%-?frame%-[%w%-]+)"') do found.art["atlas:" .. name] = path end
    for name in code:gmatch('backdrop = "([^"]+)"') do found.art["atlas:" .. name] = path end
    for text in code:gmatch('"(Interface\\\\AddOns[^"\n]+)"') do found.own[(text:gsub("\\+", "\\"))] = path end
    for text in code:gmatch('"([^"\n]+)"') do
      for _, pattern in ipairs(ART) do
        if text:find(pattern) and not text:find("^Interface\\+AddOns") and text:sub(-1) ~= "\\" then found.art[(text:gsub("\\+", "\\"))] = path end
      end
    end
    -- Icons, which our code names without their folder (Theme.ICONS).
    for name in code:gmatch('"(%u%w+_[%w_]+)"') do
      if name:find("^INV_") or name:find("^Ability_") or name:find("^Spell_") or name:find("^ClassIcon_") then
        found.art["Interface\\Icons\\" .. name] = path
      end
    end
    for name in code:gmatch('SetAtlas%("([^"]+)"') do found.art["atlas:" .. name] = path end
    for name in code:gmatch('%f[%w]atlas = "([^"]+)"') do found.art["atlas:" .. name] = path end
    for _, line in ipairs(lines("luac5.1 -l -p " .. path)) do
      local name = line:match("GETGLOBAL.*;%s*([%w_]+)$")
      if name and rawget(_G, name) == nil and not OURS[name] and name ~= "Enum" and not name:match("^C_") and name ~= "bit" then
        found.functions[name] = path
      end
    end
  end
  return found
end

return Used
