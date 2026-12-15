# What belongs to one life or one round: every library in the collection for pain 45

Read on 2026-12-15, beside what Rivet has: `until body`, `Lifetime(within: body)`, `on Players.entered |player, stay|`, `on pad.entered |player, stay|` (whose `stay` ends when the character dies) and `Ready.reset()`. Pain 45: "What belongs to one life or one round is reset by hand when it ends" ([plan.md](../plan.md), rank 30 in [pains/ranking.md](pains/ranking.md)). The census sorted one project under it, @rbxts/player-hooks; every project the census sorted under pains 17 to 19 that ties work to an Instance or a character was read again for it.

The answer first:

- **Most libraries end a life's work when the character goes, not when it dies.** The five bags tied to an Instance (Janitor, Trove, better-maid, trash, Seam's Bucket), zycore's watcher and both observer libraries kept a dead character's work running until it respawned: 182 runs of a regen, a touch and a timer in the 3 seconds a character lies dead on the test place (Roblox's default is 5). Rivet's own games do the same: timber's carried log stays on a dead woodcutter until the body is destroyed (`Lifetime(within: body)`), and clocktower's wound timer runs on in a dead climber (`after(WOUND) until body`).
- **Three end it at death, removal and leaving with nothing by hand:** Nevermore's `observeLastAliveHumanoidBrio`, its `HumanoidTracker`, and players-tracker. By hand it takes two ends, `Died` and `CharacterRemoving`. WCS's docs show one, `Died`, which never ends a life that is loaded again or leaves: 200 frame handlers after 200 lives.
- **RbxObservers' character observer leaks when the character is destroyed before its handler runs.** Its handler checks that its own connection is still connected, and `Destroy` has disconnected it: on a real server, 601 runs after the lives ended and 200 frame handlers after 200 lives. Destroyed a frame later, it ends. Since 2026-11-11 Roblox destroys a removed character "right after CharacterRemoving handlers run"; whether that is before RbxObservers' handler was not measured, since a Luau execution task has no players.
- **The one project the census sorted here never runs its callback.** player-hooks' `CharacterAdded(callback)` defers the callback and cancels the deferral in the same line, and its npm main module doesn't load.
- **Cost is not the question.** On a real server a life (a character cloned, its work set up, ended by the next spawn) costs 102 to 125 µs with no work. By hand adds 27 to 32 µs, a library 30 to 57, players-tracker 90, and Nevermore's brio chain, the dearest, 133. Lives come seconds apart.
- **The collection:** 241 character starts heard in 73 projects, 73 deaths in 27, 42 removals in 22; 657 per-player entries cleared by hand in 147 projects. Rounds are only in games (4 of 25), and no library runs one. 26 of the 51 sampled bug fixes are a life's or a round's work left behind; 18 of them are one game's, Traitor's.
- **Rivet takes three asks:** `on Players.spawned |player, character, life|`, whose `life` ends at death, removal or leaving; `@life` fields of a `player struct`, back to their defaults when each life ends; and an Instance made `until life`, destroyed when it ends.

How it was measured. The counts come from [scripts/lives.py](scripts/lives.py), run over the collection's clones (output in `research/out/lives.tsv`); it reads code that is not a test, a fixture, a type file or a package folder, with comments taken out. The bug fixes are the 51 that [pains/fixes.py](pains/fixes.py) sampled for pain 45 ([pains/out/fix-samples.json](pains/out/fix-samples.json)), each read. The libraries ran in [bench/lives.luau](bench/lives.luau), built by [bench/lives.sh](bench/lives.sh) ([bench/lives.out](bench/lives.out)), on a stand-in of Roblox's players and their characters ([bench/stand-in-lives.luau](bench/stand-in-lives.luau)): off Roblox with Luau 0.750, where a character can die, and on a real server, a Luau execution task for each version, where the characters are real Models and no Humanoid dies. Rivet's version is [bench/lives.rivet](bench/lives.rivet), built at -O1 as a game is.

## What the collection does

| What | Lines | Projects | In the 25 games | Most |
|---|---|---|---|---|
| A character's start heard (`CharacterAdded`, `CharacterAppearanceLoaded`) | 241 | 73 | 129 in 18 | Zombie Strike 25, Treasure Island 21, Traitor 13, Vesteria 13 |
| A death heard (`Died`) | 73 | 27 | 45 in 11 | Zombie Strike 23, Super Nostalgia Zone 6, Nevermore 5 |
| A removal heard (`CharacterRemoving`) | 42 | 22 | 16 in 5 | Traitor 8, luauberries 7, Treasure Island 3 |
| Respawns (`LoadCharacter`, `RespawnTime`, `CharacterAutoLoads`) | 46 | 20 | 31 in 11 | Zombie Strike 7, Treasure Island 5 |
| A player's entry cleared by hand (`coins[player] = nil`) | 657 | 147 | 192 in 19 | brickblast 39, Vesteria 36, Loren 30, Nevermore 20 |
| A player's entry set back by hand (`= 0`, `false`, `{}`) | 92 | 39 | 22 in 9 | SimplerZone 7, Vesteria 6, cyclone 6 |
| A bag tied to an Instance, or a character observed by a library | 162 | 20 | 7 in 2 | Nevermore 87, zycore 25 (npm) and 8, RbxObservers 9 |
| Round code (`startRound`, `EndRound`, intermission) | 47 | 6 | 43 in 4 | price-point 17, Traitor 14, bonk-blocks 11 |
| Functions named for a reset | 579 | 163 | 69 in 14 | tree-sitter-luau 43, Loren 31, Nevermore 25, Traitor 22 |

A game hears a start far more often than an end: 129 starts against 45 deaths and 16 removals. What the start set up ends when its parts are destroyed, or never.

The 26 fixes that are a life's or a round's work left behind, of the 51 sampled:

- **After a death (12).** Zombie Strike's bomber blew up after it died; the fix adds `if not self.alive then return end` ([adb227a](https://github.com/Kampfkarren/zombie-strike/commit/adb227a92bcfeef4c9348a2ed0e09b3c02dd574d)). Traitor: a sound playing on ([4278ce5](https://github.com/Skekdog/Traitor/commit/4278ce581b6aee259094c9551383a153aab59916)), the mouse left locked ([70bbd5b](https://github.com/Skekdog/Traitor/commit/70bbd5b5b4a90ff47f3fa3c819cb4b3c90d664b4)), the ammo bar left showing ([59d3ffc](https://github.com/Skekdog/Traitor/commit/59d3ffc455d597fcd00f02712a5ea0a53615ba20)), a disguise left on ([506f0d2](https://github.com/Skekdog/Traitor/commit/506f0d27502770e2dcd258df612747bd8df07613)), the inventory kept ([e67f77a](https://github.com/Skekdog/Traitor/commit/e67f77aea801d40fcf2bcc80c142cd4f48ba45e4)), equipping after death ([ac27b66](https://github.com/Skekdog/Traitor/commit/ac27b668062b76eb78eb2d5b81941ace1a9f32cf)). Nexus VR's camera stuck on death ([697e79d](https://github.com/TheNexusAvenger/Nexus-VR-Character-Model/commit/697e79d5db33d4f761b34849a48f0f9ea4bd0425)); DialogueMaker's dialogue going on after the player died, fixed with a check of `PlayerTalkingWithNPC` before each step ([3c19e1d](https://github.com/DialogueMaker/plugin/commit/3c19e1d5c490c694a280f4168471a9d18901e83a)); Chrono's characters that never died while anchored ([5929bca](https://github.com/Parihsz/Chrono/commit/5929bcabbe3e4c2aac16bbaaabecb2681365cd1b)); Zombie Strike's vignette not shown again after a respawn ([239a2ed](https://github.com/Kampfkarren/zombie-strike/commit/239a2ed0353179f345a3cc6dc211d4f917f3ab9d)); Traitor's action nodes gone on respawn ([d27f65a](https://github.com/Skekdog/Traitor/commit/d27f65ab0ea4effff61a6135f7917d3244a7a6d8)).
- **After a removal (5).** Traitor's footsteps going on once the character was removed ([576bfb6](https://github.com/Skekdog/Traitor/commit/576bfb65ddaa020f76b191ae64ac02c72662d46e)), and not removed for characters already there ([3bcb8f1](https://github.com/Skekdog/Traitor/commit/3bcb8f178a952f0b8cdc83c4eed5b64358a7ecc4)); QuickZone moving from `AncestryChanged` to `Destroying` and `CharacterRemoving` ([05d0350](https://github.com/LDGerrits/QuickZone/commit/05d0350b4e42845e5101fde22a29be6df8c93ade)); PlayerAnimator's animator not destroyed on the server ([522ceb9](https://github.com/NotBlackrus/PlayerAnimator/commit/522ceb9413fd0b40f7f3283f9a9da7e52aea2019)); Chrono's "fix some memory leaks", a `CharacterAdded` connection kept and ended when the player leaves ([e38b8ad](https://github.com/Parihsz/Chrono/commit/e38b8ad3e29c98781ebc84c18e393e484240dd2c)).
- **After a round (9), all Traitor's.** Red-handed marks staying on ([4526f2b](https://github.com/Skekdog/Traitor/commit/4526f2bb77898f0ed19ffad0f2362d7472f24ac8), [7ee6de7](https://github.com/Skekdog/Traitor/commit/7ee6de7ad661bc998ac11e2b066b556a95f0e8af), [640bda6](https://github.com/Skekdog/Traitor/commit/640bda6fa5b208111c8358269cd92fa9f5cdf492)), highlights ([51cd636](https://github.com/Skekdog/Traitor/commit/51cd636c1dae179f95682fec017d7d9355da4718)), role colours ([df2cf2d](https://github.com/Skekdog/Traitor/commit/df2cf2dec2e0fa78c80f69ef73a409802bec10e3)), spectating ([adf8556](https://github.com/Skekdog/Traitor/commit/adf8556df97dda56491cc54f5978688d0f6cc0a9)), the camera next round ([3b3e7c5](https://github.com/Skekdog/Traitor/commit/3b3e7c5c2fe7e20d201b21205d4530ae6ea2606f)), grenades stuck in hand before a round ([6ae624d](https://github.com/Skekdog/Traitor/commit/6ae624d3774e9996625906e3f5de1d78e3cace22)), and a round ending more than once ([1586b42](https://github.com/Skekdog/Traitor/commit/1586b4256db6fb6912007779ce98dd0daa7c829b)).

The other 25 are a reset button, typing fixes, joins in the middle of a round, and lint.

Traitor ends a round on each client in one function that lists what to clear ([ResetRound.luau](https://github.com/Skekdog/Traitor/blob/af1798d8adf577623cd0dd06b52e8d8dd035a6c0/Source/Shared/LocalState/ResetRound.luau)):

```lua
local function ResetRound(): ()
	for _, v in Players:GetPlayers() do
		v:SetAttribute("Mark", "")
	end

	workspace.Projectiles:ClearAllChildren()
	workspace.RadarPoints:ClearAllChildren()

	HighlightForRoles.Reset()
end
```

Each round fix above adds a line to a list like it. Its disguise fix ends the disguise when the character is destroyed ([Disguiser.luau](https://github.com/Skekdog/Traitor/blob/506f0d27502770e2dcd258df612747bd8df07613/Source/Shared/GameDefinition/Items/Disguiser.luau)):

```lua
participantData.CharacterDestroyingConnection = char.Destroying:Once(function()
	if participant.Player:GetAttribute("IsDisguised") then
		participant.Player:SetAttribute("IsDisguised", false)
	end

	participantData.HumanoidDescription = nil
	participantData.CharacterDestroyingConnection = nil
end)
```

## What Roblox does when a life ends

From the Creator Docs at `922ac3d` (2026-12-15), the post of 2026-11-04, and two probes on the test place:

- `CharacterAdded` fires "soon after setting `Character` to a non-`nil` value or calling `LoadCharacterAsync()`, which is before the character is parented to the `Workspace`" ([Player.yaml#L3214-L3221](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/Player.yaml#L3214-L3221)). `CharacterRemoving` fires "right before a player's `Character` is removed, such as when the player is respawning" ([#L3290-L3298](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/Player.yaml#L3290-L3298)).
- `Died` fires "when the `Humanoid` dies, usually when `Humanoid.Health` reaches 0", and "only fires if the `Humanoid` is a descendant of the `Workspace`" ([Humanoid.yaml#L2821-L2832](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/Humanoid.yaml#L2821-L2832)). A dead character stays in the world until it respawns, `RespawnTime` later, "5.0 seconds" by default ([Players.yaml#L296-L302](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/Players.yaml#L296-L302)); the test place sets 3.
- With `PlayerCharacterDestroyBehavior`, "the engine automatically calls `Destroy()` on a player's old character when it is replaced (for example, on respawn) and on the `Player` object itself when the player leaves" ([Workspace.yaml#L779-L787](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/Workspace.yaml#L779-L787)). It is the default since 2026-11-11: characters are destroyed "right after CharacterRemoving handlers run", players 5 seconds after `PlayerRemoving` ([platform/log.md](../platform/log.md), the post [4975616](https://devforum.roblox.com/t/4975616)).
- The order, as the engine emulator in the collection measured it on Roblox 0.747: a spawn fires `CharacterRemoving`, takes the old character out, fires `CharacterAdded`, sets `Character`, then puts the new one in the Workspace; a leave fires `CharacterRemoving`, takes the character out, sets `Character` to nil, then fires `PlayerRemoving` ([docs/engine.md#L920-L928](https://github.com/Anime-Vanguards/roblox-engine-emulator/blob/54002160f04903220ef2d2583d7fafb94265b2df/docs/engine.md#L920-L928)). It measured the old character destroyed a second on.
- **No Humanoid dies in a Luau execution task.** Health set to 0, `TakeDamage(1000)` and a head taken off, with the root anchored or loose on a floor: `Died` never fired in 60 frames ([bench/lives.out](bench/lives.out), probe; 2026-12-15). So deaths are checked off Roblox only, and removals on both.
- **A handler that runs after its Instance is destroyed sees its own connection disconnected.** On the test place, a Model taken out and destroyed in the same moment still ran its `AncestryChanged` handler, with the parent `nil`, and `Connected` was `false` inside it; destroyed a frame later, `true` (probe, 2026-12-15). Deferred signals, the test place's `SignalBehavior`, run the handler after the destroy.

## The libraries

Each gives a game a way to hear a life start and a way to end what it set up. Where the end comes is the difference:

| Library | A game gets | Ends at a death | At a removal | At a leave | The game writes |
|---|---|---|---|---|---|
| By hand, as WCS's docs show it | `CharacterAdded`, then `Died:Once(...)` | yes | no | no | each end, in the `Died` handler |
| By hand, as Traitor's disguise fix | `char.Destroying:Once(...)` | no | when destroyed | when destroyed | each end |
| By hand, both | `Died` and `CharacterRemoving`, each `Once` | yes | yes | yes | each end, and both connections |
| Janitor (howmanysmall `47acf39`), better-maid 1.1.0 (a copy of it) | `janitor:LinkToInstance(character)` | no | when destroyed | when destroyed | `Add` for each thing |
| Trove (Sleitnick, RbxUtil `5437776`), Seam's Bucket (`bc45faa`) | `trove:AttachToInstance(character)` | no | when destroyed | when destroyed | `Add` for each thing; both refuse an Instance outside the game |
| trash 1.0.10 (destroyable 1.0.11 holds one) | `trash:linkToInstance(character)` | no | when destroyed | when destroyed | `add` for each thing |
| zycore's `CharacterWatcher` (zyrakia, npm 2.8.1) | `onAdded` and `onRemoving` events | no | yes | yes | an end for each character, kept in a table |
| RbxObservers' `observeCharacter` (Sleitnick `adabe4a`) | a callback per character that returns its end | no | when it leaves the game, if still connected | yes, with the player | the end, returned |
| roblox-observers' `observeCharacters` (CriShoux, npm 1.0.13) | the same | no | yes, `CharacterRemoving` | yes | the end, returned |
| Nevermore's `RxCharacterUtils.observeLastAliveHumanoidBrio` (`3e65218`) | a brio per living humanoid, its maid | yes | yes | yes, `Character` set to nil | each thing given to the maid, and a maid per player |
| Nevermore's `HumanoidTracker` | `AliveHumanoid`, a value, and `HumanoidDied` | yes | yes | yes | the same, through `AliveHumanoid:ObserveBrio` |
| players-tracker (Velover `c94679d`, npm 1.1.6) | `OnSpawned` and `OnDied` events, a tracker per player | yes, `Health` at 0 | yes | yes | each end, in `OnDied` |
| player-hooks (npm 1.0.1-beta.0, RobloxianDemo's Player 0.1.7) | `CharacterAdded(callback)` | — | — | — | the callback never runs |
| KashTheKing's Init (`32376378`) | a module's `OnCharacterAdded`, `OnCharacterRemoving`, `OnDied`, on the client only | the module's own | the module's own | — | each end; read, not run (a loader for the client) |
| character-promise, promise-character | a Promise of a loaded character ([cleanup-and-waits.md](cleanup-and-waits.md)) | — | — | — | a wait, no end |

What each says, at its source:

- WCS: "To avoid **memory leaks** always destroy the wrap when the humanoid dies", then `humanoid.Died.Once(() => WCS_Character.Destroy())` ([character.md#L12-L28](https://github.com/wad4444/WCS/blob/091a53e2e82be74fa8792f1023dab73d650ff597/docs/docs/tutorial/basics/character.md#L12-L28)). A character loaded again while alive, or whose player leaves, is never destroyed by that line.
- Janitor ties its end to `Destroying` ([init.luau#L918](https://github.com/howmanysmall/Janitor/blob/47acf39d7b265fad409e438e976affa9468ff0a2/src/init.luau#L918)); Trove refuses an Instance that is not in the game, then does the same ([init.luau#L760-L770](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/trove/init.luau#L760-L770)); so does Seam's Bucket ([Bucket.luau#L110-L124](https://github.com/MiaGobble/Seam/blob/bc45faa36e2f059ca6fe25f7f7896c16a163abf6/src/Modules/Bucket.luau#L110-L124)). A dead character is not destroyed, so none of them ends at a death.
- RbxObservers runs the callback in `task.defer`, and ends a character when `AncestryChanged` gives a `nil` parent: `if newParent == nil and ancestryChangedConn.Connected then` ([observeCharacter.luau#L46-L74](https://github.com/Sleitnick/RbxObservers/blob/adabe4a68a69f01279b97833ef45254c602d56b0/lib/observeCharacter.luau#L46-L74)). When the character is destroyed before that handler runs, the second half is false and the end never runs.
- Nevermore ends a living humanoid's brio on `Died`, "the brio is killed and the subscription completes" ([RxCharacterUtils.lua#L157-L183](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/characterutils/src/Shared/RxCharacterUtils.lua#L157-L183)), and switches to the next one when `Character` changes ([#L210-L216](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/characterutils/src/Shared/RxCharacterUtils.lua#L210-L216)); its example's maid "cleans up on humanoid death, or when given player leaves the game". `HumanoidTracker` sets `AliveHumanoid` to `nil` on `Died` ([HumanoidTracker.lua#L162-L191](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/humanoidtracker/src/Shared/HumanoidTracker.lua#L162-L191)).
- players-tracker waits a thirtieth of a second after each spawn before `OnSpawned` ("waits with 30 fps delay to load everything"), and counts a death when `HealthChanged` reaches 0 ([PlayerTracker.ts#L229-L252](https://github.com/Velover/player-tracker/blob/c94679d0fd09e1fd6a7716eb2fb130099c40ffe1/src/PlayerTracker.ts#L229-L252)).
- player-hooks' `CharacterAdded` is `Cleanser.New():Grant(task.defer(function() Callback(self:RetrieveCharacter()) end)):Destroy()` (RobloxianDemo's `player/init.lua`, lines 264 to 270 in the npm package): `Destroy` cancels the deferred thread before it runs. `RetrieveCharacter` returns the character it read when the wrapper was made, before the player's own. The npm package's main module requires `script.Packages`, which it doesn't ship beside it.
- QuickZone, a zone library, changed how it ends a character on 2026-03-04, from `AncestryChanged` to `Destroying` and `CharacterRemoving` ([05d0350](https://github.com/LDGerrits/QuickZone/commit/05d0350b4e42845e5101fde22a29be6df8c93ade)).

Copies counted with their library: Weave and uQueueService carry Trove and Janitor, Knit for roblox-ts carries Janitor; central calls RbxObservers' `observeCharacter`.

## What each does

One player lives three lives: the first dies (off Roblox) and respawns 3 seconds later; the second is loaded again while alive; the third leaves. Each life runs a regen every frame, a handler for a touch on its root, and a 1-second timer. A run after its life ended is counted against where the life was then.

Off Roblox, where characters die:

| Version | Lives that ran | Runs while dead | After a reload | After leaving | Frame handlers left after 200 lives |
|---|---|---|---|---|---|
| By hand: `Died` | 3 of 3 | 0 | 240 | 120 | 200 |
| By hand: `Destroying` | 3 | 182 | 0 | 0 | 1 |
| By hand: `Died` and `CharacterRemoving` | 3 | 0 | 0 | 0 | 1 |
| Janitor, Trove, better-maid, trash, Seam's Bucket | 3 | 182 | 0 | 0 | 1 |
| zycore's `CharacterWatcher` | 3 | 182 | 0 | 0 | 1 |
| RbxObservers' `observeCharacter` | 3 | 182 | 0 | 0 | 1 |
| roblox-observers' `observeCharacters` | 3 | 182 | 0 | 0 | 1 |
| Nevermore: `observeLastAliveHumanoidBrio`, `HumanoidTracker` | 3 | 0 | 0 | 0 | 1 |
| players-tracker | 3 | 0 | 0 | 0 | 1 |
| player-hooks | 0 | — | — | — | 0 |
| Rivet: `Lifetime(within: body)` ended on `Died` | 3 | 0 | 0 | 0 | 1 |

182 runs while dead is 180 frames of regen in 3 seconds, the touch, and the timer. The one handler left after 200 lives is the life still alive.

Off Roblox the stand-in's signals run their handlers at once, before a destroy, so RbxObservers ends there.

On a real server, where no Humanoid dies, the first life is loaded again too: two reloads and a leave. First with a removed character destroyed in the moment it is removed, then a frame on:

| Version | Lives that ran | After a reload | After leaving | Frame handlers left | Destroyed a frame on |
|---|---|---|---|---|---|
| By hand: `Died` | 3 of 3 | 601 | 120 | 3 | the same |
| RbxObservers' `observeCharacter` | 3 | 601 | 0 | 2 | 0, 0 and 0 |
| player-hooks | 0 | — | — | 0 | the same |
| The other thirteen | 3 | 0 | 0 | 0 | the same |

601 is 361 runs of the first life, loaded again half a second in, and 240 of the second. After 200 lives, by hand `Died` and RbxObservers had left 200 frame handlers each, every other version 1.

## What each costs

A life: a character cloned and put in the Workspace, the library's start for it, its work set up, then the next spawn removing and destroying it. 200 lives of one player, the middle of 5 rounds, in microseconds a life. On Roblox each version ran in a task of its own beside the same lives with no work ("nothing"), and the column "more" is the difference on that server.

| Version | A life | "Nothing" beside it | More |
|---|---|---|---|
| By hand: `Died` | 154.6 | 122.2 | 32.4 |
| By hand: `Destroying` | 142.2 | 115.6 | 26.6 |
| By hand: `Died` and `CharacterRemoving` | 134.2 | 102.2 | 32.1 |
| Janitor: `LinkToInstance` | 146.0 | 108.8 | 37.2 |
| Trove: `AttachToInstance` | 152.1 | 111.2 | 41.0 |
| better-maid: `LinkToInstance` | 148.5 | 108.5 | 40.0 |
| trash: `linkToInstance` | 148.0 | 105.6 | 42.4 |
| Seam's Bucket: `AttachToInstance` | 168.6 | 124.9 | 43.7 |
| zycore: `CharacterWatcher` | 158.8 | 103.3 | 55.5 |
| RbxObservers: `observeCharacter` | 165.7 | 120.7 | 44.9 |
| roblox-observers: `observeCharacters` | 152.6 | 122.1 | 30.4 |
| Nevermore: `observeLastAliveHumanoidBrio` | 240.4 | 107.1 | 133.3 |
| Nevermore: `HumanoidTracker` | 168.5 | 111.6 | 56.9 |
| players-tracker: `OnSpawned` and `OnDied` | 201.9 | 112.5 | 89.5 |
| player-hooks (its callback never runs) | 121.7 | 121.7 | 0.0 |
| Rivet: `Lifetime(within: body)` ended on `Died` | 165.1 | 119.8 | 45.2 |

"Nothing" moved from 102 to 125 µs between tasks, so differences under about 10 µs say nothing. Off Roblox, interpreted, Nevermore's brio is the dearest too: 139 µs a life against 16 with no work ([bench/lives.out](bench/lives.out)).

What a life costs is spent once each spawn, seconds apart. A game with 50 players who respawn every 10 seconds has 5 lives a second: Nevermore's brio adds 0.67 ms a second, about 11 µs a frame; every other version under 0.45 ms a second.

## Rounds

No library in the collection runs a round. Four games do, each its own way: price-point's `StartRound` and `EndRound`, Traitor's round state with `OnReset` on each client, bonk-blocks' intermission loop, Imperium's one reset. What belongs to a round ends where the game lists it: Traitor's `ResetRound` above, and 9 of its 18 fixes here.

Rivet's own games end a round's handlers with a `Lifetime` (Cinder's `pausing`, a new one each stage) and reset each player's state with `Ready.reset()` (Keep's `Score.reset()`). What they set back by hand is the round's own state: Cinder clears its holder by hand in two places, the same three lines each time ([examples/cinder/round.rivet](../examples/cinder/round.rivet), lines 168 to 170 and 201 to 206):

```rivet
round.holder = nil
round.flaring = false
holder = nil
```

That is the game's to group, and needs no new form: a round's state in one struct, replaced whole at a round's start, as `round = Round()` already does for the synced half.

## What Rivet takes

**1. A character's life, from Rivet.** `on Players.spawned` runs for each character as it spawns, and for those already there when the `on` starts, as `Players.entered` does. `life` is a `Lifetime` that ends when the Humanoid dies, when the character is removed (a respawn, a `LoadCharacter`), or when the player leaves, whichever comes first, and before the character is destroyed. It is Nevermore's living-humanoid brio, the one design that ended every life in the bench with nothing by hand, in Rivet's `until`. Rivet already ends `on pad.entered`'s `stay` when a character dies or goes; this gives the same end without a part. On the server first; a client's own character waits for a game that needs it.

Before, as timber and clocktower write it, which runs on in a dead body until it respawns:

```rivet
on player.CharacterAdded until player |body| {
    let character = body as? Character ?? return
    let carrying = Lifetime(within: body)

    on RunService.Heartbeat until carrying {
        regen(character)
    }
}
```

Before, ending at a death too, as the bench's Rivet version does:

```rivet
on player.CharacterAdded until player |body| {
    let character = body as? Character ?? return
    let life = Lifetime(within: body)

    on character.Humanoid.Died until life {
        life.end()
    }

    on RunService.Heartbeat until life {
        regen(character)
    }
}
```

After:

```rivet
on Players.spawned |player, character, life| {
    on RunService.Heartbeat until life {
        regen(character)
    }
}
```

`Lifetime(within: body)` still works where something should last as long as the body, a corpse's glow; `until body` too. Rivet's warning for a handler `until body` inside `CharacterAdded` can name `Players.spawned`, as `player_from_parent` names `on part.entered`.

**2. What a player holds for one life.** A `player struct` field marked `@life` goes back to its default when each life ends. It is the disguise, the ammo bar, the inventory and the combo of the fixes above, and Traitor's `CharacterDestroyingConnection` with its two lines.

Before:

```rivet
player struct Guise {
    disguised: bool = false
    combo: int = 0
}

on Players.spawned |player, character, life| {
    on life.ended {
        let guise = Guise.of(player) ?? return
        guise.disguised = false
        guise.combo = 0
    }
}
```

After:

```rivet
player struct Guise {
    @life disguised: bool = false
    @life combo: int = 0
}
```

**3. An Instance made for a life or a round.** `until life` after an Instance made destroys it when `life` ends, as `until` after a call ends what the call started. It is Traitor's highlights, red-handed marks and projectiles at a round's end, and the bags' `Add(instance)`.

Before:

```rivet
let glow = Highlight(Parent: body, FillColor: RED)

on round.ended {
    glow.Destroy()
}
```

After:

```rivet
let glow = Highlight(Parent: body, FillColor: RED) until round
```

## What waits, and what stays out

- **A client's own character.** On a client, the character's parts stream in after `CharacterAdded`; `Players.spawned` there needs `await` of its parts, which `await body as? Character` does today. It waits for a game that runs per-life work on a client.
- **Rounds as a form.** No library has one, and the four games' rounds differ in their stages; `Lifetime`, `Ready.reset()` and the `round` starter (`rivet new <folder> round`) stay how a round is written.
- **Observers of other things.** RbxObservers and roblox-observers also observe tags, attributes and properties; Rivet's tag structs (`on Spinner.added`) and `until` cover those ([cleanup-and-waits.md](cleanup-and-waits.md)).

## Reliability

Read from each repository's history on 2026-12-15 by [scripts/reliability.py](scripts/reliability.py); npm-only packages from the registry. Nevermore's rows are its two packages' folders. Janitor's, Trove's and trash's are in [cleanup-and-waits.md](cleanup-and-waits.md#reliability) too.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [RbxObservers](https://github.com/Sleitnick/RbxObservers) | 449 | 0 | MIT | 2026-08-11 | 11 | 4 | 5 of 55 | no | 724 |
| [Janitor](https://github.com/howmanysmall/Janitor) | 1,267 | 2,967 | MIT | 2025-10-18 | 0 | 10 | 15 of 166 | none | |
| [Trove](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/trove) (`modules/trove`) | 627 | 177 | MIT | 2025-11-06 | 0 | 8 | 5 of 44 | yes | |
| [Seam](https://github.com/MiaGobble/Seam) | 4,116 | 2,683 | MIT | 2026-10-14 | 262 | 7 | 73 of 458 | yes | |
| [Nevermore characterutils](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/characterutils) (`src/characterutils`) | 463 | 539 | MIT | 2026-12-11 | 76 | 6 | 22 of 226 | yes | |
| [Nevermore humanoidtracker](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/humanoidtracker) (`src/humanoidtracker`) | 273 | 346 | MIT | 2026-12-11 | 69 | 3 | 18 of 224 | yes | |
| [players-tracker](https://github.com/Velover/player-tracker) | 227 | 0 | MIT | 2025-09-27 | 0 | 2 | 4 of 28 | none | 93 |
| [player-hooks](https://github.com/rbxts-libraries/rbxts-player-hooks) | 1 | 0 | MIT | 2024-08-21 | 0 | 2 | 0 of 4 | none | 45 |
| [zycore](https://github.com/zyrakia/zycore) | 2,976 | 1,037 | MIT | 2022-06-16 | 0 | 3 | 73 of 324 | none | 420 |
| [WCS](https://github.com/wad4444/WCS) | 3,134 | 915 | MIT | 2025-11-12 | 0 | 6 | 162 of 489 | no | 828 |
| [@rbxts/roblox-observers](https://www.npmjs.com/package/@rbxts/roblox-observers) | npm only | | ISC | 2026-02-09 (1.0.13) | | | | | 93 |
| [@rbxts/better-maid](https://www.npmjs.com/package/@rbxts/better-maid) | npm only | | | 2025-07-05 (1.1.0) | | | | | 46 |
| [@rbxts/trash](https://www.npmjs.com/package/@rbxts/trash) | npm only | | | 2026-05-25 (1.0.10) | | | | | 671 |

player-hooks' repository holds one line, `return require(script.Packages[script.Name])`; its code is RobloxianDemo's, in the npm package's `Packages` folder.

## So

A life ends three ways on Roblox, and the libraries mostly hear one: the destroy. The dead body keeps its work for seconds, and Rivet's own games carry the same gap. The design that ends every life is Nevermore's, a value per living humanoid; Rivet can give it as `on Players.spawned |player, character, life|` with no library and no table, and the two smaller asks finish what the fixes in the collection were patching by hand.
