# Emissary, Reputation Planner

An add-on for **World of Warcraft: Forever** (client 1.60.1). It tells you what is left between you and Exalted: which quests, in which order, how much cloth, and what the mount costs at the end.

The capitals of both sides are in: Darnassus, Stormwind, Ironforge and the Gnomeregan Exiles; Orgrimmar, Thunder Bluff, Undercity and the Darkspear Trolls. So are the five cities of the Steamwheedle Cartel, the Argent Dawn, Timbermaw Hold, the Cenarion Circle, the Thorium Brotherhood, the Shen'dralar, the Darkmoon Faire, Ravenholdt, both clans of centaurs, the Hydraxian Waterlords, the Bloodsail Buccaneers, the Wildhammer Clan, the Wintersaber Trainers and the six factions of the battlegrounds. So are the fifteen that Classic did not have, from the Kirin Tor and the Azeroth Commerce Authority to Barkskin Burrow and the Darkspear Raiders. The engine knows no faction by name: each one is a data file, with its own look.

> **In development.** 2,667 quests in all, with the donations and the mount of each capital, what the other factions take again and again, and what they pay for a hunt. 792 rewards in 36 factions. The points of a quest are marked "expected" until you hand it in: Emissary then keeps what the game really gave.

## What it does

- **Quests**: to do, at your level, in this zone, done, all. Each quest shows who gives it, who takes it, what to bring and its whole chain.
- **Reputations**: all those we can follow, where we stand with each, and one click to choose.
- **Plan**: three ways to the level you aim for. While leveling; at 60 for the lowest price (every quest left, then the quarter that the quests of the other capitals pass on, then cloth); at 60 in a hurry (cloth alone, for the capitals). For the Wintersaber Trainers: how many rounds of their three quests. For Timbermaw Hold: how many furbolgs up to Revered, then how many feathers.
- **Rewards**: what each standing opens, for you or for everybody: the item, the level, the price, who sells it and where. What nobody has confirmed in Forever says so.
- **Donations**: what is left to give, what you hold (bank included) and what the rest costs at the prices you type. No price is ever made up. For the Argent Dawn: how many scourgestones of each kind.
- **Mount**: every price, the 10% off from Honored, what you have already paid, what is left.
- **Map and minimap**: the givers of the quests you can take, and those waiting for a quest you have finished.
- **Notebook**: a quest our lists do not have is written down when you hand it in, with its points. If it pays one of your capitals, it joins the list at once.
- **Little panel**: your standing and the nearest quest, while you play.

Your level, race, class, zone, finished quests, reputation, riding skills, and the Diplomat and Bartering talents of the Legacy tree are read from the game.

## Commands

| Command | What it does |
| --- | --- |
| `/emissary` or `/emi` | opens the window, and closes it, as Escape does |
| `/emi mini` | shows or hides the little panel |
| `/emi map` | shows or hides the marks on the world map |
| `/emi minimap` | shows or hides the marks on the minimap |
| `/emi button` | shows or hides the minimap button |

The minimap button opens the window with a left click, the little panel with a right click.

## Install

Copy the folder `Emissary` into the `Interface/AddOns` folder of your Forever client, then restart the game.

On Windows, `tools/Emissary.cmd` does it with a double-click, test add-on included (`docs/PROBE.md`).

## Work on it

```
apt-get install lua5.1 lua-check lua-busted
luacheck .
busted
```

- `docs/DATA.md`: the fields of a faction file, and where each number comes from.
- `tools/foreverdb.lua`: writes the quest list of a faction, with the points `tools/questlog.py` read.
- `tools/rewards.lua`: writes the rewards of every faction.
- `tools/found.lua`: reads the notebook, to add new quests and factions.
- `tests/EmissaryProbe`: a silent test add-on, to play with. `tools/probe_report.lua` reads its answers.
- `tools/client_api.lua`: checks every game function and image we use against Blizzard's description of the client.
- `tools/logo.py`: draws the logo, the icon of the add-on.
- `tools/preview.lua`: draws every page as a web page, without the game.

## Licence and credits

GPL-3.0 (`LICENSE`). Quest lists and rewards: **Data from ForeverDB.net (https://foreverdb.net)**, built on CMaNGOS classic-db and QuestieDB. Points of the quests: **Forever Quest Log (https://foreverquestlog.com)**, built on NorgannonDB, QuestieDB, pfQuest and CMaNGOS. Details in `Emissary/NOTICE.txt`: keep it with the add-on.

English and French. No library. The logo is ours; everything else you see comes from the game client.

*World of Warcraft is a trademark of Blizzard Entertainment, Inc. Emissary is not affiliated with Blizzard Entertainment.*
