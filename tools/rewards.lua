-- Writes what each faction sells or gives at a standing, one file by faction:
-- Emissary/Data/Factions/<Name>Rewards.lua (docs/DATA.md, "The rewards").
--
--   lua5.1 tools/rewards.lua <ForeverDB/Data> <catalogue>
--
-- The catalogue is a folder with ItemSparse.csv, Item.csv and Faction.csv of the
-- client (wago.tools/db2, same build). The client says what an item asks for;
-- ForeverDB.net (GPL-3.0, credit required) says who sells it, for how much, and
-- whether players saw it in Forever.
local folder, catalogue = arg[1], arg[2]

local FRIENDLY, HONORED, REVERED, EXALTED = 3000, 9000, 21000, 42000
local RANKS = { [4] = FRIENDLY, [5] = HONORED, [6] = REVERED, [7] = EXALTED }

---------------------------------------------------------------------------
-- What the client no longer says, by hand. Sources: docs/DATA.md
---------------------------------------------------------------------------

-- Sellers of a faction whose items do not name it.
local SELLERS = { [730] = { 13217 }, [729] = { 13219 }, [890] = { 14753 }, [889] = { 14754 }, [92] = { 253140 }, [93] = { 253139 },
  [2747] = { 256629 } }
-- Not in ForeverDB: Lokhtos Darkbargainer, of the Thorium Brotherhood.
local LOKHTOS = 12944
local PLACES = { [LOKHTOS] = { "Lokhtos Darkbargainer" } }

-- Alterac Valley, and the mantles of the Dawn: standings of Classic (CMaNGOS
-- classic-db, item_template.RequiredReputationRank).
local CLASSIC = {
  [730] = { [19032] = 4, [19084] = 5, [19086] = 5, [19091] = 5, [19092] = 5, [19093] = 5, [19094] = 5, [19097] = 5, [19098] = 5,
    [19045] = 6, [19100] = 6, [19102] = 6, [19104] = 6, [19030] = 7 },
  [729] = { [19031] = 4, [19083] = 5, [19085] = 5, [19087] = 5, [19088] = 5, [19089] = 5, [19090] = 5, [19095] = 5, [19096] = 5,
    [19046] = 6, [19099] = 6, [19101] = 6, [19103] = 6, [19029] = 7 },
  [529] = { [18169] = 6, [18170] = 6, [18171] = 6, [18172] = 6, [18173] = 6 },
}
for id, rank in pairs({ [19316] = 5, [19317] = 5, [19319] = 6, [19320] = 6, [19308] = 7, [19309] = 7, [19310] = 7, [19311] = 7,
  [19312] = 7, [19315] = 7, [19321] = 7, [19323] = 7, [19324] = 7, [19325] = 7, [21563] = 7 }) do
  CLASSIC[730][id], CLASSIC[729][id] = rank, rank
end

-- Sold by the Thorium Brotherhood in Classic (CMaNGOS, npc_vendor): nobody has
-- recorded its seller in Forever yet.
local THORIUM = {}
for id in ("17018 17022 17023 17051 19444 20761 17017 17025 17049 17059 17060 19206 19219 19330 19448 17052 17053 19207 "
  .. "19208 19209 19220 19331 19332 19333 19449 19210 19211 19212 20040"):gmatch("%d+") do THORIUM[tonumber(id)] = true end

