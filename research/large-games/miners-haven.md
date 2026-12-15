# Automation and building: what the makers struggled with

For Miner's Haven's port (plan.md, step 22), written 2026-12-15. Miner's Haven is a tycoon of placed machines by Andrew Bereza: mines drop ore, conveyors carry it, upgraders raise what it is worth, furnaces sell it. It was published on 12 June 2015 and played by over 16 million users; its place and scripts were released under Apache-2.0 in September 2019 ([repository](https://github.com/berezaa/minershaven), commit `d5c8b41ca8`). The rest of its kind in the owner's list is Factorio, Industrialist, Minecraft, Cities: Skylines, Lego Fortnite and Kerbal Space Program.

The richest source is the game itself: 710 scripts in its place, 54,685 lines, as its makers left them. Roblox's own forums come next, since they met the same engine; then Factorio's developers, who wrote the most about this kind of game. Each line says what was hard, where that is written, whether it holds on Roblox, and what Rivet could do.

## The answer

- **The game is its machines, and each machine is a script.** 478 of the 710 scripts sit inside the item models, one copy running for every machine placed, in 349 different shapes. A form that gives each kind of machine its behaviour once, and runs every placed one from one place, is the port's spine.
- **Ore is moved by Roblox's physics,** which slows down for everyone once there are a few hundred loose parts, so the game caps each player's ore and lets clients own it, which lets a client move it anywhere.
- **Saving a base was rewritten four times by hand,** and positions were rounded through strings to stay small.
- **Two difficulties are new to the pain list**: incremental numbers past what a float holds exactly, named by hand; and a placed world saved by hand, piece by piece. Both are below.
- **Two are already answered by Rivet**: products granted through an `if` chain of product ids (`@product`) and remotes dispatched by a string with trusted tables (`server remote fn`).
- **Factorio's hardest problem doesn't hold on Roblox:** its lockstep simulation must run the same on every machine, and Roblox's server sends the state instead.

## The difficulties

### 1. Ore moved by physics slows the whole server down

- **What:** every ore is an unanchored part pushed by conveyors. With a few hundred of them Roblox's physics falls behind and drops move in slow motion; a player reported physics running at 9 to 66 frames a second with crystal ores of 18 parts each ([DevForum, 19 March 2021](https://devforum.roblox.com/t/why-are-my-droppers-dispensing-in-slow-motion/1119031)). Replies on another thread tell tycoon makers to move drops by `CFrame` or tweens instead, along nodes on each conveyor ([DevForum, 13 February 2020](https://devforum.roblox.com/t/what-is-a-better-way-of-moving-drops-from-droppers-in-a-tycoon/457118)). Miner's Haven caps each player's ore (`DropCount` against a limit premium raises, `Settings.lua`), puts every ore in a collision group that doesn't collide with itself, and gives each ore's physics to its owner's client (`OreLibrary.lua`, `Ore:SetNetworkOwner(Player)`).
- **On Roblox:** holds. Physics is Roblox's, and every loose part costs it.
- **Rivet:** the port keeps the original's physics, so it plays the same, and measures a full server's step with every player at their ore limit (plan.md, limit 3). Ore moved by code instead, an `entity struct` stepped along each conveyor, is the speed search's first candidate for this game, timed against the physics.

### 2. A client that owns an ore can put it anywhere

- **What:** with `SetNetworkOwner(Player)`, the client decides where its ore is, so a changed client can carry ore straight into a furnace or through every upgrader. The game has no check for it (no line in its 710 scripts tests where an ore came from before paying for it).
- **On Roblox:** holds; it is pain 46, the server can't trust where a player, or anything a player owns, is.
- **Rivet:** nothing new. Ore moved by the server (difficulty 1) ends it; the port notes it.

### 3. A script inside every machine

