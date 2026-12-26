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
  rounds = { ids },       -- instead of donations: quests done again and again, all of them each time
  hunt = { points, cap, prey, camps = { { map, x, y, level, top } } }, -- creatures that pay when killed, up to `cap`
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
| `standing` | `{ faction, points }`: the standing it asks for |
| `excludes` | quests that close this one |
| `races`, `classes`, `side` | who may do it, everyone when left out |
| `items` | `{ { id, count } }` to bring |
| `donation`, `repeatable` | true or left out |
| `kills` | `{ { creature, count } }` to kill, `CREATURE_<number>` in the locales |
| `bonus` | `{ item, points }`: an item given each time, and what using it is worth |
| `noSpill` | true when the quest passes nothing on to the other capitals |

`donations` may also say `bound = true`: its items are bound to the one who finds them. The window then asks no price, shows every line of `again` as a choice, and drops the plan "60: fastest". `icon` is the image of the tab. Without `mount`, the window has no mount page, and without `donations`, no page for them. `level` of the mount may hold one kind only.

`hunt` replaces the three plans by one: every quest, the hunt up to `cap`, then the donations. `prey` picks the words (`HUNT_<prey>`, `HUNT_NOTE_<prey>`), and `camps` go from the weakest to the strongest.

The capitals of both sides take the same cloth and teach the same lessons: `Data/Capitals.lua` writes their donations and their mount. `animal` picks the words (`MOUNT_SLOW_<animal>`, `COST_<animal>`, ...).

A cost of the mount: `key` (COST_<key> in the locales), `spell` or `item`, `price` in copper, `discount` (`"HOME"` for the capital of the character, or a faction), `kind` (`SLOW`, `FAST`, both when left out), `foreign` (only for other races), `place`, `icon`, `unsure` (the window says that the price is to be confirmed).

## Where the numbers come from

| Number | Source |
| --- | --- |
| Riding 100g and 1,000g, Tiger Riding 100g | Dany's notes |
| The seven other animal lessons 100g | supposed, from Tiger Riding: no source gives them. `unsure` in the data |
| Mounts 20g and 200g, skill each one asks for (828, 824, 826, 10907; 825, 18995, 10906, 10861) | client 1.60.1.71619, table ItemSparse |
| Diplomat 2% by rank, Bartering 5% by rank | client, spells 1225485 and 1225459 |
| Spillover 25%, up to Exalted | client, table Faction |
| Donations (60 for 150 points, 20 for 50, 10 Morrowgrain for 50), the three people of Darnassus | Dany's notes |
| Donations, trainers and sellers of the seven other capitals | ForeverDB.net. It does not list the runecloth given again to Stormwind (7796), Gnomeregan (7812), Orgrimmar (7832), Thunder Bluff (7825) and Undercity (7819): numbers of Classic. The game knows them all (docs/PROBE_RESULTS.md, E09) |
| Scourgestones: 20, 10 or 1 for 25 points and a valor token | ForeverDB.net, quests 5508, 5509, 5510 |
| Scourgestones bound when picked up; a valor token used gives 25 points | client, table ItemSparse, and spell 17047 of item 12844 |
| No Naxxramas, no Ahn'Qiraj: the raids are Barrow Deeps, Hyjal Summit and Onyxia's Lair | ForeverDB.net, `Data/Raids.lua` |

Only the live game can confirm: the price of the animal lessons, what the third quest of the Wintersaber Trainers pays, what a furbolg pays, and whether Diplomat counts on a valor token (we say it does not).

## Wintersaber Trainers

One person, three quests that never end, and a saber. No donation, no other quest: the plan counts rounds.

| Number | Source |
| --- | --- |
| Quests 4970, 5201, 5981: what they ask, level 58, the standing that opens the last two (1,500 and 9,000) | CMaNGOS classic-db (GPL-3.0). QuestieDB says the same |
| 50 points for each of the first two | CMaNGOS; seen in Forever by players of Questie |
| 50 points for the third | CMaNGOS says 75: the tier that Forever pays 50, as everywhere else. Nobody has seen it yet: Emissary corrects itself |
| Where Rivern Frostwind stands, and sells | ForeverDB.net, `Data/NPCs.lua` |
| The saber: 200g, level 60, no animal lesson | client, table ItemSparse, item 13086 |
| 10% less from Honored | client, table FactionTemplate: Rivern belongs to faction 589 |
| It asks for Exalted | the item of Classic. The tables of the client do not say it |
| The two lessons of riding | supposed, as for the other mounts of level 60 |

From 0 to Exalted: 30 rounds of one quest, 75 of two, 220 of three. 840 quests in all.

