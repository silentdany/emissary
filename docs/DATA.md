# Data

One file per faction, and one more for its quest list, in `Emissary/Data/Factions`, listed in `Emissary.toc`. Nothing else is needed: the engine and the window know no faction by name.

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
| `any` | quests of which one is enough |
| `kind` | `DUNGEON`, `GROUP`, `RAID` |
| `skill` | `{ profession, rank }` |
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

`Emissary/Data/Factions/DarnassusQuests.lua` is written by a tool, never by hand:

```
lua5.1 tools/foreverdb.lua <ForeverDB/Data> Darnassus Emissary/Data/Factions/Darnassus.lua > Emissary/Data/Factions/DarnassusQuests.lua
```

**Source.** The add-on of [ForeverDB.net](https://foreverdb.net), under GPL-3.0 with a credit to show. That is why Emissary is under GPL-3.0 too, and why the first line of the file and `Emissary/NOTICE.txt` must stay. Wowhead refuses automated readers (robots.txt, "Request blocked"): we do not go around that.

**What is in it.** 243 quests that pay reputation, 20,950 points in all, and 56 steps that pay nothing but open the next one. A human rogue may do 230 of them, for 20,250 points. The donations are not in that count: they are in `Darnassus.lua`, by hand.

**What is not.** Repeatable quests, those of a holiday, those ForeverDB marks as gone. Quests that are new in Forever: ForeverDB knows them but not what they pay.

**Points.** ForeverDB keeps those of Classic. The game stores a tier, and table QuestFactionReward of the client gives its points in Forever:

| Classic | 10 | 25 | 75 | 150 | 250 | 350 | 500 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Forever | 10 | 25 | 50 | 75 | 100 | 150 | 200 |

Compared on 26 December 2026 with what Questie's players measured (nothing copied from there): 231 of the 235 quests that can be compared, donations aside, give the same points.

**Expected, then seen.** The window says "expected" until the quest is handed in. `Core/Learn.lua` then reads what the game really gave and keeps it in `EmissaryDB.seen`.
