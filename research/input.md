# Input on every device: every library in the collection for pain 41

Read on 2026-12-15, for game 19 (Fireflies) and its `input struct`. Pain 41: "Input and screens are fitted to each device by hand: keyboard, gamepad, touch and VR each get their own code, and screens are sized for each." The sort of the projects no pain covered ([pains/new/projects.tsv](pains/new/projects.tsv)) puts 19 projects under it. Three that the census lists under other pains answer it too, and are read again: RbxUtil's Input, Praxis's Input and Nevermore's input key maps. Of the 22, 13 libraries run on game 19's controls, beside the same controls by hand three ways and in Rivet. The other 9 are read, with why.

The answer first:

- **Only Rivet and clack catch both mistakes before the game runs**: an action misspelt where its handler is connected, and an action left without its gamepad key. Rivet says ``` `Net` has no action `swnig` ``` and ``` `swing` has no gamepad button, so a player with a gamepad or on a console can't use it ```. clack's types say both in TypeScript. input-actions catches the misspelling, but takes every device as optional. In Luau, `--!strict` catches the misspelt string with spark and axis; a missing key is caught only where the game's own helper takes it as an argument.
- **Every library hears every device. Three hear the chat too.** All 13 heard the mouse, a gamepad and a keyboard, and the board opened on one device and shut on another. Left at their defaults, Inputter, OmrezKeyBind and GameJoy take a Q typed in the chat for a jar. GameJoy also hears a gamepad swing twice: it takes ButtonR2 as an axis.
- **Hints that follow the device come from Roblox's input actions.** The five versions built on them (by hand, InputContextHandler, combo, input-actions, Rivet) draw `InputActionLabel`. The other 12 write the key's enum name into a label, "MouseButton1", on each change of device.
- **Touch buttons are the game's to make in every library.** Only ContextActionService draws its own, by hand and under Nevermore. Rivet makes them from `touch: "Swing"`, shown only on touch.
- **On Roblox, a swing costs 4.8 µs by hand on UserInputService, 10.6 by hand on Roblox's input actions, and 23.3 in Rivet.** The bench's own floor is 3.8. InputContextHandler costs 10.5, combo 20.6, input-actions 57.3; RbxUtil's and Praxis's Input 6.4 and 6.3. mechanism costs 266 µs and GameJoy 309. spark pays 7.7 µs every frame, input or not; the rest pay 0.9 to 1.6. These are Roblox's slower servers; on its faster ones each takes about half.
- **Rivet sends twice what it needs.** Every library's client sends one call a swing, 14 bytes. Rivet's sends the press and the release, 2 calls and 50 bytes; game 19's server listens for presses only. The fix is the compiler's: send only what the server listens for.
- **mechanism doesn't start as npm installs it today.** It asks for @rbxts/destroyable ^1.0.2; 1.0.10 (2026-05-23) changed how it exports its class, and 1.0.11 gives "attempt to index nil with 'constructor'" at `new InputManager()`. TypeScript says nothing. The bench runs it on 1.0.9.
- **Game code: Rivet's 45 lines are server and client.** The libraries' clients take 51 (mechanism) to 91 (spark), by hand 55 to 82, each with the same 33-line server.
- **Reliability is thin.** Of the 13 run, 4 have tests (spark, GameJoy, Nevermore's key maps, input-actions) and only GameJoy's and Nevermore's run in CI. GameJoy last changed in January 2022. input-actions changes most, 67 commits in the last year.

How it was measured. The job is game 19's controls. Three actions, each on a keyboard or mouse, a gamepad and a touch button:

```
swing:   MouseLeftButton, ButtonR2, a "Swing" button; the server hears each press
jar:     Q, ButtonY, a "Jar" button; the server hears each press
scores:  B, ButtonX, a "Scores" button; the client's board opens and shuts
```

Beside each action, a hint shows its key for the device in hand; the touch buttons show only while the player plays by touch. Each library's version is a file in [bench/input/](bench/input/), written the way its README writes it. The server that hears swing and jar is [bench/input/server.luau](bench/input/server.luau), the same for each but Rivet: it takes 60 calls a second from a player, as Rivet's does. Rivet's version is [bench/input.rivet](bench/input.rivet), at -O1. [bench/input.luau](bench/input.luau) plays a player on each: the probes, what one swing sends, and the times. [bench/input.sh](bench/input.sh) runs it; the output is [bench/input.out](bench/input.out).

A Luau execution task is a server. It has no player, no keyboard and no client. So the client is played by the bench's stand-ins ([bench/stand-in-input.luau](bench/stand-in-input.luau)), on Roblox as off it: UserInputService, ContextActionService, the GUI objects, and Roblox's input actions (`InputContext`, `InputAction`, `InputBinding`, `InputActionLabel`). The enums are Roblox's own. Off Roblox they are a copy of what Roblox printed, which input.sh checks against Roblox each run ("the same as Roblox's, 17 lines"), with the defaults of a new `InputContext`, `InputAction` and `InputBinding`. So a time weighs each library's own Luau on Roblox's VM, beside the same work by hand; what Roblox's engine adds is the same for all. What Roblox's input actions cost on their own is measured apart, below.

A time is the middle of 300 of each step in a run. Off Roblox it is the median of 5 runs, the libraries in turn. On Roblox each library runs 10 times, the libraries in turn, each run a Luau execution task. Roblox's servers for these tasks come in two speeds, about 2.2 times apart: each run first times a fixed loop, which took 28 to 38 µs on the faster servers (24 of the 180 runs) and 52 to 102 on the slower. Every library's times are taken on one speed, so the rows compare: the faster if every library had 3 runs there, or else the slower. In this run the faster servers were rare, so the times are the slower's, 7 to 10 runs a library. For the libraries that ran on both, the slower took 1.97 to 2.34 times as long. A time on Roblox is the median of a library's runs on that speed ([bench/input-merge.py](bench/input-merge.py); every run as it printed is in [bench/input-runs.out](bench/input-runs.out)). "swing" is a mouse press and release with a frame after each; "jar" the same on a gamepad; "unbound" a key no action uses (H); "frame" a frame with no input. The probes gave the same answers in every run, on Roblox and off it.

## Each one

| Library | Built on | What a game writes | Device in hand | Hints | Touch buttons | Q typed in chat |
|---|---|---|---|---|---|---|
| By hand, UserInputService | `InputBegan` | an `if` on the key, per action | `PreferredInput` | by hand | the game's, `Activated` | not heard |
| By hand, ContextActionService | `BindAction` | `BindAction(name, handle, true, keyboard, gamepad)` | `PreferredInput` | by hand | Roblox's own, from `BindAction`'s `true` | not heard |
| By hand, Roblox's input actions | `InputContext`, `InputAction`, `InputBinding` | an action and three bindings each, `Pressed:Connect` | Roblox's | `InputActionLabel` | the game's, a binding's `UIButton` | not heard |
| [Inputter](https://github.com/AdamMillsy/Inputter/tree/92d6a2c04e9305280959bc94b888c9bcc9c8b5b0) | UserInputService | `Inputter.new(name, { Trigger.PRESS({ Input = key }), ... })`, `OnActivated` | `PreferredInput` | by hand | the game's, as a trigger | heard: `IgnoreGameProcessedEvent` is true unless set ([Binding.luau#L25-L27](https://github.com/AdamMillsy/Inputter/blob/92d6a2c04e9305280959bc94b888c9bcc9c8b5b0/src/Binding.luau#L25-L27)) |
| [spark](https://github.com/nezuo/spark/tree/6d54423458cb6398f264d05c3316d6c7284796f9) | UserInputService, read each frame | `Actions.new({ "swing", ... })`, `bindings:bind(name, key, button)`, `actions:update(state)` each frame ([Actions.luau#L167](https://github.com/nezuo/spark/blob/6d54423458cb6398f264d05c3316d6c7284796f9/src/Actions.luau#L167)), `justPressedSignal` | `PreferredInput` | by hand | the game's, `actions:press` | not heard |
| [OmrezKeyBind](https://github.com/omrezkeypie/OmrezKeyBind/tree/e938369eab69503c911cae91ccbfa7e8b479e4bf) | UserInputService | `CreateContexts({ Gameplay = { Swing = { PC = ..., Gamepad = ..., Button = ... } } })`, `BindToActionActivated` | `PreferredInput` | by hand | the game's, as a binding | heard: the handler is given the flag ([init.luau#L614-L620](https://github.com/omrezkeypie/OmrezKeyBind/blob/e938369eab69503c911cae91ccbfa7e8b479e4bf/src/init.luau#L614-L620), [#L104-L106](https://github.com/omrezkeypie/OmrezKeyBind/blob/e938369eab69503c911cae91ccbfa7e8b479e4bf/src/init.luau#L104-L106)) |
| [axis](https://github.com/teakzc/axis-types/tree/88af016090601208b3b81011ee5073807bf8a0c6) | UserInputService, read each frame | `Axis.input({ keyboard, gamepad })` per action, `Axis.update` each frame ([init.luau#L35](https://github.com/teakzc/axis-types/blob/88af016090601208b3b81011ee5073807bf8a0c6/src/init.luau#L35)), `pressed()` | `Axis.device()`, from the last input | by hand | the game's, `hold` and `release` | not heard |
| [RbxUtil Input](https://github.com/Sleitnick/RbxUtil/tree/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/input) | UserInputService | `Mouse.new()`, `Keyboard.new()`, `Gamepad.new()`, `KeyDown` with the flag ([Keyboard.luau#L103-L108](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/input/Keyboard.luau#L103-L108)), an `if` on the key | `PreferredInput.observe` | by hand | the game's, `Activated` | not heard |
| [Praxis Input](https://github.com/MiaGobble/Praxis/tree/2e1d721e0176264643a462fbfe82a079856a2ff7/src/Packages/Input) | UserInputService | as RbxUtil's, which it is "based on" ([init.luau#L1-L5](https://github.com/MiaGobble/Praxis/blob/2e1d721e0176264643a462fbfe82a079856a2ff7/src/Packages/Input/init.luau#L1-L5)) | `PreferredInput.observe` | by hand | the game's, `Activated` | not heard |
| [InputContextHandler](https://github.com/ivasmigins/InputContextHandler/tree/8d1a650c567f32a74b781e40cef5a5daddbfcc67) | Roblox's input actions | `CreateAction(name):AddBinding("Keyboard", key):AddBinding("Gamepad", button):AddTouchBinding("Touch", gui)` ([InputActionHandler.luau#L174-L187](https://github.com/ivasmigins/InputContextHandler/blob/8d1a650c567f32a74b781e40cef5a5daddbfcc67/src/InputActionHandler.luau#L174-L187)), `OnPressed` | Roblox's | `InputActionLabel` | the game's, as a binding | not heard |
| [combo](https://github.com/stardustdtm/combo/tree/b7c9106ce044b9a188194594a4cde4f6753def2a) | Roblox's input actions | the game's actions in the library's own file ([Actions.luau](https://github.com/stardustdtm/combo/blob/b7c9106ce044b9a188194594a4cde4f6753def2a/Combo/Actions.luau#L1-L6), [init.luau#L143](https://github.com/stardustdtm/combo/blob/b7c9106ce044b9a188194594a4cde4f6753def2a/Combo/init.luau#L143)), a one-step sequence per action, `GetSignal(name)` | Roblox's | `InputActionLabel` | the game's, on the action it reaches in `combo._Context`, a private field ([init.luau#L302-L304](https://github.com/stardustdtm/combo/blob/b7c9106ce044b9a188194594a4cde4f6753def2a/Combo/init.luau#L302-L304)) | not heard |
| [Nevermore input key maps](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/inputkeymaputils) | ContextActionService | `InputKeyMapList.new(name, { InputKeyMap.new(mode, keys), ... })`, then `BindActionAtPriority` on what it observes, as its own docs write it ([InputKeyMapList.lua#L11-L34](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/inputkeymaputils/src/Shared/InputKeyMapList.lua#L11-L34)) | `PreferredInput` | by hand, from `GetInputTypesList(mode)` | Roblox's own, from `createRobloxTouchButton()` | not heard |
| mechanism 1.1.2 (@rbxts, [repository](https://github.com/R-unic/mechanism/tree/39b6a97293078291a549dc9f2e615777b1fcf5ed)) | UserInputService | `new StandardActionBuilder(keyboard, gamepad)`, `manager.bind(action)`, `activated.Connect` | `PreferredInput` | by hand | the game's, `Activated` | not heard |
| GameJoy 1.1.4 (@rbxts, [repository](https://github.com/Rimuy/GameJoy/tree/b059474cbaf4d029469a100fb59aa3e0d0790bad)) | UserInputService | `new Context()`, `context.Bind([keyboard, gamepad, tap], act)`: an array is a Union action | `PreferredInput` | by hand | the game's, a `Manual` action it triggers | heard: unless `Process` is set, both are heard ([Context.ts#L61-L62](https://github.com/Rimuy/GameJoy/blob/b059474cbaf4d029469a100fb59aa3e0d0790bad/src/Class/Context.ts#L61-L62), [ActionConnection.ts#L23-L26](https://github.com/Rimuy/GameJoy/blob/b059474cbaf4d029469a100fb59aa3e0d0790bad/src/Class/ActionConnection.ts#L23-L26)) |
| clack 3.1.1 (@rbxts, [repository](https://github.com/Sleitnick/rbxts-clack/tree/d19c72c76d89726bb08e7740da4c879031c4c3f2)) | UserInputService | `new Mouse()`, `new Keyboard()`, `new Gamepad()`, `keyDown.connect` with the flag ([keyboard.ts#L38](https://github.com/Sleitnick/rbxts-clack/blob/d19c72c76d89726bb08e7740da4c879031c4c3f2/src/keyboard.ts#L38)), the keys in a typed table | `observePreferredInput` | by hand | the game's, `Activated` | not heard |
| input-actions 0.7.0 (@rbxts, [repository](https://github.com/Velover/input-actions/tree/025ed95835dac78d999f3444836b4d4d6b02b1ab)) | Roblox's input actions | `InputActions.Schema({ Fireflies: { Actions: { Swing: InputActions.Bool({ KeyboardAndMouse: ..., Gamepad: ... }) } } })` ([Builders.ts#L336](https://github.com/Velover/input-actions/blob/025ed95835dac78d999f3444836b4d4d6b02b1ab/src/InputActions/Builders.ts#L336)), `actions.Swing.Pressed.Connect` | `PreferredDevice` | `InputActionLabel` | the game's, `AttachButton` ([Types.ts#L1105](https://github.com/Velover/input-actions/blob/025ed95835dac78d999f3444836b4d4d6b02b1ab/src/InputActions/Types.ts#L1105)) | not heard |
| **Rivet** | Roblox's input actions, made by the compiler | `input struct Net { @keys(.MouseLeftButton, .ButtonR2, touch: "Swing") swing: bool }`, `on Net.swing.Pressed \|player\|` on the server | Roblox's | `InputActionLabel(InputAction: Net.swing)` | Rivet's, made from `touch:`, shown only on touch | not heard |

Every version heard the mouse, the gamepad and the keyboard, and the scores board opened on one device and shut on another; every touch button a version makes was drawn on touch and not on a keyboard, and a tap on it was heard (off Roblox, where a button's events can be fired). ContextActionService made its own three, by hand and through Nevermore. Two answers differ:

- **GameJoy hears a gamepad swing twice.** It takes ButtonR2, a trigger, as an axis ([TypeChecks.ts#L65-L70](https://github.com/Rimuy/GameJoy/blob/b059474cbaf4d029469a100fb59aa3e0d0790bad/src/Util/TypeChecks.ts#L65-L70)), and an axis action fires on each change ([AxisAction.ts#L36-L41](https://github.com/Rimuy/GameJoy/blob/b059474cbaf4d029469a100fb59aa3e0d0790bad/src/Actions/AxisAction.ts#L36-L41)): pressed, then let go.
- **A hint by hand reads "MouseButton1" and "ButtonR2".** Each version not built on Roblox's input actions writes the enum's name into a TextLabel when the device changes. `InputActionLabel` draws Roblox's own picture of the key or button for the device in hand.

## Before it runs

Two mistakes, each in its own copy of each version ([bench/input-checks.py](bench/input-checks.py)): swing misspelt as `swnig` where its handler is connected, and swing left without its gamepad key. Luau versions go to luau-lsp 1.71.0 with Roblox's types and a sourcemap that mounts each library, as written (no mode line) and with `--!strict`. The roblox-ts versions go to roblox-ts 3.0.0, Rivet's to its compiler. A mistake is caught when the checker says something new.

| Version | `swnig`, as written | `swnig`, strict | No gamepad key, as written | No gamepad key, strict |
|---|---|---|---|---|
| By hand, UserInputService | no | no | no | no |
| By hand, ContextActionService | no | no | no | no |
| By hand, Roblox's input actions | `Unknown global 'swnig'` | the same | no | `Argument count mismatch`: the game's own helper takes three |
| Inputter | `Unknown global 'swnig'` | the same | no | `Argument count mismatch`, the game's helper |
| spark | no | ``Expected this to be '"jar" \| "scores" \| "swing"', but got '"swnig"'`` | no | no |
| OmrezKeyBind | no | no | no | no |
| axis | no | `Key 'swnig' not found in table 'inputs'` | no | no |
| RbxUtil Input | no | no | no | no |
| Praxis Input | no | no | no | no |
| InputContextHandler | nothing to misspell: the handler is given with the keys | | no | `Argument count mismatch`, the game's helper |
| combo | no | no | no | no |
| Nevermore input key maps | no | no | no | `Argument count mismatch`, the game's helper |
| mechanism | nothing to misspell | | TS2554 `Expected 4 arguments, but got 3`, the game's helper | |
| GameJoy | nothing to misspell | | TS2554, the game's helper | |
| clack | TS2367 ``the types '"Swing" \| "Jar" \| "Scores"' and '"Swnig"' have no overlap`` | | TS2339 ``Property 'gamepad' does not exist on type '{ keyboard: MouseButton1; } \| ...`` | |
| input-actions | TS2551 ``Property 'Swnig' does not exist on type ...`` | | no: a device is optional | |
| **Rivet** | ``` `Net` has no action `swnig` ``` | | ``` `swing` has no gamepad button, so a player with a gamepad or on a console can't use it ``` | |

A missing gamepad key is caught by a library only in clack, whose table type ties each action's keys together. Everywhere else it is caught, when it is, because the version's own helper (`control(name, keyboard, gamepad)`) takes the key as an argument: that is the game's code, not the library's. The Luau versions that name an action by a local variable catch a misspelt one as an unknown global; spark and axis catch a misspelt string only under `--!strict`. Nevermore's modules come through its loader, `require("InputKeyMap")`, which luau-lsp can't follow: each is `any`, so `local n: number = Maid.new()` passes without a word.

## Speed

Each step on Roblox, in µs, the median of the runs on the slower servers; off Roblox, interpreted at -O2, for comparison. "Nothing" is the floor: the bench's stand-ins pressing a key that no code hears. "setup, once" is the client's start, in µs. Lines are the version's client without blank lines, comments or the bench's own lines, beside the 33-line server they share; Rivet's 45 are its server and client both, and combo's 5 more are its actions file.

| Version | swing | jar | unbound | frame | setup, once | swing, off Roblox | frame, off Roblox | lines, client (+ 33 server) |
|---|---|---|---|---|---|---|---|---|
| Nothing (the bench's floor) | 3.82 | 3.95 | 4.18 | 0.88 | 3 | 3.82 | 0.74 |  |
| By hand, UserInputService | 4.80 | 6.52 | 6.20 | 0.87 | 81 | 5.06 | 0.76 | 82 |
| By hand, ContextActionService | 5.98 | 7.47 | 6.31 | 0.90 | 55 | 5.94 | 0.77 | 55 |
| By hand, Roblox's input actions | 10.60 | 10.93 | 5.16 | 0.91 | 112 | 7.87 | 0.75 | 66 |
| Inputter | 26.02 | 27.12 | 9.25 | 0.91 | 303 | 12.66 | 0.76 | 64 |
| spark | 24.71 | 32.16 | 26.54 | 7.74 | 246 | 46.56 | 19.32 | 91 |
| OmrezKeyBind | 8.48 | 11.11 | 8.18 | 1.15 | 172 | 8.31 | 1.01 | 66 |
| axis | 10.93 | 11.79 | 10.61 | 1.64 | 128 | 10.52 | 1.36 | 79 |
| RbxUtil Input | 6.38 | 8.41 | 7.95 | 0.92 | 208 | 6.26 | 0.77 | 87 |
| Praxis Input | 6.29 | 8.27 | 7.84 | 0.92 | 226 | 6.27 | 0.79 | 87 |
| InputContextHandler | 10.52 | 11.67 | 5.13 | 0.90 | 277 | 8.02 | 0.76 | 55 |
| combo | 20.55 | 20.95 | 5.60 | 1.04 | 257 | 12.81 | 0.83 | 55 + 5 |
| Nevermore input key maps | 6.58 | 9.18 | 8.04 | 0.90 | 5248 | 6.11 | 0.78 | 83 |
| mechanism | 265.98 | 333.66 | 323.76 | 1.00 | 426 | 62.45 | 0.83 | 51 |
| GameJoy | 308.91 | 311.82 | 15.04 | 1.03 | 6405 | 155.57 | 0.85 | 52 |
| clack | 12.61 | 16.45 | 12.67 | 0.93 | 348 | 7.83 | 0.77 | 74 |
| input-actions | 57.26 | 61.80 | 9.63 | 0.95 | 1208 | 21.86 | 0.79 | 54 |
| **Rivet** | 23.27 | 25.98 | 5.71 | 0.95 | 265 | 13.26 | 0.76 | 45, with the server |

Within one base the rows compare fairly. Across bases, part of the gap is the stand-ins': on Roblox the input actions are the bench's, written in Luau, as UserInputService's events are. What Roblox's own `InputAction:Fire` costs is below: 0.5 to 1.0 µs, on a slower server.

- **Thin wrappers cost little.** RbxUtil's and Praxis's Input add 1.5 to 1.6 µs to a swing by hand on UserInputService, once a press. InputContextHandler costs no more than Roblox's input actions by hand.
- **Rivet's swing costs 12.7 µs more than the same input actions by hand.** It sends twice, the press and the release, and its server checks each call: its kind, and 60 a second.
- **Reading every frame costs every frame.** spark updates its actions each frame ([Actions.luau#L167](https://github.com/nezuo/spark/blob/6d54423458cb6398f264d05c3316d6c7284796f9/src/Actions.luau#L167)): 7.7 µs a frame with no input, against 0.88 for the floor, about 0.46 ms a second at 60 frames. axis reads each frame too, for 1.64.
- **mechanism looks every key up by name.** For each bound key on each input it compares the key's name with each of Roblox's 296 KeyCodes, from `Enum.KeyCode:GetEnumItems()` ([common.ts#L72-L74](https://github.com/R-unic/mechanism/blob/39b6a97293078291a549dc9f2e615777b1fcf5ed/src/common.ts#L72-L74), [standard-action.ts#L66-L68](https://github.com/R-unic/mechanism/blob/39b6a97293078291a549dc9f2e615777b1fcf5ed/src/standard-action.ts#L66-L68)): 324 µs for a key no action uses.
- **GameJoy runs each press through Promises.** A press makes a `Promise` with a timeout ([Action.ts#L57-L62](https://github.com/Rimuy/GameJoy/blob/b059474cbaf4d029469a100fb59aa3e0d0790bad/src/Actions/Action.ts#L57-L62)), and its queue calls the handler inside `Promise.try` ([ActionQueue.ts#L51-L60](https://github.com/Rimuy/GameJoy/blob/b059474cbaf4d029469a100fb59aa3e0d0790bad/src/Class/ActionQueue.ts#L51-L60)). Its start takes 6.4 ms, the longest; Nevermore's takes 5.2 ms.

## What one swing sends

Every library's client sends one remote call with nothing in it, 14 bytes as the bench weighs a call ([bench/README.md](bench/README.md)): the game's `Swing:FireServer()`. Rivet's sends two calls of 25 bytes, 50 in all: the press and the release, each the action's number and its state, `remote:FireServer(1, true)` then `remote:FireServer(1, false)`. language.md: "Each client sends the server each change." The server may read `Net.of(player).swing` at any time; game 19's only listens for presses.

Since 2026-12-15 (decisions.md, "An `input struct` sends what the server hears, and no more"), Rivet's client sends what the game's server reads of each action: game 19's sends each press alone, one call of 14 bytes on its own remote, `input Net.swing`. Run again by input.sh's steps for nothing, by hand on Roblox's input actions and Rivet ([bench/input-sends.out](bench/input-sends.out)), a swing on Roblox costs 11.2 µs in Rivet, against 17.1 before and 9.4 to 10.0 by hand in the same runs, on the faster servers. The tables above are as first measured.

## Roblox's own input actions

[bench/input-ias.luau](bench/input-ias.luau) asks a server of the test place, 2026-12-15:

| Question | Roblox's answer |
|---|---|
| Two bindings on one action: a down, b down, a up | the state is `false`; events `Pressed`, `Released`: the last change wins |
| A handler, right after `InputAction:Fire(true)`, and after a wait | not run yet, then run: handlers are deferred |
| A `BindableEvent`'s handler, the same | not run yet, then run |
| Presses with the context's `Enabled` false | 0 |
| Presses with the context outside the game (`Parent` nil) | 1, through `Fire` |
| An `InputActionLabel` and a `UIButton` binding made on a server | both made |
| `ContextActionService:BindAction` on a server | an error: "ContextActionService:BindAction can only be called from a local script" |
| UserInputService on a server | connects; the last input is `MouseMovement`, a keyboard and a mouse are said to be there, preferred input `KeyboardAndMouse` |
| What `Fire` costs | 0.47 to 1.01 µs a call; 1,000 handlers run 0.48 µs apart (three rounds, on a slower server) |

Two follow for the bench. Roblox runs a `BindableEvent`'s handlers deferred, so @rbxts/signal, which GameJoy uses and which fires a real `BindableEvent`, runs nothing inside the bench's moment; the stand-in `BindableEvent` defers its handlers too, into the bench's queue. A Luau execution task's server says `game:IsLoaded()` is false. roblox-ts's runtime, on a client, waits for `game.Loaded` while it is (roblox-ts 3.0.0's `include/RuntimeLib.lua`, lines 25 and 26), and the bench plays a client, so mechanism and GameJoy waited until the task timed out. A player's client has loaded the game, and the stand-in says so.

## What Rivet takes

`input struct` takes what the libraries built on Roblox's input actions agree on, and adds the two checks none makes together:

- **Roblox's input actions under it,** as InputContextHandler, combo, input-actions and iasy (read below) build on them: `InputActionLabel` draws the hint for the device in hand, and Roblox ties an action's bindings together.
- **One declaration names every device.** input-actions' `Schema` and iasy's `binding_schema` are the same shape. A missing device is a compile error in Rivet; input-actions and iasy take it as optional.
- **Names checked by the compiler.** `Net.swnig` is a compile error, as `actions.Swnig` is in input-actions and clack's typed keys are in TypeScript.
- **Its own touch buttons,** shown only on touch. Every library but ContextActionService leaves them to the game.
- **The chat is not heard,** as with Roblox's input actions and 10 of the 13 libraries left at their defaults.

It costs more than most on the wire. Fixing that is a compiler change, which this thread doesn't make: send only the changes the server listens for. In game 19 that is presses alone, one call a swing; an action the server reads with `Net.of(player)` or `StateChanged` would still send each change.

Two of Roblox's own plans touch it ([platform/roblox.md](../platform/roblox.md), [platform/roblox-coming.md](../platform/roblox-coming.md)). Under Server Authority, input is read through `InputAction`, and a `ControlState` instance "for replicating Inputs from Client -> Server reliably" is Pending in release 749: when it is live, `input struct` could ride on it in place of its own remote. And Roblox's roadmap lists the input action label for early 2027; a server of the test place made an `InputActionLabel` on 2026-12-15, but how it draws on a client is not checked here.

## Read, not run

| Project | What it is | Why not run |
|---|---|---|
| [iasy](https://github.com/hephaistic/iasy/tree/ccc26bd882e3363ed80fcee247b125ad7f51d017) | a schema of contexts, actions and `{ keyboard, gamepad, mobile }` bindings over Roblox's input actions ([iasy.luau#L52](https://github.com/hephaistic/iasy/blob/ccc26bd882e3363ed80fcee247b125ad7f51d017/iasy.luau#L52)); a Bool action with no mobile binding gets one ([#L59](https://github.com/hephaistic/iasy/blob/ccc26bd882e3363ed80fcee247b125ad7f51d017/iasy.luau#L59)) | no license: only counted. The closest in the collection to `input struct`; its keys are optional |
| [TouchScreenJoysticks](https://github.com/Bytebit-Org/roblox-TouchScreenJoysticks/tree/5fb7c0849f0d153837397dd083cafaf3c13d69c3) | on-screen sticks for touch | game 19 has no stick; a Rivet `Vector2` uses Roblox's own thumbstick on touch |
| [input_src](https://github.com/pankiikust/input_src/tree/c2c53d59dd2a6f8ca1c4dafadc7ec29a9be1887c) | mobile controls in place of ContextActionService's touch buttons | the same: sticks and buttons drawn by the library; game 19's buttons are each version's own |
| [ControllerCursorTS](https://github.com/DanzLua/ControllerCursorTS/tree/d3be5ef50067ef4c23977a4b554aab6e2e71320e) | a cursor moved by a gamepad's stick over screens | game 19 has no menu to point at |
| [strokescale](https://github.com/hpenney2/strokescale/tree/da51e0db42ae5a3004d623683b65fbaa1dc98a65) | scales a `UIStroke`'s thickness with the screen's width | the screens half of pain 41, and the only project in the collection on it; game 19 has no stroke |
| [VRLib](https://github.com/raphtalia/VRLib/tree/b6c74d0d6fd2216ac7b0683f645abe8bcc6b9ae0) | VR hardware, made for the Quest 2 | no VR in game 19, and none on a server |
| [Nexus VR Character Model](https://github.com/TheNexusAvenger/Nexus-VR-Character-Model/tree/c6e3ad0a2213539460d14f00282f1ad0160e957a) | replaces the character's controls and camera in VR | the same |
| [MasVibrate](https://github.com/WunderMaschine/MasVibrate/tree/9901c3755666ed975849323a4dc081be4cdf8d01) | gamepad vibration with patterns | game 19 doesn't vibrate |
| [EasyVibration](https://github.com/WunderMaschine/EasyVibration/tree/f1993c6c18763e005ded81b527415e09fbd4c8e1) | gamepad vibration, small or large motor | no license, and no vibration in game 19 |

Nevermore's `scoredactionservice`, which picks one action a frame among those bound to the same key, is read for the same reason: no two of game 19's actions share a key.

## Reliability

From [scripts/reliability.py](scripts/reliability.py), each at the commit read. "CI runs tests" is the census's test: "yes" for a workflow that names a test tool, "no" for workflows that name none, "none" for no workflow.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [Inputter](https://github.com/AdamMillsy/Inputter) | 770 | 0 | MIT | 2025-07-06 | 0 | 3 | 4 of 62 | yes, but none: see below |  |  |
| [spark](https://github.com/nezuo/spark) | 1,355 | 410 | MIT | 2025-06-24 | 0 | 2 | 13 of 65 | none |  |  |
| [OmrezKeyBind](https://github.com/omrezkeypie/OmrezKeyBind) | 648 | 0 | MIT | 2025-12-06 | 0 | 1 | 0 of 100 | none |  |  |
| [axis](https://github.com/teakzc/axis-types) | 424 | 0 | MIT | 2026-02-11 | 6 | 1 | 3 of 6 | none |  | 58 |
| [RbxUtil Input](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/input) (`modules/input`) | 915 | 0 | MIT | 2025-11-06 | 0 | 5 | 3 of 25 | yes, but none: see below |  |  |
| [Praxis Input](https://github.com/MiaGobble/Praxis/tree/2e1d721e01/src/Packages/Input) (`src/Packages/Input`) | 548 | 0 | MIT | 2026-09-17 | 9 | 3 | 1 of 9 | no |  |  |
| [InputContextHandler](https://github.com/ivasmigins/InputContextHandler) | 770 | 0 | MIT | 2026-10-01 | 3 | 2 | 4 of 8 | none |  |  |
| [combo](https://github.com/stardustdtm/combo) | 466 | 0 | MIT | 2026-07-25 | 16 | 1 | 1 of 16 | none |  |  |
| [Nevermore inputkeymaputils](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/inputkeymaputils) (`src/inputkeymaputils`) | 1,405 | 96 | MIT | 2026-12-11 | 111 | 6 | 36 of 368 | yes |  |  |
| [Nevermore inputmode](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/inputmode) (`src/inputmode`) | 874 | 0 | MIT | 2026-12-11 | 57 | 5 | 23 of 239 | yes |  |  |
| [Nevermore scoredactionservice](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/scoredactionservice) (`src/scoredactionservice`) | 596 | 1,516 | MIT | 2026-12-11 | 103 | 4 | 29 of 349 | yes |  |  |
| [mechanism](https://github.com/R-unic/mechanism) | 476 | 0 | ISC (package.json) | 2025-06-23 | 0 | 1 | 3 of 25 | none |  | 129 |
| [GameJoy](https://github.com/Rimuy/GameJoy) | 1,639 | 281 | MIT | 2022-01-27 | 0 | 2 | 33 of 130 | yes |  | 166 |
| [clack](https://github.com/Sleitnick/rbxts-clack) | 1,036 | 0 | MIT | 2022-11-02 | 0 | 1 | 1 of 17 | none |  | 190 |
| [input-actions](https://github.com/Velover/input-actions) | 9,027 | 30,196 | MIT | 2026-10-26 | 67 | 2 | 44 of 177 | none |  | 331 |
| [iasy](https://github.com/hephaistic/iasy) | 160 | 0 | none | 2025-11-03 | 0 | 1 | 1 of 10 | none |  |  |
| [TouchScreenJoysticks](https://github.com/Bytebit-Org/roblox-TouchScreenJoysticks) | 639 | 1,573 | MIT | 2022-04-04 | 0 | 4 | 10 of 110 | yes |  | 155 |
| [ControllerCursorTS](https://github.com/DanzLua/ControllerCursorTS) | 166 | 0 | ISC (package.json) | 2020-04-23 | 0 | 2 | 0 of 5 | none |  | 47 |
| [input_src](https://github.com/pankiikust/input_src) | 1,393 | 0 | MIT | 2025-09-09 | 0 | 1 | 0 of 35 | none |  |  |
| [strokescale](https://github.com/hpenney2/strokescale) | 257 | 0 | ISC (package.json) | 2022-03-11 | 0 | 1 | 0 of 2 | none |  | 23 |
| [VRLib](https://github.com/raphtalia/VRLib) | 1,797 | 0 | MIT | 2022-06-18 | 0 | 1 | 3 of 22 | no |  | 115 |
| [Nexus VR Character Model](https://github.com/TheNexusAvenger/Nexus-VR-Character-Model) | 4,166 | 520 | MIT | 2025-06-05 | 0 | 4 | 71 of 308 | yes |  |  |
| [EasyVibration](https://github.com/WunderMaschine/EasyVibration) | 59 | 0 | none | 2025-01-16 | 0 | 2 | 0 of 5 | none |  |  |
| [MasVibrate](https://github.com/WunderMaschine/MasVibrate) | 515 | 0 | MIT | 2025-01-19 | 0 | 2 | 0 of 19 | none |  |  |

Inputter's "yes" is its release workflow's `lune run`, a build script, and RbxUtil's test job is commented out: neither runs tests. Of the 13 run, 4 have tests: spark, GameJoy, Nevermore's key maps, and input-actions, in a test place that no CI runs. Only GameJoy's and Nevermore's run in CI.

## So

`input struct` holds up. Of the 18 versions, it is the only one that catches both mistakes before the game runs and draws its own touch buttons, and it hears what the best libraries hear, chat left out. Its game code is the shortest by 39 lines.

One change for the compiler, from here: send only the changes the server listens for. Game 19 would send one call a swing, as every library does.

What the libraries have that no Rivet game has asked for, so nothing is built for it: a player's own keys (spark's [Rebind.luau#L8](https://github.com/nezuo/spark/blob/6d54423458cb6398f264d05c3316d6c7284796f9/src/Rebind.luau#L8), input-actions' rebinding menu, [InputActions.ts#L121](https://github.com/Velover/input-actions/blob/025ed95835dac78d999f3444836b4d4d6b02b1ab/src/InputActions/InputActions.ts#L121), iasy's `wait_for_rebind`, [iasy.luau#L174](https://github.com/hephaistic/iasy/blob/ccc26bd882e3363ed80fcee247b125ad7f51d017/iasy.luau#L174), and Nevermore's `rebindable`, [InputKeyMapList.lua#L91](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/inputkeymaputils/src/Shared/InputKeyMapList.lua#L91)); sequences of presses (combo); vibration; VR; and screens sized for each device, where the collection has only strokescale.