## Timbermaw Hold

We start at -3,500, Hostile (client, table Faction). Killing the other furbolgs pays until Revered. The feathers and the beads they wear pay to the end. So the plan hunts up to Revered, keeps everything, and gives it afterwards: giving earlier would only shorten the time when killing pays.

| Number | Source |
| --- | --- |
| 5 points for each Deadwood or Winterfall furbolg, until Revered | CMaNGOS classic-db (GPL-3.0), table creature_onkill_reputation: numbers of Classic. No table of the client says it. The probe looks (E14) |
| The camps, and their levels | CMaNGOS, table creature: the middle of each camp, turned into a place of the map with table UiMapAssignment of the client. Meilosh, placed the same way, falls where ForeverDB puts him |
| 5 feathers or 5 beads for 50 points | ForeverDB.net, quests 8467 and 8469: 75 and 50 in Classic |
| Feathers and beads bound when picked up | client, table ItemSparse, items 21377 and 21383 |
| 25 points lost for each Timbermaw killed | CMaNGOS |

From -3,500, with the nine quests (775 points): 4,745 furbolgs, then 2,100 feathers or beads.

Left out, on purpose:

- **How often a feather drops.** CMaNGOS says 25 to 35%, round numbers: an estimate. The window says how many to bring, not how many to kill for them.
- **The chiefs.** They pay 25 points, up to Exalted, but there are five of them.
- **Quest 8466.** The same feathers for the same points, given to Grazle.
- **Quest 8481.** It opens at Exalted, and gives the Defender of the Timbermaw.
- **What is new in Forever.** The game has other quests for them: no source we may use says what they pay. The notebook writes them down.

Checked against what Questie's players measured (nothing copied from there): eight of the eleven quests pay what we expect, the three others (8461, 8470, 8471) pay more. Emissary corrects itself when we hand them in.

## Scourgestones

The Argent Dawn shares with no capital and has no mount. What takes us to Exalted is the stones. A hand-in is worth 50 points, 25 at once and 25 with its token. Three quests of Light's Hope Chapel are in the plan. The same ones at Chillwind Camp (5402 to 5404) and at the Bulwark (5406 to 5408) pay the same.

They ask for the Argent Dawn Commission first, one quest among three.

Tokens may also buy: the Mantles of the Dawn (5504, 5524) take 10 or 25 of them, worth 250 or 625 points, for 100 or 150. They are left out: buying is not planning a reputation.

The points of the monsters we kill are not counted, and the window says it. CMaNGOS has those of Classic: not used yet, the probe looks at the real ones first (E14).

## Sharing

A quest of one capital gives a quarter of its points to the three others of its side. Three cases, written by `tools/foreverdb.lua`:

- **The cradles.** A quest of Teldrassil, Elwynn Forest, Dun Morogh, Durotar, Mulgore or Tirisfal Glades up to level 12, or a first quest of a class, passes nothing on. In Dun Morogh, Ironforge and Gnomeregan both get the whole.
- **Several capitals at once.** When two are paid the same, the others get nothing. When three or four are, all four get the whole.
- **One paid more than the others.** Only that one counts as paid: the others get their quarter, whatever Classic said.

Donations pass nothing on. Checked on 26 December 2026 against what Questie's players measured, donations included (nothing copied from there): 735 of 781 quests of the Alliance (94%) and 605 of 637 of the Horde (95%) give the four capitals exactly what these rules say. `Core/Learn.lua` corrects the rest: it keeps in `EmissaryDB.shared` whether a quest handed in reached the other capitals.

The plan counts these quarters after the quests of the faction, one step for each capital. A quest never counts twice.

## The quest lists

The files `Emissary/Data/Factions/*Quests.lua` are written by a tool, never by hand:

```
lua5.1 tools/foreverdb.lua <ForeverDB/Data> Darnassus Darnassus > Emissary/Data/Factions/DarnassusQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> Stormwind Stormwind > Emissary/Data/Factions/StormwindQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> Ironforge Ironforge > Emissary/Data/Factions/IronforgeQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> "Gnomeregan Exiles" Gnomeregan > Emissary/Data/Factions/GnomereganQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> Orgrimmar Orgrimmar > Emissary/Data/Factions/OrgrimmarQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> "Thunder Bluff" ThunderBluff > Emissary/Data/Factions/ThunderBluffQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> Undercity Undercity > Emissary/Data/Factions/UndercityQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> "Darkspear Trolls" Darkspear > Emissary/Data/Factions/DarkspearQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> "Argent Dawn" ArgentDawn > Emissary/Data/Factions/ArgentDawnQuests.lua
lua5.1 tools/foreverdb.lua <ForeverDB/Data> "Timbermaw Hold" Timbermaw > Emissary/Data/Factions/TimbermawQuests.lua
```

