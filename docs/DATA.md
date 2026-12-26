# Data

One file per faction, and one more for its quest list, in `Emissary/Data/Factions`, listed in `Emissary.toc`. Nothing else is needed: the engine and the window know no faction by name.

## Fields

```lua
Emissary.Factions.Add({
  id = 69,                -- number of the faction in the game
  key = "DARNASSUS",      -- FACTION_<key> in the locales
  side = "Alliance",      -- leave out when both sides may serve it
  group = "ALLIANCE",     -- who shares the spillover (Domain/Spillover.lua)
  shelf = "WORLD",        -- its place on the page of the reputations: CAPITALS (default with a group), CARTEL, WORLD (default), BATTLES, NEW
  theme = "NIGHT_ELF",    -- its look (Data/Themes.lua)
  icon = "Interface\\...", -- its own icon and crest, over those of the theme. A theme without a crest needs it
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
| `max` | the level above which it is closed (battlegrounds) |
| `below` | the standing with this faction from which it is refused (Darkmoon Faire) |
| `kind` | `DUNGEON`, `GROUP`, `RAID` |
| `skill` | `{ profession, rank }` |
| `standing` | `{ faction, points }`: the standing it asks for |
| `excludes` | quests that close this one |
| `races`, `classes`, `side` | who may do it, everyone when left out |
| `items` | `{ { id, count } }` to bring |
| `donation`, `repeatable` | true or left out |
| `kills` | `{ { creature, count } }` to kill, `CREATURE_<number>` in the locales |
| `bonus` | `{ item, points }`: an item given each time, and what using it is worth |
| `loses` | `{ faction, points }`: what each hand-in takes from another faction |
| `noSpill` | true when the quest passes nothing on to the other cities of the group |

`donations` may also say `bound = true`: its items are bound to the one who finds them. The window then asks no price, shows every line of `again` as a choice, and drops the plan "60: fastest". `aside = "KILLS"` or `"BATTLES"` says what is not counted. `icon` is the image of the tab. A gift may take several items: the first one names it, the others are counted along. When the first of `again` asks for a standing with the faction itself, and another one carries `below`, the plan goes from one to the other. Without `mount`, the window has no mount page, and without `donations`, no page for them. `level` of the mount may hold one kind only.

A faction with no donation, no hunt and no quest that pays is only followed: the window says so, shows the words of the game about it, and waits for the notebook.

`hunt` replaces the three plans by one: every quest, the hunt up to `cap`, then the donations. `prey` picks the words (`HUNT_<prey>`, `HUNT_NOTE_<prey>`), and `camps` go from the weakest to the strongest. `opens = true` when most quests wait for a standing the hunt leads to: the plan then goes from quests to hunt to quests.

The capitals of both sides take the same cloth and teach the same lessons: `Data/Capitals.lua` writes their donations and their mount. `animal` picks the words (`MOUNT_SLOW_<animal>`, `COST_<animal>`, ...).

A cost of the mount: `key` (COST_<key> in the locales), `spell` or `item`, `price` in copper, `discount` (`"HOME"` for the capital of the character, or a faction), `kind` (`SLOW`, `FAST`, both when left out), `foreign` (only for other races), `place`, `icon`, `unsure` (the window says that the price is to be confirmed).

The rewards of a faction are in `<Name>Rewards.lua`, written by `tools/rewards.lua`:

```lua
Emissary.Factions.AddRewards(id, {
  [npc] = { name, map, x, y },                     -- the sellers. Without a map, the window has no button to go there
}, {
  { item, name, at, level, quality, price, stack,  -- `at`: the points it asks for. `price` in copper, for `stack` of them
    armor, weapon,                                 -- subclass numbers of the client, for the choice "For me"
    skill = { profession, rank }, classes, mount,  -- `mount`: the people of the capital need no standing
    cost = { token, count }, by = { sellers }, quest = { id, name }, note },
})
```

`note` tells what is not sure: `SELLER` (known from Classic alone), `RANK` (the standing is that of Classic), `GUIDE` (what it asks for comes from players' guides), `UNSEEN` (in the files of the game, nobody has seen it on sale). A faction without rewards has no such page.

## Where the numbers come from

| Number | Source |
| --- | --- |
| Riding 100g and 1,000g, Tiger Riding 100g | Dany's notes |
| The seven other animal lessons 100g | supposed, from Tiger Riding: no source gives them. `unsure` in the data |
| Mounts 20g and 200g, skill each one asks for (828, 824, 826, 10907; 825, 18995, 10906, 10861) | client 1.60.1.71619, table ItemSparse |
| Diplomat 2% by rank, Bartering 5% by rank | client, spells 1225485 and 1225459 |
| Spillover 25% between capitals, 50% between the cities of the Steamwheedle Cartel, up to Exalted | client, table Faction |
| Donations (60 for 150 points, 20 for 50, 10 Morrowgrain for 50), the three people of Darnassus | Dany's notes |
| Donations, trainers and sellers of the seven other capitals | ForeverDB.net. It does not list the runecloth given again to Stormwind (7796), Gnomeregan (7812), Orgrimmar (7832), Thunder Bluff (7825) and Undercity (7819): numbers of Classic. The game knows them all (docs/PROBE_RESULTS.md, E09) |
| Scourgestones: 20, 10 or 1 for 25 points and a valor token | ForeverDB.net, quests 5508, 5509, 5510 |
| Scourgestones bound when picked up; a valor token used gives 25 points | client, table ItemSparse, and spell 17047 of item 12844 |
| No Naxxramas, no Ahn'Qiraj: the raids are Barrow Deeps, Hyjal Summit and Onyxia's Lair | ForeverDB.net, `Data/Raids.lua` |

Only the live game can confirm: the price of the animal lessons, what the third quest of the Wintersaber Trainers pays, what a creature pays, and whether Diplomat counts on a valor token (we say it does not).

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

## The Steamwheedle Cartel

Booty Bay, Ratchet, Gadgetzan, Everlook, and Powderfuse, new in Forever. Table Faction of the client gives them one parent, faction 169, and half of what each one earns goes to the others. We start with 500 points. `Data/Cartel.lua` holds what they have in common.

- **Shared like the capitals**, with a half instead of a quarter: one paid alone shares, two paid the same do not, three or more pay all five. Checked against what Questie's players measured (nothing copied from there): some 190 of 213 quests follow the half, and 20 pay the five cities the whole.
- **Powderfuse**: no source knows its own quests. It lives on its share, and on the five quests that pay every city.
- **Zorbin Fandazzle**, Feralas: 10 residues (7725) or 6 cores (7726) for 25 points with each city, again and again (ForeverDB.net; the points in CMaNGOS too). Both are bound: client, table ItemSparse.
- **Not counted**: the pirates and the Venture Company, who pay too when killed, until Revered in Classic. Most are far below level 60, where a kill may pay less.

## The other factions of Classic

Quests come from ForeverDB.net, at the rate of the tiers below. The creatures, their camps and their points are those of CMaNGOS classic-db (Classic), like for Timbermaw Hold: "expected" until the probe sees them (E14).

| Faction | What repeats | Source, and what is left out |
| --- | --- | --- |
| Cenarion Circle | 5 points for each follower of the Twilight's Hammer in Silithus, until Revered. 10 Encrypted Twilight Texts for 100, to the end (8319, after 8318) | CMaNGOS; 250 points in Classic. Left out: what needs Ahn'Qiraj, Zul'Gurub or Blackwing Lair, the Lunar Festival, and the "Armaments of War" (8316, 8376 to 8382), marked for a raid without saying what they ask |
| Thorium Brotherhood | 10 Dark Iron Ore for 50 points (6642), level 60, to Lokhtos in Blackrock Depths | CMaNGOS. Left out: what drops in the Molten Core, the flux of the first levels (7736, 7737, 8241, 8242: 25 points each), and 7604, whose 1,000 points fit no tier |
| Shen'dralar | One libram, one Pristine Black Diamond, shards and one more thing, for 200 points (7483 to 7485) | ForeverDB.net for the items. Part of them are bound |
| Darkmoon Faire | 10 Evil Bat Eyes for 100 points up to 5,500, then 6 Thorium Widgets for 100 (7903, 7942) | CMaNGOS for the limits. Left out: the decks, and what is taken only at the first levels |
| Ravenholdt | 5 Heavy Junkboxes for 50 points (8249), rogues only | ForeverDB.net; 75 in Classic. Left out: the Syndicate Emblems (6701), taken until 2,999 |
| Gelkis, Magram | 20 points for each centaur of the other clan, until Honored, and 100 lost with that clan. 5 Carved Centaur Totems for 750 (92812, 92811), from Friendly to the end | CMaNGOS. We start at 2,000 with both. The totems: below |
| Hydraxian Waterlords | 5 points for each Dust Stormer or Desert Rumbler of Silithus, until Honored | CMaNGOS. Their quests need the Molten Core: left out |
| Wildhammer Clan | 10 points for each Witherbark or Vilebranch troll, to the end. 5 Troll Tribal Necklaces for 25 (2881, after 2880) | CMaNGOS, ForeverDB.net |
| Bloodsail Buccaneers | 25 points for each Booty Bay Bruiser, until Revered, and 125 lost with the whole Cartel | CMaNGOS. We start at -6,500 |

**The clans of centaurs.** Forever gave each a long chain, and what they pay follows no tier.

- **The quests**, who gives them, where and in which order: ForeverDB.net. `tools/foreverdb.lua` writes them, with the points, goods and professions below (`CLANS`, `HONORED`, `TRADE`, `GOODS`).
- **The points:** wowforever.be and rankedboost.com (the pages of "The rewards"), which agree on every quest: 125, 250, 500, 1,000, 3,000 for "Buying Friendship" and 6,000 for "Khan Jehn". Checked against what Questie's players measured in Forever (nothing copied from there): all of them, and all of them the same. These two sites keep the points of Classic for older factions, so do not take a number from them without such a check. The first quest of each side pays 250, not the 100 of its tier.
- **What the other clan loses:** five times what we gain, by quests, kills and totems. Same check.
- **The standings:** both sites open the Valley of Bones at Honored, and we follow them. QuestieDB asks for Friendly. The probe tells: a quest offered that we call locked (E07).
- **The professions:** three quests of each clan are for one, whatever the rank. The plan counts them for those who have it.
- **Totems:** every centaur of Desolace carries them, they are not bound (table ItemSparse) and players sell them (the auction prices of ForeverDB.net). First 5 of them to Captain Pentigast or Gurda Wildmane (93224, 93225: no point known), which opens "Buying Friendship" of the clan we choose (93227, 94873, 93226, 94872), once and for one clan only (QuestieDB); then "Economic Warfare" (92812, 92811), again and again: 5 for 750 points, from Friendly to the end.
- **Left out:** "Khan Hratha" (96222), which pays neither clan.

What is far below our level may pay less when killed: no source says how much in Forever. The window warns from nine levels up.

## The battlegrounds

Stormpike and Frostwolf (Alterac Valley), Silverwing and Warsong (Warsong Gulch), Arathor and Defilers (Arathi Basin). The battles pay, and we have no source for how much in Forever: not counted, and the window says it. What is planned: the quests, then three marks for 100 points in Alterac (8383, 8387) or 50 elsewhere (8408, 8435, 8398, 8443), ForeverDB.net.

- Several quests are the same one for ranges of ten levels: `max` closes each above its range (CMaNGOS, `quest_template.MaxLevel`).
- Left out: the same marks at lower levels, the quests that take one mark of each kind again and again, and those of four bases in Arathi Basin (8114, 8121): their 1,000 points fit no tier.

## The factions only followed

Kirin Tor, High Order, Brotherhood of the Horse, Azeroth Commerce Authority, Theramore Expeditionary Force (Alliance); Windshapers, Bolder'ok Clan, Earthen Ring, Durotar Supply and Logistics, Darkspear Raiders, Ravasaur Trainers (Horde); Barkskin Burrow, Guardians of Hyjal, Nightclaw Druids, The Watchers (both). Their side and their start come from table Faction of the client.

ForeverDB knows many of their quests but not what they pay, and the client does not say it. So their files hold no quest, and the notebook fills the list.

**Not even followed:** the Cenarion Scouts (2719), with nothing seen that pays them; the Emerald Wardens (2641), hidden by the client; the Zandalar Tribe (270) and the Brood of Nozdormu (910), whose raids Forever does not have. The notebook watches them all the same.

## Scourgestones

The Argent Dawn shares with no capital and has no mount. What takes us to Exalted is the stones. A hand-in is worth 50 points, 25 at once and 25 with its token. Three quests of Light's Hope Chapel are in the plan. The same ones at Chillwind Camp (5402 to 5404) and at the Bulwark (5406 to 5408) pay the same.

They ask for the Argent Dawn Commission first, one quest among three.

Tokens may also buy: the Mantles of the Dawn (5504, 5524) take 10 or 25 of them, worth 250 or 625 points, for 100 or 150. They are left out: buying is not planning a reputation.

The points of the monsters we kill are not counted, and the window says it. CMaNGOS has those of Classic: not used yet, the probe looks at the real ones first (E14).

## Sharing

A quest of one capital gives a quarter of its points to the three others of its side (the cities of the Cartel give half: above). Three cases, written by `tools/foreverdb.lua`:

- **The cradles.** A quest of Teldrassil, Elwynn Forest, Dun Morogh, Durotar, Mulgore or Tirisfal Glades up to level 12, or a first quest of a class, passes nothing on. In Dun Morogh, Ironforge and Gnomeregan both get the whole.
- **Several capitals at once.** When two are paid the same, the others get nothing. When three or four are, all four get the whole.
- **One paid more than the others.** Only that one counts as paid: the others get their quarter, whatever Classic said.

Donations pass nothing on. Checked on 26 December 2026 against what Questie's players measured, donations included (nothing copied from there): 735 of 781 quests of the Alliance (94%) and 605 of 637 of the Horde (95%) give the four capitals exactly what these rules say. `Core/Learn.lua` corrects the rest: it keeps in `EmissaryDB.shared` whether a quest handed in reached the other capitals.

The plan counts these quarters after the quests of the faction, one step for each capital. A quest never counts twice.

## The rewards

792 lines for 36 factions: 604 seen on sale in Forever, 41 with a seller of Classic, 77 with a standing of Classic, 46 with a standing from players' guides, 24 nobody has seen. 26 of them are given by a quest. An item sold for several factions counts once for each.

```
lua5.1 tools/rewards.lua <ForeverDB/Data> <folder with ItemSparse, Item and Faction of the client>
```

| What | Source |
| --- | --- |
| The faction and the standing an item asks for, its level, its quality, the class and the profession it wants | client, table ItemSparse; ForeverDB.net (`Data/Items.lua`, `Data/Gear.lua`) for the items the table lacks |
| Who sells it, where, for how much, by how many | ForeverDB.net, `Data/NPCs.lua`: what players saw in Forever |
| The items of the Warsong Gulch and the draughts of every battleground | the client keeps their standing, not their faction: that of the seller |
| Alterac Valley, and the five mantles of the Argent Dawn | the client no longer asks for a standing: that of CMaNGOS classic-db (GPL-3.0). Note `RANK` |
| Timbermaw Hold, Wintersaber Trainers | the standing and the price are those of Forever, nobody has recorded the sale yet. Note `SELLER` |
| Thorium Brotherhood | Lokhtos Darkbargainer, in Blackrock Depths: ForeverDB does not know him. What he sells is from CMaNGOS, the standing and the price from the client. Note `SELLER` |
| Insignias of Alterac Valley, tabards of Arathi, the Defender of the Timbermaw, the Chromatic Mantle | given by a quest, at the standing of CMaNGOS. Note `RANK` |
| Both clans of centaurs, Barkskin Burrow: what is paid in tokens (`TOKENS` in the tool) | who sells it: ForeverDB.net, seen in Forever. The standing and the count: players' guides, see below. Note `GUIDE` |
| Weapons of the clans of centaurs | which quest gives them: ForeverDB.net. Honored: the guides. Note `GUIDE` |
| Mounts of the capitals | ForeverDB.net, at Exalted for the other peoples |
| What each class may hold and wear (`Domain/Rewards.lua`) | ForeverDB.net, `Data/Gear.lua`. "For me" keeps the heaviest armor the class wears at the level of the item |

**From the guides.** The tables of the client do not tie a standing to what Molkar, Gorhak and Dala Fairmaw sell. We took it from pages of players, read on 26 December 2026, and only where they agree: wowforever.be (`/reputations/gelkis-clan-centaur/`, `/reputations/magram-clan-centaur/`) and rankedboost.com (`/reputation/centaur-clans/`, `/reputation/barkskin-burrow/`) for the standings, wowforever.be for the totems, a search over the guides of Barkskin Burrow for the beads. Only the facts are taken, no text. The client confirms the counts: its table ItemExtendedCost has prices of 15 and 60 Carved Centaur Totems, and of 5, 10, 15, 20 and 25 Deadwood Tribal Beads, and no other but the 5 totems of a quest. The probe (E15) reads both at the seller.

**Only for show.** The client gives subclass 5 (cosmetic) to six armors, among them the Nightclaw Mantle and the five hats of the goblins: every class wears them, so they have no `armor`.

**What is not.** Items of Naxxramas, Zandalar and the Brood; what the client keeps of another version of the game and nobody sells; the discount of Honored, which the window calls "before any discount". No price when ForeverDB gives 0: the item is not paid in coins, or nobody knows.

**No page.** Shen'dralar, Darkmoon Faire, Ravenholdt, the Hydraxian Waterlords, the Wildhammer Clan, the Bloodsail Buccaneers, the High Order, the Brotherhood of the Horse, the Windshapers, Bolder'ok and the Ravasaur Trainers: no source gives them a reward for a standing, or the sources disagree (the Whistle of the Venomhide Ravasaur). The recipes of Aisarra Nightmeadow, on Mount Hyjal, are left out for the same reason.

The probe checks all of it at each seller (E15).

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

And the same way: "Booty Bay" BootyBay, Ratchet Ratchet, Gadgetzan Gadgetzan, Everlook Everlook, Powderfuse Powderfuse, "Cenarion Circle" CenarionCircle, "Thorium Brotherhood" ThoriumBrotherhood, "Shen'dralar" Shendralar, "Darkmoon Faire" Darkmoon, Ravenholdt Ravenholdt, "Gelkis Clan Centaur" Gelkis, "Magram Clan Centaur" Magram, "Wildhammer Clan" Wildhammer, "Bloodsail Buccaneers" Bloodsail, "Stormpike Guard" Stormpike, "Frostwolf Clan" Frostwolf, "Silverwing Sentinels" Silverwing, "Warsong Outriders" Warsong, "The League of Arathor" Arathor, "The Defilers" Defilers.

**Source.** The add-on of [ForeverDB.net](https://foreverdb.net), under GPL-3.0 with a credit to show. That is why Emissary is under GPL-3.0 too, and why the first line of the file and `Emissary/NOTICE.txt` must stay. Wowhead refuses automated readers (robots.txt, "Request blocked"): we do not go around that.

**What is in it.** 1,794 different quests. 162 pay the Steamwheedle Cartel, 1,397 pay the capitals, 777 for the Alliance and 620 for the Horde, some of them several. The donations are not in this count. The last columns are for a rogue of level 60, human or orc, who still has the points of the first day (4,000 at home, 3,100 elsewhere, 500 for an orc in Undercity): runecloth left with the quests of the faction alone, then with those of the other capitals too.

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

The same rogue with the others, "60: all that is left" or the hunt, and Exalted when it can be reached:

| Faction | Quests | Points | This rogue | Then |
| --- | --- | --- | --- | --- |
| Booty Bay | 65 | 7,000 | 64 for 6,900 | 3,698 from the other cities, 7,422 Water Elemental Cores |
| Ratchet | 54 | 4,845 | 43 for 3,820 | 5,238 from the other cities, 7,788 cores |
| Gadgetzan | 36 | 3,745 | 34 for 3,520 | 5,374 from the other cities, 7,830 cores |
| Everlook | 23 | 2,100 | 22 for 2,050 | 6,108 from the other cities, 8,004 cores |
| Powderfuse | 5 | 650 | 5 for 650 | 6,806 from the other cities, 8,172 cores |
| Cenarion Circle | 63 | 5,265 | 45 for 3,980 | 3,404 kills, 2,100 texts |
| Thorium Brotherhood | 16 | 2,050 | 16 for 2,050 | 7,990 Dark Iron Ore |
| Shen'dralar | 14 | 2,800 | 5 for 1,000 | 205 librams |
| Darkmoon Faire | 5 | 250 | 4 for 200 | 530 eyes, 2,190 widgets |
| Ravenholdt | 5 | 460 | 5 for 460 | 4,155 junkboxes |
| Gelkis | 21 | 22,125 | 16 for 15,875 | 88 kills on the way, 150 totems |
| Magram | 22 | 22,625 | 17 for 16,375 | 88 kills on the way, 150 totems |
| Hydraxian Waterlords | 0 | 0 | 0 | 1,800 kills, Honored |
| Wildhammer Clan | 0 | 0 | 0 | 4,200 kills |
| Bloodsail Buccaneers | 1 | 10 | 1 for 10 | 1,100 kills, Revered |
| Stormpike Guard | 17 | 1,945 | 17 for 1,945 | 1,203 marks |
| Frostwolf Clan | 14 | 1,446 | 14 for 1,446 | 1,218 marks |
| Silverwing, Warsong | 10 | 705 | 3 for 185 | 2,511 marks |
| Arathor, Defilers | 10 | 805 | 4 for 385 | 2,499 marks |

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
