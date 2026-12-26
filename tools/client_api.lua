-- Compares what our code uses with Blizzard's own description of a client
-- build, and writes the answer to spec/data/client_<build>.lua. The tests then
-- run without the client source (spec/client_spec.lua).
--
--   git clone --branch forever --depth 1 https://github.com/Gethe/wow-ui-source
--   lua5.1 tools/client_api.lua wow-ui-source [catalogue]
--
-- The catalogue is a folder with ManifestInterfaceData.csv, UiTextureAtlasMember.csv
-- and UiTextureAtlasElement.csv of the same build (wago.tools/db2). SetAtlas takes
-- the name of an element. The members are its versions ("-2x", "-c60"): the game
-- chooses one, and shows nothing when it is given their name. The interface
-- code of Blizzard names images that Forever does not have: only the catalogue
-- tells. Without it, images keep the answer they had in the previous file.
--
-- Run it again when the tests say a name is unknown, and on each new client.
package.path = "./?.lua;" .. package.path
local Used = require("tools.used_api")
local source = assert(arg[1], "usage: lua5.1 tools/client_api.lua <wow-ui-source folder>")
local DIRS = { "Emissary", "tests/EmissaryProbe" }

local functions, events, enums = {}, {}, {}

local function serialize(value, indent)
  if type(value) == "string" then return (("%q"):format(value):gsub("\n", "n")) end
  if type(value) ~= "table" then return tostring(value) end
  indent = indent or ""
  local keys, parts = {}, {}
  for key in pairs(value) do keys[#keys + 1] = key end
  table.sort(keys, function(a, b)
    if type(a) == type(b) then return a < b end
    return type(a) == "number"
  end)
  for _, key in ipairs(keys) do
    parts[#parts + 1] = ("%s  [%s] = %s,\n"):format(indent, serialize(key), serialize(value[key], indent .. "  "))
  end
  return "{\n" .. table.concat(parts) .. indent .. "}"
end

local function keys(list)
  local out = {}
  for i, item in ipairs(list or {}) do out[i] = item.Name .. (item.Nilable and "?" or "") end
  return out
end

-- Which rule may hide the result ("SecretWhenUnitIdentityRestricted"...).
local function secret(entry)
  for key in pairs(entry) do
    if type(key) == "string" and (key:match("^SecretWhen") or key:match("^SecretIn") or key == "SecretReturns") then return key end
  end
end

-- The documentation files are Lua: load them with a listener instead of the game.
local anything = setmetatable({}, { __index = function(self) return self end, __call = function(self) return self end })
local env = setmetatable({
  APIDocumentation = {
    AddDocumentationTable = function(_, t)
      for _, f in ipairs(t.Functions or {}) do
        functions[(t.Namespace and t.Namespace .. "." or "") .. f.Name] = {
          args = keys(f.Arguments), returns = keys(f.Returns), secret = secret(f), restricted = f.HasRestrictions,
        }
      end
      for _, e in ipairs(t.Events or {}) do
        events[e.LiteralName] = { payload = keys(e.Payload), secret = secret(e), restricted = e.HasRestrictions }
      end
      for _, d in ipairs(t.Tables or {}) do
        if d.Type == "Enumeration" then
          enums["Enum." .. d.Name] = true
          for _, field in ipairs(d.Fields) do enums["Enum." .. d.Name .. "." .. field.Name] = true end
        end
      end
    end,
  },
}, { __index = function(_, key) return rawget(_G, key) or anything end })

local docs = source .. "/Interface/AddOns/Blizzard_APIDocumentationGenerated"
for _, path in ipairs(Used.Files(docs)) do
  local chunk = assert(loadfile(path))
  setfenv(chunk, env)
  pcall(chunk)
end

-- Not in the documentation: does Blizzard's own interface use it?
local function seenInSource(name)
  local pipe = io.popen((
    "grep -rlwF --include=*.lua --include=*.xml --exclude-dir=Blizzard_APIDocumentationGenerated -m1 '%s' %s/Interface | head -1"):format(name, source))
  local hit = pipe:read("*l")
  pipe:close()
  return hit ~= nil
end

-- Fonts and templates are defined in XML. Images are in the catalogue.
local catalogue, images = arg[2], {}
if catalogue then
  for line in io.lines(catalogue .. "/ManifestInterfaceData.csv") do
    local folder, name = line:match("^%d+,([^,]+),([^,]+)%.%w+")
    if folder then images[(folder .. name):lower()] = "image" end
  end
  local drawn = {} -- by element: some have no image at all
  for line in io.lines(catalogue .. "/UiTextureAtlasMember.csv") do
    local element = line:match("^" .. ("[^,]*,"):rep(9) .. "(%d+),")
    if element then drawn[element] = true end
  end
  for line in io.lines(catalogue .. "/UiTextureAtlasElement.csv") do
    local name, id = line:match("^(.*),(%d+)%s*$")
    if drawn[id] then images["atlas:" .. name:lower()] = "image" end
  end
end

local function findArt(name, previous)
  if name:find("^atlas:") or name:find("^Interface") then
    if catalogue then return images[name:lower()] or false end
    return previous and previous.art and previous.art[name] or false
  end
  local pipe = io.popen(("grep -rlF --include=*.xml -m1 'name=\"%s\"' %s/Interface | head -1"):format(name, source))
  local hit = pipe:read("*l")
  pipe:close()
  return hit and "xml" or false
end

local file = assert(io.open(source .. "/version.txt"))
local build = file:read("*l"):match("[%d.]+")
file:close()
local path = "spec/data/client_" .. build .. ".lua"
local previous = loadfile(path)
previous = previous and previous()

local out = { functions = {}, events = {}, enums = {}, art = {} }
local missing = {}
for _, dir in ipairs(DIRS) do
  local used = Used.Scan(dir)
  for kind, known in pairs({ functions = functions, events = events, enums = enums, art = {} }) do
    for name, user in pairs(used[kind]) do
      local entry
      if kind == "art" then
        entry = findArt(name, previous)
      else
        entry = known[name] or (seenInSource(name) and "undocumented") or false
      end
      out[kind][name] = entry
      if not entry then missing[#missing + 1] = ("%s (%s)"):format(name, user) end
    end
  end
end

os.execute("mkdir -p spec/data")
file = assert(io.open(path, "w"))
file:write("-- Written by tools/client_api.lua. Do not edit.\nreturn ", serialize(out), "\n")
file:close()

table.sort(missing)
print(path)
print(#missing == 0 and "Everything we use exists in this client." or "MISSING:\n  " .. table.concat(missing, "\n  "))
