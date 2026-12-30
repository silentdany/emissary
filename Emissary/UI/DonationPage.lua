-- The donations: how much cloth is left to give, how much we hold, what the
-- rest costs at the prices the player types.
local E = Emissary
local L = E.L
local Theme = E.Theme

local DonationPage = { rows = {}, others = {} }
E.DonationPage = DonationPage
E.Window.pages.GIFTS = DonationPage

local ROWS, ROW, TOP = 5, 46, 40
local COLUMNS = { NEED = 360, OWN = 448, MISSING = 536, PRICE = 640 }

-- Silver typed by the player -> copper for one. Nil when it is not a number.
function DonationPage.ReadPrice(text)
  local value = tonumber(((text or ""):gsub(",", ".")))
  return value and value > 0 and math.floor(value * 100 + 0.5) or nil
end

local function priceBox(parent, x, y, onPrice)
  local box = CreateFrame("EditBox", nil, parent)
  box:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  box:SetSize(66, 22)
  Theme.Fill(box, -5, 0, 76, 22, { 0, 0, 0, 0.55 }, { layer = "BACKGROUND" })
  Theme.Fill(box, -5, 21, 76, 1, Theme.EDGE, { layer = "BORDER" })
  box:SetFontObject("GameFontHighlight")
  box:SetAutoFocus(false)
  box:SetMaxLetters(8)
  box:SetJustifyH("RIGHT")
  box:SetScript("OnEscapePressed", box.ClearFocus)
  box:SetScript("OnEnterPressed", box.ClearFocus)
  box:SetScript("OnEditFocusLost", function() onPrice(DonationPage.ReadPrice(box:GetText())) end)
  Theme.Tooltip(box, function(tip)
    tip:SetText(L.PRICE)
    tip:AddLine(L.PRICE_HINT, 1, 1, 1, true)
  end)
  return box
end

local function makeRow(view, i)
  local row = CreateFrame("Frame", nil, view)
  row:SetPoint("TOPLEFT", view, "TOPLEFT", 0, -(TOP + (i - 1) * ROW))
  row:SetSize(748, ROW - 4)
  Theme.Fill(row, 0, 0, 748, ROW - 4, { 0, 0, 0, 0.42 }, { layer = "BACKGROUND" })
  row.icon = Theme.Icon(row, 6, 5, 32)
  row.name = Theme.Text(row, "GameFontNormal", 48, 6, 306, 14, { color = Theme.WHITE, line = true })
  row.what = Theme.Text(row, "GameFontNormalSmall", 48, 23, 306, 12, { color = Theme.GRAY, line = true })
  for key, x in pairs(COLUMNS) do
    if key ~= "PRICE" then row[key] = Theme.Text(row, "GameFontNormal", x, 14, 78, 14, { align = "RIGHT", color = Theme.PALE }) end
  end
  row.price = priceBox(row, COLUMNS.PRICE + 24, 10, function(price)
    if not row.item or EmissaryDB.prices[row.item] == price then return end
    EmissaryDB.prices[row.item] = price
    E:Fire("EMISSARY_CHANGED")
  end)
  return row
end

function DonationPage.Build(view, faction)
  -- What is bound to the one who finds it has no price.
  local bound = faction.donations and faction.donations.bound or false
  DonationPage.view = view
  DonationPage.title = Theme.Text(view, "GameFontNormal", 4, 8, 340, 14, { color = Theme.GOLD })
  for key, x in pairs(COLUMNS) do
    if key ~= "PRICE" or not bound then
      Theme.Text(view, "GameFontNormalSmall", x - 10, 10, key == "PRICE" and 104 or 88, 12, { align = "RIGHT", text = L["COLUMN_" .. key] })
    end
  end
  for i = 1, ROWS do
    DonationPage.rows[i] = makeRow(view, i)
    DonationPage.rows[i].price:SetShown(not bound)
  end
  local paper = Theme.Parchment(view, 12, TOP + ROWS * ROW + 16, 724, 96)
  DonationPage.total = Theme.Text(paper, "GameFontNormal", 48, 16, 326, 64, { color = Theme.INK })
  -- A city has another way, in a battle: a second button.
  local battle = E.Battle.Source(faction)
  DonationPage.other = Theme.Text(paper, "GameFontNormal", 384, 16, battle and 166 or 210, 64, { color = Theme.INK })
  DonationPage.go = Theme.Button(paper, battle and 558 or 602, battle and 16 or 34, battle and 136 or 92, L.MAP,
    function() E.Points.Go(DonationPage.place) end)
  DonationPage.battle = battle and Theme.Button(paper, 558, 50, 136, E.Names.Map(battle.battle.map), function() E.Window.Open("BATTLE") end)
  DonationPage.empty = Theme.Text(view, "GameFontNormal", 160, 130, 428, 60, { align = "CENTER" })
end

