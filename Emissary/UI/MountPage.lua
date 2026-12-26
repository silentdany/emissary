-- The mount: every price, what is already paid, what is left.
local E = Emissary
local L = E.L
local Theme = E.Theme

local MountPage = { rows = {} }
E.MountPage = MountPage
E.Window.pages.MOUNT = MountPage

local ROWS, ROW, TOP = 4, 52, 44

local function makeRow(view, i)
  local row = CreateFrame("Button", nil, view)
  row:SetPoint("TOPLEFT", view, "TOPLEFT", 0, -(TOP + (i - 1) * ROW))
  row:SetSize(748, ROW - 4)
  Theme.Fill(row, 0, 0, 748, ROW - 4, { 0, 0, 0, 0.42 }, { layer = "BACKGROUND" })
  row.icon = Theme.Icon(row, 6, 6, 36)
  row.name = Theme.Text(row, "GameFontNormal", 54, 8, 420, 14, { color = Theme.WHITE, line = true })
  row.what = Theme.Text(row, "GameFontNormalSmall", 54, 27, 320, 12, { color = Theme.GRAY, line = true })
  row.price = Theme.Text(row, "GameFontNormal", 540, 8, 170, 14, { align = "RIGHT", color = Theme.GOLD })
  row.note = Theme.Text(row, "GameFontNormalSmall", 380, 27, 330, 12, { align = "RIGHT", color = Theme.GRAY })
  row.check = Theme.Image(row, 716, 12, 24, 24, { file = "Interface\\Buttons\\UI-CheckBox-Check" })
  row:SetScript("OnClick", function() E.Points.Go(row.place) end)
  return row
end

function MountPage.Build(view, faction)
  MountPage.kinds = {}
  local x = 0
  for _, id in ipairs(E.Mount.LIST) do
    if faction.mount.level[id] then
      MountPage.kinds[id] = Theme.Button(view, x, 0, 370, "", function()
        EmissaryCharDB.mount = id
        MountPage.Refresh(MountPage.faction, E.Character.Read())
      end)
      x = x + 378
    end
  end
  for i = 1, ROWS do MountPage.rows[i] = makeRow(view, i) end
  local paper = Theme.Parchment(view, 12, TOP + ROWS * ROW + 14, 724, 116)
  MountPage.paper = paper
  MountPage.left = Theme.Text(paper, "QuestTitleFont", 48, 18, 320, 22, { color = Theme.INK })
  MountPage.total = Theme.Text(paper, "GameFontNormal", 48, 46, 320, 60, { color = Theme.INK })
  MountPage.needs = Theme.Text(paper, "GameFontNormal", 384, 22, 296, 80, { color = Theme.INK })
end

local function fillRow(row, line, c)
  local cost = line.cost
  row.place = cost.place
  row.icon:SetTexture(cost.item and E.Names.ItemIcon(cost.item) or cost.icon)
  row.name:SetText(L["COST_" .. cost.key])
  row.what:SetText(cost.place and E.Names.Place(cost.place):gsub("\n", ", ") or L.ANY_TRAINER)
  row.price:SetText(E.Names.Money(line.price))
  Theme.Color(row.price, line.paid and Theme.GRAY or Theme.GOLD)
  row.check:SetShown(line.paid)
  local faction = line.from and E.Safe.FactionName(line.from)
  if line.paid then
    row.note:SetText(L.PAID)
  elseif cost.unsure then
    row.note:SetText(L.UNSURE)
  elseif line.price < line.full then
    row.note:SetText(L.INSTEAD_OF:format(E.Names.Money(line.full)))
  elseif faction and c.standing(line.from) < E.Standing.HONORED then
    row.note:SetText(L.DISCOUNT_FROM:format(E.Mount.DISCOUNT, faction))
  else
    row.note:SetText("")
  end
end

local function needs(faction, c, cost)
  local animal = faction.mount.animal
  local lines = {}
  if c.level < cost.level then lines[#lines + 1] = L.MOUNT_LEVEL:format(cost.level) end
  if cost.native then
    lines[#lines + 1] = L["MOUNT_NATIVE_" .. animal]
  elseif cost.missing > 0 then
    lines[#lines + 1] = L.MOUNT_MISSING:format(E.Names.Number(cost.missing), E.Names.Faction(faction))
  else
    lines[#lines + 1] = L["MOUNT_READY_" .. animal]:format(E.Names.Faction(faction))
  end
  return table.concat(lines, "\n")
end

function MountPage.Refresh(faction, c)
  -- A faction may sell only one of the two.
  local kind = MountPage.kinds[EmissaryCharDB.mount] and EmissaryCharDB.mount or "FAST"
  MountPage.faction = faction
  local cost = E.Mount.Cost(faction, c, kind)
  MountPage.paper:SetShown(cost ~= nil)
  for i, row in ipairs(MountPage.rows) do
    local line = cost and cost.lines[i]
    row:SetShown(line ~= nil)
    if line then fillRow(row, line, c) end
  end
  for id, button in pairs(MountPage.kinds) do
    button.label:SetText(faction.mount and L["MOUNT_" .. id .. "_" .. faction.mount.animal] or "")
    button.Select(id == kind)
  end
  if not cost then return end
  MountPage.left:SetText(cost.left > 0 and L.MOUNT_LEFT:format(E.Names.Money(cost.left)) or L.MOUNT_PAID)
  local lines = { L.MOUNT_TOTAL:format(E.Names.Money(cost.total)) }
  local purse = E.Safe.Money()
  if purse and cost.left > 0 then
    lines[2] = purse >= cost.left and L.PURSE_ENOUGH or L.PURSE_SHORT:format(E.Names.Money(cost.left - purse))
  end
  MountPage.total:SetText(table.concat(lines, "\n"))
  MountPage.needs:SetText(needs(faction, c, cost))
end