**Source.** The add-on of [ForeverDB.net](https://foreverdb.net), under GPL-3.0 with a credit to show. That is why Emissary is under GPL-3.0 too, and why the first line of the file and `Emissary/NOTICE.txt` must stay. Wowhead refuses automated readers (robots.txt, "Request blocked"): we do not go around that.

**What is in it.** 1,457 different quests. 3 are those of the Wintersaber Trainers, 9 those of Timbermaw Hold. 1,397 pay the capitals, 777 for the Alliance and 620 for the Horde, some of them several. The donations are not in this count. The last columns are for a rogue of level 60, human or orc, who still has the points of the first day (4,000 at home, 3,100 elsewhere, 500 for an orc in Undercity): runecloth left with the quests of the faction alone, then with those of the other capitals too.

| Faction | Quests | Points | Steps that pay nothing | This rogue | Runecloth | With the others |
| --- | --- | --- | --- | --- | --- | --- |
| Darnassus | 236 | 20,615 | 54 | 227 for 20,115 | 7,340 | 3,760 |
| Stormwind | 312 | 25,079 | 114 | 298 for 24,077 | 5,400 | 2,240 |
| Ironforge | 221 | 20,225 | 87 | 209 for 19,375 | 7,640 | 4,080 |
| Gnomeregan Exiles | 99 | 8,930 | 45 | 90 for 8,330 | 12,060 | 7,380 |
| Orgrimmar | 212 | 21,075 | 66 | 205 for 20,515 | 6,820 | 3,960 |
| Thunder Bluff | 162 | 15,450 | 45 | 145 for 13,975 | 9,800 | 6,420 |
| Undercity | 209 | 19,105 | 52 | 192 for 17,780 | 9,320 | 6,260 |
| Darkspear Trolls | 130 | 12,325 | 50 | 121 for 11,665 | 10,720 | 7,000 |

The Argent Dawn: 52 quests for 5,080 points, 71 steps that pay nothing, and 4 of these quests pay a capital too. A rogue of level 60 on the first day (200 points, table Faction) finds 37 quests for 3,655 points in the Alliance, 35 for 3,430 in the Horde. The three Commissions are in these numbers, 10 points each, and only one can be done. Then 763 or 768 hand-ins are left: 15,260 or 15,360 Minion's Scourgestones, or half as many Invader's, or 763 or 768 Corruptor's.

Checked against what Questie's players measured (nothing copied from there): 54 of the 62 quests they know pay the Argent Dawn exactly what we expect, repeatable ones included. The eight others pay more in the game.

**What is not.** Repeatable quests, those of a holiday ("Seasonal" in ForeverDB, and Children's Week), those ForeverDB marks as gone, those of raids that Forever does not have (Naxxramas, Ahn'Qiraj). Quests that are new in Forever: ForeverDB knows them but not what they pay. Quest 5651 (Undercity): its 60 points fit no tier, and we do not guess.

**Points.** ForeverDB keeps those of Classic. The game stores a tier, and table QuestFactionReward of the client gives its points in Forever:

| Classic | 10 | 25 | 75 | 150 | 250 | 350 | 500 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Forever | 10 | 25 | 50 | 75 | 100 | 150 | 200 |

**Expected, then seen.** The window says "expected" until the quest is handed in. `Core/Learn.lua` then reads what the game really gave and keeps it in `EmissaryDB.seen`.

## The notebook

No source says what the new quests of Forever pay. `Core/Notebook.lua` writes it down while we play: at each quest handed in, it looks at every reputation of the client (`Data/Reputations.lua`, table Faction) and keeps in `EmissaryDB.found` the quests that pay something our lists do not say. The name, the level, who gives it, who takes it, where they stand, the points. Never the name of a player, neither ours nor the one who shared the quest.

- **One of our factions is paid:** the quest joins its list at once, for every character of the account, when a tier explains the points. Repeatable quests stay in the notebook.
- **Another faction is paid:** it waits there until we write its file.
- **What it cannot know:** the quests before it, the classes and races that may take it, and the points of a faction the game had not shown yet.

```
lua5.1 tools/found.lua <Emissary.lua>...
lua5.1 tools/found.lua 2740 <Emissary.lua>...
```

The first line counts by faction, the second writes the quests of one, to put in a file of its own. The file of the game is `WTF/Account/<account>/SavedVariables/Emissary.lua`, written when we log out.
