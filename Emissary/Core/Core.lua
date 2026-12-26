-- Event dispatcher and lifecycle.
-- Messages of our own start with EMISSARY_ and never touch the frame.
local E = Emissary

local handlers = {} -- event -> list of functions
E.frame = CreateFrame("Frame")

-- One failing handler never stops the others; the error still reaches the
-- game's error handler.
local function call(fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok then geterrorhandler()(err) end
end

function E:On(event, fn)
  local list = handlers[event]
  if not list then
    list = {}
    handlers[event] = list
    -- An unknown event raises an error: a client patch must not break the rest.
    if event:sub(1, 9) ~= "EMISSARY_" then pcall(E.frame.RegisterEvent, E.frame, event) end
  end
  list[#list + 1] = fn
end

function E:Fire(event, ...)
  for _, fn in ipairs(handlers[event] or {}) do call(fn, event, ...) end
end

E.frame:SetScript("OnEvent", function(_, event, ...) E:Fire(event, ...) end)

E:On("ADDON_LOADED", function(_, name)
  if name ~= "Emissary" then return end
  E.DB.Load()
end)

E:On("PLAYER_LOGIN", function()
  E.DB.LoadCharacter()
  E.ready = true
  E:Fire("EMISSARY_READY")
end)
