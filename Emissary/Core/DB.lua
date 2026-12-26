-- SavedVariables: defaults, never a saved value replaced.
local E = Emissary

local DB = { VERSION = 1 }
E.DB = DB

local function accountDefaults()
  return {
    version = DB.VERSION,
    config = {
      sound = true,
      worldMap = true,
      miniMap = true,
      spillover = { rate = 0.25, cap = 42000 }, -- see Domain/Spillover.lua
      minimap = { hide = false, angle = 225 },
    },
    seen = {},   -- quest -> faction -> points before any talent, seen when handed in (Core/Learn.lua)
    shared = {}, -- quest -> did the other capitals get their part? (Core/Learn.lua)
    found = {},  -- quest -> what the game showed of a quest no list knows (Core/Notebook.lua)
    prices = {}, -- item -> copper for one, typed by the player
  }
end

local function characterDefaults()
  return {
    version = DB.VERSION,
    faction = 69,
    target = 42000,
    strategy = "CHEAP",
    filter = "TODO",
    rewards = "MINE",
    mount = "FAST",
    mini = { shown = false },
    taken = {}, -- quest in the log -> who gave it, and our level then (Core/Notebook.lua)
  }
end

local function fill(target, defaults)
  for key, value in pairs(defaults) do
    if type(value) == "table" then
      if type(target[key]) ~= "table" then target[key] = {} end
      fill(target[key], value)
    elseif type(target[key]) ~= type(value) then
      target[key] = value
    end
  end
  return target
end

function DB.Load()
  EmissaryDB = fill(type(EmissaryDB) == "table" and EmissaryDB or {}, accountDefaults())
end

function DB.LoadCharacter()
  EmissaryCharDB = fill(type(EmissaryCharDB) == "table" and EmissaryCharDB or {}, characterDefaults())
end
