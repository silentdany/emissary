-- Every read of the game that can fail or be hidden goes through here.
--
-- Since patch 12.0 the client may return "secret" values: they can be shown but
-- not compared, joined or used in math (doing so raises an error). Each reader
-- returns nil when the function is missing, fails, or when the value is secret.
local E = Emissary

local Safe = {}
E.Safe = Safe

function Safe.Value(value)
  if canaccessvalue and not canaccessvalue(value) then return nil end
  return value
end

-- Calls fn and hides what must not be read. Up to four results.
function Safe.Read(fn, ...)
  if not fn then return nil end
  local ok, a, b, c, d = pcall(fn, ...)
  if not ok then return nil end
  local V = Safe.Value
  return V(a), V(b), V(c), V(d)
end
local read = Safe.Read

function Safe.Number(fn, ...)
  local value = read(fn, ...)
  return type(value) == "number" and value or nil
end

function Safe.Level()
  return Safe.Number(UnitLevel, "player") or 1
end

-- The number of a race, the same in every language.
function Safe.Race()
  local _, _, id = read(UnitRace, "player")
  return id
end

-- "ROGUE", "MAGE"...
function Safe.Class()
  local _, token = read(UnitClass, "player")
  return token
end

-- "Alliance" or "Horde".
function Safe.Side()
  return (read(UnitFactionGroup, "player"))
end

function Safe.Map()
  return Safe.Number(C_Map and C_Map.GetBestMapForUnit, "player")
end

-- Our position on a map, from 0 to 1. The game says nothing in instances.
function Safe.Position(map)
  local position = map and read(C_Map and C_Map.GetPlayerMapPosition, map, "player")
  if type(position) ~= "table" then return nil end
  local x, y = read(position.GetXY, position)
  if type(x) ~= "number" or type(y) ~= "number" or (x == 0 and y == 0) then return nil end
  return x, y
end

-- Width and height of a map, in yards.
function Safe.MapSize(map)
  local width, height = read(C_Map and C_Map.GetMapWorldSize, map)
  if type(width) ~= "number" or type(height) ~= "number" or width <= 0 then return nil end
  return width, height
end

function Safe.Facing()
  return Safe.Number(GetPlayerFacing)
end

function Safe.Knows(spell)
  return read(C_SpellBook and C_SpellBook.IsSpellKnown, spell) == true
end

function Safe.QuestDone(id)
  return read(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted, id) == true
end

function Safe.OnQuest(id)
  return read(C_QuestLog and C_QuestLog.IsOnQuest, id) == true
end

function Safe.QuestReady(id)
  return read(C_QuestLog and C_QuestLog.ReadyForTurnIn, id) == true
end

function Safe.QuestTitle(id)
  local title = read(C_QuestLog and C_QuestLog.GetTitleForQuestID, id)
  return type(title) == "string" and title ~= "" and title or nil
end

function Safe.QuestLevel(id)
  local level = Safe.Number(C_QuestLog and C_QuestLog.GetQuestDifficultyLevel, id)
  return level and level > 0 and level or nil
end

function Safe.QuestRepeats(id)
  return read(C_QuestLog and C_QuestLog.IsRepeatableQuest, id) == true
end

-- The quest of the window that is open.
function Safe.QuestShown()
  return Safe.Number(GetQuestID)
end

-- The person or the object of that window: "Creature", its number, its name.
-- Nothing when it is a player.
function Safe.QuestGiver()
  for _, unit in ipairs({ "questnpc", "npc" }) do
    local guid = read(UnitGUID, unit)
    local kind, id = nil, nil
    if type(guid) == "string" then kind, id = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-") end
    if kind then return kind, tonumber(id), (read(UnitName, unit)) end
  end
end

-- Our rank in a profession, by its number. 0 when we do not have it.
function Safe.Skill(line)
  if not GetProfessions then return 0 end
  local ok, first, second, archaeology, fishing, cooking, aid = pcall(GetProfessions)
  if not ok then return 0 end
  local all = { first or 0, second or 0, archaeology or 0, fishing or 0, cooking or 0, aid or 0 }
  for _, index in ipairs(all) do
    if index ~= 0 then
      local fine, _, _, rank, _, _, _, number = pcall(GetProfessionInfo, index)
      if fine and Safe.Value(number) == line then return Safe.Value(rank) or 0 end
    end
  end
  return 0
end

-- The name of a profession, in the language of the client.
function Safe.SkillName(line)
  return (Safe.Read(C_TradeSkillUI and C_TradeSkillUI.GetTradeSkillDisplayName, line))
end

-- Points since Neutral. Nil when the game does not know the faction yet.
function Safe.Standing(faction)
  local data = read(C_Reputation and C_Reputation.GetFactionDataByID, faction)
  local value = type(data) == "table" and Safe.Value(data.currentStanding)
  return type(value) == "number" and value or nil
end

-- What we hold of an item. The bank counts: the cloth is often there.
function Safe.Count(item)
  return Safe.Number(C_Item and C_Item.GetItemCount, item, true) or 0
end

-- What an item is, in the words of the game: "Armor", "Leather", "INVTYPE_HAND",
-- then its class and its subclass by number.
function Safe.ItemKind(id)
  if not (C_Item and C_Item.GetItemInfoInstant) then return nil end
  local ok, _, kind, subkind, slot, _, class, subclass = pcall(C_Item.GetItemInfoInstant, id)
  if not ok then return nil end
  local V = Safe.Value
  return V(kind), V(subkind), V(slot), V(class), V(subclass)
end

-- The rank of a talent of the Legacy tree, found by its spell. The tree is
-- number 45 of the talent systems of the client.
local LEGACY = 45

local function rankIn(config, node, spell)
  local info = read(C_Traits.GetNodeInfo, config, node)
  for _, entry in ipairs(type(info) == "table" and info.entryIDs or {}) do
    local entryInfo = read(C_Traits.GetEntryInfo, config, entry)
    local definition = type(entryInfo) == "table" and entryInfo.definitionID
      and read(C_Traits.GetDefinitionInfo, entryInfo.definitionID)
    if type(definition) == "table" and definition.spellID == spell then
      return Safe.Value(info.activeRank) or 0
    end
  end
end

function Safe.LegacyRank(spell)
  local config = C_Traits and read(C_Traits.GetConfigIDBySystemID, LEGACY)
  local info = config and read(C_Traits.GetConfigInfo, config)
  for _, tree in ipairs(type(info) == "table" and info.treeIDs or {}) do
    for _, node in ipairs(read(C_Traits.GetTreeNodes, tree) or {}) do
      local rank = rankIn(config, node, spell)
      if rank then return rank end
    end
  end
  return 0
end

-- The name of any faction, in the language of the client.
function Safe.FactionName(faction)
  local data = read(C_Reputation and C_Reputation.GetFactionDataByID, faction)
  return type(data) == "table" and Safe.Value(data.name) or nil
end

-- What the game itself says of a faction, in the language of the client.
function Safe.FactionWords(faction)
  local data = read(C_Reputation and C_Reputation.GetFactionDataByID, faction)
  local words = type(data) == "table" and Safe.Value(data.description)
  return type(words) == "string" and words ~= "" and words or nil
end

-- What we carry, in copper.
function Safe.Money()
  return Safe.Number(GetMoney)
end
