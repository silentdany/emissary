# Data

One file per faction in `Emissary/Data/Factions`, listed in `Emissary.toc`. Nothing else is needed: the engine and the window know no faction by name.

## Fields

```lua
Emissary.Factions.Add({
  id = 69,                -- number of the faction in the game
  key = "DARNASSUS",      -- FACTION_<key> in the locales
  side = "Alliance",      -- leave out when both sides may serve it
  group = "ALLIANCE",     -- who shares the spillover (Domain/Spillover.lua)
  theme = "NIGHT_ELF",    -- its look (Data/Themes.lua)
  items = { [2592] = "Wool Cloth" },                 -- English names, until the game answers
  donations = { once = { ids }, again = { ids } },   -- the first of `again` is the one we plan with
  mount = { standing, natives = { races }, level = { SLOW, FAST }, costs = { ... } },
  quests = { [id] = { ... } },
})
```

A quest:

| Field | Meaning |
| --- | --- |
| `name`, `level`, `min` | English name, level, level required |
| `zone` | uiMapID of its zone |
| `rep` | points, before any talent. 0 for a step that only opens the next one |
| `start`, `finish` | `{ name, map, x, y }`, from 0 to 100 |
| `after` | quests that must all be done first |
| `excludes` | quests that close this one |
| `races`, `classes`, `side` | who may do it, everyone when left out |
| `items` | `{ { id, count } }` to bring |
| `donation`, `repeatable`, `noSpill` | true or left out |

A cost of the mount: `key` (COST_<key> in the locales), `spell` or `item`, `price` in copper, `discount` (`"HOME"` for the capital of the character, or a faction), `kind` (`SLOW`, `FAST`, both when left out), `foreign` (only for other races), `place`, `icon`.

## Where the numbers come from

| Number | Source |
| --- | --- |
| Riding 100g and 1,000g, Tiger Riding 100g | Dany's notes |
| Sabers 20g and 200g, skill each mount asks for | client 1.60.1.71619, table ItemSparse |
| Diplomat 2% by rank, Bartering 5% by rank | client, spells 1225485 and 1225459 |
| Spillover 25%, up to Exalted | client, table Faction |
| Donations (60 for 150 points, 20 for 50, 10 Morrowgrain for 50), places of the three people | Dany's notes |

Only the live game can confirm: the price of Tiger Riding, and the real spillover.

## The quest list

Not in yet. Wowhead was the planned source, but it refuses automated readers: its robots.txt names AI tools, Claude included, and its pages answer "Request blocked". We do not go around that.
