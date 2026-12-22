# What MMO and RPG makers struggled with, before porting Vesteria

Written 15 December 2026, before the port (plan.md, step 22). Vesteria's own code and its developers' posts come first, since they met Roblox. Then the other games of the kind in [../large-games.md](../large-games.md). Each difficulty has its source, whether it holds on Roblox, and what Anvil could do. Vesteria's files are read at commit [`d99de18`](https://github.com/berezaa/vesteria/tree/d99de18cff82fc326fc6778571709a1ead3407d8), the last one; its lines are linked there.

## What was released, and what wasn't

- **Only code.** berezaa, 2 November 2020: the repository is a historical archive and not a template, and running a game from it would take a lot of work ([DevForum #40](https://devforum.roblox.com/t/vesteria-open-source/842436/40)). Replies in the same thread say the maps, models and assets were not released ([page 3](https://devforum.roblox.com/t/vesteria-open-source/842436?page=3), #50, #51, #55). The repository's `assets/` holds a logo.
- **The code can't start a world without them.** `monsterLookup` registers a monster only when `ReplicatedStorage.assets.monsters` holds its model ([init.lua#L14](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ReplicatedStorage/monsterLookup/init.lua#L14)), and the 54 files of `StarterGui` drive frames (`gameUI`, `main.Frame`, `customize`) that aren't in the repository.
- **What the port does about it:** builds its own world in Anvil (the first town, its monsters as plain models with the parts the code names, every screen written as Anvil screens), and holds each system's rules to the original Luau on the same inputs, as [ports/vesteria-damage](../../ports/vesteria-damage/README.md) already does.

## Vesteria's own difficulties

### 1. Remotes named by strings, and a wrong name bans the player

The game makes its remotes by name through its `network` module: 360 names made with `network:create`, 287 used by `fire…`, `invoke…` and `connect`. 25 names are used and never made, among them `playerRequest_readEvilJournal`, `getHotbarKeyCodes`, `abilityUseRequest`, `playerFailedQuest` and `getGuildDataByPlayer` (counted with `grep` over the repository). Every request a client sends goes through one RemoteFunction, `playerRequest`, with the name as its first value; the server looks the name up, and when it isn't there, outside Studio, bans the player for a day as a "Compromised client" ([manager_network.lua#L46-L56](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/contents/manager_network.lua#L46-L56)). So reading the evil journal, a lore book whose client asks `playerRequest_readEvilJournal` ([loreBooks.lua#L24](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ReplicatedStorage/loreBooks.lua#L24)), would ban an honest player in this version of the game.

- **On Roblox:** yes; remotes are Instances found by name.
- **Anvil:** already answers it. A `server remote fn` is a function the client calls by name, checked when compiled; a call to one that doesn't exist doesn't compile (pains 11 and 12). The port writes every one of the 360 as Anvil's remote functions and events, and the 25 dead calls become errors to fix, each named in the port's README.

### 2. Start order by a field that does nothing

`server.server.lua` requires every module into a table keyed by name, then sorts that table by each module's `priority` and calls each `init(modules)` ([server.server.lua#L47-L52](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/server.server.lua#L47-L52)). `table.sort` on a table keyed by strings does nothing, so the 8 modules that set `priority` start in the order `pairs` gives. The client's screens show what follows: "can't direct ref .open bc of init race condition" ([leaderboard.lua#L30](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/StarterGui/leaderboard.lua#L30)), "module requires module!!!!!!!" ([animationInterface.lua#L8](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/StarterPlayer/StarterPlayerScripts/contents/animationInterface.lua#L8)), and `itemData` requiring `levels` by path "to avoid a circular require problem" ([itemData/init.lua#L49](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ReplicatedStorage/itemData/init.lua#L49)).

- **On Roblox:** yes; `require` order is the game's start order (pains 24 and 25).
- **Anvil:** answers it. A game's files are one program, its start order is the compiler's, and a name used before the file that sets it has run is an error (`anvil convert` already reports 8 such lines in Vesteria). The port drops `init(modules)` and the `modules` table: each file `use`s what it needs.

### 3. Duplicated items, again and again

The community's timeline of updates lists items copied or leaked in July 2019 (Mirror World items reaching the main game, wiped), duplication fixes in May 2021, November 2022 and January 2025, a rollback after "a widespread duplication bug" in October 2023, and trading or the bank switched off in March 2020 and from October to November 2021 ([forum.playvesteria.com](https://forum.playvesteria.com/t/timeline-of-vesteria-updates/2236)). The code guards by hand: "lock the state of the player's Inventory to prevent duplications" ([manager_player.lua#L3644](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/contents/manager_player.lua#L3644)), "we make copies to prevent duplications" (#L3700). Its saves have no session lock: each save is a new version in a player's own data store, with an ordered data store of versions beside it ([datastoreInterface.lua#L129-L146](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/contents/datastoreInterface.lua#L129-L146)), so two servers holding one player both save.

- **On Roblox:** yes. A trade changes two saves that can't be written together, and a player can be loaded on a second server before the first has saved (Roblox staff's guide on player data, [DevForum](https://devforum.roblox.com/t/implementing-player-data-and-purchasing-systems/2839941)).
- **Anvil:** pains 21 and 65. While one server has a player's saved struct, no other loads it, and `Garden.trade(a, b, ...)` changes two saves so that both hold it or neither does. The port's inventory, bank and trading are written on them, and a test plays the timeline's cases: a trade cut off by a server stopping, and a player joining a second server mid-save.

### 4. A save's shape drifts, and old saves are fixed by flags

A real save kept in a comment ([datastoreInterface.lua#L302](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/contents/datastoreInterface.lua#L302)) shows what years of changes leave: inventory slots holding two items at one position ("game will violently remove contents that overlap", #L28), items carrying loot-table fields (`spawnChance`, `itemName`) that were saved by mistake, and a `flags` table of one-time fixes run on load: `revokeCheatWeapons`, `fixcolors2`, `moneyFlag2`, `removeSpiderQueenCrown`. The shape of a save is written only in a comment (#L24-L80). Three level curves sit side by side: `levels`, `levels_old` and `levels_older`.

- **On Roblox:** yes; a data store holds what it was given (pains 22 and 23).
- **Anvil:** a saved struct's type is the shape, checked when compiled; a value that no longer fits loads as its field's default, and `@was` keeps a renamed field's saves (pain 22). A one-time fix run on old saves, as Vesteria's flags are, has no form of its own yet. The port's save is one saved struct; its flags are ported as the original runs them, and the port's README counts them, so the port shows whether such a form is needed.

### 5. The client is trusted, for now

"todo: sanity check to make sure player is near shop!" ([manager_item.lua#L536](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/contents/manager_item.lua#L536)); "further validation, rn it just gives it to them" ([manager_player.lua#L3571](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/contents/manager_player.lua#L3571)); "if an exploiter messes with this, oh well. have fun with a memory leak." ([clientServerDamageSourceInterface.client.lua#L410](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/StarterPlayer/StarterPlayerScripts/contents/clientServerDamageSourceInterface.client.lua#L410)). Damage is judged by the server from what the client says it hit, with distance pads "for laggy players" ([manager_damage.lua#L705](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/contents/manager_damage.lua#L705)).

- **On Roblox:** yes; each client moves its own character (pain 46) and sends a remote anything (pain 11).
- **Anvil:** a remote's values are checked as they arrive; the range checks are the game's to write. The port keeps the original's checks and adds none, so it plays as the original; each todo above is listed in its README as an open hole, for the owner to see.

### 6. Leaks, and leak fixes years later

Connections dropped by hand: "onUnequipped this player's equipment to avoid memory leaks" ([manager_player.lua#L198](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/contents/manager_player.lua#L198)), "get rid of it to avoid memory leaks" (clientServerDamageSourceInterface.client.lua#L387). The game, still running, fixed memory leaks in November 2024 and January 2025, and "extreme server lag" in July 2025 (the timeline above).

- **On Roblox:** yes (pain 18).
- **Anvil:** what a player or a character owns ends with them (`Lifetime`, and the lives work on pain 45). The port writes each hand-made cleanup as the owner's lifetime, and counts what it removed.

### 7. Code shared by server and client is copied

"this line is duplicated in client monsterBook ui module" ([manager_bounty.lua#L29](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/contents/manager_bounty.lua#L29)) and its twin "this line is duplicated in manager_player" ([monsterBook.lua#L195](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/StarterGui/monsterBook.lua#L195)); "make important settings like below in a module to be easily sync'd between server and client scripts" ([manager_item.lua#L35](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/contents/manager_item.lua#L35)).

- **On Roblox:** yes (pain 15).
- **Anvil:** a function with no side runs on both. The port writes each copied rule once.

### 8. Screens reached by absolute paths, and a hack for Roblox's GUI replication

"todo: remove this disgusting absolute reference" ([questLog.lua#L14](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/StarterGui/questLog.lua#L14), and storage.lua#L9); "Annoying hack to get around Roblox's dumb gui replication changes" ([guiLoader.client.lua#L1](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/StarterPlayer/StarterPlayerScripts/contents/guiLoader.client.lua#L1)). 12,000 lines of `StarterGui` find frames by name chains, such as `script.Parent.customize.shirtColor` (9 times).

- **On Roblox:** yes (pains 19, 26 and 40).
- **Anvil:** screens are written in Anvil and kept in step with the game's state. The port writes every screen this way, which is also how it gets screens at all (the frames weren't released).

### 9. Moving the game to files was hard

berezaa, 29 October 2020: rbxlx-to-rojo still left a lot of manual work before anything ran, and other developers hit problems with it that the team never solved ([DevForum #19](https://devforum.roblox.com/t/vesteria-open-source/842436/19)). The README: "Multiple global refactors followed, hackily attempting to salvage the game's codebase."

- **On Roblox:** yes (pain 33).
- **Anvil:** Anvil writes its own place and syncs it to Studio. Moving a Luau game in is `anvil convert`, which this study ran on Vesteria: before it could, two crashes (one also met and fixed by Zombie Strike's thread) and three walks of every file, repeated per struct, field and expression, had to be fixed: it took over ten minutes and then crashed, and now finishes in 85 seconds.

### 10. Many places of one game

Vesteria is many places sharing one code base: teleports in 9 files, and 81 reads of teleport data. The timeline: "teleporting immediately after joining broke teleporting entirely", fixed April 2021.

- **On Roblox:** yes (pain 51).
- **Anvil:** no form yet for several places of one game. The port is where it comes in, when it ports `manager_teleport` and its party teleports.

## The other games of the kind

| Game | What was hard | Source | On Roblox | What Anvil could do |
|---|---|---|---|---|
| World of Warcraft | Thousands of players at one event (the gates of Ahn'Qiraj, 2006) crashed servers; the fix was copies of the world, which later grew into layering, "sharding with a lot of sticky tape" | GDC 2021 talk, as reported by [Massively OP](https://massivelyop.com/2021/08/27/gdc-2021-war-stories-from-wows-servers/) (not read whole: the page refused); [PC Gamer](https://www.pcgamer.com/the-server-tech-that-saved-wow-10-years-ago-is-causing-problems-for-classics-season-of-discovery-dev-reveals-a-layer-is-actually-just-sharding-with-a-lot-of-sticky-tape/) | Roblox caps a server's players and starts copies by itself; the game decides only where a party goes | Nothing in the language; the places form (pain 51) carries a party to one server |
| World of Warcraft | Achievements turned a game that read saves into one that wrote them, and saves moved to batches | the same talk, reported by [Edgegap](https://edgegap.com/blog/how-mmo-games-architecture-scales-with-a-smart-fleet-manager) | yes: data stores have budgets | Anvil's saved structs already save on a timer and at the end, not per change (pain 21) |
| RuneScape (Old School) | The engine runs out of ids for models and scenery, in 2018 and again in 2026 | Mod Nin, reported by [The Express Tribune](https://tribune.com.pk/story/2607005/old-school-runescape-developers-warn-game-is-running-out-of-space-after-25-years) and [PC Gamer](https://pcgamer.com/games/mmo/old-school-runescape-needs-to-do-a-bunch-of-work-to-stop-the-game-exploding-soon-as-a-problem-from-2018-rears-its-ugly-head/) | no such cap on Roblox; but Vesteria numbers its items by hand (ids up to 403, written in each item's file), and a save holds the number | An item is a case of an enum, saved by name, with no number to keep unique by hand (pain 4) |
| RuneScape | An emergency rollback, for too many runes given out | [PC Gamer](https://www.pcgamer.com/games/mmo/jagex-initiates-emergency-runescape-rollback-for-the-most-ironic-reason-possible-too-many-runes/) (headline only read) | yes: Vesteria rolled back after a dupe in 2023 | Nothing to add beyond pain 65 |
| Fallout 76 | Duplication found again after each fix; duped items then removed from inventories | [Kotaku](https://kotaku.com/fallout-76-players-are-punishing-people-they-suspect-of-1831775419), [PC Gamer](https://www.pcgamer.com/fallout-76-duped-items-are-being-removed-from-inventories) | yes, the same as Vesteria's | pain 65: a trade as one step |
| Kingdom Come: Deliverance | Changing one quest broke another; testing every quest would take about 600 hours (Daniel Vávra, Reboot Develop, April 2018) | [Wccftech](https://wccftech.com/kingdom-come-deliverance-bugs/) | yes: Vesteria's quests are tables of objectives and triggers by string (`"monster-killed"`) | Quests as enums with cases, checked; tests that play a quest off Roblox (pains 4, 28 and 60) |
| Kingdom Come: Deliverance | Saving only at a bed or with a potion was the most criticised choice at launch | [Game Informer](https://gameinformer.com/b/features/archive/2018/02/21/10-reasons-kingdom-come-deliverance-needs-a-save-anywhere-system.aspx) | a design choice, not the engine's | nothing |
| Star Wars: The Old Republic | Players blame lag in crowds of more than about 40 on its licensed engine | players on [forums.swtor.com](https://forums.swtor.com/topic/441029-why-hero-engine-bioware/page/4), not a developer: weak | Roblox is the engine; a full server's step and bytes per player are measured (limit 3) | measure the port with a full server |

## What joins the pain list

Every difficulty above is already one of plan.md's pains: 4, 11, 12, 15, 18, 19, 21, 22, 24, 25, 26, 33, 40, 46, 51 and 65. None is new. Vesteria adds weight to three, by what it cost a live game: 12 (a wrong name bans a player), 24 (a start order that does nothing) and 65 (dupes over six years).

The port's features come from the original, not from this list: it ports everything the code does, except Roblox's own chat scripts (`Chat/`, 8,561 lines, Roblox's Lua chat system as it was in 2020, now replaced by TextChatService) and the GameAnalytics SDK, which are others' libraries.

## Nothing for the platform watch

No difficulty above is one only Roblox can fix.