-- The quest that opens a gift. Cloth opens cloth: its lines say it already.
local function opener(gift, faction, c)
  if #faction.donations.once > 0 then return nil end
  for _, id in ipairs(E.Quests.Before(gift.quest)) do
    local quest = faction.quests[id]
    if quest and not c.done(id) and E.Quests.Status(faction, quest, c) ~= "NEVER" then return quest end
  end
end

local function fillRow(row, gift, faction, c)
  row.item = gift.item
  local first = opener(gift, faction, c)
  row.icon:SetTexture(E.Names.ItemIcon(gift.item) or E.ZONE_ICON)
  row.name:SetText(E.Names.Item(gift.item, faction))
  row.NEED:SetText(E.Names.Number(gift.need))
  row.OWN:SetText(E.Names.Number(math.min(gift.own, gift.need)))
  row.MISSING:SetText(E.Names.Number(gift.missing))
  Theme.Color(row.MISSING, gift.missing > 0 and Theme.WHITE or Theme.GRAY)
  local price = EmissaryDB.prices[gift.item]
  -- Never under the fingers of the player.
  if not row.price:HasFocus() then row.price:SetText(price and tostring(price / 100) or "") end
  if gift.with then return row.what:SetText(L.GIFT_WITH:format(gift.each, E.Names.Item(gift.with, faction))) end
  local times = gift.times > 1 and L.GIFT_TIMES:format(E.Names.Number(gift.times), gift.each) or L.GIFT_ONCE
  if gift.status == "LATER" then times = L.STATUS_LATER:format(gift.quest.min) end
  if gift.status == "LOCKED" and first then times = L.STATUS_LOCKED:format(E.Names.Quest(first)) end
  row.what:SetText(times .. L.GIFT_POINTS:format(E.Names.Number(gift.points)))
end

-- The same item twice (60 to give once, then by 20): what we hold counts once.
local function share(gifts)
  local left = {}
  for _, gift in ipairs(gifts) do
    left[gift.item] = left[gift.item] or gift.own
    gift.own = left[gift.item]
    gift.missing = math.max(0, gift.need - gift.own)
    left[gift.item] = math.max(0, left[gift.item] - gift.need)
  end
end

function DonationPage.Refresh(faction, c)
  local target = E.Standing.Goal(faction, EmissaryCharDB.target)
  local points = c.standing(faction.id)
  local plan = E.Donations.Plan(faction, c, points, target)
  local gifts = {}
  for _, gift in ipairs(plan.once) do gifts[#gifts + 1] = gift end
  gifts[#gifts + 1] = plan.again
  local also = plan.again and plan.again.also
  for _, entry in ipairs(also or {}) do
    entry.with = plan.again.item
    gifts[#gifts + 1] = entry
  end
  local bound = faction.donations and faction.donations.bound
  local either = bound and not also -- each line alone is enough
  for _, gift in ipairs(either and plan.others or {}) do gifts[#gifts + 1] = gift end
  DonationPage.title:SetText(either and #gifts > 1 and L.GIFTS_TITLE_BOUND or L.GIFTS_TITLE)
  local cost, known = E.Donations.Cost(plan, EmissaryDB.prices) -- before the split below
  share(gifts)
  for i, row in ipairs(DonationPage.rows) do
    row:SetShown(gifts[i] ~= nil)
    if gifts[i] then fillRow(row, gifts[i], faction, c) end
  end
  local goal = E.Names.Level((E.Standing.Of(target)))
  DonationPage.empty:SetText(#gifts > 0 and "" or points >= target and L.PLAN_ARRIVED or L.GIFTS_NONE)
  local lines = { (either and #gifts > 1 and L.GIFTS_TOTAL_BOUND or L.GIFTS_TOTAL):format(goal) }
  if not bound then lines[2] = known and L.GIFTS_COST:format(E.Names.Money(cost)) or L.GIFTS_NO_PRICE end
  if E.Quests.Known(faction) then
    lines[#lines + 1] = L.GIFTS_QUESTS:format(E.Names.Number(E.Quests.Progress(faction, c).left))
  end
  local aside = faction.donations and faction.donations.aside
  if aside then lines[#lines + 1] = L["GIFTS_" .. aside] end
  DonationPage.total:SetText(table.concat(lines, "\n"))
  -- The other donation, alone, for the same distance.
  local other = plan.others[1]
  local bonus = bound and plan.again and plan.again.quest.bonus
  local words = bonus and L.GIFTS_BONUS:format(E.Names.Item(bonus[1], faction), bonus[2])
    or not either and other and (other.also and L.GIFTS_OTHER_WITH or L.GIFTS_OTHER)
      :format(E.Names.Number(other.need), E.Names.Item(other.item, faction))
  local quest = faction.donations and faction.quests[faction.donations.again[1]]
  DonationPage.other:SetText(words or quest and E.Names.Loss(quest) or "")
  DonationPage.place = quest and quest.start
  DonationPage.go:SetShown(DonationPage.place ~= nil)
end
