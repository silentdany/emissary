-- EmissaryProbe: checks Emissary against the real game while the player simply
-- plays. Nothing to click, nothing to type, nothing on screen, nothing in the
-- chat. Everything goes to EmissaryProbeDB; tools/probe_report.lua reads it and
-- gives the answers. Same idea as SicariusProbe.
local _, P = ...
local E = Emissary

local MAX_ROWS = 300 -- by test, over all sessions
local MAX_ERRORS = 50

P.VERSION = "0.6.1"
P.frame = CreateFrame("Frame")

local rowsOf = {} -- test -> rows in the file

---------------------------------------------------------------------------
-- Reading the client without ever touching a secret value
---------------------------------------------------------------------------

function P.CanUse(value)
  if canaccessvalue then return canaccessvalue(value) and true or false end
  return true
end

-- What is stored: "<secret>" when the value must not be touched, "<nil>" when
-- there is none (a nil would vanish from the file).
function P.Describe(value, depth)
  if not P.CanUse(value) then return "<secret>" end
  local kind = type(value)
  if kind == "nil" then return "<nil>" end
  if kind == "string" or kind == "number" or kind == "boolean" then return value end
  if kind == "table" and (depth or 0) < 3 then
    local out = {}
    for key, item in pairs(value) do
      if P.CanUse(key) and (type(key) == "string" or type(key) == "number") then out[key] = P.Describe(item, (depth or 0) + 1) end
    end
    return out
  end
  return "<" .. kind .. ">"
end

local function describeAll(ok, ...)
  if not ok then
    local err = ...
    return { err = P.CanUse(err) and tostring(err) or "<secret>" }
  end
  local out = {}
  for i = 1, select("#", ...) do out[i] = P.Describe((select(i, ...))) end
  return out
end

-- { v1, v2, ... }, or { err = "..." }, or { missing = true }.
function P.Read(fn, ...)
  if type(fn) ~= "function" then return { missing = true } end
  return describeAll(pcall(fn, ...))
end

-- The first result when it can be used, or nil.
function P.First(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, value = pcall(fn, ...)
  if ok and P.CanUse(value) then return value end
  return nil
end

---------------------------------------------------------------------------
-- Results
---------------------------------------------------------------------------

function P.Log(test, ok, data, err)
  local db = EmissaryProbeDB
  if not db then return end
  rowsOf[test] = (rowsOf[test] or 0) + 1
  if rowsOf[test] > MAX_ROWS then
    db.dropped = (db.dropped or 0) + 1
    return
  end
  db.results[#db.results + 1] = {
    t = GetServerTime(), test = test, ok = ok and true or false, data = data, err = err, v = P.VERSION, addon = E.VERSION,
  }
end

-- The errors of Emissary, wherever they come from. This file is in every stack,
-- since it listens: only the folder of Emissary counts there. The handler of the
-- game still gets them all, ours or not.
local errors, count = {}, 0
local handler = geterrorhandler()
seterrorhandler(function(err, ...)
  local text = P.CanUse(err) and tostring(err) or "<secret>"
  local stack = P.First(debugstack, 3) or ""
  if text:find("Emissary", 1, true) or stack:find("AddOns/Emissary/", 1, true) then
    if errors[text] then
      errors[text].times = errors[text].times + 1
    elseif count < MAX_ERRORS then
      count = count + 1
      errors[text] = { times = 1, addon = E.VERSION, stack = stack:sub(1, 600) }
    end
  end
  return handler(err, ...)
end)

---------------------------------------------------------------------------
-- Autopilot: what needs a quiet moment runs by itself, one test at a time
---------------------------------------------------------------------------

local jobs = {}

function P.Quiet()
  return E.ready and not InCombatLockdown() and P.First(IsInInstance) == false and P.First(UnitIsDeadOrGhost, "player") ~= true
end

-- One people and one class are enough to tell our characters apart: no name.
function P.Who()
  local c = E.Character.Read()
  return ("%s-%s-%s"):format(tostring(c.side), tostring(c.race), tostring(c.class))
end

-- options.times: how many times by client build (default 1).
-- options.each: again for each character.
-- `run` gets the number of times already done; returning false means "not now".
function P.Auto(id, options, run)
  jobs[#jobs + 1] = { id = id, times = options.times or 1, each = options.each, run = run }
end

local function attempt(job)
  local db = EmissaryProbeDB
  local key = job.each and job.id .. ":" .. P.Who() or job.id
  local done = db.done[key] or 0
  if done >= job.times then return false end
  -- Counted first: a test that breaks the client must not run at each login.
  db.done[key] = done + 1
  local ok, result = pcall(job.run, done)
  if not ok then
    P.Log(job.id, false, nil, P.CanUse(result) and tostring(result) or "<secret>")
  elseif result == false then
    db.done[key] = done
    return false
  end
  return true
end

function P.Tick()
  if not P.Quiet() then return end
  for _, job in ipairs(jobs) do
    if attempt(job) then return end
  end
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------

local handlers = {}

-- `id` is the test an error is filed under.
function P.On(event, id, fn)
  if not handlers[event] then
    handlers[event] = {}
    pcall(P.frame.RegisterEvent, P.frame, event)
  end
  table.insert(handlers[event], { id = id, fn = fn })
end

P.frame:SetScript("OnEvent", function(_, event, ...)
  for _, item in ipairs(handlers[event]) do
    local ok, err = pcall(item.fn, ...)
    if not ok then P.Log(item.id, false, { event = event }, P.CanUse(err) and tostring(err) or "<secret>") end
  end
end)

P.On("ADDON_LOADED", "E02", function(name)
  if name ~= "EmissaryProbe" then return end
  local loaded = type(EmissaryProbeDB) == "table"
  EmissaryProbeDB = loaded and EmissaryProbeDB or {}
  local db = EmissaryProbeDB
  for _, key in ipairs({ "results", "errors", "quests", "gifts", "done" }) do db[key] = db[key] or {} end
  for text, old in pairs(db.errors) do
    local new = errors[text]
    if new then new.times = new.times + old.times else errors[text], count = old, count + 1 end
  end
  db.errors = errors
  db.sessions = (db.sessions or 0) + 1
  local version, build, date, toc = GetBuildInfo()
  db.client = { version = version, build = build, date = date, toc = toc, locale = GetLocale() }
  for _, row in ipairs(db.results) do rowsOf[row.test] = (rowsOf[row.test] or 0) + 1 end
  -- Another client, probe or Emissary asks every question again.
  local key = table.concat({ build, P.VERSION, E.VERSION }, " ")
  if db.key ~= key then db.key, db.done = key, {} end
  P.Log("E02", true, { sessions = db.sessions, loadedFromDisk = loaded })
  C_Timer.NewTicker(10, P.Tick)
end)
