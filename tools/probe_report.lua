-- Reads the file of the probe and answers the questions of docs/PROBE.md.
--
--   lua5.1 tools/split_report.lua Emissary-rapport.txt <folder>
--   lua5.1 tools/probe_report.lua <folder>/..._EmissaryProbe.lua > docs/PROBE_RESULTS.md
--
-- The answers hold no name of a player, no realm, no account.
local Report = {}

local HONORED, DISCOUNT, BARTERING = 9000, 10, 5
local NEAR = 60 -- yards: we stand in front of the person, who may walk a little

function Report.Load(path)
  local file = assert(io.open(path, "rb"))
  local text = file:read("*a")
  file:close()
  assert(text:sub(1, 1) ~= "\27", path .. " is not a text file")
  local env = {}
  setfenv(assert(loadstring(text, path)), env)()
  return assert(env.EmissaryProbeDB, "no EmissaryProbeDB in " .. path)
end

local function verdict(yes, total)
  if total == 0 then return "NOT SEEN" end
  if yes == total then return "YES" end
  return yes == 0 and "NO" or "MIXED"
end

-- test(data, row): true, false, or nil when the row says nothing. Those that
-- say no are shown by `name`.
local function rate(test, name)
  return function(rows)
    local yes, total, wrong = 0, 0, {}
    for _, row in ipairs(rows) do
      local answer = test(row.data or {}, row)
      if answer ~= nil then
        total = total + 1
        if answer then yes = yes + 1 elseif #wrong < 20 then wrong[#wrong + 1] = name(row.data or {}, row) end
      end
    end
    local detail = total == 0 and "" or ("%d of %d"):format(yes, total)
    return verdict(yes, total), #wrong > 0 and detail .. ". Not: " .. table.concat(wrong, "; ") or detail
  end
end

