-- Shared look: a dark window in the bronze frame of the game, parchment for
-- what is written, the images of a people around them. Everything is placed
-- from the top left corner of its parent.
local E = Emissary
local L = E.L

local Theme = {
  INK = { 0.18, 0.11, 0.05 },
  FADED = { 0.36, 0.25, 0.13 },
  RED = { 0.55, 0.07, 0.05 },
  GREEN = { 0.10, 0.36, 0.06 },
  GOLD = { 1.00, 0.82, 0.00 },
  WHITE = { 1.00, 1.00, 1.00 },
  PALE = { 0.88, 0.82, 0.70 },
  GRAY = { 0.60, 0.57, 0.52 },
  EDGE = { 0.65, 0.48, 0.18 },
}
E.Theme = Theme

local ON_PAPER = { [Theme.INK] = true, [Theme.FADED] = true, [Theme.RED] = true, [Theme.GREEN] = true }

function Theme.Color(text, color)
  text:SetTextColor(color[1], color[2], color[3])
  if ON_PAPER[color] then text:SetShadowOffset(0, 0) end -- no shadow on paper
end

-- A text of one line too long for its place is written smaller, down to this.
local SMALLEST = 0.8

local function fit(text)
  text:SetTextScale(1)
  local width, whole = text:GetWidth(), text:GetUnboundedStringWidth() or 0
  if width > 0 and whole > width then text:SetTextScale(math.max(SMALLEST, width / (whole + 1))) end
end

function Theme.Text(parent, font, x, y, width, height, options)
  options = options or {}
  local text = parent:CreateFontString(nil, "OVERLAY", font)
  text:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  text:SetSize(width, height)
  text:SetJustifyH(options.align or "LEFT")
  text:SetJustifyV("TOP")
  Theme.Color(text, options.color or Theme.PALE)
  if options.line then
    text:SetWordWrap(false)
    hooksecurefunc(text, "SetText", fit)
  end
  if options.text then text:SetText(options.text) end
  return text
end

-- options: file or atlas, layer, level (inside the layer), color, coords, add (light only).
function Theme.Image(parent, x, y, width, height, options)
  local image = parent:CreateTexture(nil, options.layer or "ARTWORK", nil, options.level or 0)
  image:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  image:SetSize(width, height)
  if options.atlas then image:SetAtlas(options.atlas) end
  if options.file then image:SetTexture(options.file) end
  if options.coords then image:SetTexCoord(unpack(options.coords)) end
  if options.color then image:SetVertexColor(unpack(options.color)) end
  if options.add then image:SetBlendMode("ADD") end
  return image
end

function Theme.Fill(parent, x, y, width, height, color, options)
  local image = Theme.Image(parent, x, y, width, height, options or {})
  image:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
  return image
end

-- A small icon in the line of a text, without the border the game draws in it.
function Theme.Icon(parent, x, y, size, file)
  return Theme.Image(parent, x, y, size, size, { file = file, level = 2, coords = { 0.08, 0.92, 0.08, 0.92 } })
end

-- A picture the game cut in squares, of 256 pixels unless `tile` says more, or
-- one square alone when it says no `columns`.
-- `view` is the part to show (left, top, right, bottom), stretched to width x height.
local SQUARE = 256

function Theme.Tiles(parent, x, y, width, height, picture, options)
  local TILE = picture.tile or SQUARE
  local TALL = picture.tall or TILE
  local columns, rows = picture.columns or 1, picture.rows or 1
  local view = picture.view or { 0, 0, columns * TILE, rows * TALL }
  local kx, ky = width / (view[3] - view[1]), height / (view[4] - view[2])
  local tiles = {}
  for row = 0, rows - 1 do
    for column = 0, columns - 1 do
      local left, right = math.max(view[1], column * TILE), math.min(view[3], (column + 1) * TILE)
      local top, bottom = math.max(view[2], row * TALL), math.min(view[4], (row + 1) * TALL)
      if right > left and bottom > top then
        -- Whole pixels, or a line shows between two squares.
        local x1, x2 = math.floor((left - view[1]) * kx + 0.5), math.floor((right - view[1]) * kx + 0.5)
        local y1, y2 = math.floor((top - view[2]) * ky + 0.5), math.floor((bottom - view[2]) * ky + 0.5)
        tiles[#tiles + 1] = Theme.Image(parent, x + x1, y + y1, x2 - x1, y2 - y1, {
            file = picture.file .. (picture.columns and row * columns + column + 1 or ""), layer = options.layer, level = options.level,
            coords = { left / TILE - column, right / TILE - column, top / TALL - row, bottom / TALL - row },
          })
      end
    end
  end
  return tiles
