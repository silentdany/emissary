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
  mount = { animal, icon, standing, natives = { races }, level = { SLOW, FAST }, costs = { ... } },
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
| `donation`, `repeatable` | true or left out |
| `noSpill` | true when the quest passes nothing on to the other capitals |

The four capitals take the same cloth and teach the same lessons: `Data/Capitals.lua` writes their donations and their mount. `animal` picks the words (`MOUNT_SLOW_<animal>`, `COST_<animal>`, ...).

A cost of the mount: `key` (COST_<key> in the locales), `spell` or `item`, `price` in copper, `discount` (`"HOME"` for the capital of the character, or a faction), `kind` (`SLOW`, `FAST`, both when left out), `foreign` (only for other races), `place`, `icon`, `unsure` (the window says that the price is to be confirmed).

## Where the numbers come from

| Number | Source |
| --- | --- |
| Riding 100g and 1,000g, Tiger Riding 100g | Dany's notes |
| Horse, Ram Riding and Mechanostrider Piloting 100g | supposed, from Tiger Riding: no source gives them. `unsure` in the data |
| Mounts 20g and 200g, skill each one asks for (828, 824, 826, 10907) | client 1.60.1.71619, table ItemSparse |
| Diplomat 2% by rank, Bartering 5% by rank | client, spells 1225485 and 1225459 |
| Spillover 25%, up to Exalted | client, table Faction |
| Donations (60 for 150 points, 20 for 50, 10 Morrowgrain for 50), the three people of Darnassus | Dany's notes |
| Donations, trainers and sellers of the three other capitals | ForeverDB.net. It does not list 7796 and 7812, the runecloth given again to Stormwind and Gnomeregan: numbers of Classic |

Only the live game can confirm: the price of the four riding lessons, and quests 7796 and 7812.

## Sharing

A quest of one capital gives a quarter of its points to the three others. Three cases, written by `tools/foreverdb.lua`:

- **The cradles.** A quest of Teldrassil, Elwynn Forest or Dun Morogh up to level 12, or a first quest of a class, passes nothing on. In Dun Morogh, Ironforge and Gnomeregan both get the whole.
- **Several capitals at once.** When two are paid the same, the others get nothing. When three or four are, all four get the whole.
- **One paid more than the others.** Only that one counts as paid: the others get their quarter, whatever Classic said.

Donations pass nothing on. Checked on 26 December 2026 against what Questie's players measured, donations included (nothing copied from there): 735 of 781 quests, 94%, give the four capitals exactly what these rules say. `Core/Learn.lua` corrects the rest: it keeps in `EmissaryDB.shared` whether a quest handed in reached the other capitals.

The plan counts these quarters after the quests of the faction, one step for each capital. A quest never counts twice.

## The quest lists

The files `Emissary/Data/Factions/*Quests.lua` are written by a tool, never by hand:

```
lua5.1 tools/foreverdb.lua <ForeverDB/Data> Darnassus Darnassus > Emissary/Data/Factions/DarnassusQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> Stormwind Stormwind > Emissary/Data/Factions/StormwindQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> Ironforge Ironforge > Emissary/Data/Factions/IronforgeQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> "Gnomeregan Exiles" Gnomeregan > Emissary/Data/Factions/GnomereganQuests.lua
```

**Source.** The add-on of [ForeverDB.net](https://foreverdb.net), under GPL-3.0 with a credit to show. That is why Emissary is under GPL-3.0 too, and why the first line of the file and `Emissary/NOTICE.txt` must stay. Wowhead refuses automated readers (robots.txt, "Request blocked"): we do not go around that.

**What is in it.** 781 different quests: some pay several capitals. The donations are not in this count. The last two columns are for a human rogue of level 60 with 3,100 points: runecloth left with the quests of the faction alone, then with those of the other capitals too.

| Faction | Quests | Points | Steps that pay nothing | Human rogue | Runecloth | With the others |
| --- | --- | --- | --- | --- | --- | --- |
| Darnassus | 238 | 20,700 | 54 | 229 for 20,200 | 7,300 | 3,700 |
| Stormwind | 315 | 25,264 | 114 | 301 for 24,262 | 5,680 | 2,500 |
| Ironforge | 224 | 20,510 | 88 | 212 for 19,660 | 7,520 | 3,960 |
| Gnomeregan Exiles | 101 | 9,015 | 45 | 92 for 8,415 | 12,020 | 7,320 |

**What is not.** Repeatable quests, those of a holiday, those ForeverDB marks as gone. Quests that are new in Forever: ForeverDB knows them but not what they pay.

**Points.** ForeverDB keeps those of Classic. The game stores a tier, and table QuestFactionReward of the client gives its points in Forever:

| Classic | 10 | 25 | 75 | 150 | 250 | 350 | 500 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Forever | 10 | 25 | 50 | 75 | 100 | 150 | 200 |

**Expected, then seen.** The window says "expected" until the quest is handed in. `Core/Learn.lua` then reads what the game really gave and keeps it in `EmissaryDB.seen`.
