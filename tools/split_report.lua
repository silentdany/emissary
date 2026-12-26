-- Cuts Emissary-rapport.txt (written by tools/Emissary.cmd on the player's
-- computer) back into the files of the game.
--
--   lua5.1 tools/split_report.lua Emissary-rapport.txt <folder>
local path, folder = assert(arg[1], "which report?"), assert(arg[2], "into which folder?")
local out, total = nil, 0
for line in io.lines(path) do
  local name = line:match("^%-%-@@ (.-)\r?$")
  if name then
    if out then out:close() end
    -- "account1/Some Realm/Name/SavedVariables/Emissary.lua" -> one flat, safe name
    name = name:gsub("SavedVariables/", ""):gsub("[^%w._-]+", "_")
    out, total = assert(io.open(folder .. "/" .. name, "w")), total + 1
    print(name)
  elseif out then
    out:write(line, "\n")
  end
end
if out then out:close() end
assert(total > 0, "not a report")
