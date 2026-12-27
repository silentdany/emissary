-- A small World of Warcraft client for the tests: frames, events, timers, a
-- character with its quests, its bags and its reputations.
local Stub = {}

-- A secret value: any comparison, join or math on it raises an error, as in
-- game. Equality with another type cannot be trapped in Lua 5.1.
local function forbidden() error("attempt to use a secret value", 2) end
local secretMeta = {
  __lt = forbidden, __le = forbidden, __eq = forbidden, __concat = forbidden,
  __add = forbidden, __sub = forbidden, __mul = forbidden, __index = forbidden,
  __tostring = forbidden, __unm = forbidden, __mod = forbidden, __div = forbidden,
}
function Stub.Secret() return setmetatable({}, secretMeta) end
local function isSecret(v) return type(v) == "table" and getmetatable(v) == secretMeta end

local function readToc(path)
  local files = {}
  for line in io.lines(path) do
    line = line:gsub("\r", ""):match("^%s*(.-)%s*$")
    if line ~= "" and line:sub(1, 1) ~= "#" then files[#files + 1] = line end
  end
  return files
end
Stub.ReadToc = readToc

-- The size of a font in the interface files of the client.
local SIZES = { GameFontNormalSmall = 10, GameFontHighlightSmall = 10, GameFontNormalLarge = 16, QuestTitleFont = 18 }
function Stub.Size(font) return SIZES[font] or 12 end

-- Widget methods the tests do not look at simply do nothing.
local function newFrame(stub, kind, parent)
  local frame = { events = {}, scripts = {}, shown = true, kind = kind, parent = parent, points = {}, look = {}, inside = {} }
  if parent and parent.inside then parent.inside[#parent.inside + 1] = frame end
  local function held(drawn)
    local out = {}
    for _, item in ipairs(frame.inside) do
      if (item.kind == "FontString" or item.kind == "Texture") == drawn then out[#out + 1] = item end
    end
    return unpack(out)
  end
  function frame:GetRegions() return held(true) end
  function frame:GetChildren() return held(false) end
  function frame:RegisterEvent(event)
    if stub.unknownEvents[event] then error("Attempt to register unknown event " .. event) end
    self.events[event] = true
  end
  function frame:UnregisterEvent(event) self.events[event] = nil end
  function frame:IsEventRegistered(event) return self.events[event] or false end
  function frame:SetScript(name, fn) self.scripts[name] = fn end
  function frame:GetScript(name) return self.scripts[name] end
  function frame:SetShown(shown)
    shown = shown and true or false
    if shown == self.shown then return end
    self.shown = shown
    local script = self.scripts[shown and "OnShow" or "OnHide"]
    if script then script(self) end
  end
  function frame:Show() self:SetShown(true) end
  function frame:Hide() self:SetShown(false) end
  function frame:IsShown() return self.shown end
  function frame:CreateFontString(_, layer, font)
    local text = newFrame(stub, "FontString", self)
    text.font, text.layer, text.level = font, layer or "ARTWORK", 0
    return text
  end
  function frame:CreateTexture(_, layer, _, level)
    local texture = newFrame(stub, "Texture", self)
    texture.layer, texture.level = layer or "ARTWORK", level or 0
    return texture
  end
  -- Movements: they exist, nothing moves.
  function frame:CreateAnimationGroup() return newFrame(stub, "AnimationGroup", nil) end
  function frame:CreateAnimation(animation) return newFrame(stub, animation, nil) end
  function frame:SetSize(width, height) self.width, self.height = width, height end
  function frame:SetWidth(width) self.width = width end
  function frame:SetHeight(height) self.height = height end
  function frame:GetFrameLevel() return 1 end
  function frame:GetHeight() return self.height or 0 end
  function frame:HasFocus() return false end
  function frame:GetPoint(i) return unpack(self.points[i]) end
  function frame:HookScript(name, fn)
    local before = self.scripts[name]
    self.scripts[name] = function(...)
      if before then before(...) end
      fn(...)
    end
  end
  function frame:GetWidth() return self.width or 0 end
  function frame:SetPoint(...) self.points[#self.points + 1] = { ... } end
  function frame:ClearAllPoints() self.points = {} end
  function frame:GetEffectiveScale() return 1 end
  function frame:GetCenter() return 0, 0 end
  -- What tools/preview.lua draws.
  for _, name in ipairs({ "AllPoints", "WordWrap", "Atlas", "Texture", "ColorTexture", "TextColor", "JustifyH", "JustifyV", "ShadowOffset", "StatusBarColor",
    "MinMaxValues", "Value", "Backdrop", "TexCoord", "VertexColor", "Desaturated", "BlendMode", "Alpha", "NormalFontObject", "TextScale" }) do
    frame["Set" .. name] = function(self, ...) self.look[name] = { ... } end
  end
  function frame:SetText(value) self.text = value end
  function frame:GetText() return self.text end
  -- Close to Friz Quadrata at 12 pixels, accents aside.
  local function measure(text)
    local width = 0
    for letter in text:gmatch("[%z\1-\127\194-\244]") do
      width = width + (letter:find("[ilIjt.,:' ]") and 3.6 or letter:find("[mwMW]") and 10 or 6.8)
    end
    return width * Stub.Size(frame.font) / 12
  end
  function frame:GetStringWidth() return measure(self.text or "") end
  function frame:GetUnboundedStringWidth() return measure(self.text or "") end
  -- Lines are cut between words, as the game does.
  function frame:GetStringHeight()
    local count = 0
    for line in ((self.text or "") .. "\n"):gmatch("(.-)\n") do
      local used = 0
      count = count + 1
      for word in line:gmatch("%S+") do
        local size = measure(word)
        if used > 0 and used + 4 + size > self.width then
          count, used = count + 1, 0
        end
        used = used + size + (used > 0 and 4 or 0)
      end
    end
    return count * Stub.Size(self.font) * 1.17
  end
  stub.frames[#stub.frames + 1] = frame
  -- Methods start with a capital letter; any other missing field is nil, as in game.
  return setmetatable(frame, { __index = function(_, key)
    if type(key) == "string" and key:match("^%u") then return function() end end
  end })
end

-- The colors of the game: gray, white, green, blue, purple.
Stub.QUALITIES = { [0] = { 0.62, 0.62, 0.62 }, { 1, 1, 1 }, { 0.12, 1, 0 }, { 0, 0.44, 0.87 }, { 0.64, 0.21, 0.93 } }

-- Installs a fresh client in the global table. `options` describe the character:
--   level, race, class, side, locale, map, x, y, money
--   done, log, ready, spells   sets: { [id] = true }
--   bags, standings, legacy    { [id] = number }; legacy by spell
function Stub.New(options)
  options = options or {}
  local stub = {
    now = 0, map = options.map, x = options.x, y = options.y, side = options.side or "Alliance",
    level = options.level or 60, race = options.race or 1, class = options.class or "ROGUE", money = options.money or 0,
    frames = {}, timers = {}, sounds = {}, printed = {}, errors = {}, unknownEvents = {}, tooltip = {},
  }
  for _, key in ipairs({ "done", "log", "ready", "spells", "bags", "standings", "legacy" }) do stub[key] = options[key] or {} end

  local G = _G
  G.EmissaryDB, G.EmissaryCharDB = options.account, options.character
  G.UIParent, G.Minimap, G.GameTooltip = newFrame(stub, "Frame"), newFrame(stub, "Frame"), newFrame(stub, "Frame")
  G.Minimap:SetSize(140, 140)
  G.UISpecialFrames = { "ItemRefTooltip" }
  G.GameTooltip.SetText = function(_, text) stub.tooltip = { text } end
  G.GameTooltip.AddLine = function(_, text) table.insert(stub.tooltip, text) end
  G.GameTooltip.AddDoubleLine = function(_, left, right) table.insert(stub.tooltip, left .. " | " .. right) end
  G.GameTooltip.SetItemByID = function(_, id) stub.tooltip = { id } end
  G.CreateFrame = function(kind, _, parent) return newFrame(stub, kind, parent) end
  G.GetCursorPosition = function() return 0, 0 end
  G.SOUNDKIT = setmetatable({}, { __index = function(_, key) return key end })
  G.PlaySound = function(kit) stub.sounds[#stub.sounds + 1] = kit end
  G.SlashCmdList = {}
  G.print = function(...) stub.printed[#stub.printed + 1] = { ... } end
  G.geterrorhandler = function() return function(err) stub.errors[#stub.errors + 1] = err end end
  G.canaccessvalue = function(v) return not isSecret(v) end
  G.hooksecurefunc = function(table, name, hook)
    local original = table[name]
    table[name] = function(...)
      local result = original(...)
      hook(...)
      return result
    end
  end

  G.GetLocale = function() return options.locale or "enUS" end
  G.UnitLevel = function() return stub.level end
  G.UnitClass = function() return stub.class, stub.class, 4 end
  G.UnitRace = function() return "Race", "Race", stub.race end
  G.UnitFactionGroup = function() return stub.side, stub.side end
  -- The window of a quest: stub.shown = { id, guid, name }.
  G.GetQuestID = function() return stub.shown and stub.shown.id or 0 end
  G.UnitGUID = function(unit) return unit == "questnpc" and stub.shown and stub.shown.guid or nil end
  G.UnitName = function(unit) return unit == "questnpc" and stub.shown and stub.shown.name or nil end
  G.GetPlayerFacing = function() return 0 end
  G.GetMoney = function() return stub.money end
  G.InCombatLockdown = function() return stub.combat or false end

  G.C_CVar = { GetCVarBool = function() return false end }
  G.C_Reputation = { GetFactionDataByID = function(id)
    local standing = stub.standings[id]
    return standing and { name = (options.factions or {})[id] or "Faction" .. id, currentStanding = standing,
      description = (options.words or {})[id] } or nil
  end }
  G.C_QuestLog = {
    IsQuestFlaggedCompleted = function(id) return stub.done[id] or false end,
    IsOnQuest = function(id) return stub.log[id] or false end,
    ReadyForTurnIn = function(id) return stub.ready[id] or false end,
    GetTitleForQuestID = function(id) return (options.quests or {})[id] end,
    GetQuestDifficultyLevel = function(id) return (options.questLevels or {})[id] or 0 end,
    IsRepeatableQuest = function(id) return (options.repeatable or {})[id] or false end,
    RequestLoadQuestByID = function(id) stub.asked = id end,
  }
  G.C_SpellBook = { IsSpellKnown = function(id) return stub.spells[id] or false end }
  G.C_Item = {
    GetItemCount = function(id, bank) return bank and stub.bags[id] or 0 end,
    GetItemIconByID = function(id) return (options.icons or {})[id] end,
    GetItemNameByID = function(id) return (options.items or {})[id] end,
    -- options.kinds: { [id] = { type, subtype, slot, class, subclass } }
    GetItemInfoInstant = function(id)
      local kind = (options.kinds or {})[id]
      if kind then return id, kind[1], kind[2], kind[3], 1, kind[4], kind[5] end
    end,
    GetItemQualityByID = function(id) return (options.qualities or {})[id] end,
    GetItemQualityColor = function(quality) return unpack(Stub.QUALITIES[quality]) end,
    RequestLoadItemDataByID = function() end,
  }
  -- The Legacy tree: one node by talent, numbered by its spell.
  G.C_Traits = {
    GetConfigIDBySystemID = function(system) return system == 45 and 1 or nil end,
    GetConfigInfo = function() return { treeIDs = { 1 } } end,
    GetTreeNodes = function()
      local nodes = {}
      for spell in pairs(stub.legacy) do nodes[#nodes + 1] = spell end
      return nodes
    end,
    GetNodeInfo = function(_, node) return { entryIDs = { node }, activeRank = stub.legacy[node] } end,
    GetEntryInfo = function(_, entry) return { definitionID = entry } end,
    GetDefinitionInfo = function(definition) return { spellID = definition } end,
  }
  G.C_Minimap = { GetViewRadius = function() return 200 end }
  G.UiMapPoint = { CreateFromCoordinates = function(map, x, y) return { map = map, x = x, y = y } end }
  G.C_SuperTrack = { SetSuperTrackedUserWaypoint = function(on) stub.tracked = on end }
  G.C_Map = {
    GetBestMapForUnit = function() return stub.map end,
    GetPlayerMapPosition = function()
      if not stub.x then return nil end
      return { GetXY = function() return stub.x, stub.y end }
    end,
    GetMapWorldSize = function() return 1000, 1000 end,
    GetMapInfo = function(id) return { name = (options.maps or {})[id] or "Map" .. id } end,
    CanSetUserWaypointOnMap = function() return true end,
    SetUserWaypoint = function(point) stub.waypoint = point end,
    OpenWorldMap = function(map) stub.opened = map end,
  }
  G.WorldMapFrame = newFrame(stub, "Frame")
  local canvas = newFrame(stub, "Frame", G.WorldMapFrame)
  canvas:SetSize(1002, 668)
  function G.WorldMapFrame:GetCanvas() return canvas end
  function G.WorldMapFrame:GetCanvasScale() return 1 end
  function G.WorldMapFrame:GetMapID() return stub.looking end
  function G.WorldMapFrame:OnMapChanged() end
  function G.WorldMapFrame:OnCanvasScaleChanged() end
  G.WorldMapFrame.shown = false

  G.C_Timer = {
    After = function(delay, fn) stub.timers[#stub.timers + 1] = { at = stub.now + delay, fn = fn } end,
    NewTicker = function(interval, fn)
      local ticker = { at = stub.now + interval, fn = fn, interval = interval }
      function ticker:Cancel() self.cancelled = true end
      stub.timers[#stub.timers + 1] = ticker
      return ticker
    end,
  }

  -- Moves the clock and runs the timers that fall due, in order.
  function stub:Advance(seconds)
    local target = self.now + seconds
    while true do
      local due
      for _, timer in ipairs(self.timers) do
        if not timer.cancelled and timer.at <= target and (not due or timer.at < due.at) then due = timer end
      end
      if not due then break end
      self.now = math.max(self.now, due.at)
      if due.interval then due.at = due.at + due.interval else due.cancelled = true end
      due.fn()
    end
    self.now = target
  end

  function stub:Fire(event, ...)
    for _, frame in ipairs(self.frames) do
      if frame.events[event] and frame.scripts.OnEvent then frame.scripts.OnEvent(frame, event, ...) end
    end
  end

  -- Loads the add-on in TOC order, as the game does. `before` runs once the
  -- engine is there: a test adds its own faction.
  function stub:Load(before)
    G.Emissary = nil
    for _, file in ipairs(Stub.ReadToc("Emissary/Emissary.toc")) do assert(loadfile("Emissary/" .. file))("Emissary", {}) end
    if before then before(G.Emissary) end
    self:Fire("ADDON_LOADED", "Emissary")
    self:Fire("PLAYER_LOGIN")
    return G.Emissary
  end

  -- Loads the test add-on after ours, as its TOC asks.
  function stub:LoadProbe()
    local P = {}
    for _, file in ipairs(Stub.ReadToc("tests/EmissaryProbe/EmissaryProbe.toc")) do
      assert(loadfile("tests/EmissaryProbe/" .. file))("EmissaryProbe", P)
    end
    self:Fire("ADDON_LOADED", "EmissaryProbe")
    return P
  end

  -- Clicks a button, as a hand would.
  function stub:Click(button, mouse)
    button.scripts.OnClick(button, mouse or "LeftButton")
  end
  return stub
end

-- Loads only the named files: enough for the pure ones.
-- The key, as Blizzard's CloseSpecialWindows does it. True when it closed something.
function Stub.Escape()
  local found
  for _, name in pairs(_G.UISpecialFrames) do
    local frame = _G[name]
    if frame and frame:IsShown() then
      frame:Hide()
      found = true
    end
  end
  return found or false
end

function Stub.Pure(...)
  _G.Emissary = nil
  dofile("Emissary/Init.lua")
  for _, file in ipairs({ ... }) do dofile("Emissary/" .. file) end
  return _G.Emissary
end

return Stub