-- Given by a quest that asks for a standing (CMaNGOS, quest_template): { faction,
-- standing, quest, its name, note }. Without a note of its own, the standing is
-- that of Classic.
local QUESTS = {
  [21326] = { 576, EXALTED, 8481, "The Root of All Evil" },
  [20132] = { 509, EXALTED, 8115, "Control Five Bases" },
  [20131] = { 510, EXALTED, 8122, "Take Five Bases" },
  [18182] = { 529, EXALTED, 5524, "Chromatic Mantle of the Dawn" },
  [17900] = { 730, FRIENDLY, 7168, "Rise and Be Recognized" }, [17901] = { 730, HONORED, 7169, "Honored Amongst the Guard" },
  [17902] = { 730, REVERED, 7170, "Earned Reverence" }, [17903] = { 730, EXALTED, 7171, "Legendary Heroes" },
  [17904] = { 730, 42999, 7172, "The Eye of Command" },
  [17905] = { 729, FRIENDLY, 7163, "Rise and Be Recognized" }, [17906] = { 729, HONORED, 7164, "Honored Amongst the Clan" },
  [17907] = { 729, REVERED, 7165, "Earned Reverence" }, [17908] = { 729, EXALTED, 7166, "Legendary Heroes" },
  [17909] = { 729, 42999, 7167, "The Eye of Command" },
}
-- New in Forever: ForeverDB says which quest gives the item, the guides say Honored.
for item, quest in pairs({ [271794] = { 92, 93045, "Test Your Theory" }, [271801] = { 92, 93128, "Khan Jehn" },
  [271796] = { 93, 92873, "Proof of Concept" }, [271800] = { 93, 93196, "Khan Jehn" } }) do
  -- One of three to choose.
  local same = item == 271794 and { 271794, 271795, 271799 } or item == 271801 and { 271801, 271802, 271805 }
    or item == 271796 and { 271796, 271797, 271798 } or { 271800, 271803, 271804 }
  for _, id in ipairs(same) do QUESTS[id] = { quest[1], HONORED, quest[2], quest[3], "GUIDE" } end
end

-- Paid in tokens, at a standing the tables of the client do not tie to the item:
-- { token, item = { rank, how many } }. ForeverDB saw who sells them; the ranks and
-- the counts are those of the players' guides, all alike, and the client has
-- those very counts in ItemExtendedCost (docs/DATA.md).
local TOTEM, BEADS = 254432, 263439
local OWN, RIVAL = { 5, 15 }, { 7, 60 }
local GELKIS = { 274491, 253974, 249486, 249489, 252833, 254682 }
local MAGRAM = { 250979, 250985, 251458, 251390, 269903, 269901 }
local TOKENS = {
  [92] = { TOTEM, {} }, [93] = { TOTEM, {} },
  [2747] = { BEADS, { [274415] = { 4, 5 }, [262801] = { 5, 15 }, [254134] = { 5, 10 }, [274424] = { 5, 10 }, [274417] = { 6, 10 },
    [274418] = { 6, 10 }, [274419] = { 6, 20 }, [274420] = { 6, 20 }, [268873] = { 7, 25 }, [13517] = { 7, 10 } } },
}
-- Each clan sells its own six for little, and the six of the other for a lot.
for _, item in ipairs(GELKIS) do TOKENS[92][2][item], TOKENS[93][2][item] = OWN, RIVAL end
for _, item in ipairs(MAGRAM) do TOKENS[93][2][item], TOKENS[92][2][item] = OWN, RIVAL end

-- The mounts of a people: sold by these, Exalted for the others (`mount` of the faction).
local STABLES = { [69] = { 4730 }, [72] = { 384 }, [47] = { 1261 }, [54] = { 7955 }, [76] = { 3362 }, [81] = { 3685 }, [68] = { 4731 },
  [530] = { 7952 }, [589] = { 10618 } }

-- Left over in the client: no reward.
local LEFT_OUT = { [1164] = true, [4996] = true, [215450] = true }

---------------------------------------------------------------------------
-- Reading
---------------------------------------------------------------------------

