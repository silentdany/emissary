# CurseForge

What to paste on the page of the project, and how a version goes out.

## The project

| Field | Value |
| --- | --- |
| Game | World of Warcraft, add-ons |
| Name | Emissary, Reputation Planner |
| Summary | Every quest, chain and donation left to reach Exalted in WoW: Forever, at your level and in your zone. |
| Main category | Quests & Leveling |
| Other category | Map & Minimap |
| License | GNU General Public License version 3 (GPLv3) |
| Logo | `docs/curseforge/logo.png`, 400 x 400, drawn by `tools/logo.py` |
| Source | https://github.com/silentdany/emissary |
| Issues | https://github.com/silentdany/emissary/issues |

The pictures of the gallery are those of the add-on page of the website (`public/addon` in `silentdany/emissary-site`), saved as PNG: CurseForge handles WebP badly. They hold the art of the game, so they are not kept here. `tools/preview.lua` draws them, and the description says so.

## A version

1. The same version in `Emissary/Emissary.toc`, `Emissary/Init.lua` and at the top of `CHANGELOG.md`, written for players.
2. A tag `v` and the version, on the default branch. `.github/workflows/release.yml` checks all of it, then publishes on CurseForge and on GitHub.

`.github/workflows/package.yml` builds the same zip at each change, without publishing.

The first one also needs the number of the project (`## X-Curse-Project-ID` in the TOC) and its key (the secret `CF_API_KEY` of the repository). Without them, nothing goes out. Until then the website gives the zip, to install by hand: after each version, `python3 scripts/make-zip.py ../emissary` there. Once the page is public, `CURSEFORGE` in `src/lib/site.ts` of the website takes its address.

## The description

CurseForge wants English first. The credit of ForeverDB.net, with its link, must stay.

---

**The game tells you how far. Emissary tells you how.**

Emissary turns a reputation bar into a list of things to do: which quest, where, who gives it, what to keep in your bags and what the mount costs at the end.

For **World of Warcraft: Forever** only (client 1.60.1).

## You type nothing

It reads your level, race and class, your zone, the quests you have finished, your reputation, your bags and your bank. Log in, type `/emi`: it already knows.

## One window, six pages

- **Reputations**: 47 of them. The capitals, the goblins, the battlegrounds and the fifteen that Forever adds, for more than 2,600 quests.
- **Quests**: to do, at your level, in this zone, done, or all. Each one with its giver, what to bring, where to hand it in and its whole chain.
- **Plan**: while you level, at 60 for the lowest price, or at 60 in a hurry. Zone by zone, the richest first.
- **Rewards**: what each standing opens, for your class or for everyone, with the price and the seller.
- **Donations**: what is left to give, what you hold, and what the rest costs at the prices you type.
- **Mount**: every price on the way to the saddle, what you have paid and what is left.

And while you play: the givers of your quests on the world map and on the minimap, and a little panel with your standing and the nearest quest.

## Good to know

- It shows, you play: it takes no quest and moves nothing in your bags.
- The points of a quest are marked "expected" until you hand it in. Emissary then keeps what the game really gave.
- Some plans stop before Exalted, because nobody has found what comes next, or because the game closes the reputation earlier. The window says it.
- A quest nobody knows is written down when you hand it in, on your computer only.
- English and French. No library, and it stays quiet in the chat.

## Commands

- `/emi` opens and closes the window
- `/emi mini` the little panel
- `/emi map` the marks on the world map
- `/emi minimap` the marks on the minimap
- `/emi button` the minimap button

## Without the game

The same planner, for free, on [the website of Emissary](https://emissary.accura.dev/en).

## Credits

Free, under the GPL-3.0 licence. Quests and rewards: **Data from [ForeverDB.net](https://foreverdb.net)**, built on CMaNGOS classic-db and QuestieDB. Points of the quests: [Forever Quest Log](https://foreverquestlog.com), built on NorgannonDB, QuestieDB, pfQuest and CMaNGOS.

The pictures are drawn by the code of the add-on, outside the game, with a character made up for them. World of Warcraft is a trademark of Blizzard Entertainment, Inc. Emissary is not affiliated with or endorsed by Blizzard Entertainment.

---

## En français

**Le jeu vous dit combien. Emissary vous dit comment.**

Emissary transforme une barre de réputation en liste de choses à faire : quelle quête, où, qui la donne, quoi garder dans vos sacs et combien coûte la monture à la fin. Il lit votre personnage tout seul : tapez `/emi`, c'est prêt.

- **47 réputations** et plus de 2 600 quêtes, avec les quinze réputations que Forever ajoute.
- **Un plan** pour monter en niveau, pour payer le moins au niveau 60, ou pour aller vite.
- **Les récompenses, les dons et la monture**, avec ce qu'il vous reste à payer.
- **Les donneurs de quêtes** sur la carte et la minicarte.

Pour World of Warcraft: Forever uniquement. Gratuit, en français et en anglais. Le même calcul existe [sur le site d'Emissary](https://emissary.accura.dev/fr).
