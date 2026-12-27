# Emissary

World of Warcraft: Forever add-on that plans a reputation, Darnassus first. The website is `silentdany/emissary-site`. The plan is Dany's Notion page "Emissary, Reputation Planner".

- **Forever only.** Interface 16001, client 1.60.1. No other client, no library, no image of ours but the logo (`Emissary/Art/Logo.tga`, drawn by `tools/logo.py`): the window wears the art of the game, never its red buttons.
- **The engine knows no faction.** Everything about one is in its file in `Emissary/Data/Factions` (`docs/DATA.md`). A new faction is a new file, its quest list written by `tools/foreverdb.lua`, its rewards by `tools/rewards.lua`, up to three lines in the TOC, a `FACTION_<KEY>` in the locales, and a theme if it needs one. What the capitals share is in `Data/Capitals.lua`.
- **No invented number.** Each one has its source in `docs/DATA.md`. Prices of cloth are typed by the player.
- **Do not get around a site that refuses automated readers** (Wowhead does). Check the licence before shipping someone's data. Quest lists come from ForeverDB.net, points from Forever Quest Log (`tools/questlog.py`): GPL-3.0, credits in `Emissary/NOTICE.txt`, never removed.
- One global, `Emissary`. Files in `Domain/` never touch the game: the character comes in `c` (`Core/Character.lua`).
- Every read of the game that may fail or be secret goes through `Core/Safe.lua`.
- Texts go through the locales, `enUS` and `frFR` together. Code, commits and docs in English.
- Nothing is printed in the chat, except the help when a command is unknown.
- **No test session for Dany.** Check outside the game, and let `tests/EmissaryProbe` record what only the live game can tell (`docs/PROBE.md`). A new doubt about the game is a new question there.
- Publishing: `docs/CURSEFORGE.md`. A tag `v*` goes live: never push one without Dany's yes.
- Before pushing: `luacheck .`, `busted`, `python3 tools/check_toc.py Emissary tests/EmissaryProbe`. After using a new function or image: `lua5.1 tools/client_api.lua <wow-ui-source> <catalogue>`. After a change of a page or a text: `tools/preview.lua`.
