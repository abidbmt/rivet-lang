# Roblox's camera, controls and character scripts: every library in the collection for pain 42

Read on 2026-12-15, beside game 20 (Timber) and its `Heavy.animate(body) until log`. Pain 42: "Changing Roblox's camera, controls or character scripts means forking them." The sort of the projects no pain covered ([pains/new/projects.tsv](pains/new/projects.tsv)) puts 10 projects under it. Eleven more that the census lists under other pains answer it too, and are read again: Nevermore's camera stack and its first-person transparency, camera-shaker, gravity-controller, Luanoid, Chickynoid, Nexus VR Character Model, EasyCutscene2, InventoryMaker, input-actions (which forks part of Roblox's camera) and one game, Traitor, which forks the whole PlayerModule. Four camera libraries run on one job on real Roblox, beside Roblox's own camera three ways and shift lock by hand; every fork is measured against Roblox's own history of the script it copies; the rest are read, with why.

The answer first:

- **Roblox changes these scripts in most releases, so a fork falls behind within weeks.** From release 0.702 to 0.751 (2025-12-08 to 2026-12-15), the PlayerModule every game runs today changed in 19 of the 50 releases, the new one that replaces it in 40, the backpack in 13 and the R15 `Animate` script in 7.
- **Every fork in the collection is behind.** Luanoid's PlayerModule is Roblox's of June 2021: Roblox has since taken out 1,366 of those lines and put in 1,770. Purse says it mirrors Roblox's backpack of July 2025, which has 63 new lines since. BetterReplication's `Animate` is Roblox's of December 2025, line for line; Roblox's today has 74 of those lines out and 273 new.
- **Roblox exposes almost nothing.** The PlayerModule's camera half ends in `return {}`. Its controls are reached through `GetControls()`, which the new module deprecates for its one public field, `ControlModule.Enabled`. Shift lock is the player's own setting: a game can allow it, not turn it on. The one change made with no fork is to a character's moves: `Animate` hears `StringValue`s put under it, and Anvil's `Heavy.animate(body) until log` (game 20) does that.
- **Forcing shift lock, the most asked (DevForum 239206, 324 replies), takes four ways, none Roblox's:** 20 lines by hand after Roblox's camera each frame, a camera of a library's own (ShiftUnlocked, CameraProfiler), patch-cameramodule reaching into Roblox's camera, or a fork.
- **On Roblox, shift lock forced by hand costs 6.7 µs a frame over Roblox's camera, which takes 45.4.** Roblox's own shift lock, which only the player can turn on, costs 2.6. A camera of a library's own costs more: ShiftUnlocked's frame is 62.9 µs in all, and Nevermore's camera stack adds 28.7 over Roblox's. cmove's is cheaper, 23.7 µs in all, because a `Scriptable` camera turns Roblox's camera off; it follows the character and doesn't turn with the mouse.
- **First Person Camera can't start on today's characters.** It clones the character's shoulder joint and sets the clone's `Part0` ([Helper.lua#L112-L115](https://github.com/MonzterDev/First-Person-Camera-Roblox/blob/948cc56cddaf40986a7afd28a5416eb43c59d7ec/src/Helper.lua#L112-L115)). The test place's R15 characters have Roblox's new joints, `AnimationConstraint`s, whose `Part0` is read only. Roblox turns these joints on for every R15 game on 2027-02-18 ([platform/log.md](../platform/log.md)).
- **patch-cameramodule rests on one line of Roblox's.** It catches `CameraModule.new` from the call stack, `debug.info(2, "f")`, when that calls `TransparencyController.new()`. Both of Roblox's camera modules still do, at 0.751; when that line moves, nothing says so before the game runs.
- **Reliability is thin.** Of the 21, 8 have tests, and 3 run them in CI: Nevermore's camera, Luanoid and Nexus VR Character Model. The most downloaded is a set of TypeScript types for the PlayerModule's insides, 1,971 a month, for calls Roblox doesn't promise to keep.

How it was measured. The job is a third-person camera over the right shoulder with the mouse locked, as shift lock gives it, while a character walks a circle of 24 studs on a floor between eight walls and the player turns the mouse 4 pixels a frame. Each version is a file in [bench/camera/](bench/camera/), set up the way its README does it; cmove's is TypeScript, [bench/camera/ts/](bench/camera/ts/), compiled by roblox-ts 3.0.0. [bench/camera.luau](bench/camera.luau) plays the client and times a frame; [bench/camera.sh](bench/camera.sh) runs it; the output is [bench/camera.out](bench/camera.out).

A Luau execution task is a server, with no player and no client. The bench's stand-ins play the client on Roblox ([bench/stand-in-camera.luau](bench/stand-in-camera.luau), over the input stand-in of [input.md](input.md)): `Players.LocalPlayer`, the player's settings, the mouse, `UserSettings()`, and the frame's order, what is bound to render steps by priority then `RenderStepped`. The rest is Roblox's own: the character is a real R15 character from `Players:CreateHumanoidModelFromDescription`, in the real `workspace`, and the camera is the server's real `workspace.CurrentCamera`, whose `CFrame` the scripts set. Roblox's PlayerModule is the one its client 0.751 ships, from the Roblox Client Tracker ([MaximumADHD/Roblox-Client-Tracker](https://github.com/MaximumADHD/Roblox-Client-Tracker/tree/c35bde6d52887c25fa3f041d18dcf9dfb70428fe)), run as it is under every version, as in a game. A frame is the middle of 41 rounds of 60 frames; each version runs 10 times, the versions in turn, and its times are the median of its runs on one server speed, as in [input.md](input.md) ([bench/README.md](bench/README.md), "Two server speeds").

## Each one

| Project | Changes | How | License |
|---|---|---|---|
| [ShiftUnlocked](https://github.com/Yiannis123Git/ShiftUnlocked/tree/f8b9cbadfeea4d50b9216d73da5d7b05b1a12736) | the camera: third person over the shoulder, the mouse locked | its own camera, `Scriptable`, bound before Roblox's ([init.lua#L426](https://github.com/Yiannis123Git/ShiftUnlocked/blob/f8b9cbadfeea4d50b9216d73da5d7b05b1a12736/src/init.lua#L426)), with a fork of Roblox's `Popper` that keeps the camera out of walls | MIT |
| [cmove](https://github.com/IrishFix/rbxts-cmove-wrapper/tree/0e7592e1526549392d9fe4445aace7ea2e31a892) | the camera: follows or looks at a target, smoothed, stepping aside from walls | its own camera, `Scriptable`, bound at Roblox's camera priority ([index.ts#L278](https://github.com/IrishFix/rbxts-cmove-wrapper/blob/0e7592e1526549392d9fe4445aace7ea2e31a892/src/index.ts#L278)) | MIT |
| [CameraProfiler](https://github.com/4x8Matrix/CameraProfiler/tree/62e82f0af6e704cda3d43455d37cf63a4fc6f027) | the camera: one of several cameras the game writes, swapped by name | a new `Camera` made `workspace.CurrentCamera` ([init.lua#L66](https://github.com/4x8Matrix/CameraProfiler/blob/62e82f0af6e704cda3d43455d37cf63a4fc6f027/Source/init.lua#L66)); the frame is the game's | none: only counted |
| [First Person Camera](https://github.com/MonzterDev/First-Person-Camera-Roblox/tree/948cc56cddaf40986a7afd28a5416eb43c59d7ec) | first person with the arms seen, swaying | Roblox's camera locked in first person, and the character's shoulder joints moved to a model of its own | none: only counted |
| [camera-shaker](https://github.com/osyrisrblx/rbxts-camera-shaker/tree/10f3e78dd3faf6ca1089c5eeb477746d3f08c496) | shakes | after Roblox's camera each frame, its `CFrame` times the shake | ISC (package.json) |
| [patch-cameramodule](https://github.com/6ixfalls/rbxts-patch-cameramodule/tree/acbe6d92bc72a3bf2d7cc6f993605d821497abab) | nothing itself: reaches Roblox's camera module, which returns `{}` | catches `CameraModule.new` on the call stack and puts proxies where the module was ([init.luau#L52-L75](https://github.com/6ixfalls/rbxts-patch-cameramodule/blob/acbe6d92bc72a3bf2d7cc6f993605d821497abab/src/init.luau#L52-L75)) | MIT |
| [PlayerModule types](https://github.com/CanineData62816/PlayerModule/tree/6164c755a4ebbe3f2fe5408a7bb5a57854abe5df) | nothing: TypeScript types for the PlayerModule's insides | `.d.ts` only | MIT |
| [Nevermore camera](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/camera) | the camera: a stack of effects over Roblox's | reads Roblox's camera each frame, before and after it ([DefaultCamera.lua#L153-L180](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/camera/src/Client/Effects/DefaultCamera.lua#L153-L180)), and sets the top of the stack ([CameraStackService.lua#L79-L88](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/camera/src/Client/CameraStackService.lua#L79-L88)) | MIT |
| [Nevermore firstpersoncharactertransparency](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/firstpersoncharactertransparency) | the character's parts shown in first person | beside Roblox's camera, which hides them | MIT |
| [Purse](https://github.com/ryanlua/purse/tree/e4d9f1878ce00cc2f64c4c8bfecc534b685dd84a) | the backpack and hotbar | a fork of Roblox's `BackpackScript`, out of the CoreGui | Apache-2.0 |
| [Satchel](https://github.com/RyanLua/Satchel/tree/f858cef34660f2f37cb7fcd01c6678738864ae81) | the same | an older fork, rewritten; "unmaintained" | MPL-2.0 |
| [sling](https://github.com/encodedlux/sling/tree/3dc9b6bf6aaae82c7050d1da903d6e4d757b3744) | the same | its own, on vide | MIT |
| [InventoryMaker](https://github.com/Asiandayboy/InventoryMaker/tree/abe56671cc41c2e730164a19211e600dfcde597b) | an inventory with a hotbar | its own | MIT |
| [character-animate](https://github.com/EgoMoose/character-animate/tree/bc2ba3a43e7b34c196f3cb7ebac55e7ccc26462c) | the character's moves | its own `Animate`, rewritten as modules | MIT |
| [gravity-controller](https://github.com/AngleOpera/gravity-controller/tree/35c6fe0e2eb96eabaf307b932d39e044c3dad494) | walking on walls and ceilings | its own `PlayerScriptsLoader`, which patches Roblox's camera and controls as they load, and copies of `Animate` and `RbxCharacterSounds` | MIT (package.json) |
| [Luanoid](https://github.com/raphtalia/Luanoid/tree/0ba79beb25ed23eefe3e53e14ed0411535f50a4f) | a character with no Humanoid | a fork of the whole PlayerModule | MIT |
| [Traitor](https://github.com/Skekdog/Traitor/tree/af1798d8adf577623cd0dd06b52e8d8dd035a6c0) (a game) | its own camera and controls | a fork of the whole PlayerModule | MPL-2.0 |
| [Chickynoid](https://github.com/easy-games/chickynoid/tree/8c3b643526f2cd4f3b682a148f654071d530c004) | a character the server simulates | reads Roblox's controls' move vector, its own character | MIT |
| [Nexus VR Character Model](https://github.com/TheNexusAvenger/Nexus-VR-Character-Model/tree/c6e3ad0a2213539460d14f00282f1ad0160e957a) | the camera and controls in VR | its own | MIT |
| [EasyCutscene2](https://github.com/iliiililiiliillilil/EasyCutscene2/tree/016d4b7781bcafeed7dc7a479b79ca0bb8ba9a87) | the camera in a cutscene | `Scriptable`, then `Custom` again ([main.luau#L17-L21](https://github.com/iliiililiiliillilil/EasyCutscene2/blob/016d4b7781bcafeed7dc7a479b79ca0bb8ba9a87/main.luau#L17-L21)) | none: only counted |
| [input-actions](https://github.com/Velover/input-actions/tree/025ed95835dac78d999f3444836b4d4d6b02b1ab) | input (pain 41) | reads `GetControls()`, and forks Roblox's `CameraInput` ([RawInputHandler.ts#L9](https://github.com/Velover/input-actions/blob/025ed95835dac78d999f3444836b4d4d6b02b1ab/src/RawInputHandler/RawInputHandler.ts#L9)) | MIT |

## Forks against Roblox's history

Each fork's file, against every version of the script it copies in the tracker's history from 0.460 (2021-01-06) to 0.751. "Nearest" is the version with the fewest lines in one and not the other, comment and blank lines left out; a match at 0.460 means that version or older. "Since" is what Roblox changed from the nearest to its script today, lines out and in. [scripts/forkage.py](scripts/forkage.py) counts it.

| Fork | Copies | Lines | Nearest Roblox version | Lines its own | Roblox since: out, in |
|---|---|---|---|---|---|
| Luanoid | the PlayerModule, 32 files | 8,227 | 0.481 (2021-06-01); 3 files 0.543 (2022-09-07) | 1,006 | 1,366, 1,770 |
| Traitor (a game) | the PlayerModule, 40 files | 8,837 | 0.542 to 0.698 (2022-08-30 to 2025-11-04), file by file | 131 | 517, 612 |
| gravity-controller | `RbxCharacterSounds` | 249 | 0.460 or older (2021-01-06) | 10 | 97, 239 |
| gravity-controller | R15 `Animate` | 658 | 0.460 or older | 66 | 104, 319 |
| gravity-controller | R6 `Animate` | 455 | 0.492 (2021-08-23) | 50 | 113, 414 |
| Purse | `BackpackScript` | 1,671 | says 0.681 (2025-07-16) | 442 against 0.681 | 17, 63 from 0.681 |
| Satchel | `BackpackScript` | 1,699 | 0.654 (2024-12-06) | 1,003 | 21, 82 |
| input-actions | `CameraInput` | 458 | 0.632 (2024-07-01) | 43 | 51, 55 |
| ShiftUnlocked | `Popper` | 86 | 0.543 (2022-09-07) | 69 | 15, 119 |
| PlayerAnimator | R15 `Animate` | 1,248 | 0.576 (2023-05-17) | 741 | 80, 278 |
| BetterReplication | R15 `Animate` | 633 | 0.702 (2025-12-08), line for line | 0 | 74, 273 |
| Imperium (a game), for bots | R15 `Animate` | 609 | 0.702 (2025-12-08), 24 lines left out | 0 | 74, 273 |
| Imperium, for bots | R6 `Animate` | 422 | 0.702 (2025-12-08), 23 lines left out | 0 | 124, 395 |

The output is [out/forks.tsv](out/forks.tsv), a row a file. "Roblox since" for an `Animate` is against Roblox's R15 or R6 `Animate` today, which moved in 0.739. Three are not copies, so they have no row: gravity-controller's `PlayerScriptsLoader` (175 of its 177 lines its own), character-animate (627 of 666 lines) and Super Nostalgia Zone's `Animator` (all its own). One of Traitor's 41 files, `FindPartOnRay`, is its own.

So a fork starts behind and stays there. Nothing tells a game when Roblox changes the script it copied: the copy keeps running, with the old behavior, and Roblox's fixes miss it.

## What a game asks for, four ways

DevForum's three most-read asks on pain 42, and the backpack, each the way Roblox lets a game do it and the way the collection does it.

**Force shift lock** ([239206](https://devforum.roblox.com/t/239206), 324 replies). Roblox's camera turns shift lock on only when the player has picked it ([MouseLockController.lua#L102-L108](https://github.com/MaximumADHD/Roblox-Client-Tracker/blob/c35bde6d52887c25fa3f041d18dcf9dfb70428fe/scripts/PlayerScripts/StarterPlayerScripts/PlayerModule.module/CameraModule/MouseLockController.lua#L102-L108)): `UserGameSettings.ControlMode` must be `MouseLockSwitch`. A game can allow it, `StarterPlayer.EnableMouseLockOption`, not set it. A script on a server of the test place that sets it gets an error. So a game does it by hand, after Roblox's camera each frame:

```lua
RunService:BindToRenderStep("ShiftLock", Enum.RenderPriority.Camera.Value + 1, function()
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter

	humanoid.AutoRotate = false
	humanoid.CameraOffset = Vector3.new(1.75, 0, 0)

	local look = workspace.CurrentCamera.CFrame.LookVector
	root.CFrame = CFrame.lookAt(root.Position, root.Position + Vector3.new(look.X, 0, look.Z))
end)
```

or with a library's camera in place of Roblox's:

```lua
local camera = ShiftUnlocked.new()

camera.MouseLocked = true
camera:SetEnabled(true)
```

or reaching into Roblox's camera through patch-cameramodule, whose README shows the patch and leaves the rest to the game: its own `activeMouseLockController`, toggled.

**Stop a player moving** ([235833](https://devforum.roblox.com/t/235833), 206 replies). The PlayerModule every game runs today hands out its controls, an object of its insides ([PlayerModule.module.lua#L23-L25](https://github.com/MaximumADHD/Roblox-Client-Tracker/blob/c35bde6d52887c25fa3f041d18dcf9dfb70428fe/scripts/PlayerScripts/StarterPlayerScripts/PlayerModule.module.lua#L23-L25)):

```lua
local PlayerModule = require(player.PlayerScripts:WaitForChild("PlayerModule"))

PlayerModule:GetControls():Disable()
```

Nine projects in the collection call `GetControls()`, among them zombie-strike's stun, Imperium's freecam and gravity-controller. The new PlayerModule, which comes with Roblox's input actions in place of ContextActionService (`Workspace.PlayerScriptsUseInputActionSystem`, [platform/roblox.md](../platform/roblox.md)), warns on that call: "ControlModule:Enable() and ControlModule:Disable() are deprecated and will be removed soon" ([ControlModule/init.lua#L630](https://github.com/MaximumADHD/Roblox-Client-Tracker/blob/c35bde6d52887c25fa3f041d18dcf9dfb70428fe/scripts/PlayerScripts/StarterPlayer/PlayerModule/ControlModule/init.lua#L630)). Its whole public API is one field ([init.lua](https://github.com/MaximumADHD/Roblox-Client-Tracker/blob/c35bde6d52887c25fa3f041d18dcf9dfb70428fe/scripts/PlayerScripts/StarterPlayer/PlayerModule/init.lua)):

```lua
require("@rbx/PlayerModule").ControlModule.Enabled = false
```

The server's way, which every module hears, is the character's own: `humanoid.WalkSpeed = 0`.

**Change the character's moves** (game 20; [4590964](https://devforum.roblox.com/t/4590964): animations changed with an update). Roblox's `Animate` reads its moves from `StringValue`s under it, and listens for a change ([humanoidAnimateR15.lua#L349-L350](https://github.com/MaximumADHD/Roblox-Client-Tracker/blob/c35bde6d52887c25fa3f041d18dcf9dfb70428fe/avatar/scripts/humanoidAnimateR15.lua#L349-L350)): a game sets `Animate.walk.WalkAnim.AnimationId` and puts the old one back by hand. That is the one change Roblox's scripts take without a fork. character-animate, gravity-controller, PlayerAnimator and two games copy or rewrite `Animate` instead. Anvil does it from an `asset struct`:

```
Heavy.animate(body) until log
```

**A backpack of the game's own** ([2569127](https://devforum.roblox.com/t/2569127), 552 replies, calls the new CoreGui a downgrade). Roblox's backpack is a CoreGui: a game turns it off, `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)`, and draws its own from `player.Backpack`. Purse and Satchel are Roblox's own `BackpackScript` taken out of the CoreGui and changed; sling and InventoryMaker are written from scratch.

## Speed

The middle frame of each version, a third-person camera with the mouse locked while the character walks and the player turns ([bench/camera.out](bench/camera.out)). "Beside Roblox's camera" is the frame less Roblox's camera's, 45.4 µs. "Nothing" runs no camera script at all: 9.8 µs is the bench's own frame, the stand-ins and the walk.

| Version | A frame, µs | Beside Roblox's camera | Setup, ms | What the player sees, after 41 rounds | Runs on the faster servers |
|---|---|---|---|---|---|
| nothing | 9.8 | −35.6 | 0.0 | the camera where it was, 32.1 studs from the head | 8 of 10 |
| Roblox's camera | 45.4 | 0 | 1.4 | `Custom`, 12.5 studs from the head, the head in the middle, the mouse free | 8 of 10 |
| Roblox's camera, shift lock (the player's setting) | 48.0 | +2.6 | 1.8 | 12.6 studs, the head 1.75 studs left of the middle, the mouse locked | 8 of 10 |
| by hand, shift lock on Roblox's camera | 52.1 | +6.7 | 1.3 | 12.5 studs, the head 1.75 studs left, the mouse locked | 10 of 10 |
| ShiftUnlocked | 62.9 | +17.5 | 1.7 | `Scriptable`, 13.8 studs, the head 1.71 studs right, the mouse locked | 7 of 10 |
| cmove | 23.7 | −21.7 | 1.6 | `Scriptable`, 16.8 studs, following; the mouse free, and the camera doesn't turn with it | 5 of 10 |
| Roblox's camera, first person | 31.1 | −14.3 | 1.3 | 0.5 studs, the mouse locked | 9 of 10 |
| camera-shaker, a shake on Roblox's camera | 50.5 | +5.1 | 1.5 | Roblox's camera, the head up to 0.04 studs from the middle | 8 of 10 |
| Nevermore camera stack, an effect on Roblox's camera | 74.1 | +28.7 | 7.9 | 12.6 studs, the head 1.75 studs left, the mouse free | 8 of 10 |

A camera that is `Scriptable` turns Roblox's camera controller off ([CameraModule.lua#L344-L350](https://github.com/MaximumADHD/Roblox-Client-Tracker/blob/c35bde6d52887c25fa3f041d18dcf9dfb70428fe/scripts/PlayerScripts/StarterPlayerScripts/PlayerModule.module/CameraModule.lua#L344-L350)), so ShiftUnlocked's and cmove's frames hold their camera alone, and Roblox's camera less what that leaves running. ShiftUnlocked's 62.9 µs is the whole of its frame: it costs 10.8 µs more than Roblox's camera with shift lock forced by hand on top. Nevermore's stack runs Roblox's camera beneath it, reads it each frame and sets the top of the stack, and costs 28.7 µs over it. The slower servers ran these frames at 0.99 to 1.18 times the faster's, so the speeds barely matter here.

## Roblox's own

[bench/camera-probe.luau](bench/camera-probe.luau) asks a server of the test place, Roblox 0.751.0.7511587, 2026-12-15 ([bench/camera-probe.out](bench/camera-probe.out)):

| Question | Roblox's answer |
|---|---|
| A default R15 character's joints | 15 `AnimationConstraint`s and 14 `BallSocketConstraint`s; no `Motor6D` |
| Its `LeftShoulder`'s `Part0`, set | "Unable to assign property Part0. Property is read only" |
| A new `Motor6D`'s `Part0`, set | set |
| `StarterPlayer.AvatarJointUpgrade`, read | "lacking capability RobloxScript" |
| `UserGameSettings.ControlMode`, set, through `UserSettings().GameSettings` or `GetService` | an error, "std::exception" |
| `UserSettings().GameSettings`, read | `ControlMode` `Classic`, `RotationType` `MovementRelative` |
| `RunService:BindToRenderStep` on a server | binds, with no error |
| `RunService.RenderStepped` on a server | "RenderStepped event can only be used from local scripts" |
| `workspace.CurrentCamera` on a server | `Workspace.Camera`, its `CFrame` settable |
| The character's `Animate` | 20 `StringValue`s, one a move: `walk`, `run`, `idle`, `jump`, `climb`... |
| The place's `StarterPlayer` | `CameraMode` `Classic`, `EnableMouseLockOption` true, zoom 0.5 to 128 |

The joints answer the most. Roblox's "Avatar Joint Upgrade" replaces an R15 character's `Motor6D`s with `AnimationConstraint`s, and is forced on for every R15 game on 2027-02-18 ([platform/log.md](../platform/log.md)). Code that sets a joint's `Part0` or `C0`, as First Person Camera does ([Helper.lua#L115](https://github.com/MonzterDev/First-Person-Camera-Roblox/blob/948cc56cddaf40986a7afd28a5416eb43c59d7ec/src/Helper.lua#L115)), stops there.

## What Anvil takes

Anvil never copies Roblox's scripts, and reaches them only where they listen:

- **The character's moves, through `Animate`'s own values.** `Heavy.animate(body) until log` (game 20) swaps the `StringValue`s Roblox's `Animate` reads, and puts its own back when `log` goes. It relies on the names of those values, which every version of `Animate` since 0.460 has read, and not on the script's code, which changed in 7 releases this year. The five copies of `Animate` above are the other way.
- **The character's speed, from the server.** Game 20 slows a woodcutter with `body.Humanoid.WalkSpeed = 9`, which both PlayerModules hear. A game that must turn the player's controls off, for a cutscene, would call `GetControls():Disable()`, deprecated in the new module, or set `require("@rbx/PlayerModule").ControlModule.Enabled`, which exists only where Roblox's new module runs. No Anvil game has asked; when one does, the new field, typed, once Roblox runs the new module everywhere.
- **No joints in the types.** Anvil's `Character` holds a `Humanoid`, a `HumanoidRootPart` and a `Head?` (language.md), and no `Motor6D`. So the joints Roblox swaps on 2027-02-18 break no Anvil game, where they stop First Person Camera.
- **The camera stays Roblox's.** No Anvil game has a camera of its own, and none of the 21 games asked for shift lock forced. When one does, the measured way is the 20 lines by hand after Roblox's camera: it keeps Roblox's zoom, walls, first person, gamepad and VR, which a camera of a library's own (ShiftUnlocked, cmove, CameraProfiler) must do again, and it costs 6.7 µs a frame over Roblox's camera, where ShiftUnlocked's camera takes 10.8 more than the two together.

Asks for: nothing now. Pain 42's open part is the camera, and it waits for a game that needs a camera Roblox doesn't give.

## Read, not run

| Project | Why not run |
|---|---|
| patch-cameramodule | it clones `ModuleScript`s and requires the clones; in the bench a module is run by the bundle, and a clone of it is empty. Its frame is Roblox's camera's, which runs |
| PlayerModule types | types only, no code |
| Nevermore firstpersoncharactertransparency | it shows the parts Roblox's camera hides in first person: a look, with nothing to time but a transparency a frame |
| Purse, Satchel, sling, InventoryMaker | a backpack works when tools come and go, not each frame, and draws a screen the bench doesn't look at; read for how each takes Roblox's place |
| character-animate, gravity-controller's `Animate` | the character's moves: timed with pain 48, which weighs every `Animate` in the collection |
| gravity-controller, Luanoid, Chickynoid | each is its own character, walking on walls, with no Humanoid, or simulated by the server: not the camera job. Chickynoid's step is ported to Anvil in [ports/](../ports/README.md) |
| Traitor, Imperium | games |
| Nexus VR Character Model | VR, and a server has none |
| CameraProfiler, First Person Camera | no license: only counted. First Person Camera is read below |
| EasyCutscene2 | a cutscene, and no license: only counted |
| input-actions | run for pain 41 ([input.md](input.md)); its fork of `CameraInput` is in the table above |

First Person Camera has no license, so it is read, not run. Its start sets a joint's `Part0`, which today's characters make read only (above). Reading it finds three more slips: `if Helper.isFirstPerson and Settings.INCLUDE_JUMP_SWAY` tests the function, always true, not its answer ([init.client.lua#L32](https://github.com/MonzterDev/First-Person-Camera-Roblox/blob/948cc56cddaf40986a7afd28a5416eb43c59d7ec/src/init.client.lua#L32)); `if Helper.INCLUDE_JUMP_SWAY` reads a field nothing sets, so a jump never sways ([Helper.lua#L324](https://github.com/MonzterDev/First-Person-Camera-Roblox/blob/948cc56cddaf40986a7afd28a5416eb43c59d7ec/src/Helper.lua#L324)); and `Player:WaitForChild("Character")` waits for a child, where `Character` is a property ([Helper.lua#L12](https://github.com/MonzterDev/First-Person-Camera-Roblox/blob/948cc56cddaf40986a7afd28a5416eb43c59d7ec/src/Helper.lua#L12)). Anvil's checker refuses the first two: ``expected bool, and this is fn() -> bool`` and `` `Helper` has no field `include_jump_sway` ``. The third is `player.Character` in Anvil, a typed property.

## Reliability

From [scripts/reliability.py](scripts/reliability.py), each at the commit read. "CI runs tests" is the census's test: "yes" for a workflow that names a test tool, "no" for workflows that name none, "none" for no workflow.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [ShiftUnlocked](https://github.com/Yiannis123Git/ShiftUnlocked) | 1,640 | 0 | MIT | 2024-10-06 | 0 | 1 | 16 of 79 | none |  |
| [cmove](https://github.com/IrishFix/rbxts-cmove-wrapper) | 2,390 | 0 | MIT | 2025-12-08 | 0 | 1 | 0 of 1 | none | 30 |
| [CameraProfiler](https://github.com/4x8Matrix/CameraProfiler) | 214 | 42 | none | 2023-06-25 | 0 | 2 | 1 of 9 | no |  |
| [First Person Camera](https://github.com/MonzterDev/First-Person-Camera-Roblox) | 316 | 0 | none | 2022-04-25 | 0 | 1 | 0 of 3 | none | 46 |
| [camera-shaker](https://github.com/osyrisrblx/rbxts-camera-shaker) | 306 | 0 | ISC (package.json) | 2023-10-20 | 0 | 6 | 1 of 18 | no | 696 |
| [patch-cameramodule](https://github.com/6ixfalls/rbxts-patch-cameramodule) | 99 | 0 | MIT | 2025-07-31 | 0 | 2 | 2 of 16 | no | 30 |
| [PlayerModule types](https://github.com/CanineData62816/PlayerModule) | 0 | 0 | MIT | 2024-07-30 | 0 | 2 | 1 of 23 | no | 1,971 |
| [Nevermore camera](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/camera) (`src/camera`) | 4,645 | 736 | MIT | 2026-12-11 | 113 | 6 | 44 of 343 | yes |  |
| [Nevermore firstpersoncharactertransparency](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/firstpersoncharactertransparency) | 159 | 0 | MIT | 2026-12-11 | 68 | 4 | 14 of 227 | yes |  |
| [Purse](https://github.com/ryanlua/purse) | 1,800 | 0 | Apache-2.0 | 2026-12-12 | 270 | 4 | 78 of 470 | no |  |
| [Satchel](https://github.com/RyanLua/Satchel) | 1,723 | 0 | MPL-2.0 | 2026-12-12 | 71 | 9 | 143 of 895 | no |  |
| [sling](https://github.com/encodedlux/sling) | 2,757 | 241 | MIT | 2026-07-20 | 67 | 1 | 15 of 67 | no |  |
| [InventoryMaker](https://github.com/Asiandayboy/InventoryMaker) | 5,671 | 0 | MIT | 2025-12-21 | 5 | 1 | 24 of 61 | none |  |
| [character-animate](https://github.com/EgoMoose/character-animate) | 1,402 | 38 | MIT | 2024-01-29 | 0 | 1 | 2 of 23 | none |  |
| [gravity-controller](https://github.com/AngleOpera/gravity-controller) | 2,647 | 0 | MIT (package.json) | 2026-07-03 | 16 | 1 | 2 of 29 | no | 84 |
| [Luanoid](https://github.com/raphtalia/Luanoid) | 10,260 | 346 | MIT | 2022-07-16 | 0 | 2 | 7 of 35 | yes | 105 |
| [Chickynoid](https://github.com/easy-games/chickynoid) | 935 | 0 | MIT | 2024-01-03 | 0 | 17 | 54 of 328 | none |  |
| [Nexus VR Character Model](https://github.com/TheNexusAvenger/Nexus-VR-Character-Model) | 4,166 | 520 | MIT | 2025-06-05 | 0 | 4 | 71 of 308 | yes |  |
| [EasyCutscene2](https://github.com/iliiililiiliillilil/EasyCutscene2) | 59 | 0 | none | 2026-02-21 | 7 | 2 | 0 of 7 | none |  |
| [Traitor](https://github.com/Skekdog/Traitor) (a game) | 39,175 | 123 | MPL-2.0 | 2026-12-02 | 1,086 | 1 | 865 of 4,019 | none |  |

input-actions' row is in [input.md](input.md). Satchel's README says v1 is unmaintained, for v2 and Purse. Purse changes most: 270 commits in the last year.

## So

Roblox's camera, controls and character scripts are Roblox's, and change in most releases. A fork stops hearing those changes the day it is made, and every fork in the collection is behind; a library that reaches inside (patch-cameramodule) rests on a line Roblox never promised; a camera of a library's own does Roblox's work again, and costs more for it. The way that holds is the one Anvil already takes for the moves: reach Roblox's scripts only where they listen, `Animate`'s values and the Humanoid's speed, and leave the rest Roblox's.

Nothing changes in Anvil from here. When a game asks for a camera Roblox doesn't give, the measured start is shift lock by hand on top of Roblox's camera: 20 lines, 6.7 µs a frame, and Roblox's zoom, walls, first person, gamepad and VR kept.

What the libraries have that no Anvil game has asked for: a camera that follows a target or looks at it (cmove), shakes (camera-shaker), cameras swapped by name (CameraProfiler), effects stacked on Roblox's (Nevermore), a backpack of the game's own (Purse, sling, InventoryMaker), walking on walls (gravity-controller) and VR (Nexus VR Character Model).