end

-- The crest of a people. The gnomes have none in the credits of the game: their
-- emblem is an icon, smaller, in the bronze of a tracking button.
function Theme.Crest(parent, x, y, size, crest, options)
  if crest.columns then return Theme.Tiles(parent, x, y, size, size, crest, options) end
  local inner = math.floor(size * 0.62)
  local edge = math.floor((size - inner) / 2)
  local shade = { 0.04, 0.03, 0.02, 0.9 }
  Theme.Fill(parent, x + edge - 3, y + edge - 3, inner + 6, inner + 6, shade, { layer = options.layer, level = options.level - 2 })
  Theme.Fill(parent, x + edge - 2, y + edge - 2, inner + 4, inner + 4, Theme.EDGE, { layer = options.layer, level = options.level - 1 })
  return Theme.Image(parent, x + edge, y + edge, inner, inner, { file = crest.icon, layer = options.layer, level = options.level,
    coords = { 0.08, 0.92, 0.08, 0.92 } })
end

-- The paper is larger than its frame: its burnt edges stay away from the text.
local BURNT = 12

function Theme.Parchment(parent, x, y, width, height)
  local paper = CreateFrame("Frame", nil, parent)
  paper:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  paper:SetSize(width, height)
  Theme.Image(paper, -BURNT, -BURNT, width + 2 * BURNT, height + 2 * BURNT, { atlas = "warboard-parchment", layer = "BACKGROUND" })
  return paper
end

-- A plate of leather in the bronze of the window, a little larger than the button.
local function plate(button, width, layer, add)
  local side = 33
  return {
    Theme.Image(button, -6, -6, side, 40, { atlas = "ui-frame-diamondmetal-header-cornerleft", layer = layer, add = add }),
    Theme.Image(button, side - 6, -6, width + 12 - 2 * side, 40, { atlas = "_ui-frame-diamondmetal-header-tile", layer = layer, add = add }),
    Theme.Image(button, width + 6 - side, -6, side, 40, { atlas = "ui-frame-diamondmetal-header-cornerright", layer = layer, add = add }),
  }
end

-- button.Select(true) writes it in white: the choice in force.
function Theme.Button(parent, x, y, width, text, onClick)
  local button = CreateFrame("Button", nil, parent)
  button:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  button:SetSize(width, 28)
  plate(button, width, "BACKGROUND")
  for _, part in ipairs(plate(button, width, "HIGHLIGHT", true)) do part:SetAlpha(0.6) end
  button.label = Theme.Text(button, "GameFontNormal", 4, 8, width - 8, 14, { align = "CENTER", color = Theme.GOLD, text = text, line = true })
  function button.Select(selected) Theme.Color(button.label, selected and Theme.WHITE or Theme.GOLD) end
  button:SetScript("OnClick", function()
    Theme.Sound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    onClick()
  end)
  return button
end

function Theme.Tooltip(frame, write)
  frame:EnableMouse(true)
  frame:SetScript("OnEnter", function()
    GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
    write(GameTooltip)
    GameTooltip:Show()
  end)
  frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- A tab under the window, as on the windows of the game, with an icon.
local OFF = { "uiframe-tab-left", "_uiframe-tab-center", "uiframe-tab-right" }
local ON = { "uiframe-activetab-left", "_uiframe-activetab-center", "uiframe-activetab-right" }