-- One line of CSV; quoted fields may hold commas, doubled quotes and new lines.
local function csv(name, keep)
  local file = assert(io.open(catalogue .. "/" .. name .. ".csv", "rb"))
  local text, at = file:read("*a"):gsub("\r\n", "\n"), 1
  file:close()
  local function line()
    if at > #text then return nil end
    local fields = {}
    while true do
      local value
      if text:sub(at, at) == '"' then
        local from, parts = at + 1, {}
        while true do
          local stop = text:find('"', from, true)
          parts[#parts + 1] = text:sub(from, stop - 1)
          if text:sub(stop + 1, stop + 1) ~= '"' then at = stop + 1 break end
          parts[#parts + 1], from = '"', stop + 2
        end
        value = table.concat(parts)
      else
        local stop = text:find("[,\n]", at) or #text + 1
        value, at = text:sub(at, stop - 1), stop
      end
      fields[#fields + 1] = value
      local mark = text:sub(at, at)
      at = at + 1
      if mark ~= "," then return fields end
    end
  end
  local head, rows = line(), {}
  for fields in line do
    local id, row = tonumber(fields[1]), {}
    for i, key in ipairs(head) do if keep[key] then row[key] = keep[key] == "text" and fields[i] or tonumber(fields[i]) end end
    if id then rows[id] = row end
  end
  return rows
end

local sparse = csv("ItemSparse", { Display_lang = "text", MinReputation = 1, MinFactionID = 1, BuyPrice = 1, RequiredLevel = 1,
  RequiredSkill = 1, RequiredSkillRank = 1, AllowableClass = 1, OverallQualityID = 1 })
local kinds = csv("Item", { ClassID = 1, SubclassID = 1, InventoryType = 1 })
local names = csv("Faction", { Name_lang = "text" })

local db = {}
for _, file in ipairs({ "NPCs", "Items", "Gear" }) do
  local run = assert(loadfile(folder .. "/" .. file .. ".lua"))
  setfenv(run, {})
  run("ForeverDB", db)
end
local build = assert(io.open(folder .. "/NPCs.lua")):read("*l"):match("build (%d[%d%.]*%d)")

local byName = {}
for id, faction in pairs(names) do byName[faction.Name_lang] = id end

-- Our own factions, and the name of their files.
local ours, files = {}, {}
Emissary = { Factions = { Add = function(faction) ours[#ours + 1] = faction end } }
dofile("Emissary/Data/Capitals.lua")
dofile("Emissary/Data/Cartel.lua")
for line in io.lines("Emissary/Emissary.toc") do
  local name = line:match("^Data/Factions/(%a+)%.lua")
  if name and not name:find("Quests$") and not name:find("Rewards$") then
    dofile("Emissary/Data/Factions/" .. name .. ".lua")
    files[ours[#ours].id] = name
  end
end

---------------------------------------------------------------------------
-- Sorting: faction -> item -> what we say of it
---------------------------------------------------------------------------

-- { npc, price, stack, limited, npc, price... } -> { npc = price }, and the stack
local function sellers(item)
  local out, list = {}, db.sold[item] or {}
  for i = 1, #list, 4 do out[list[i]] = { price = list[i + 1], stack = list[i + 2] } end
  return out
end

local function has(list, value)
  for _, entry in ipairs(list or {}) do if entry == value then return true end end
  return false
end

local rewards, mine = {}, {} -- mine: faction -> npc -> true
for _, faction in ipairs(ours) do rewards[faction.id], mine[faction.id] = {}, {} end
for id, list in pairs(SELLERS) do for _, npc in ipairs(list) do mine[id][npc] = true end end

local function asks(item)
  local fact = db.items[item]
  local name, rank = ("|" .. (fact or "")):match("|r([^~|]+)~(%d)")
  local row = sparse[item]
  if row and row.MinFactionID ~= 0 then return row.MinFactionID, row.MinReputation end
  if name then return byName[name], tonumber(rank) end
  return nil, row and row.MinReputation or 0
end

local function new(item) return ("|" .. (db.items[item] or "") .. "|"):find("|n|", 1, true) ~= nil end

local function add(id, item, at, extra)
  -- Without a name, all we have is a number.
  if LEFT_OUT[item] or not at or not (sparse[item] or db.soldNames[item]) then return end
  local entry = { item = item, at = at, by = {} }
  for key, value in pairs(extra or {}) do entry[key] = value end
  for npc, sale in pairs(sellers(item)) do
    if (mine[id][npc] or extra and has(extra.stable, npc)) and db.npcs[npc] then
      entry.by[#entry.by + 1] = npc
      if sale.price > 0 then entry.price, entry.stack = sale.price, sale.stack end
      -- A seller known from Classic alone.
      if db.npcs[npc][7] ~= 1 and not entry.note then entry.note = "SELLER" end
      if db.npcs[npc][7] == 1 and entry.note == "SELLER" then entry.note = nil end
    end
  end
  table.sort(entry.by)
  if #entry.by == 0 and not entry.quest then
    if id == 59 and THORIUM[item] then
      entry.by, entry.price, entry.note = { LOKHTOS }, sparse[item].BuyPrice, "SELLER"
    elseif new(item) then
      entry.note = "UNSEEN"
    else
      return -- of another version of the game, or not sold by a seller we know well
    end
  end
  rewards[id][item] = entry
end

local all = {}
for item in pairs(sparse) do all[item] = true end
for item in pairs(db.items) do all[item] = true end
-- First who sells for whom, then what they sell.
for item in pairs(all) do
  local id = asks(item)
  if id and mine[id] then for npc in pairs(sellers(item)) do mine[id][npc] = true end end
end
for item in pairs(all) do
  local id, rank = asks(item)
  if id and rewards[id] and not QUESTS[item] then
    add(id, item, RANKS[rank])
  elseif not id and RANKS[rank] then
    -- The item keeps a standing and names no faction: that of who sells it.
    for faction, list in pairs(mine) do
      for npc in pairs(sellers(item)) do if list[npc] then add(faction, item, RANKS[rank]) break end end
    end
  end
end
-- The mantles of the Dawn are paid in tokens: their sellers give no price.
for id, list in pairs(CLASSIC) do for item, rank in pairs(list) do add(id, item, RANKS[rank], { note = "RANK" }) end end
for id, shop in pairs(TOKENS) do
  for item, sale in pairs(shop[2]) do add(id, item, RANKS[sale[1]], { note = "GUIDE", cost = { shop[1], sale[2] } }) end
end
for item, quest in pairs(QUESTS) do add(quest[1], item, quest[2], { quest = { quest[3], quest[4] }, note = quest[5] or "RANK" }) end
for id, stable in pairs(STABLES) do
  for _, npc in ipairs(stable) do
    for item in pairs(db.sold) do
      local kind = kinds[item]
      if kind and kind.ClassID == 15 and kind.SubclassID == 5 and sellers(item)[npc] then
        add(id, item, EXALTED, { mount = true, stable = stable })
      end
    end
  end
end

---------------------------------------------------------------------------
-- Writing
---------------------------------------------------------------------------

-- Table SkillLine: First Aid of Classic (2942) is a part of First Aid (129), the
-- one a character has.
local PARENTS = { [2942] = 129 }

local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", false, "SHAMAN", "MAGE", "WARLOCK", false, "DRUID" }
local EVERY = 0
for i, class in ipairs(CLASSES) do if class then EVERY = EVERY + 2 ^ (i - 1) end end

local function classes(mask)
  if not mask or mask < 0 then return nil end
  local out, sum = {}, 0
  for i, class in ipairs(CLASSES) do
    if class and math.floor(mask / 2 ^ (i - 1)) % 2 == 1 then out[#out + 1], sum = class, sum + 2 ^ (i - 1) end
  end
  return sum < EVERY and #out > 0 and out or nil
end

-- What the client says of an item, or ForeverDB when the client has no line:
-- "slot;class;subclass;level;..."
local function facts(entry)
  local item = entry.item
  local row, kind = sparse[item] or {}, kinds[item] or {}
  local slot, class, sub, level = (db.gear[item] or ""):match("^(%d*);(%d*);(%d*);(%d*)")
  slot, class, sub = kind.InventoryType or tonumber(slot), kind.ClassID or tonumber(class), kind.SubclassID or tonumber(sub)
  entry.name = row.Display_lang or db.soldNames[item]
  entry.level = row.RequiredLevel or tonumber(level) or 0
  entry.quality = row.OverallQualityID
  -- Arrows (6, 2) and quivers (11, 2) go with a bow (2, 2), bullets with a gun (2, 3).
  if class == 2 or (class == 6 or class == 11) and (sub == 2 or sub == 3) then entry.weapon = sub end
  -- A cloak is cloth, and everybody wears one. So do they what is only for show (5).
  if class == 4 and slot ~= 16 and sub ~= 0 and sub ~= 5 then entry.armor = sub end
  if row.RequiredSkill and row.RequiredSkill > 0 then entry.skill = { PARENTS[row.RequiredSkill] or row.RequiredSkill, row.RequiredSkillRank } end
  entry.classes = classes(row.AllowableClass)
  entry.order = ("%06d %d %d %03d %s %03d"):format(entry.at, 9 - (entry.quality or 3), class or 99, sub or 99, entry.name, 999 - entry.level)
end

local function write(id, name)
  local list, people = {}, {}
  for _, entry in pairs(rewards[id]) do
    facts(entry)
    list[#list + 1] = entry
    for _, npc in ipairs(entry.by) do people[npc] = true end
  end
  if #list == 0 then return 0 end
  table.sort(list, function(a, b) return a.order < b.order end)
  local out = {
    "-- Data: ForeverDB.net (https://foreverdb.net), build " .. build .. ". Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).",
    "-- Derived from their Data/NPCs.lua, Items.lua and Gear.lua, and from table ItemSparse of the client. Written by",
    "-- tools/rewards.lua: do not edit by hand.",
    "-- luacheck: max line length 999",
    ("Emissary.Factions.AddRewards(%d, {"):format(id),
  }
  local order = {}
  for npc in pairs(people) do order[#order + 1] = npc end
  table.sort(order)
  for _, npc in ipairs(order) do
    local who = PLACES[npc] or db.npcs[npc]
    out[#out + 1] = who[3] and ("  [%d] = { name = %q, map = %d, x = %s, y = %s },"):format(npc, who[1], who[3], who[4], who[5])
      or ("  [%d] = { name = %q },"):format(npc, who[1])
  end
  out[#out + 1] = "}, {"
  for _, entry in ipairs(list) do
    local parts = { ("item = %d, name = %q, at = %d"):format(entry.item, entry.name, entry.at) }
    local function put(text, ...) parts[#parts + 1] = text:format(...) end
    if entry.level > 1 then put("level = %d", entry.level) end
    for _, key in ipairs({ "quality", "armor", "weapon", "price" }) do if entry[key] then put("%s = %d", key, entry[key]) end end
    if entry.price and (entry.stack or 1) > 1 then put("stack = %d", entry.stack) end
    if entry.cost then put("cost = { %d, %d }", entry.cost[1], entry.cost[2]) end
    if entry.skill then put("skill = { %d, %d }", entry.skill[1], entry.skill[2]) end
    if entry.classes then put('classes = { "%s" }', table.concat(entry.classes, '", "')) end
    if entry.mount then put("mount = true") end
    if entry.quest then put("quest = { %d, %q }", entry.quest[1], entry.quest[2]) end
    if #entry.by > 0 then put("by = { %s }", table.concat(entry.by, ", ")) end
    if entry.note then put("note = %q", entry.note) end
    out[#out + 1] = "  { " .. table.concat(parts, ", ") .. " },"
  end
  out[#out + 1] = "})\n"
  local file = assert(io.open("Emissary/Data/Factions/" .. name .. "Rewards.lua", "wb"))
  file:write(table.concat(out, "\n"))
  file:close()
  return #list
end

local total = 0
for _, faction in ipairs(ours) do
  local count = write(faction.id, files[faction.id])
  total = total + count
  print(count, files[faction.id])
end
print(total, "in all")
