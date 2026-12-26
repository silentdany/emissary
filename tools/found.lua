-- Reads what Core/Notebook.lua wrote down while playing, to add new quests and
-- new factions. Several players may help: give several files.
--
--   lua5.1 tools/found.lua <Emissary.lua>...              every faction, in short
--   lua5.1 tools/found.lua <faction> <Emissary.lua>...    its quests, ready for a file of Data/Factions
--
-- The file: World of Warcraft/<Forever>/WTF/Account/<account>/SavedVariables/Emissary.lua
local TOOL = arg[0]:match("^(.*)tools/[^/]*$") or ""
dofile(TOOL .. "Emissary/Init.lua")
dofile(TOOL .. "Emissary/Domain/Standing.lua")
dofile(TOOL .. "Emissary/Data/Reputations.lua")
local E = Emissary

local faction, files = nil, {}
for _, value in ipairs(arg) do
  if tonumber(value) then faction = tonumber(value) else files[#files + 1] = value end
end
if #files == 0 then
  io.stderr:write("usage: lua5.1 tools/found.lua [faction] <Emissary.lua>...\n")
  os.exit(1)
end

-- Someone else's file: only text, and nothing within its reach.
local function saved(path)
  local file = assert(io.open(path, "rb"))
  local text = file:read("*a")
  file:close()
  assert(text:sub(1, 1) ~= "\27", path .. " is not a text file")
  local box = {}
  setfenv(assert(loadstring(text, path)), box)()
  return type(box.EmissaryDB) == "table" and box.EmissaryDB.found or {}
end

-- faction -> quest -> { found, rep (nil when no tier explains the points), gained, clash }
local all = {}
for _, path in ipairs(files) do
  for id, found in pairs(saved(path)) do
    for number, gained in pairs(found.points or {}) do
      local quests = all[number] or {}
      all[number] = quests
      local rep = E.Standing.Reward(gained, found.diplomat)
      local before = quests[id]
      if not before then
        quests[id] = { found = found, rep = rep, gained = gained, side = found.side, min = found.min }
      else
        before.clash = before.clash or before.rep ~= rep
        before.min = math.min(before.min or 99, found.min or 99)
        if before.side ~= found.side then before.side = nil end
        before.found.start = before.found.start or found.start
      end
    end
  end
end

local function sorted(list)
  local out = {}
  for id in pairs(list) do out[#out + 1] = id end
  table.sort(out)
  return out
end

if not faction then
  for _, number in ipairs(sorted(all)) do
    local count, points = 0, 0
    for _, quest in pairs(all[number]) do count, points = count + 1, points + (quest.rep or 0) end
    print(("%5d  %-32s %3d quests  %6d points"):format(number, E.Reputations[number] or "?", count, points))
  end
  return
end

local function place(spot)
  local out = {}
  if spot.name then out[1] = ("name = %q"):format(spot.name) end
  for _, key in ipairs({ "map", "x", "y" }) do
    if spot[key] then out[#out + 1] = key .. " = " .. spot[key] end
  end
  return "{ " .. table.concat(out, ", ") .. " }"
end

print(("-- %s. Written down in the game by Core/Notebook.lua."):format(E.Reputations[faction] or faction))
for _, id in ipairs(sorted(all[faction] or {})) do
  local quest = all[faction][id]
  local found, notes = quest.found, {}
  local where = found.start or found.finish or {}
  local parts = { ("name = %q"):format(found.name or "?"), "level = " .. (found.level or quest.min or 0), "min = " .. (quest.min or 0) }
  if where.map then parts[#parts + 1] = "zone = " .. where.map end
  parts[#parts + 1] = "rep = " .. (quest.rep or 0)
  if quest.side then parts[#parts + 1] = ("side = %q"):format(quest.side) end
  if found.repeatable then parts[#parts + 1] = "repeatable = true" end
  for _, key in ipairs({ "start", "finish" }) do
    if found[key] then parts[#parts + 1] = key .. " = " .. place(found[key]) end
  end
  if not quest.rep then notes[#notes + 1] = ("%g points fit no tier"):format(quest.gained) end
  if quest.clash then notes[#notes + 1] = "the files disagree on the points" end
  if found.locale and found.locale:sub(1, 2) ~= "en" then notes[#notes + 1] = "name in " .. found.locale end
  print(("  [%d] = { %s },%s"):format(id, table.concat(parts, ", "), #notes > 0 and " -- " .. table.concat(notes, "; ") or ""))
end