local function tabParts(tab, width, names, height, layer, add)
  local parts, x = {}, 0
  for i, size in ipairs({ 35, width - 72, 37 }) do
    parts[i] = Theme.Image(tab, x, 0, size, height, { atlas = names[i], layer = layer, add = add })
    x = x + size
  end
  return parts
end

local function show(parts, shown)
  for _, part in ipairs(parts) do part:SetShown(shown) end
end

function Theme.Tab(parent, x, y, width, icon, text, onClick)
  local tab = CreateFrame("Button", nil, parent)
  tab:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  tab:SetSize(width, 34)
  local off, on = tabParts(tab, width, OFF, 36, "BACKGROUND"), tabParts(tab, width, ON, 42, "BACKGROUND")
  tabParts(tab, width, OFF, 36, "HIGHLIGHT", true)
  local label = Theme.Text(tab, "GameFontNormal", 0, 9, width, 14, { text = text })
  local left = math.floor((width - 25 - label:GetStringWidth()) / 2) -- the icon and the text, together
  tab.icon = Theme.Icon(tab, left, 6, 18, icon)
  label:ClearAllPoints()
  label:SetPoint("TOPLEFT", tab, "TOPLEFT", left + 25, -9)
  function tab.Select(selected)
    show(on, selected)
    show(off, not selected)
    tab.icon:SetDesaturated(not selected)
    Theme.Color(label, selected and Theme.WHITE or Theme.GOLD)
  end
  tab:SetScript("OnClick", function()
    Theme.Sound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    onClick()
  end)
  return tab
end

-- The bronze frame of the game: four corners, four sides. The rail is inside its
-- images, which start OUT pixels before the window.
local CORNER, OUT = 64, 10

local function border(frame, width, height)
  local right, bottom, inside = width + OUT - CORNER, height + OUT - CORNER, CORNER - OUT
  local across, down = width - 2 * inside, height - 2 * inside
  for name, box in pairs({
    ["ui-frame-diamondmetal-cornertopleft"] = { -OUT, -OUT, CORNER, CORNER },
    ["ui-frame-diamondmetal-cornertopright"] = { right, -OUT, CORNER, CORNER },
    ["ui-frame-diamondmetal-cornerbottomleft"] = { -OUT, bottom, CORNER, CORNER },
    ["ui-frame-diamondmetal-cornerbottomright"] = { right, bottom, CORNER, CORNER },
    ["_ui-frame-diamondmetal-edgetop"] = { inside, -OUT, across, CORNER },
    ["_ui-frame-diamondmetal-edgebottom"] = { inside, bottom, across, CORNER },
    ["!ui-frame-diamondmetal-edgeleft"] = { -OUT, inside, CORNER, down },
    ["!ui-frame-diamondmetal-edgeright"] = { right, inside, CORNER, down },
  }) do
    Theme.Image(frame, box[1], box[2], box[3], box[4], { atlas = name, layer = "BORDER" })
  end
end

-- The same rail, across the window.
function Theme.Rail(frame, y, width)
  return Theme.Image(frame, 10, y - 19, width - 20, CORNER, { atlas = "_ui-frame-diamondmetal-edgetop", layer = "BORDER", level = -1 })
end

-- The cross of a window: gold on brown leather.
function Theme.Close(frame, x, y)
  local button = CreateFrame("Button", nil, frame)
  button:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -y)
  button:SetSize(26, 26)
  button:SetFrameLevel(frame:GetFrameLevel() + 20)
  Theme.Image(button, 0, 0, 26, 26, { atlas = "ui-squarebuttonbrown-up", layer = "BACKGROUND" })
  Theme.Image(button, 0, 0, 26, 26, { atlas = "ui-squarebuttonbrown-up", layer = "HIGHLIGHT", add = true })
  Theme.Image(button, 5, 5, 16, 16, { file = "Interface\\Buttons\\UI-StopButton" })
  button:SetScript("OnClick", function() frame:Hide() end)
  return button
end

