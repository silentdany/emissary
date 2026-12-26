-- The character as the pure files want it: Character.Read() gives `c`. What
-- changed is announced once, a moment later: EMISSARY_CHANGED.
local E = Emissary
local Safe = E.Safe

local Character = {
  DIPLOMAT = 1225485,  -- Legacy talents, by spell
  BARTERING = 1225459,
  DELAY = 0.3,
}
E.Character = Character

local talents -- read when they change: the tree is long to walk

local function readTalents()
  talents = { diplomat = Safe.LegacyRank(Character.DIPLOMAT), bartering = Safe.LegacyRank(Character.BARTERING) }
end

-- A faction never met is not in the game's list yet: Neutral, 0.
local function standing(faction)
  return Safe.Standing(faction) or 0
end

local function build()
  if not talents then readTalents() end
  local map = Safe.Map()
  local x, y = Safe.Position(map)
  local width, height = Safe.MapSize(map)
  local done = {}
  return {
    level = Safe.Level(), race = Safe.Race(), class = Safe.Class(), side = Safe.Side(),
    diplomat = talents.diplomat, bartering = talents.bartering,
    map = map, x = width and x or nil, y = y, width = width, height = height,
    standing = standing, knows = Safe.Knows, count = Safe.Count,
    onQuest = Safe.OnQuest, ready = Safe.QuestReady, skill = Safe.Skill,
    -- The same quest is asked for many times while a page is drawn.
    done = function(id)
      if done[id] == nil then done[id] = Safe.QuestDone(id) end
      return done[id]
    end,
  }
end

local current

-- The same answer until something changes. Our place alone is read each time.
function Character.Read()
  if not current then current = build() end
  local map = Safe.Map()
  if map ~= current.map then current = build() end
  local x, y = Safe.Position(current.map)
  current.x, current.y = current.width and x or nil, y
  return current
end

local waiting = false

function Character.Changed()
  current = nil
  if waiting or not E.ready then return end
  waiting = true
  C_Timer.After(Character.DELAY, function()
    waiting = false
    current = nil
    E:Fire("EMISSARY_CHANGED")
  end)
end

for _, event in ipairs({ "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "QUEST_LOG_UPDATE", "UPDATE_FACTION",
  "PLAYER_LEVEL_UP", "ZONE_CHANGED_NEW_AREA", "BAG_UPDATE_DELAYED", "SKILL_LINES_CHANGED", "PLAYER_ENTERING_WORLD" }) do
  E:On(event, Character.Changed)
end
E:On("TRAIT_CONFIG_UPDATED", function()
  talents = nil
  Character.Changed()
end)
