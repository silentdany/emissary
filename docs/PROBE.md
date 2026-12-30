# The probe

Dany plays little and does not spend that time on tests. What only the live game can tell is recorded by itself, by a second add-on: `tests/EmissaryProbe`. Same idea as `SicariusProbe`. It is never published.

## For the player (Windows)

Double-click `tools/Emissary.cmd`. It installs the latest Emissary and its probe, and puts what they saved in one file on the desktop, `Emissary-rapport.txt`. It sends nothing. Then play. After leaving the game, double-click again and give the file.

It finds the game by itself; the first time, through the script of Sicarius if it has run on that computer. A folder of add-on that is a link or a git clone is left alone.

## For us

```
lua5.1 tools/split_report.lua Emissary-rapport.txt <folder>
lua5.1 tools/probe_report.lua <folder>/account1_EmissaryProbe.lua > docs/PROBE_RESULTS.md
lua5.1 tools/found.lua <folder>/account1_Emissary.lua
```

The report holds no name of a player. The other files name characters and realms by their path: never commit them.

## Behavior

- No window, no command, nothing in the chat, no sound.
- The tests that need a quiet moment run by themselves, one every 10 seconds at most, out of combat and out of instances. Once per client build and version of Emissary, some once per people and class.
- E12 draws the pages of our side and hides them before the next image. It waits while the window is open, and puts back the choices of the player.
- E01 listens to every Lua error, keeps those that go through the folder of Emissary, and hands them all on to the game.
- E08 and E12: the report reads the answers of the last version only.

## Questions

| ID | Question |
| --- | --- |
| E01 | Does Emissary raise an error, anywhere? |
| E02 | Is the file read back? |
| E03 | Are the character, the place, the Legacy tree and the professions read? |
| E04 | Which reputations does the game give before we meet the faction? |
| E05 | Points of a quest, part of the other capitals, delay: as we expect? Is the quest marked done at once? `IsRepeatableQuest` says no for all the gifts, so that mark is what could tell a quest to repeat. The totems of the centaurs too: 750 points a hand-in, 3,000 for "Buying Friendship", 3,750 lost with the other clan? And the hand-ins of Alterac Valley (`docs/DATA.md`): 10, 25 or 50 for Ironforge or Orgrimmar, and a quarter for the other capitals? Seen for three of the Alliance; the Horde and the supplies are still to see. |
| E06 | Who gives a quest: readable, and where our lists say? |
| E07 | Is a quest offered one we call open? Which quests do our lists not hold? The game marks a quest done a moment after it is handed in: what we just handed in counts as done. |
| E08 | Do our lists forbid a quest the character has done? The quests made for a range of levels, or that exclude one another, are read as they were then. When each side has its own quest of the same name, does the game mark both done (7064 with 7065, 93225 with 93224, 94895 with 94841)? |
| E09 | Does the game know the repeated quests? For the thirteen gifts of the capitals: yes. The table QuestV2 of the client holds every other quest of ours, but none of those. It did not know 6642 and 8319, left out since then: E07 tells if Lokhtos Darkbargainer or Bor Wildmane still offers one. |
| E10 | Price of the riding lessons (100g by analogy for seven of the eight peoples) |
| E11 | Price of the animals |
| E12 | Is every page drawn, in how long, and does every text fit? |
| E13 | What is a valor token of the Argent Dawn worth when used, and does Diplomat count on it? |
| E14 | What does a creature pay when it dies? What Classic says for those we hunt: 5 points for a furbolg, 5 for the Twilight's Hammer or an elemental of Silithus, 10 for a forest troll, 20 for a centaur, 25 for a bruiser? Less when they are far below our level? |
| E15 | Do the sellers of rewards sell what we list, at the standing and the price we say? What do they sell that we do not list? The standing is read in the tooltip of the seller's window: it settles those we took from Classic (Alterac Valley, the mantles of the Argent Dawn), and Lokhtos Darkbargainer. What is paid in tokens is compared too: totems of the centaurs, beads of Barkskin Burrow. |
| E16 | Does somebody keep back a quest we call open? ForeverDB infers a step before 87 of the new quests, which we do not ask for (`docs/DATA.md`, "What comes before a new quest"): this says which of them are needed. |