-- Puts a window back where it was left: { point, point of the screen, x, y }.
function Theme.Place(frame, place)
  if type(place) ~= "table" then return end
  frame:ClearAllPoints()
  frame:SetPoint(place[1], UIParent, place[2], place[3], place[4])
end

-- A movable window, hidden at first. `moved` hears where it was left.
function Theme.Window(width, height, backdrop, moved)
  local frame = CreateFrame("Frame", nil, UIParent)
  frame:SetSize(width, height)
  frame:SetPoint("CENTER")
  frame:SetToplevel(true)
  -- The plain color stays under the image: a window is never transparent.
  Theme.Fill(frame, 4, 4, width - 8, height - 8, { 0.05, 0.05, 0.07, 0.97 }, { layer = "BACKGROUND", level = -8 })
  frame.backdrop = Theme.Image(frame, 4, 4, width - 8, height - 8, { atlas = backdrop, layer = "BACKGROUND", level = -7 })
  border(frame, width, height)
  frame:SetMovable(true)
  frame:SetClampedToScreen(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function()
    frame:StopMovingOrSizing()
    local point, _, relative, left, top = frame:GetPoint(1)
    moved({ point, relative, left, top })
  end)
  frame:Hide()
  return frame
end

-- A list of rows that share a few frames. `make(row)` builds one, `fill(row,
-- item)` writes in it. list.Set(items) shows them from the top, or stays where
-- it was when `keep` is true.
function Theme.List(parent, x, y, width, height, rowHeight, make, fill)
  local list = CreateFrame("Frame", nil, parent)
  list:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  list:SetSize(width, height)
  local count = math.floor(height / rowHeight)
  local rows, items, first = {}, {}, 0
  local all = count
  local bar = CreateFrame("Button", nil, list)
  bar:SetPoint("TOPLEFT", list, "TOPLEFT", width - 10, 0)
  bar:SetSize(10, height)
  local track = Theme.Fill(bar, 4, 0, 4, height, { 0, 0, 0, 0.45 }, { layer = "BACKGROUND" })
  local thumb = Theme.Fill(bar, 4, 0, 4, 20, Theme.EDGE)
  for i = 1, count do
    local row = CreateFrame("Button", nil, list)
    row:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -(i - 1) * rowHeight)
    row:SetSize(width - 12, rowHeight - 2)
    row.width = width - 12
    make(row)
    rows[i] = row
  end
  local function draw()
    first = math.max(0, math.min(first, #items - count))
    for i, row in ipairs(rows) do
      local item = i <= count and items[first + i] or nil
      row.item = item
      row:SetShown(item ~= nil)
      if item then fill(row, item) end
    end
    local more = #items > count
    bar:SetShown(more)
    if more then
      local size = math.max(20, height * count / #items)
      thumb:SetSize(4, size)
      thumb:ClearAllPoints()
      thumb:SetPoint("TOPLEFT", bar, "TOPLEFT", 4, -(height - size) * first / (#items - count))
    end
  end
  function list.Set(newItems, keep)
    items = newItems
    if not keep then first = 0 end
    draw()
  end
  function list.Scroll(delta)
    first = math.floor(first - delta * 3 + 0.5)
    draw()
  end
  -- Moves the list between two heights of its parent: fewer rows when it is short.
  function list.Room(top, bottom)
    count = math.max(1, math.min(all, math.floor((bottom - top) / rowHeight)))
    height = count * rowHeight
    list:ClearAllPoints()
    list:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -top)
    list:SetSize(width, height)
    bar:SetSize(10, height)
    track:SetSize(4, height)
  end
  -- The bar follows the hand that holds it, and only then.
  function list.Drag()
    local _, cursor = GetCursorPosition()
    local top = bar:GetTop()
    if not top then return end
    local share = (top - cursor / bar:GetEffectiveScale()) / height
    first = math.floor(share * (#items - count) + 0.5)
    draw()
  end
  bar:SetScript("OnMouseDown", function() bar:SetScript("OnUpdate", list.Drag) end)
  bar:SetScript("OnMouseUp", function() bar:SetScript("OnUpdate", nil) end)
  bar:SetScript("OnHide", function() bar:SetScript("OnUpdate", nil) end)
  list.rows = rows
  list:EnableMouseWheel(true)
  list:SetScript("OnMouseWheel", function(_, delta) list.Scroll(delta) end)
  return list
end

-- Text written from the top down: each block starts where the last one ends.
-- flow.Start(y), then flow.Put(text, value, gap). An empty value takes no room.
function Theme.Flow(parent, x)
  local flow = { y = 0 }
  function flow.Start(y) flow.y = y end
  function flow.Put(text, value, gap)
    local filled = value ~= nil and value ~= ""
    text:SetShown(filled)
    if not filled then return end
    flow.y = flow.y + (gap or 0)
    text:SetText(value)
    text:ClearAllPoints()
    text:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -flow.y)
    text:SetHeight(0) -- as high as its lines
    flow.y = flow.y + math.ceil(text:GetStringHeight())
  end
  return flow
end

function Theme.Sound(kit)
  if EmissaryDB.config.sound then pcall(PlaySound, kit) end
end

---------------------------------------------------------------------------
-- The reputation: ink on a strip of parchment, a flag at each level
---------------------------------------------------------------------------

local GOAL = 42000

-- onPick(level) hears a click on a flag. Without it the strip is bare.
function Theme.Reputation(parent, x, y, width, height, theme, onPick)
  local strip = CreateFrame("Frame", nil, parent)
  strip:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  strip:SetSize(width, height)
  Theme.Image(strip, -8, -7, width + 16, height + 14, { atlas = "warboard-parchment", layer = "BACKGROUND" })
  local ink = Theme.Image(strip, 0, 0, width, height, { file = "Interface\\TargetingFrame\\UI-StatusBar", color = theme.bar })
  ink:SetAlpha(0.8)
  local spark = Theme.Fill(strip, 0, 0, 2, height, Theme.INK, { level = 1 })
  strip.text = Theme.Text(strip, "GameFontNormal", 0, height / 2 - 7, width, 14, { align = "CENTER", color = Theme.INK })
  strip.flags = {}
  for _, level in ipairs(onPick and E.Standing.LEVELS or {}) do
    if level.from > 0 then
      local flag = CreateFrame("Button", nil, strip)
      flag:SetPoint("TOPLEFT", strip, "TOPLEFT", level.from / GOAL * width - 14, 24)
      flag:SetSize(28, 28)
      flag.icon = Theme.Image(flag, 0, 0, 28, 28, { file = theme.flag })
      Theme.Image(flag, 0, 0, 28, 28, { file = theme.flag, layer = "HIGHLIGHT", add = true })
      flag.name = Theme.Text(strip, "GameFontNormalSmall", level.from / GOAL * width - 50, height + 6, 100, 12, { align = "CENTER" })
      Theme.Tooltip(flag, function(tip)
        tip:SetText(E.Names.Level(level))
        tip:AddLine(L.FLAG_HINT, 1, 1, 1)
      end)
      flag:SetScript("OnClick", function() onPick(level) end)
      strip.flags[#strip.flags + 1] = { button = flag, level = level }
    end
  end
  function strip.Set(points, target)
    local share = math.max(0, math.min(1, points / GOAL))
    local size = math.max(1, share * width)
    ink:SetSize(size, height)
    ink:SetTexCoord(0, math.max(0.01, share), 0, 1)
    ink:SetShown(share > 0)
    spark:ClearAllPoints()
    spark:SetPoint("TOPLEFT", strip, "TOPLEFT", size - 1, 0)
    for _, flag in ipairs(strip.flags) do
      flag.button.icon:SetDesaturated(points < flag.level.from)
      flag.button.name:SetText(E.Names.Level(flag.level))
      Theme.Color(flag.button.name, flag.level.from == target and Theme.GOLD or Theme.PALE)
    end
  end
  return strip
end
