# Animations, sounds and tweens: every library in the collection for pain 48

Read on 2026-12-15, beside game 20 (Timber) and its `asset struct`s. Pain 48: "Animations and sounds are loaded, layered and stopped by hand." The sort of the projects no pain covered ([pains/new/projects.tsv](pains/new/projects.tsv)) puts 16 projects under it. Fourteen more that the census lists under other pains answer it too, and are read again: Nevermore's animation, sound and spring packages, spr, zycore, rbxts-gameutil, Moonlets' Footstepper, synthetic's sounds, forge-vfx, ChainLink, UpsideEngine, Chance, and pain 42's copies of Roblox's `Animate` (character-animate, gravity-controller). Twenty versions run four jobs on real Roblox, beside Roblox's own way by hand and Rivet's `asset struct`; the rest are read, with why.

The answer first:

- **A swing costs the same in Rivet as by hand.** On Roblox a swing takes 2.46 µs in Rivet, 2.30 by hand and 2.71 in SimpleAnimate: each loads the slash once and plays it. wrello's Animations takes 5.64 and Nevermore's `playAnimation` 7.57. Loading the slash again each swing, the common slip, takes 10.97, and makes a new track each time.
- **One `Sound` is one voice.** A swish every 0.3 s of a 0.65 s sound should leave two playing. Rivet's swish (0.57 µs) and one `Sound` by hand (0.49) leave one: each swish cuts the last off. A copy each swish by hand (20.7 µs), Nevermore's `SoundUtils` (23.9) and Echo's pool (35.3) leave two.
- **Setup can wait a long time.** wrello's Animations waits on `ContentProvider:PreloadAsync` for every id before its first swing: 69 ms ([init.lua#L288](https://github.com/wrello/Animations/blob/0ae11c2101e787c70469167a2c47ea22d8c1df55/src/ReplicatedStorage/Animations/Package/Util/AnimationsClass/init.lua#L288)). By hand and Rivet start in 0.10 and 0.13 ms.
- **A walk worked out in Luau costs 1.7 to 2.5 times Roblox's own.** For 20 characters, a frame: Roblox's Animator 93 µs, reel 162, crunchyroll 236. Both land within 0.04 degrees of Roblox's pose after 21 seconds.
- **TweenService costs a game nothing a frame.** 100 doors take 256 µs to start, then Roblox's engine moves them. The Luau tweens pay every frame: 139 µs (spr) to 228 (MethodTween) for 100 doors.
- **Moves swapped and put back:** only Rivet puts the character's own back, when the log goes. wrello's Animations writes the new ids in place; SimpleAnimate and PlayerAnimator replace `Animate` whole.
- **Reliability is mixed.** Of the 12 libraries run, Nevermore's three packages, crunchyroll, reel and Echo have tests, and Nevermore's, crunchyroll's and Echo's run in CI. SimpleAnimate, wrello's Animations and the three Luau tweens have none. BoatTween-ts last changed in 2021.

How it was measured. Four jobs, each a game's: a woodcutter's character plays Roblox's R15 tool slash each swing (the swing); the axe plays a 0.65-second sound each swing, a swing every 0.3 seconds, so two should be heard at once (the swish); 20 characters walk with Roblox's R15 walk, their joints worked out each frame (the walk); 100 doors swing open together in a second (the doors). Each version is a file in [bench/moves/](bench/moves/), set up the way its README does it; Rivet's is [bench/moves.rivet](bench/moves.rivet) as the compiler writes it at -O1. [bench/moves.luau](bench/moves.luau) plays the job and times it; [bench/moves.sh](bench/moves.sh) runs it; the output is [bench/moves.out](bench/moves.out). Each version runs 10 times, the versions in turn, and its times are the median of its runs on one server speed, as in [input.md](input.md) ([bench/README.md](bench/README.md), "Two server speeds").

