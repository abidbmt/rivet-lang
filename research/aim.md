# Aiming on every device

What the collection and Roblox give for "where does the player aim", read for the `Aim` action (decisions/2026-12-15-0725-an-aim-says-where-a-press-aims.md). The libraries are the 22 of pain 41 that [input.md](input.md) read, at its commits, with Nevermore's ray utilities and the one crosshair library in the collection (research/pains/new/projects.tsv) beside them. None of it is a decision about Anvil.

## What games do today

Eight of Anvil's games aimed with `mouse.Hit.Position` or `mouse.Target` after an `input struct` press. Roblox's docs say what that gives on each device (Roblox/creator-docs, main at f1ece7cb, read 2026-12-12):

| | `Mouse.Hit` after a press |
|---|---|
| Keyboard and mouse | the point under the mouse: a ray from the camera through it, 1,000 studs long, past the player's own character (`Mouse.yaml`, `Hit`, `Target`) |
| Gamepad | where a mouse that isn't there last was: the DevForum threads on console aiming (159434, 69737, 3078772, 2984349) find it off the middle, and aim through the middle of the screen instead |
| Touch | the last tap, which a touch button is not: a press of the button aims where the finger was before it |

## The libraries

| Library | Commit | What it gives for aiming |
|---|---|---|
| RbxUtil, `Input.Mouse` | 5437776752 | `GetRay`, `Raycast` and `Project` through `GetMouseLocation` and `ViewportPointToRay`, 1,000 studs; `Touch` passes `TouchTapInWorld` on. The mouse alone. |
| Praxis, `Input` | 2e1d721e01 | RbxUtil's `Mouse` and `Touch`, the same code. |
| clack | d19c72c76d | RbxUtil's `Mouse` in TypeScript, 1,000 studs. |
| Nevermore, `InputObjectRayUtils` | 3e652188c5 | a ray from an input object, the mouse, a screen or a viewport point, 1,000 studs, and rings of rays around one. No device is picked. |
| input-actions | 025ed95835 | Roblox's `ViewportPosition` actions: the mouse or a touch, never a gamepad. |
| iasy | ccc26bd882 | the same. |
| InputContextHandler | 8d1a650c56 | which pointer moved last, by index. No point in the world. |
| ControllerCursorTS | d3be5ef500 | a cursor a gamepad moves over the screen's buttons. Not the world. |
| CrosshairModule | f5d9bfa645 | a crosshair drawn in the middle of the screen; no ray. CC BY-NC-ND: read, not copied. |
| Inputter, spark, OmrezKeyBind, axis, combo, mechanism, GameJoy, input_src, TouchScreenJoysticks | input.md's | nothing for aiming. |

None gives a point in the world for a gamepad, and none picks the ray by the device in hand. Every one that casts a ray casts it 1,000 studs from the camera, as `Mouse.Hit` does, and through `ViewportPointToRay` for the mouse; Nevermore uses `ScreenPointToRay` for a screen point, as a touch's position is (`TouchTapInWorld`, `UserInputService.yaml`).

Speed is not compared: each answer is one raycast a press, the same in all of them. Their reliability is input.md's.

## Roblox's own input actions

`InputActionType.ViewportPosition` binds the mouse's and a touch's position, and no gamepad one (`InputActionType.yaml`). An `InputBinding` whose `Type` is `Scriptable` takes its state from `Fire()` alone, and fires the action's `Pressed` and `Released` as a key would, while the action and its context are enabled (`InputBinding.yaml`, `Fire`; `InputBindingType.yaml`). `UserInputService.TouchTapInWorld` fires for a tap on the world with whether the screen's buttons took it, `processedByUI` (`UserInputService.yaml`).

## On a real server

`python3 research/bench/aim-probe.py` runs Anvil's client code for an `Aim` (runtime.rs, `INPUT_AIM`) on a server of the test place, which has no player and no screen ([aim-probe.out](bench/aim-probe.out), 2026-12-15): a Scriptable binding's `Fire(true)` and `Fire(false)` reach the game once, with the point and part the tap's ray met; `PreferredInput` reads `KeyboardAndMouse` there, and `GetMouseLocation` gives -10000, -10000, so a server's own aim is meaningless, as expected; a ray at the sky ends 1,000 studs out, with no part. What a phone, a gamepad and a mouse do is the owner's to play.
