# What makers of VR games struggled with

Read on 15 December 2026 for plan step 22's VR game, before its feature list and before any Rivet. The kind's games ([../large-games.md](../large-games.md)): Boneworks, Bonelab, Blade and Sorcery, Hellsplit: Arena, Pavlov VR, Onward, Contractors VR, Tactical Assault VR, Into the Radius 1 and 2, Arizona Sunshine VR, Superhot VR, VTOL VR and VR Hands (Roblox). Roblox's own sources come first, since they met the same engine: Roblox's VR guidelines and announcements, DevForum threads by people building VR hands, and the two VR libraries in the collection, read whole: [Nexus VR Character Model](https://github.com/TheNexusAvenger/Nexus-VR-Character-Model/tree/c6e3ad0a2213539460d14f00282f1ad0160e957a) (MIT, 2.15.1, 2025-06-05, 5,515 lines, 314 commits) and [VRLib](https://github.com/raphtalia/VRLib/tree/b6c74d0d6fd2216ac7b0683f645abe8bcc6b9ae0) (MIT, 2022-06-18, 2,078 lines, made for the Quest 2 alone).

No maker of the non-Roblox games has a written post-mortem of their VR work that the search found; Boneworks' GDC showing and Arizona Sunshine's GDC talk have no transcript. What they said is from interviews, store pages and their own forums, each named.

Each difficulty: what was hard, with its source and date; whether it holds on Roblox; what Rivet could do.

## Hands and the body

**1. A hand moved by setting its CFrame on the client shows to nobody else.** DevForum, "I made vr arms, but I can't manage to replicate their movements to the server" ([1609079](https://devforum.roblox.com/t/i-made-vr-arms-but-i-cant-manage-to-replicate-their-movements-to-the-server/1609079)), and "How would I go about making VR hands server sided?" ([945576](https://devforum.roblox.com/t/how-would-i-go-about-making-vr-hands-server-sided/945576)). One answer: "network ownership doesn't directly replicate cframe but instead the physics of said object."
- *On Roblox:* holds. A client's change to a part reaches others only as the physics of an assembly it owns.
- *Rivet:* the framework. A hand is a part the player's client owns, moved by an `AlignPosition` and `AlignOrientation` toward where the player's hand is; Roblox sends it to everyone. The game writes this once, and the tracked pose it follows is the language's (13).

**2. Hands moved by physics look laggy to others, and turn rigid or fall when the character's joints fight them.** "VR Hands are extremely laggy on the server", 2024-10-21 ([3223293](https://devforum.roblox.com/t/vr-hands-are-extremely-laggy-on-the-server/3223293)): AlignPosition and AlignOrientation hands, ownership given to the player "made no difference"; fixed two days later by "writing their own engine and building a custom character", blaming the Motor6Ds. "Weird rigid vr physics movements" ([2745072](https://devforum.roblox.com/t/weird-rigid-vr-physics-movements/2745072)) and "NetworkOwned VRHandModels Spazzing" ([943324](https://devforum.roblox.com/t/networkowned-vrhandmodels-spazzing-with-primarypartcframe/943324)) the same.
- *On Roblox:* holds. A hand welded or jointed into the character is one assembly with it, so the character's physics and the hand's movers fight.
- *Rivet:* nothing in the language. The game keeps each hand its own assembly, never jointed to the character, which is what the fix found.

**3. Ownership is lost when a weld changes, and the hand falls.** "VR Grabbing does not work on specific models" ([2388649](https://devforum.roblox.com/t/2388649)): "if you attach the weld after the network owner is set, your hand just falls"; a reply suspects removing welds resets the assembly's owner to the server.
- *On Roblox:* holds. Welding two assemblies makes a new one, whose owner Roblox picks again.
- *Rivet:* nothing new. The game welds on the server and gives the assembly to the player in the same step, after the weld; a test checks it.

**4. A dropped item flings, because the hand's velocity carries into it.** "Unwelding item from VR hand causes it to fling", 2024-04-22 ([2942108](https://devforum.roblox.com/t/unwelding-item-from-vr-hand-causes-it-to-fling/2942108)): the hands were unanchored for ownership, physics pulled them down between frames, and the momentum went into the item on release.
- *On Roblox:* holds.
- *Rivet:* nothing in the language. The game sets a dropped item's velocity from the hand's tracked speed, which is also how a throw works.

**5. An item in two hands spins or fights itself.** "How could I make 2 hand VR grabbing?" ([2159797](https://devforum.roblox.com/t/how-could-i-make-2-hand-vr-grabbing/2159797)): welding to both hands "confused the physics engine"; averaging the two hands' orientations made the object spin.
- *On Roblox:* holds.
- *Rivet:* nothing in the language. The game holds a two-handed item by its main hand alone and turns it to look from the main hand toward the other, `CFrame.lookAt`, which is what Pavlov and Onward do with a foregrip.

**6. The headset's height is arbitrary.** Nexus VR's `VRInputService.luau`: "the Y position of the inputs is arbitrary, meaning it can be the floor, eye level, or random", so it keeps the highest head height seen and sets eye level from the menu. Roblox added `UserCFrame.Floor` and `VRService.AutomaticScaling` in June 2023 ([announcement](https://devforum.roblox.com/t/2435150)), needing "a valid room-scale setup".
- *On Roblox:* holds, eased by `AutomaticScaling = World`.
- *Rivet:* the language. A tracked pose is read in the world already, from the camera and `HeadScale` (Roblox's `VRService` docs: `camera.CFrame * (offset.Rotation + offset.Position * HeadScale)`), so the game never meets the raw offset. Recentering stays the game's, from Roblox's `RecenterUserHeadCFrame`.

**7. A physics body took years, and "nobody knew how to do it".** Stress Level Zero on Boneworks, Game Developer, 2020-03-06 ([article](https://gamedeveloper.com/design/how-classical-game-mechanics-and-physics-converge-in-vr-hit-i-boneworks-i-)): "three years of iterations"; the body started two and a half years before release; they refused shortcuts "introducing an infinite force". Bonelab has no multiplayer; the community's Fusion mod "solves all interactions using physical forces rather than making players kinematic" ([Thunderstore](https://thunderstore.io/c/bonelab/p/Lakatrazz/Fusion)).
- *On Roblox:* holds for a whole body; Roblox gives a character, and since 2024 animates its head and hands from the headset (`VRService.AvatarGestures`).
- *Rivet:* nothing. The game keeps Roblox's character and makes only the hands physical, with movers whose force has a cap, so a hand stops at a wall and a heavy item lags behind it.

**8. Default animations fight the tracked arms.** Nexus VR's thread ([post 198](https://devforum.roblox.com/t/needs-maintainer-nexus-vr-character-model-open-source/109055/198)): with IK on, "limbs move wildly when moving" and hands and head are misaligned, since Roblox's animations still run.
- *On Roblox:* holds.
- *Rivet:* nothing new; the game turns `AvatarGestures` off and draws its own hands, as Roblox's docs advise "for experiences where VR hand and head tracking conflicts with custom game mechanics".

## Input

**9. Buttons differ by headset, and nothing official lists them.** "The definitive list of Roblox VR bugs/issues, broken down by headset", 2020-09-28 to 2022-02-02 ([794537](https://devforum.roblox.com/t/the-definitive-list-of-roblox-vr-bugsissues-broken-down-by-headset/794537)): Index grips only fire on a hard squeeze and its A buttons report as `ButtonL1`/`ButtonR1`; Windows Mixed Reality grips are on or off and its A/B/X/Y do nothing; the Rift's trigger fires 0.2 s late. Two DevForum guides disagree on whether grip is `ButtonR1` or `ButtonR2` ([826858](https://devforum.roblox.com/t/keycode-button-assignments-a-small-guide/826858), [497620](https://devforum.roblox.com/t/keycodes-for-vr-controls/497620)). Roblox's input action page never mentions VR ([docs](https://create.roblox.com/docs/input/input-action-system.md), read 2026-12-15), while its VR guidelines say to use input actions ([docs](https://create.roblox.com/docs/production/publishing/vr-guidelines)).
- *On Roblox:* holds. VR controllers report as gamepad `KeyCode`s, so a gamepad's bindings fire in VR with other meanings: on a gamepad R1 is a bumper, in VR it is the grip.
- *Rivet:* the language. An action names its VR button beside its gamepad one, `vr: .ButtonR1`, and the client binds that one when a headset is on. The game names Roblox's codes once; nothing is read per headset.

**10. A held stick fires once.** Roblox's input action page: `StateChanged` fires once per change, so a held thumbstick fires once; poll `GetState()` each frame.
- *On Roblox:* holds.
- *Rivet:* already answered. An `input struct`'s `Vector2` is read as `Walk.move.GetState()` on the client, and the server gets the newest at most 20 times a second.

**11. VR players are few, and nobody knows how few.** No figure is published: "Give developers statistics on Virtual Reality players" ([1752050](https://devforum.roblox.com/t/give-developers-statistics-on-virtual-reality-players/1752050)); Roblox's Quest beta had a million downloads in five days ([UploadVR](https://www.uploadvr.com/roblox-vr-quest-downloads/)) against 66 million daily players. Roblox's guidelines: "Avoid platform-dependent code".
- *On Roblox:* holds, more than anywhere: a Roblox VR game that a keyboard can't play has few players.
- *Rivet:* the language. A tracked pose has a stand-in without a headset: the head is the camera, and a hand is in front of it, the right turned to where the mouse or the middle of the screen aims. A game written for hands plays with a mouse, a gamepad and touch, unchanged (pain 41).

## Trusting what a client says

**12. The server takes any hand a client sends.** Nexus VR's server checks only `typeof(Data) ~= "table"` before passing a player's head and hands to every client (`src/init.luau`, line 113). A DevForum reply: "VR is vulnerable to exploiters especially" ([2159797](https://devforum.roblox.com/t/how-could-i-make-2-hand-vr-grabbing/2159797)). Pavlov's and Contractors' players blame cheaters for shots they can't explain ([Steam](https://steamcommunity.com/app/963930/discussions/0/2521353993654197528/)).
- *On Roblox:* holds (pains 11 and 46). A client owns its hands' physics, so it can put them anywhere.
- *Rivet:* the language. The server reads a tracked pose only after a check: a finite `CFrame`, a hand within `@reach` of the head, the head within `@reach` of the character's root; one past its reach is pulled back to it. What the hand does there is the game's to check.

**13. Hit judgement needs where the hand was when the trigger went.** Epic's staff on VR replication ([forum](https://forums.unrealengine.com/t/help-with-replicating-vr-avatar-movements-and-hand-tracking-in-unreal-engine-5-5/2619837/2)): the client must respond at once while the server verifies; corrections come from loss and lag. On Roblox the server sees a client-owned hand's physics a moment late, so a shot judged from it misses what the shooter aimed at.
- *On Roblox:* holds.
- *Rivet:* the language. A press of any action carries its struct's poses with it, so a handler on the server reads the hand where the player had it when they pressed.

**14. Sending every pose every frame costs bytes.** The same Unreal thread: "sending full transforms on tick is going to be very bandwidth heavy"; pack them. Nexus VR sends three CFrames 30 times a second, each 28 bytes (three f32s and an axis-angle), plus a byte a field and an 8-byte time (`BufferProtocol.luau`).
- *On Roblox:* holds (limit 3: a full server's bytes per player).
- *Rivet:* the language. A client sends a pose only when it moved, at most 20 times a second as for a stick, the newest last, unreliably; a press carries the poses reliably. Fewer bytes a pose is the speed search's.

## Comfort and the camera

**15. Players want both teleport and smooth movement, and snap and smooth turning.** Arizona Sunshine shipped with teleport, then added stick movement after players asked ([UploadVR](https://uploadvr.com/arizona-sunshine-locomotion-update/), [Tom's Hardware](https://www.tomshardware.com/news/arizona-sunshine-smooth-locomotion-system,33487.html)). Superhot VR dropped teleporting for room-scale scenes ([Road to VR](https://roadtovr.com/interview-superhot-vr-game-designer-joy-slow-motion-full-body-experience/)). Nexus VR's users: snap turning stays on when smooth is chosen ([post 196](https://devforum.roblox.com/t/needs-maintainer-nexus-vr-character-model-open-source/109055/196)); its log fixes "smooth rotation snapping after inactivity" (2025-02-09).
- *On Roblox:* eased. Roblox's camera has comfort levels a player sets once for every game, vignette and stepped turning among them, since September 2023 ([announcement](https://devforum.roblox.com/t/2594435)), and "your own VR settings will carry over to every game that is using the default playerscripts".
- *Rivet:* nothing. The game keeps Roblox's camera and controls, which carry the player's comfort settings, rather than forking them (pain 42: Nexus VR replaces both, and its log is half camera and movement fixes).

**16. The camera breaks on death.** Nexus VR: "Fix camera getting stuck on death with HeadLocked" ([697e79d](https://github.com/TheNexusAvenger/Nexus-VR-Character-Model/commit/697e79d5db33d4f761b34849a48f0f9ea4bd0425), 2023-09-14), and "Fix camera not updating when character dies" (2021-03-21).
- *On Roblox:* holds (pain 45).
- *Rivet:* already answered: what a life made ends with `until life`.

**17. Frame rate is the first rule.** Roblox's VR guidelines: 72 frames a second on Quest, two images drawn, few raycasts, `Heartbeat` rather than `task.wait`, few semi-transparent parts and SurfaceGuis. Arizona Sunshine's GDC talk was on holding 90 ([GDC Vault](https://www.gdcvault.com/play/1024734/contactUs)). Onward's Quest port "required compromises in the amount of objects and level of details" ([Meta](https://developers.meta.com/horizon/blog/onward-porting-from-pc-vr-to-quest/)); Into the Radius 2's Quest build left out a whole location ([Mixed](https://mixed-news.com/en/into-the-radius-2-has-launched-into-early-access-on-quest-3-how-does-it-run/)).
- *On Roblox:* holds.
- *Rivet:* the speed search, measured once for the game: a client's frame with its hands, and a full server's step.

**18. Roblox's VR changes under a game.** Nexus VR's thread: "the new OpenXR update for Roblox has completely bricked games using this system" ([post 182](https://devforum.roblox.com/t/nexus-vr-character-model-open-source/109055/182)); Roblox replaced OpenVR and OculusVR with OpenXR in June 2023.
- *On Roblox:* holds (pain 67).
- *Rivet:* already answered for what a server runs (`rivet test --roblox --next`). A headset's side can't run through Open Cloud; the platform watch reads Roblox's VR notes.

## Fighting with physics

**19. Physics fights over a network feel bad.** Blade and Sorcery dropped its first, multiplayer design: "high lag with physics made it unsatisfying to fight other players" ([Wikipedia](https://en.wikipedia.org/wiki/Blade_%26_Sorcery), development). Bonelab's makers left multiplayer out; one guess on its forum, "multiplayer is very hard to do without desync issues in physics games" (unconfirmed).
- *On Roblox:* holds. Each client owns its own weapon's physics, so two players' blades meet only as each saw the other a moment ago.
- *Rivet:* nothing; a choice of the game's. It is co-op against enemies the server runs, which each player's hits meet as that player saw them.

**20. Melee needs damage from speed, not from a touch.** Blade and Sorcery found "melee weapons were so satisfying with the physics" ([UploadVR](https://uploadvr.com/blade-and-sorcery-interview/)); Hellsplit's blade "will bounce off a wall" ([VR Grid](https://www.thevrgrid.com/hellsplit-arena/)). A DevForum thread: hands moved by CFrame never fire `Touched` ([3572298](https://devforum.roblox.com/t/vr-hands-wont-detect-touch-events/3572298)); the answer is a radius query.
- *On Roblox:* holds (pain 47).
- *Rivet:* already has the parts: the game measures a blade's speed from its tracked hand, and asks what it passes through with `rivet.hits`.

**21. VTOL VR's controls are grabbed, and the grab is soft.** Its developer, Road to VR ([interview](https://roadtovr.com/vtol-vr-hands-on-developer-interview-paolo-encarnacion/)): once you grab the stick and throttle, a "soft lock" lets your hand drift; the controller's angle at the grab is the stick's neutral.
- *On Roblox:* holds as design.
- *Rivet:* nothing; the game takes a held item's grip from where the hand was when it closed, relative to the item, so nothing snaps. The flight game (plan step 22) shares it.

## What this changes

Three answers join the feature list as Rivet's to give, all in the `input struct`, so a game's VR is written as its other input is (pain 41):

- **Tracked poses** (6, 11, 12, 13, 14): a `CFrame` action with `@track(.RightHand)`, read in the world, with a stand-in without a headset, checked against `@reach` on the server, carried by every press.
- **A VR button beside the gamepad's** (9): `vr: .ButtonR1`.
- **Hands owned by the player and moved by physics** (1 to 5) stay the game's code, on Roblox's movers; if the combined-arms game needs them too, they move into the framework.

Nothing joins the platform watch that isn't there: Roblox's VR changes are release notes it already reads. Pain 41's line in plan.md already names VR.
