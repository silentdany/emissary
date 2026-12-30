-- Names in the language of the client. The data are in English: the game knows
-- its own quests, items and zones, but answers for some only after a moment.
local E = Emissary
local L = E.L
local Safe = E.Safe

local Names = {}
E.Names = Names

local asked = {}
local english = GetLocale() == "enUS" or GetLocale() == "enGB"

function Names.Quest(quest)
  if english and not quest.found then return quest.name end
  local title = Safe.Read(C_QuestLog and C_QuestLog.GetTitleForQuestID, quest.id)
  if type(title) == "string" and title ~= "" then return title end
  if not asked[quest.id] then
    asked[quest.id] = true
    Safe.Read(C_QuestLog and C_QuestLog.RequestLoadQuestByID, quest.id)
  end
  return quest.name
end

function Names.Item(id, faction)
  local name = Safe.Read(C_Item and C_Item.GetItemNameByID, id)
  if type(name) == "string" and name ~= "" then return name end
  if not asked["item" .. id] then
    asked["item" .. id] = true
    Safe.Read(C_Item and C_Item.RequestLoadItemDataByID, id)
  end
  return faction and faction.items and faction.items[id] or L.ITEM:format(id)
end

function Names.ItemIcon(id)
  return Safe.Read(C_Item and C_Item.GetItemIconByID, id)
end

-- The color of its quality, a little lighter than in the bags: the blue and the
-- purple of the game are hard to read on our rows. The data do not know every quality.
local LIGHT = 0.3

function Names.ItemColor(reward)
  local quality = reward.quality or Safe.Number(C_Item and C_Item.GetItemQualityByID, reward.item)
  local r, g, b = Safe.Read(quality and C_Item and C_Item.GetItemQualityColor, quality)
  if type(r) ~= "number" then return nil end
  return { r + (1 - r) * LIGHT, g + (1 - g) * LIGHT, b + (1 - b) * LIGHT }
end

-- What it is, in the words of the game: { "Leather", "Hands" }, { "Dagger" },
-- { "Finger" }, { "Tailoring" } for a pattern.
local ARMOR = 4
local CLOTH_ON_ALL = { INVTYPE_CLOAK = true }

function Names.ItemKind(id)
  local kind, subkind, slot, class, subclass = Safe.ItemKind(id)
  local out = {}
  if class == ARMOR then
    if subclass ~= 0 and type(subkind) == "string" and subkind ~= "" and not CLOTH_ON_ALL[slot] then out[1] = subkind end
    local where = type(slot) == "string" and slot ~= "" and _G[slot]
    if type(where) == "string" and where ~= "" and where ~= out[1] then out[#out + 1] = where end
  elseif type(subkind) == "string" and subkind ~= "" then
    out[1] = subkind
  end
  if #out == 0 and type(kind) == "string" and kind ~= "" then out[1] = kind end
  return out
end

function Names.Skill(line)
  return Safe.SkillName(line) or L["SKILL_" .. line]
end

function Names.Map(map)
  local info = map and map > 0 and Safe.Read(C_Map and C_Map.GetMapInfo, map)
  return type(info) == "table" and info.name or L.ELSEWHERE
end

function Names.Faction(faction)
  local data = Safe.Read(C_Reputation and C_Reputation.GetFactionDataByID, faction.id)
  return type(data) == "table" and Safe.Value(data.name) or L["FACTION_" .. faction.key]
end

-- What a gift takes from another faction, nil when it takes nothing.
function Names.Loss(quest)
  local other = quest.loses and E.Factions.Get(quest.loses[1])
  return other and L.GIFT_LOSS:format(Names.Number(quest.loses[2]), Names.Faction(other)) or nil
end

-- Why a faction has no quest to show: all we have on it, or the words of the
-- game about it and what the notebook will do.
function Names.Silence(faction)
  if faction.hunt or faction.donations then return L.QUESTS_NONE end
  local words = Safe.FactionWords(faction.id)
  return (words and words .. "\n\n" or "") .. L.NOT_YET
end

-- The game's own words for its levels: "Honored", "Honoré".
function Names.Level(level)
  local word = _G["FACTION_STANDING_LABEL" .. level.id]
  return type(word) == "string" and word or L["LEVEL_" .. level.key]
end

-- The standing at so many points: "Honored", or "Exalted and 999".
function Names.Standing(points)
  local level, into = E.Standing.Of(points)
  local name = Names.Level(level)
  return into > 0 and L.LEVEL_AND:format(name, Names.Number(into)) or name
end

-- 36.6, as the maps of the game and of the guides write it.
local function decimal(value)
  return ("%.1f"):format(value)
end

-- "Raene Wolfrunner, Ashenvale 36.6, 49.6"
function Names.Place(place)
  if not place then return L.UNKNOWN_PLACE end
  local where = place.map and L.PLACE:format(Names.Map(place.map), decimal(place.x), decimal(place.y)) or L.UNKNOWN_PLACE
  local name = place.object and L.OBJECT_NAME:format(place.name) or place.name
  return name and name .. "\n" .. where or where
end

-- 12345 -> "12 345", or "12,345" in English.
function Names.Number(value)
  local text = tostring(math.floor(value + 0.5))
  local sign, digits = text:match("^(-?)(%d+)$")
  digits = digits:reverse():gsub("(%d%d%d)", "%1" .. L.THOUSANDS):reverse()
  if #digits > 0 and digits:sub(1, #L.THOUSANDS) == L.THOUSANDS then digits = digits:sub(#L.THOUSANDS + 1) end
  return sign .. digits
end

-- With its decimals when it has some, two at most: 2.5.
function Names.Exact(value)
  local cents = math.floor(value * 100 + 0.5)
  local digits = ("%02d"):format(cents % 100):gsub("0+$", "")
  return Names.Number(math.floor(cents / 100)) .. (digits ~= "" and L.DECIMAL .. digits or "")
end

-- Copper -> "1,080g", "12g 50s".
function Names.Money(copper)
  local gold, silver, rest = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
  local parts = {}
  if gold > 0 then parts[#parts + 1] = L.GOLD:format(Names.Number(gold)) end
  if silver > 0 then parts[#parts + 1] = L.SILVER:format(silver) end
  if rest > 0 or #parts == 0 then parts[#parts + 1] = L.COPPER:format(rest) end
  return table.concat(parts, " ")
end

E:On("QUEST_DATA_LOAD_RESULT", function(_, id)
  if asked[id] then E.Character.Changed() end
end)
E:On("GET_ITEM_INFO_RECEIVED", function(_, id)
  if asked["item" .. tostring(id)] then E.Character.Changed() end
end)