A Luau execution task is a server that is not running: `RunService:IsRunning()` is false there, and it steps no animation and no `Sound` by itself ([bench/moves-probe.out](bench/moves-probe.out)). So the bench steps the Animator itself, with `Animator:StepAnimations`, which is Roblox's own step, and times it as Roblox's cost in the walk. The characters are real R15 characters from `Players:CreateHumanoidModelFromDescription`, the animations and sounds are Roblox's own ids, loaded by Roblox. The swing and the walk run on Roblox's own `game`; the swish and the doors play a client's frames through the stand-ins of [input.md](input.md) and [player-scripts.md](player-scripts.md), since Echo runs only on a client and four of the tweens move on `RunService` events. A frame there is 1/60 s, and a library that reads `os.clock` sees the frames' time pass.

## Each one

| Project | Does | How | License |
|---|---|---|---|
| [SimpleAnimate](https://github.com/athar-adv/SimpleAnimate/tree/f4d740268405c03eb536e44cdcf918fc8aa1b7db) | the character's moves and actions | its own `Animate`: an object per character that plays core moves by the Humanoid's state, and actions by name, each a weighted list of tracks loaded once | MIT |
| [Animations](https://github.com/wrello/Animations/tree/0ae11c2101e787c70469167a2c47ea22d8c1df55) (wrello) | actions by name, moves swapped | ids in one module, by rig type then name; a rig registered and its tracks loaded once; `PlayTrack(rig, "chop")`; profiles that rewrite `Animate`'s ids in place | MIT |
| [PlayerAnimator](https://github.com/NotBlackrus/PlayerAnimator/tree/8fc4c5894a19fe585531be207627705e49993f98) | animations in step on every client, for emotes | Roblox's replication replaced: the server's tracks are tables sent to each client, which plays them; its own `Animate` | MIT |
| [Nevermore animations](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/animations) | play by id | `AnimationUtils.playAnimation(target, id)`: the playing track of that id, or a new one loaded ([AnimationUtils.lua#L201-L217](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/animations/src/Shared/AnimationUtils.lua#L201-L217)); slot and track players; weighted groups (animationgroup) | MIT |
| [zycore](https://github.com/zyrakia/zycore/tree/ca3c441d66fa8706747975f643f024ac56b25823) | helpers | an id read from an Animation; every track stopped and destroyed | MIT |
| [rbxts-gameutil](https://github.com/cmumme/rbxts-gameutil/tree/6da7e7fa57cd027a0ef49bdbff06af4174ff5999) | helpers | the Animator found or made; an Animation made and loaded each call | MIT (package.json) |
| [crunchyroll](https://github.com/ffrostfall/crunchyroll/tree/736bdb0f73fcc6257f20bbf58487a5d2b55daeab) | a pose with no Animator | a `KeyframeSequence` read into tables, solved in Luau at a time, blended by weight and numbered priorities | MIT |
| [crunchyroll](https://github.com/christopher-buss/crunchyroll/tree/a5650e545dea104039e94f2b3e204ca17e1da89c) (christopher-buss) | the same | crunchyroll's solver with its fields in camelCase, for roblox-ts | MIT |
| [BasicCrunchyrollAnimPlayer](https://github.com/SteelProjectsRBX/BasicCrunchyrollAnimPlayer/tree/3b6e5b4c97a60d36eca2811e1c6c4472a7bb9422) | a player over crunchyroll | each frame, each `Motor6D`'s `C1` set from the solved pose ([player.luau#L92](https://github.com/SteelProjectsRBX/BasicCrunchyrollAnimPlayer/blob/3b6e5b4c97a60d36eca2811e1c6c4472a7bb9422/src/player.luau#L92)) | MIT |
| [reel](https://github.com/unityjaeger/reel/tree/e01ca4ade9244fdcfb36e9f3eceb196daec909bd) | a pose with no Animator, as Roblox would pose it | the same idea, written to match Roblox's solver, with additive layers; the game writes each joint's `Transform` | MIT |
| [Moonlite](https://github.com/Tesmi-Devlop/MoonlightTS/tree/452ee77321bbe4fb4edc5ba2f1a902c89b4ff853) | cutscenes from Moon Animator 2 | a save of the plugin, a `StringValue`, played back on any Instances | ISC (package.json) |
| [retarget-r15-to-r6](https://github.com/revvy02/retarget-r15-to-r6/tree/ceaa9a5e6a19c35fcc90894f36062dc8546cff74) | R15 animations made R6 | a Studio plugin and a module that writes a new `KeyframeSequence` | MIT |
| [character-animate](https://github.com/EgoMoose/character-animate/tree/bc2ba3a43e7b34c196f3cb7ebac55e7ccc26462c), [gravity-controller](https://github.com/AngleOpera/gravity-controller/tree/35c6fe0e2eb96eabaf307b932d39e044c3dad494) | the character's moves | copies of Roblox's `Animate`, read in [player-scripts.md](player-scripts.md) | MIT |
| [Echo](https://github.com/Whiteoak-Studios/Echo/tree/10a18e18b751acd0c153be9cd2d730a5baca92e2) | sounds, declared once, played by name | elements shaped like React's, mounted in roots, played from a pool of voices cloned at boot, fired by named signals; client only | Apache-2.0 |
| [Nevermore sounds](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/sounds), [soundplayer](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/soundplayer), [soundgroups](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/soundgroups) | play by id; layered loops; volume groups | a new `Sound` a call, destroyed after its length ([SoundUtils.lua#L130-L141](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/sounds/src/Shared/SoundUtils.lua#L130-L141)) | MIT |
| [SoundtrackController](https://github.com/demofocus/SoundtrackController/tree/1ab5cfe77070bd071acc53a57bc5ff01c992c9f6) | music: a playlist, crossfades | its own object | none: only counted |
| [Footstepper](https://github.com/ImAvafe/Moonlets/tree/a2f46c2cfbf80978165328e9237d280a7e0477df/modules/Footstepper) (Moonlets) | footsteps by floor | a looped `Sound` per material in the root part, swapped as the Humanoid runs | MIT |
| [synthetic](https://github.com/nightcycle/synthetic/tree/1a0c0d5bb16b9838567e49bfb405eaa6eda691bf) | a UI kit's clicks | `SoundService:PlayLocalSound` of a new `Sound`, by name from a table of Roblox's UI sounds | Apache-2.0 |
| [forge-vfx](https://github.com/christopher-buss/forge-vfx/tree/3091f15bcb6a9dc2ddde0e1efedc4895d4fd625c) | sounds inside visual effects | a copy of a `Sound` an effect, set by attributes made in its Studio editor | MIT |
| [ChainLink](https://github.com/Hex-Interactive/ChainLink/tree/3d524bcc818c5384e4b366ea29b26c67d88861b8) | actions written as data, `PlaySounds` among them | every `Sound` of that name under a target, found by `GetDescendants` each call | MIT |
| [UpsideEngine](https://github.com/TheHackerPuppy/UpsideEngine/tree/ff62f6227bfeb590b517a3bb45c0f43dc8725f26) | a 2D engine's sounds | sounds placed in a 2D scene | Apache-2.0 |
| [FunctionTween](https://github.com/bdidk235/FunctionTween/tree/997407b5740a6dfced9495a72828b73aa4feaf75) | tween anything | a function of t, run on a `RunService` event or on a TweenService tween of a `NumberValue` | MIT |
| [MethodTween](https://github.com/PysephWasntAvailable/MethodTween/tree/9d7d954ee0b935eb1b5a68ac30b26a2f6640a2ff) | tween what a method sets (`PivotTo`, `ScaleTo`) | on `Stepped`, each method called with the eased value | MIT |
| [BoatTween](https://github.com/ReturnedTrue/BoatTween-ts/tree/e1b1a03bc38a7cbdb9f897726903cd2b6478d45e) (BoatTween-ts) | TweenService's tweens, in Luau, with more easings | boatbomber's BoatTween with roblox-ts types | ISC (package.json) |
| [twin](https://github.com/glomdom/twin/tree/2382aa1b8c46799f8131944de15bee9fc72ce2f9) | a builder for tweens, in roblox-ts | `TweenService:Create` at the end of a chain | BSD-2-Clause |
| [RbxTween](https://github.com/BSheII/RbxTween/tree/a4106f9fa77e21ffdb6d9b34e1e203ccb9aaed1f) | tweens, timelines, staggers | its own loop | none: only counted |
| [spr](https://www.npmjs.com/package/@rbxts/spr) (2.1.1) | springs on any property | one `Heartbeat` loop over every spring, each set toward its goal | MIT (spr.lua) |
| [Nevermore spring](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/spring) | a spring value | a value read at a time; the game moves what it moves | MIT |
| [Chance](https://github.com/AlexeyLegasov63/Chance/tree/93b6c877c62a067a16b225b28fe3f96d37b53cef) | an Instance's properties bound to Charm, moved by Ripple | screens (pain 40), read in [screens.md](screens.md)'s family | MIT |

## What a game asks for

**A swing** (game 20, `Axe.of(body).chop.Play()`). Roblox's Animator gives a new `AnimationTrack` each `LoadAnimation`, the first `Length` is 0 until the asset arrives, and an Animator plays 64 tracks at most. By hand, the track is loaded once and kept:

```lua
local chop = Instance.new("Animation")
chop.AnimationId = "rbxassetid://522635514"

local track = animator:LoadAnimation(chop)
track.Priority = Enum.AnimationPriority.Action

local function swing()
	track:Play(0.1)
end
```

Loading it again in `swing`, the common slip, makes a track each swing. Nevermore's `playAnimation` does that whenever the last one has stopped, since it looks only among the playing tracks. SimpleAnimate and wrello's Animations load once, named:

```lua
controller.Action:CreateAction("chop", {
	{ id = 522635514, weight = 10 },
})

controller.Action:PlayAction("chop")
```

```lua
-- AnimationIds, a module
return {
	Woodcutter = {
		chop = 522635514,
	},
}

Animations:PlayTrack(body, "chop")
```

Rivet names it once and loads it once per character:

```rivet
asset struct Axe {
    @id(522635514, priority: .Action)
    chop: Animation
}

fn swing(body: Character) {
    Axe.of(body).chop.Play()
}
```

**A sound faster than it lasts.** A `Sound` played again starts over: one `Sound` is one voice. Echo's README says it first ([README.md#L18](https://github.com/Whiteoak-Studios/Echo/blob/10a18e18b751acd0c153be9cd2d730a5baca92e2/README.md#L18)), and plays each swish on a free voice of a pool. By hand, a copy a swish, removed once it has played:

```lua
local copy = swish:Clone()
copy.Parent = axe
copy:Play()
Debris:AddItem(copy, swish.TimeLength)
```

Nevermore's `playFromIdInParent` makes a new `Sound` a call and destroys it after its length. Rivet's `Axe.of(axe).swish` is one `Sound`, put in the axe once, so a swish cuts the last one off.

**A character's moves swapped and put back** (game 20, a woodcutter under a log). Roblox's `Animate` hears its `StringValue`s change, the children and each `Animation`'s `AnimationId` ([humanoidAnimateR15.lua#L349-L369](https://github.com/MaximumADHD/Roblox-Client-Tracker/blob/c35bde6d52887c25fa3f041d18dcf9dfb70428fe/avatar/scripts/humanoidAnimateR15.lua#L349-L369)). wrello's Animations writes the new ids in place and puts nothing back: a game applies another profile to undo it ([init.lua#L481-L513](https://github.com/wrello/Animations/blob/0ae11c2101e787c70469167a2c47ea22d8c1df55/src/ReplicatedStorage/Animations/Package/Util/AnimationsClass/init.lua#L481-L513)). SimpleAnimate replaces `Animate`, and swaps a move with `ChangeCoreAnim`; PlayerAnimator replaces it too. Rivet swaps them and puts them back when the log goes:

```rivet
Heavy.animate(body) until log
```

**A door that swings open.** TweenService, by hand, a tween a door; Roblox's engine moves it:

```lua
TweenService:Create(door, TweenInfo.new(1, Enum.EasingStyle.Quad), {
	CFrame = open,
}):Play()
```

FunctionTween, MethodTween, BoatTween, spr and RbxTween move it in Luau, on a `RunService` event, for what TweenService can't tween: a model's pivot, a spring that can be retargeted mid-way, more easings.

**A pose with no Animator.** For hits checked on the server where the player saw them, crunchyroll and reel work out a rig's pose at any time in Luau, with no Instance. Roblox's `KeyframeSequenceProvider:RegisterKeyframeSequence` works only in Studio; `AnimationClipProvider:GetAnimationClipAsync` gives a server Roblox's own `KeyframeSequence` for an id.

## Speed

Each job on Roblox, in µs: in each run the middle of its rounds, then the median of 10 runs, each a Luau execution task of its own, taking only the runs on the server speed most runs had ([bench/README.md](bench/README.md), "Two server speeds"; every run is in [moves-runs.out](bench/moves-runs.out), the medians in [moves.out](bench/moves.out)). Each version ran on the faster servers in 5 to 10 of its 10 runs. "Setup" includes any wait: loading an asset, or Animations' preload.

The swing, a character playing the slash:

| Version | A swing | Setup and the first swing |
|---|---|---|
| By hand | 2.30 | 102 |
| **Rivet `asset struct`** | 2.46 | 134 |
| SimpleAnimate | 2.71 | 870 |
| wrello's Animations | 5.64 | 68,694 |
| Nevermore `AnimationUtils` | 7.57 | 237 |
| By hand, loaded each swing | 10.97 | 97 |

The swish, the axe's sound each swing:

| Version | A swish | Setup and the first swish | Two swishes 0.3 s apart |
|---|---|---|---|
| One `Sound`, by hand | 0.49 | 131 | the second cuts the first off |
| **Rivet `asset struct`** | 0.57 | 199 | the second cuts the first off |
| A copy each swish, by hand | 20.69 | 176 | both play |
| Nevermore `SoundUtils` | 23.87 | 415 | both play |
| Echo | 35.33 | 12,950 | both play |

Echo's setup clones its pool of voices: 1,024 here, since a `Sound` never ends on a task's server and no voice comes back (its file says why). On a client three would do.

The walk, 20 characters, a frame:

| Version | A frame | Setup, once | Farthest joint from Roblox's pose after 21 s |
|---|---|---|---|
| Roblox's Animator (`StepAnimations`) | 93.13 | 282 | |
| reel | 162.49 | 3,958 | 0.03 degrees |
| crunchyroll | 236.41 | 4,408 | 0.04 degrees |

reel and crunchyroll read Roblox's walk from `AnimationClipProvider` and solve it in Luau; the bench writes each joint's `Transform`. Rig 1 beside Roblox's own rig: 15 joints compared.

The doors, 100 doors opening in a second:

| Version | A frame | Starting 100 | Farthest from open, after 60 frames |
|---|---|---|---|
| TweenService | 0.70 | 256 | Roblox's clock: 50.6 degrees, then 0 at 1.1 s |
| spr | 138.60 | 131 | 0.06 degrees |
| Nevermore `Spring` | 197.12 | 117 | 1.22 degrees, 0.08 at 1.1 s |
| BoatTween | 211.73 | 918 | 0 |
| FunctionTween | 212.79 | 184 | 0 |
| MethodTween | 228.28 | 167 | 0 |

TweenService's 0.70 µs is the bench's own frame: its tweens are moved by Roblox's engine, on Roblox's clock, which the stand-in's 60 frames don't step, so they open in a second of real time. The rest move in Luau, each frame. The springs settle rather than stop.

## Roblox's own

[bench/moves-probe.luau](bench/moves-probe.luau) asks a server of the test place, Roblox 0.751.0.7511587, 2026-12-15 ([bench/moves-probe.out](bench/moves-probe.out)):

| Asked | Roblox's answer |
|---|---|
| A character's `Animate` | a `LocalScript`, so it runs on no server |
| `LoadAnimation`, then at once | `Length` 0; 0.5 a second later, when the asset has come |
| The same `Animation` loaded twice | two tracks |
| 70 tracks played on one Animator | 6 refused: "AnimationTrack limit of 64 tracks exceeded for 'Player', new animations will not be played", and all 70 say `IsPlaying` |
| A Luau execution task's server | `IsRunning` false: no track and no `Sound` moves on, `Sound.Ended` never fires; `Animator:StepAnimations` steps one; an `AudioPlayer` plays on |
| `KeyframeSequenceProvider:RegisterKeyframeSequence` | "can only be called in Studio" |
| `AnimationClipProvider:GetAnimationClipAsync(522635514)` | the `KeyframeSequence` |
| `SoundService:PlayLocalSound` on a server | "only works on a client" |
| TweenService, 100 tweens played | 12 µs, then Roblox's engine moves them, each at its goal on time |

## What Rivet takes

`asset struct` takes what the best of them do, and leaves one job open:

- **Each animation loaded once per character,** as by hand, SimpleAnimate and wrello's Animations do: `Axe.of(body).chop` is the same track every swing. A swing costs 0.16 µs more than by hand.
- **Named once, with its options.** `@id(522635514, priority: .Action)`: a priority out of range or an id written as a URL is a compile error. Every library takes the id as a number or a string.
- **Moves swapped and put back:** `Heavy.animate(body) until log`. No library puts the character's own moves back.
- **One voice a sound.** `Axe.of(axe).swish` is one `Sound`, so a swish played before the last has ended cuts it off. Games with a quick repeated sound (a swing, footsteps, gunfire) want it to overlap: a copy each play, as by hand, Nevermore and Echo do. That is a change to how Rivet plays a sound, so it goes to a thread as a brief, not built here. Built since: a sound played again while it plays is heard twice ([decision](../decisions/2026-12-15-0658-a-sound-played-again-overlaps.md)).
- **Tweens stay Roblox's.** TweenService costs a game nothing a frame; Rivet calls it as Luau does. A spring that can be retargeted mid-way (spr, Nevermore) is the one job TweenService can't do; no Rivet game has asked for one.

## Read, not run

| Project | Why not run |
|---|---|
| PlayerAnimator | It replaces Roblox's replication: a server's track is a table sent to every client, and the server sees no animation, by design. It needs clients and its own networking. |
| BasicCrunchyrollAnimPlayer | It sets each `Motor6D`'s `C1` by the limb's name. Today's R15 characters have `AnimationConstraint`s instead (player-scripts.md, Roblox's own), which have no `C1`, so it moves none of them; it also wants an older crunchyroll, whose result keeps a `root`. |
| crunchyroll (christopher-buss) | ffrostfall's solver with its names in camelCase: run as ffrostfall's. |
| Moonlite | It plays Moon Animator 2's saves; there is none in the collection, and its job, a cutscene, is no other library's. |
| retarget-r15-to-r6 | A Studio plugin: it writes a new `KeyframeSequence` once, and nothing runs in the game. |
| twin | A builder whose end is `TweenService:Create`: what it plays is TweenService's tween, measured above. |
| zycore, rbxts-gameutil | Helpers: an id read, tracks stopped, an Animator found. rbxts-gameutil's `LoadById` makes and loads a new `Animation` each call, the slip measured above as "loaded each swing". |
| SoundtrackController, RbxTween | No license: only counted. |
| Footstepper | Footsteps, a looped sound per floor: no job here. Its test whether to play, `WalkSpeed >= WalkSpeed / 2` ([init.luau#L66](https://github.com/ImAvafe/Moonlets/blob/a2f46c2cfbf80978165328e9237d280a7e0477df/modules/Footstepper/src/init.luau#L66)), is true at every speed, standing still too. |
| synthetic | UI clicks through `PlayLocalSound`, which works only on a client: a screen's job (pain 40). |
| forge-vfx | Its sounds are part of effects made in its Studio editor and read from attributes. |
| ChainLink | Actions written as data; `PlaySounds` is one, a scan of every descendant a call. |
| UpsideEngine | Sounds of a 2D engine's scenes, drawn in screens. |
| Nevermore soundplayer, soundgroups, animationgroup | Layered music loops, volume groups and a weighted idle: jobs no game here has. |
| Chance | Screens (pain 40), animated by Ripple, which [screens.md](screens.md) counts. |

## Reliability

From [scripts/reliability.py](scripts/reliability.py), each at the commit read. "CI runs tests" is the census's test: "yes" for a workflow that names a test tool, "no" for workflows that name none, "none" for no workflow.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [SimpleAnimate](https://github.com/athar-adv/SimpleAnimate) | 1,496 | 0 | MIT | 2026-01-05 | 9 | 1 | 1 of 9 | none |  |
| [Animations](https://github.com/wrello/Animations) | 2,728 | 0 | MIT | 2026-11-20 | 10 | 5 | 3 of 68 | none |  |
| [PlayerAnimator](https://github.com/NotBlackrus/PlayerAnimator) | 2,809 | 0 | MIT | 2026-06-02 | 17 | 1 | 6 of 17 | none |  |
| [Nevermore animations](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/animations) | 784 | 140 | MIT | 2026-12-11 | 86 | 5 | 27 of 199 | yes |  |
| [zycore](https://github.com/zyrakia/zycore) | 2,976 | 1,037 | MIT | 2022-06-16 | 0 | 3 | 73 of 324 | none | 420 |
| [rbxts-gameutil](https://github.com/cmumme/rbxts-gameutil) | 204 | 0 | MIT (package.json) | 2023-06-17 | 0 | 1 | 0 of 2 | none | 62 |
| [crunchyroll](https://github.com/ffrostfall/crunchyroll) | 677 | 276 | MIT | 2025-12-12 | 0 | 5 | 6 of 65 | yes |  |
| [crunchyroll](https://github.com/christopher-buss/crunchyroll) (christopher-buss) | 733 | 276 | MIT | 2025-12-18 | 16 | 5 | 12 of 81 | yes | 429 |
| [BasicCrunchyrollAnimPlayer](https://github.com/SteelProjectsRBX/BasicCrunchyrollAnimPlayer) | 111 | 0 | MIT | 2025-08-01 | 0 | 1 | 2 of 22 | none |  |
| [reel](https://github.com/unityjaeger/reel) | 1,201 | 2,435 | MIT | 2026-07-20 | 28 | 2 | 2 of 28 | no |  |
| [Moonlite](https://github.com/Tesmi-Devlop/MoonlightTS) | 1,179 | 398 | ISC (package.json) | 2023-08-25 | 0 | 1 | 2 of 10 | none | 90 |
| [retarget-r15-to-r6](https://github.com/revvy02/retarget-r15-to-r6) | 1,243 | 264 | MIT | 2026-10-25 | 17 | 1 | 0 of 17 | no |  |
| [character-animate](https://github.com/EgoMoose/character-animate) | 1,402 | 38 | MIT | 2024-01-29 | 0 | 1 | 2 of 23 | none |  |
| [Echo](https://github.com/Whiteoak-Studios/Echo) | 4,417 | 10,367 | Apache-2.0 | 2026-11-03 | 8 | 1 | 6 of 39 | yes |  |
| [Nevermore sounds](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/sounds) | 275 | 97 | MIT | 2026-12-08 | 60 | 6 | 18 of 166 | yes |  |
| [Nevermore soundplayer](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/soundplayer) | 1,275 | 0 | MIT | 2026-12-11 | 113 | 4 | 15 of 198 | yes |  |
| [SoundtrackController](https://github.com/demofocus/SoundtrackController) | 608 | 0 | none | 2025-06-26 | 0 | 1 | 0 of 24 | none |  |
| [Footstepper](https://github.com/ImAvafe/Moonlets/tree/a2f46c2cfb/modules/Footstepper) | 247 | 0 | MIT | 2025-01-17 | 0 | 1 | 0 of 6 | no |  |
| [forge-vfx](https://github.com/christopher-buss/forge-vfx) | 8,582 | 0 | MIT | 2026-04-07 | 65 | 3 | 29 of 128 | yes | 410 |
| [ChainLink](https://github.com/Hex-Interactive/ChainLink) | 1,869 | 85 | MIT | 2024-09-17 | 0 | 2 | 20 of 186 | no |  |
| [UpsideEngine](https://github.com/TheHackerPuppy/UpsideEngine) | 7,654 | 1,142 | Apache-2.0 | 2026-12-12 | 66 | 5 | 106 of 346 | no |  |
| [FunctionTween](https://github.com/bdidk235/FunctionTween) | 528 | 0 | MIT | 2026-05-10 | 2 | 1 | 4 of 21 | none |  |
| [MethodTween](https://github.com/PysephWasntAvailable/MethodTween) | 148 | 0 | MIT | 2024-06-02 | 0 | 3 | 1 of 14 | none |  |
| [BoatTween-ts](https://github.com/ReturnedTrue/BoatTween-ts) | 1,163 | 0 | ISC (package.json) | 2021-12-17 | 0 | 1 | 3 of 9 | no | 161 |
| [twin](https://github.com/glomdom/twin) | 144 | 0 | BSD-2-Clause | 2025-05-26 | 0 | 1 | 1 of 12 | none | 80 |
| [RbxTween](https://github.com/BSheII/RbxTween) | 275 | 0 | none | 2024-12-01 | 0 | 1 | 0 of 5 | none |  |
| [@rbxts/spr](https://www.npmjs.com/package/@rbxts/spr) | npm only | | MIT (spr.lua) | 2023-10-11 (2.1.1) | | | | | 323 |
| [Nevermore spring](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/spring) | 503 | 481 | MIT | 2026-12-08 | 22 | 5 | 21 of 132 | yes |  |
| [Chance](https://github.com/AlexeyLegasov63/Chance) | 708 | 0 | MIT | 2026-11-06 | 19 | 1 | 2 of 17 | none | 58 |

synthetic's row is in [screens.md](screens.md), gravity-controller's in [player-scripts.md](player-scripts.md).

## So

1. **No change to how Rivet loads animations.** Rivet's swing is within 0.16 µs of by hand, and it loads once per character.
2. **A sound played again while it plays should overlap.** Rivet's one-voice `Sound` cuts a quick repeated swish off; a copy each play, removed when it ends, is what by hand, Nevermore and Echo do, at about 20 µs a play. A brief goes to the state file under "Start now".
3. **Tweens stay TweenService's.** The Luau tweens cost 1.4 to 2.3 µs a door a frame; TweenService costs nothing in Luau.
4. **Poses with no Animator stay a library's job.** reel and crunchyroll match Roblox within 0.04 degrees at 1.7 to 2.5 times its cost; no Rivet game checks hits against a pose on the server yet.
