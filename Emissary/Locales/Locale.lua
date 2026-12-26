-- Picks the client language. A missing translation falls back to English, a
-- missing key shows its own name so it is easy to spot.
local E = Emissary

function E.BuildLocale(code)
  local source = E.Locales.enUS
  local translated = E.Locales[code] or source
  return setmetatable({}, {
    __index = function(_, key)
      return translated[key] or source[key] or key
    end,
  })
end

E.L = E.BuildLocale(GetLocale())