- **What:** each item model carries its own scripts (`DropperScript`, `UpgraderShip`, `MoneyScript`, `ConveyorScript`, `Infuse` and more), cloned and turned on for every copy placed (`Main.server.lua`, `v.Disabled = false`). 478 scripts in 349 shapes: most differ in a few numbers, the rest in rules. A dropper is `while true do wait(2) ... end`, so a base of fifty droppers is fifty threads waking up.
- **On Roblox:** holds.
- **Rivet:** a `tag struct` per kind of machine, each placed model tagged, with `on X.added` and one `every` per kind. Each machine's numbers are fields, and each rule a function: the port shows whether that reads as well as 349 small scripts, and what is left when it doesn't.

### 4. What an ore is lives in child values found by name

- **What:** an ore's worth is a `NumberValue` named `Cash`; what happened to it is a child per effect, `Fire`, `Roaster` (an `IntValue` counting uses), found with `hit:FindFirstChild("Roaster")`. Every upgrader reads and writes them by string, and a misspelt name is an ore that silently skips a rule.
- **On Roblox:** holds; pains 1, 2 and 4.
- **Rivet:** an ore's fields in one struct, with an enum of its effects. Ores are made and thrown away by the thousand, so the port tries an `entity struct` first.

### 5. Saving a placed base by hand, four times

