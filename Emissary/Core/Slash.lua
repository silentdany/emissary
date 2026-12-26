-- /emissary and /emi. Alone, it opens the window. An unknown word says what exists.
local E = Emissary

local function toggle(key, module)
  return function()
    EmissaryDB.config[key] = not EmissaryDB.config[key]
    module.Refresh()
  end
end

E.Commands = {
  [""] = function() E.Window.Toggle() end,
  mini = function() E.MiniPanel.Toggle() end,
  map = toggle("worldMap", E.WorldMap),
  minimap = toggle("miniMap", E.MiniMap),
  button = function() E.MinimapButton.Toggle() end,
}

SLASH_EMISSARY1 = "/emissary"
SLASH_EMISSARY2 = "/emi"
SlashCmdList.EMISSARY = function(message)
  local run = E.Commands[(message or ""):lower():match("^%s*(.-)%s*$")]
  if run then run() else print(E.L.HELP) end
end