local function last(describe)
  return function(rows)
    local row = rows[#rows]
    if not row then return "NOT SEEN", "" end
    return describe(row.data or {}, row)
  end
end

local function sorted(list)
  local keys = {}
  for key in pairs(list or {}) do keys[#keys + 1] = key end
  table.sort(keys, function(a, b)
    if type(a) == type(b) then return a < b end
    return type(a) == "number"
  end)
  return keys
end

local function points(list)
  local out = {}
  for _, id in ipairs(sorted(list)) do out[#out + 1] = id .. "=" .. ("%g"):format(list[id]) end
  return #out > 0 and table.concat(out, " ") or "nothing"
end

local function quest(d) return "quest " .. tostring(d.quest or d.quests and d.quests[1]) end

-- A quest handed in alone, which our lists know.
local function alone(d)
  return d.quests and #d.quests == 1 and next(d.expected or {}) ~= nil
end

-- Do the points of the best paid, or those of the others, come as expected?
-- The game may round where we round down: less than one point apart is the same.
local function compare(d, best)
  local top, seen = 0, false
  for _, value in pairs(d.expected) do top = math.max(top, value) end
  for id, value in pairs(d.expected) do
    if value > 0 and (value == top) == best then
      seen = true
      if math.abs((d.moved[id] or 0) - value) >= 1 then return false end
    end
  end
  return seen or nil
end

local function shownPoints(d) return ("%s: expected %s, came %s"):format(quest(d), points(d.expected), points(d.moved)) end

-- A price of the game against ours, before any discount.
local function price(d)
  if type(d.price) ~= "number" or d.price == 0 then return nil end
  local listed = d.listed
  if (d.standing or 0) >= HONORED then listed = listed * (100 - DISCOUNT) / 100 end
  listed = listed * (100 - BARTERING * (d.bartering or 0)) / 100
  return math.abs(d.price - listed) < 1
end

local function shownPrice(d)
  return ("%s %s: %s copper, we say %s (standing %s, Bartering %s)"):format(tostring(d.key), tostring(d.spell or d.item), tostring(d.price),
    tostring(d.listed), tostring(d.standing), tostring(d.bartering or 0))
end

-- The prices of a seller that we do not have right. A discount is the same on
-- all it sells: only what differs from the others is wrong.
local function priced(d)
  local shares, common, out = {}, nil, {}
  local function share(sale)
    if type(sale[1]) ~= "number" or not sale[2] or sale[3] ~= sale[4] then return nil end
    return math.floor(sale[1] / sale[2] * 100 + 0.5)
  end
  for _, item in ipairs(sorted(d.prices)) do
    local part = share(d.prices[item])
    if part and part <= 100 then
      shares[part] = (shares[part] or 0) + 1
      if not common or shares[part] > shares[common] then common = part end
    end
  end
  for _, item in ipairs(sorted(d.prices)) do
    local sale = d.prices[item]
    local free = not sale[2] and (sale[1] or 0) == 0 -- not paid in coins, and we say no price
    if share(sale) ~= common and not free then
      out[#out + 1] = ("%d costs %s for %s, we say %s for %s"):format(item, tostring(sale[1]), tostring(sale[3]), tostring(sale[2]), tostring(sale[4]))
    end
  end
  for _, item in ipairs(sorted(d.costs or {})) do
    local seen, ours = d.costs[item][1], d.costs[item][2]
    if not seen or seen[1] ~= ours[1] or seen[2] ~= ours[2] then
      out[#out + 1] = ("%d costs %s, we say %d of %d"):format(item, seen and ("%s of %s"):format(tostring(seen[2]), tostring(seen[1])) or "no token",
        ours[2], ours[1])
    end
  end
  return out
end

local function readable(event)
  return rate(function(d, row)
    if d.event ~= event then return nil end
    return row.ok
  end, quest)
end

local QUESTIONS = {
  { "E02", "File read back", function(rows)
    local yes = 0
    for _, row in ipairs(rows) do if row.data.loadedFromDisk then yes = yes + 1 end end
    return #rows < 2 and "NOT SEEN" or yes >= #rows - 1 and "YES" or "NO", #rows .. " sessions"
  end },
  { "E03", "Character read", rate(function(d)
    return type(d.level) == "number" and type(d.race) == "number" and type(d.class) == "string" and type(d.side) == "string" end,
    function(d) return ("level %s, race %s, class %s, side %s"):format(tostring(d.level), tostring(d.race), tostring(d.class), tostring(d.side)) end) },
  { "E03", "Place on the map read", rate(function(d) return d.placed end, function(d) return "map " .. tostring(d.map) end) },
  { "E03", "Talents of the Legacy tree found", last(function(d)
    local found = d.diplomat ~= "<none>" and d.bartering ~= "<none>"
    return found and "YES" or "NO", ("Diplomat %s, Bartering %s, tree %s"):format(tostring(d.diplomat), tostring(d.bartering),
      tostring((d.legacy or {})[1] or (d.legacy or {}).err))
  end) },
  { "E04", "Reputations given before we meet them", last(function(d)
    return #d.unknown == 0 and "YES" or "MIXED", ("%d known, unknown: %s"):format(#sorted(d.known), table.concat(d.unknown, " "))
  end) },
  { "E05", "Points of a quest as expected", rate(function(d)
    if not alone(d) or d.seenBefore then return nil end
    return compare(d, true) end, shownPoints) },
  { "E05", "Part of the other capitals as expected", rate(function(d)
    if not alone(d) then return nil end
    return compare(d, false) end, shownPoints) },
  { "E05", "What a gift takes from another faction, as expected", rate(function(d)
    if not alone(d) then return nil end
    for id, value in pairs(d.expected) do
      if value < 0 then return math.abs((d.moved[id] or 0) - value) < 1 end
    end end, shownPoints) },
  { "E05", "Quest marked done at once", rate(function(d)
    if #(d.quests or {}) ~= 1 then return nil end -- only asked of a quest handed in alone
    return d.flagged end, quest) },
  { "E05", "Points kept by Emissary", rate(function(d)
    if not alone(d) or not next(d.moved) then return nil end
    return type(d.kept) == "table" or d.found == true end, shownPoints) },
  { "E05", "Points come within the wait of Emissary", rate(function(d)
    if not (d.delays and next(d.moved or {})) then return nil end
    return (d.delays[1] or 0) < 1.5 end, function(d) return ("%s after %.1f s"):format(quest(d), d.delays[1]) end) },
  { "E05", "Quests of no list that pay", function(rows)
    local out = {}
    for _, row in ipairs(rows) do
      local d = row.data or {}
      if d.quests and #d.quests == 1 and not next(d.expected or {}) then out[#out + 1] = d.quests[1] .. ": " .. points(d.moved) end
    end
    return #out == 0 and "NOT SEEN" or tostring(#out), table.concat(out, "; ")
  end },
  { "E06", "Giver readable when offered", readable("QUEST_DETAIL") },
  { "E06", "Giver readable when accepted", readable("QUEST_ACCEPTED") },
  { "E06", "Taker readable at the reward", readable("QUEST_COMPLETE") },
  { "E06", "Taker readable once handed in", readable("QUEST_TURNED_IN") },
  { "E06", "People where our lists put them", rate(function(d)
    if not d.theirs then return nil end
    return d.yards ~= nil and d.yards <= NEAR end,
    function(d) return ("%s (%s) %s"):format(quest(d), d.event, d.yards and ("%.0f yards away"):format(d.yards)
      or ("map %s, we say %s"):format(tostring(d.map), tostring(d.theirs))) end) },
  { "E07", "A quest offered is one we call open", rate(function(d)
    if not d.status then return nil end
    return d.status == "OPEN" end, function(d) return ("%s is %s at level %s (%s)"):format(quest(d), d.status, tostring(d.level), d.who) end) },
  { "E07", "Names of the quests", rate(function(d) return d.title == nil end, function(d) return quest(d) .. " is " .. tostring(d.title) end) },
  { "E08", "Quests already done, all allowed by our lists", rate(function(d)
    if (d.done or 0) == 0 then return nil end
    return next(d.wrong) == nil end, function(d)
    local out = {}
    for _, id in ipairs(sorted(d.wrong)) do out[#out + 1] = id .. " " .. d.wrong[id] end
    return ("%s: %s"):format(d.who, table.concat(out, ", ")) end) },
  { "E08", "Quests of the other side marked done with ours", function(rows)
    local out = {}
    for _, row in ipairs(rows) do
      for _, id in ipairs(sorted(row.data.twins)) do out[#out + 1] = ("%s: %d with %d"):format(row.data.who, id, row.data.twins[id]) end
    end
    return #out == 0 and "NOT SEEN" or tostring(#out), table.concat(out, "; ")
  end },
  { "E10", "Price of the lessons", rate(price, shownPrice) },
  { "E11", "Price of the animals", rate(price, shownPrice) },
  { "E12", "Pages drawn without an error", rate(function(_, row) return row.ok end, function(d)
    local out = {}
    for _, name in ipairs(sorted(d.pages)) do
      if d.pages[name].err then out[#out + 1] = name .. " " .. d.pages[name].err end
    end
    return tostring(d.faction) .. ": " .. table.concat(out, ", ") end) },
  { "E12", "Every text fits", rate(function(d)
    if not d.pages then return nil end
    for _, page in pairs(d.pages) do if page.cut then return false end end
    return true end, function(d)
    local out = {}
    for _, name in ipairs(sorted(d.pages)) do
      local texts = {}
      for i, text in ipairs(d.pages[name].cut or {}) do -- the start is enough, and a letter is never cut in two
        texts[i] = #text > 60 and text:sub(1, 60):gsub("[\194-\244][\128-\191]*$", "") .. "..." or text
      end
      if #texts > 0 then out[#out + 1] = name .. " (" .. table.concat(texts, ", ") .. ")" end
    end
    return ("%s %s: %s"):format(tostring(d.faction), tostring(d.locale), table.concat(out, "; ")) end) },
  { "E13", "Points of a token used", rate(function(d)
    return math.abs(d.gained - d.listed) < 1 end, function(d)
    return ("item %s: %s points, we say %s (Diplomat %s)"):format(tostring(d.item), tostring(d.gained), tostring(d.listed),
      tostring(d.diplomat)) end) },
  { "E14", "Points of a creature we hunt", rate(function(d)
    if not next(d.listed or {}) then return nil end
    -- Several may die in the same second.
    for id, listed in pairs(d.listed) do
      local gained = d.moved[id]
      if gained < 0 or gained % listed ~= 0 or gained > listed * math.max(1, d.changes or 1) then return false end
    end
    return true end, function(d)
    return ("creature %s (level %s, we are %s): %s"):format(tostring(d.creature), tostring(d.theirs), tostring(d.level), points(d.moved)) end) },
  { "E14", "Other creatures that pay", function(rows)
    local out = {}
    for _, row in ipairs(rows) do
      if not next(row.data.listed or {}) then out[#out + 1] = tostring(row.data.creature) .. ": " .. points(row.data.moved) end
    end
    return #out == 0 and "NOT SEEN" or tostring(#out), table.concat(out, "; ")
  end },
  { "E16", "Quests we call open, offered by who gives them", rate(function(_, row) return row.ok end, function(d)
    local out = {}
    for _, id in ipairs(sorted(d.missing)) do out[#out + 1] = id .. " " .. d.missing[id] end
    return ("%s, level %s: %s"):format(tostring(d.who), tostring(d.level), table.concat(out, ", ")) end) },
  { "E15", "Rewards sold where our lists say", rate(function(d)
    if not d.faction then return nil end
    return #d.missing == 0 end, function(d) return ("seller %d lacks %s"):format(d.npc, table.concat(d.missing, " ")) end) },
  { "E15", "Standing of the rewards", rate(function(d)
    if d.checked == 0 then return nil end
    return next(d.ranks) == nil end, function(d)
    local out = {}
    for _, item in ipairs(sorted(d.ranks)) do
      out[#out + 1] = ("%d asks for %s, we say %s"):format(item, tostring(d.ranks[item][1]), tostring(d.ranks[item][2]))
    end
    return ("seller %d: %s"):format(d.npc, table.concat(out, ", ")) end) },
  { "E15", "Price of the rewards", rate(function(d)
    if d.checked == 0 then return nil end
    return #priced(d) == 0 end, function(d) return ("seller %d: %s"):format(d.npc, table.concat(priced(d), ", ")) end) },
  { "E15", "Rewards that our lists do not hold", function(rows)
    local out = {}
    for _, row in ipairs(rows) do
      local d = row.data
      for _, item in ipairs(sorted(d.extra)) do
        local sale = d.extra[item]
        out[#out + 1] = ("%d (seller %d, faction %s, %s points, %s for %s)"):format(item, d.npc, tostring(sale.faction), tostring(sale.at),
          sale.cost and ("%s of item %s"):format(tostring(sale.cost[2]), tostring(sale.cost[1])) or tostring(sale.price) .. " copper",
          tostring(sale.stack))
      end
    end
    return #out == 0 and "NOT SEEN" or tostring(#out), table.concat(out, "; ")
  end },
  { "E12", "Slowest page", function(rows)
    local slow, where = 0, nil
    for _, row in ipairs(rows) do
      for name, page in pairs((row.data or {}).pages or {}) do
        if (page.ms or 0) > slow then slow, where = page.ms, name .. " of " .. tostring(row.data.faction) end
      end
    end
    return where and ("%.0f ms"):format(slow) or "NOT SEEN", where or ""
  end },
}

-- What was drawn or listed by an older version says nothing of this one.
local NEWEST = { E08 = true, E12 = true }

local function newest(rows)
  local out, version = {}, rows[#rows] and rows[#rows].addon
  for _, row in ipairs(rows) do if row.addon == version then out[#out + 1] = row end end
  return out
end

-- Our errors only: the first probes kept those of every add-on, for they were
-- themselves in the stack.
local function ours(db)
  local out = {}
  for _, text in ipairs(sorted(db.errors)) do
    if text:find("Emissary", 1, true) or tostring(db.errors[text].stack):find("AddOns/Emissary/", 1, true) then out[#out + 1] = text end
  end
  return out
end

-- List of { id, question, answer, detail }.
function Report.Answers(db)
  local rows, out = {}, {}
  for _, row in ipairs(db.results or {}) do
    rows[row.test] = rows[row.test] or {}
    table.insert(rows[row.test], row)
  end
  local lines, times = {}, 0
  for test in pairs(NEWEST) do rows[test] = newest(rows[test] or {}) end
  for _, text in ipairs(ours(db)) do
    lines[#lines + 1], times = text, times + db.errors[text].times
  end
  out[1] = { "E01", "No Lua error", (db.sessions or 0) == 0 and "NOT SEEN" or #lines == 0 and "YES" or "NO",
    #lines > 0 and ("%d errors, %d times: see below"):format(#lines, times) or "" }
  for _, q in ipairs(QUESTIONS) do
    -- What the probe itself failed to do is told apart: it is no answer.
    local good = {}
    for _, row in ipairs(rows[q[1]] or {}) do if row.data and not row.err then good[#good + 1] = row end end
    local answer, detail = q[3](good)
    out[#out + 1] = { q[1], q[2], answer, detail }
  end
  local yes, total, wrong = 0, 0, {}
  for _, id in ipairs(sorted(db.gifts)) do
    total = total + 1
    if db.gifts[id].ok == true then yes = yes + 1 else wrong[#wrong + 1] = tostring(id) end
  end
  out[#out + 1] = { "E09", "Repeated quests known by the game", verdict(yes, total),
    total == 0 and "" or ("%d of %d%s"):format(yes, total, #wrong > 0 and ". Not: " .. table.concat(wrong, " ") or "") }
  local new = sorted(db.quests)
  out[#out + 1] = { "E07", "Quests met that our lists do not hold", #new > 0 and tostring(#new) or "NOT SEEN", "" }
  for i, answer in ipairs(out) do answer.at = i end
  table.sort(out, function(a, b)
    if a[1] ~= b[1] then return a[1] < b[1] end
    return a.at < b.at
  end)
  return out
end

function Report.Errors(db)
  local out, seen = {}, {}
  for _, text in ipairs(ours(db)) do out[#out + 1] = ("%s (%d times)"):format(text, db.errors[text].times) end
  for _, row in ipairs(db.results or {}) do
    local line = row.err and ("probe %s: %s"):format(row.test, row.err)
    if line and not seen[line] then seen[line], out[#out + 1] = true, line end
  end
  return out
end

function Report.Markdown(db)
  local client = db.client or {}
  local lines = {
    "# Probe results", "",
    ("Client %s.%s (%s), %s sessions, %d results. Written by `tools/probe_report.lua`."):format(tostring(client.version),
      tostring(client.build), tostring(client.locale), tostring(db.sessions), #(db.results or {})), "",
    "NOT SEEN means that the situation did not come up while playing. Nothing to do: it will.", "",
    "| ID | Question | Answer | Detail |", "| --- | --- | --- | --- |",
  }
  for _, answer in ipairs(Report.Answers(db)) do
    lines[#lines + 1] = ("| %s | %s | %s | %s |"):format(answer[1], answer[2], answer[3], (answer[4]:gsub("|", "/"):gsub("%s+", " ")))
  end
  local errors = Report.Errors(db)
  if #errors > 0 then
    lines[#lines + 1] = "\n## Errors\n"
    for _, err in ipairs(errors) do lines[#lines + 1] = "- " .. err:gsub("%s+", " ") end
  end
  return table.concat(lines, "\n") .. "\n"
end

if arg and arg[0] and arg[0]:find("probe_report", 1, true) then
  io.write(Report.Markdown(Report.Load(assert(arg[1], "usage: lua5.1 tools/probe_report.lua EmissaryProbe.lua"))))
end

return Report