- **What:** the save of a base is a list of `{ItemId, Position}`, positions measured from the base's corner, each coordinate rounded to a half through text by `formatfloat` ("there's probably a better way to do this though", `DataLib.lua`), and the facing as three numbers rounded to -1, 0 or 1. Layouts are kept as JSON in `StringValue`s, capped at 202 items. The data stores were renamed as the shape changed (`Inventory20`, `BaseLayout4`, `MiscStore6`, `RebirthData`), and loading still reads each old one (`PlayerDataGuardian.server.lua`). The game prints each player's save size on load, to watch it. Makers of building games ask how big a base can get under one key and how to split it over several ([DevForum](https://devforum.roblox.com/t/help-understanding-the-limits-of-a-datastore-and-how-to-save-large-amounts-of-data/2392572)).
- **On Roblox:** holds; pains 22 (a save's shape changed by hand) and 23 (Vector3 and CFrame saved by hand), and one the pain list doesn't have: a world built by players, saved piece by piece, near a size limit.
- **Rivet:** a `saved struct` holds `CFrame`s and lists of structs, and `@was` keeps a renamed field. What's new for the pain list: **a placed world saved by hand**, its pieces, their spots on a grid and their size against the store's limit. A form for a grid spot (a `value struct` of whole numbers) and a check of how big a save can grow are what Rivet could add; the port shows which.

### 6. Items told apart by magic numbers

- **What:** an item's kind is `ItemType.Value`, a number, and code asks `(Real.ItemType.Value >= 1 and Real.ItemType.Value <= 4) or Real.ItemType.Value == 11` and `Real.Tier.Value == 78 and Real.ItemType.Value == 10`. Items are found by walking all 478 for a matching `ItemId` on every lookup (`getItem` in `Main.server.lua`).
- **On Roblox:** holds; pains 4 and 66.
- **Rivet:** enums for an item's kind and tier, `type ItemId: int`, and the items read once into a map.

### 7. Huge numbers named by hand

- **What:** money grows past a trillion trillion, so `MoneyLib.lua` names 62 suffixes by hand, from `k` to `SXGNTL` (10^186), and cuts the number's text to its first three or four characters. Money is a `NumberValue`, a float: past 2^53 it can't count a single coin, and "todo: infinite money?" sits beside where each ore's worth is made (`OreLibrary.lua`).
- **On Roblox:** holds. Luau has one number type, pain 7.
- **Rivet:** what's new for the pain list: **an incremental game's numbers pass where a float counts exactly, and their names are written by hand**. `rivet.text`'s `short` names numbers; the port shows whether it reaches as far as the game's money does, and whether money wants a type of its own (`type Cash: number`).

### 8. Products granted through an `if` chain

- **What:** `ProcessReceipt` is one `if receiptInfo.ProductId == 82337331 then ... elseif` chain over every product, with "TODO CHANGE PLEASE DEAR GOD CHANGE" over one branch (`VirtualStore.server.lua`).
- **On Roblox:** holds; pain 44.
- **Rivet:** answered: each product is a `@product` remote, granted once.

### 9. Remotes that take a string and trust a table

- **What:** `Layouts.OnServerInvoke(Player, Func, Arg, Arg2)` picks what to do by `Func == "Check"`, `"Load"` or `"Save"`; `"Load"` takes a client's list of items to buy, checks only `Item.Amount > 0`, and reads `Real.ItemType` of an item it may not have found. Players' state is shared through `_G["Inventory"][Player.Name]`, keyed by a name that can change.
- **On Roblox:** holds; pains 3, 24 and 57.
- **Rivet:** answered: a `server remote fn` per job, its values checked all the way in; `player struct` and `saved struct` keyed by the player.

### 10. Placement checked twice, in two copies of the rules

- **What:** the client's preview snaps to a 3-stud grid, turns and colours the box red where it can't go (`PlacementModule.lua`, 1,039 lines, and `Placement.lua`, 1,856); the server checks again with its own copy (`CanPlace` in `Main.server.lua`, with `FindPartOnRayWithIgnoreList` and `FindPartsInRegion3`).
- **On Roblox:** holds: the server must check, and the client must answer at once.
- **Rivet:** answered in part: a function with no side mark runs on the side that calls it, so the rule is written once and both call it.

### 11. Roblox moved on under the game

- **What:** the place uses what Roblox has deprecated since: `PhysicsService:CreateCollisionGroup`, `Region3` searches, `Ray.new`, `wait()`, `spawn`, `:connect`, the legacy chat's modules. The README says the place "will not be functional in Play Solo until it is published online".
- **On Roblox:** holds; pain 67.
- **Rivet:** the port writes today's calls, and `rivet test --roblox --next` runs its checks on the coming Roblox.

### 12. Belts: every item moved every tick (Factorio)

- **What:** Factorio advanced every item on every belt each tick. Version 0.15 merged runs of belts into one line and stored the gaps between items, so most ticks change two numbers per line; the developers report 50 to 100 times faster item movement, 5 to 10 times overall expected, and bases going from 25 to 35-40 updates a second ([Friday Facts #176, 2017](https://factorio.com/blog/post/fff-176)).
- **On Roblox:** holds for ore moved by code (difficulty 1), not for ore moved by physics.
- **Rivet:** the speed search's model for conveyors once ore moves by code: a conveyor run as one line, stepped as a whole.

### 13. Every machine must run the same on every computer (Factorio)

- **What:** Factorio's multiplayer runs deterministic lockstep: each player's computer simulates every tick, and one that differs desyncs and must download the map again. "Making a fully deterministic game is not easy"; they diagnose desyncs by comparing saved states from the server and the client ([Friday Facts #188, 2017](https://factorio.com/blog/post/fff-188)).
- **On Roblox:** doesn't hold. The server simulates and replicates; clients never need to agree tick by tick.
- **Rivet:** nothing.

### 14. More machines, more Instances, more risk (Industrialist)

- **What:** Industrialist, a Roblox automation game, dropped Roblox's rope objects for its wires as "a major performance gain" (v0.11.3), and its community wiki warns that raising the machine limit lags and that the larger model cap risks corruption. Read through search results on 2026-12-15; the wiki's pages refused this session's requests, so the wording is the search's.
- **On Roblox:** holds: every Instance costs memory, replication and rendering.
- **Rivet:** nothing yet beyond measuring the port's Instances per machine and the bytes each player gets (plan.md, limit 3).

## For the feature list

Miner's Haven is ported, so its feature list is the original's. What this study adds to the port: the server step and bytes per player measured with every player at their ore limit (1), each kind of machine one `tag struct` (3), an ore's state in one struct (4), saves of bases in a `saved struct` with grid spots (5), item kinds as enums (6), and money shown as the original shows it (7).
