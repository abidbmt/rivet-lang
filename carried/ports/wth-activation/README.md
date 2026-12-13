# Port: Welcome To Hell's activation, and its networking read as a bar

[Welcome To Hell's proof of concept](https://github.com/welcomestohell/wth-poc) (zlib, Team Fireworks, 2025, commit `58ad4779ea`), the engine of a tower game kept open as an archive. Picked in [../../../research/real-code/](../../../research/real-code/README.md) as the one modern licensed game the scan found; this is its queue row `port-wth-activation`, ported 2026-12-13 on main `1f568d85`, Luau 0.750. Nothing here decides anything about Rivet (rule 2): it is evidence of where Rivet hurts on code someone else wrote. As the zlib license asks: the Rivet files are altered versions, not the original, which is in [original/](original/) unchanged.

**The result in one line.** The port prints the original's 96 lines at every level of Luau's and of Rivet's, and runs level with it or ahead. Rivet hurt in 15 kinds of place. The worst: Rivet compiles the original's one real bug without a word.

## The files

| File | What it is |
|---|---|
| [original/](original/) | `kit/std/activation.luau`, with what it calls: `touch.luau`, `character.luau` and `attributes/`, unchanged, with the project's `LICENSE.md`. In `original/packages/`, the two packages it names, from npm, unchanged with their licenses: `@rbxts/trove` 1.3.0 (MIT) and `@rbxts/t` 3.2.1 (ISC). In `original/net/`, `src/game/server/net.luau`, the Luau Blink 0.17.2 wrote, and `game.blink`, what it was written from |
| [activation.rivet](activation.rivet) | The port: activation, the attributes and touch checks it reads, the Trove it uses (Rivet can't use a package), and the game's side. Each line that is not the original's line for line carries a mark, listed below |
| [button.luau](button.luau) | The game's side for the original: a button pressed as the kit's Button script presses one (`kit/scripts/Core/Gameplay/Button`), its sound, tween and glow left out. The port writes the same at its end |
| [roblox.luau](roblox.luau) | A stand-in for the Roblox activation uses: instances with attributes, signals, click detectors, prompts, input, a local player with a character, `typeof`, a clock for `task.delay`, and the tower of 14 parts, one for each way of switching on and each corner |
| [play.luau](play.luau), [expected.out](expected.out), [activation.luau](activation.luau) | Nine seconds of play: touches by the player's foot and by a brick, prompts triggered by the player and by another, clicks, keys, a part switched on late, a part destroyed while pressed. What both print, and the Luau the compiler writes |
| [assemble.py](assemble.py) | Puts the original together on the same stand-in: each file inside a function, found by the path it requires |
| [bench.luau](bench.luau), [bench.py](bench.py), [bench.out](bench.out) | The timed play |
| [net/](net/) | The networking read, below |

`python3 tools/test.py wth-activation` plays the port at every level of Rivet's and Luau's, with the stage switches, and the original at every level of Luau's; each prints `expected.out`. `python3 tests/ports/wth-activation/net/run.py` runs the networking read (it is run by `tools/test.py` too).

## Same output

The port printed the original's 92 lines once Trove's clean read a removed key as the original reads a cleaned trove (item 3). The play shows two things the original does that the port keeps, since it does what the original does:

- **Pressing E never switches KeyPad on.** `inputObject == activation.ActivationKeyCode(instance)` compares an `InputObject` with an `Enum.KeyCode`; they are never equal, so the `KeyCode` way of switching on does nothing. The line wants `inputObject.KeyCode`. Rivet compiles it too (item 6).
- **A trove grows each time a part is switched off and on.** `activationTrove = activationTrove:clean()` cleans the old trove but leaves it in its parent's list, so a part toggled 5,000 times holds 5,000 empty troves until it is destroyed. The port holds the same records in its pool.

## Speed

`python3 tests/ports/wth-activation/bench.py 7`, Luau 0.750, seven processes each, taking turns. 100,000 rounds: a brick touches a pad and the foot touches a pad that does not take it, every tenth round a press, every fourth a part switched on or off. The share is the original's middle time over the port's; above 100% the port is faster.

| | Original | Port | Share |
|---|---|---|---|
| Interpreted (-O2) | 636.2 ms | 567.4 ms | 112.1% [91.3%, 126.2%] |
| Native (-O2 --codegen) | 661.8 ms | 545.1 ms | 121.4% [97.6%, 137.0%] |

Level, the port likely ahead; both intervals reach below 100%. Most of the time is the stand-in's (signals, a thread per handler), the same in both. The original reads each attribute through a metatable's `__call`, then `t`'s check function; the port reads it in line. No careful hand form was written, since the port is not slower (research/real-code, "How a port runs", step 4).

## Size

The original's activation is 174 lines of code (comments and blank lines left out); the port's is 127. Beside it, the port writes 44 lines of Trove and 33 of attributes and touch checks that the original takes from packages and modules.

## Where Rivet hurt

Each with the original's line and the port's, the count of lines it touched, and where it went in [the queue](../../../sketch/queue.md).

**1. No type for a function** (`[fn-type]`, 5 lines, and the shape of the file). The callback `onActivated` is taken as `any` and called with no check. The frozen table of behaviour records, each with a `predicate` and an `implement` function, is a `match` on the name with a function for each arm. A trove's function to call is `Run(run: any)`.

```diff
- onActivated: (trove: trove.Trove, instance: T) -> ()
+ whenActivated: any
```

Queue: evidence on stage 4 (it finishes area 6, functions), the third port to meet it.

**2. A package can't be used** (`[package]`, 9 lines). Trove is written in the port, 44 lines; each `trove:add(x)` is `add(trove, Thing(instance = x))`, each `trove:connect(signal, f)` is `add(trove, Link(connection = signal.Connect(f)))`. Queue: evidence on stage 4, the second port after simple-game.

**3. A tree of troves is a pool and keys, and a key outlives its record** (`[one owner]`, 4 lines). Pool-key's one owner: each trove is a record in `troves`, and a parent holds keys. When a parent cleans a child, the port takes the child out of the pool. A button's `task.delay` still holds the key and cleans it two seconds later; `troves[key]` then stops, where the original cleans an empty table. The port's first run, before it tested `troves.has(trove)` first:

```
error: removed: troves[trove] reads a record its pool no longer holds (activation.rivet:42)
```

Queue: evidence on pool-key's mark under "Worth going back?".

**4. A walk can't call what changes the pool** (`[lent]`, 1 line). `clean` walks its list and cleans each child, which changes `troves`. The compiler refuses the walk; the port walks by place. The trove's `cleaning` flag already keeps the list from changing. Queue: evidence on the same mark.

**5. No read of a text, a bool or an enum item from outside** (`[read]`, 4 lines). `GetAttribute` gives `unknown`; only `int(…)` and `number(…)` read it. So `ActivationBehavior` stays `unknown` and is met by a `match` on texts, `ActivationKeyCode` stays `unknown`, and its `EnumType` is read as `value["EnumType"]`, past every check. And `number(value)` stops on NaN or ±inf, where the original's `t.numberPositive` gives nil for NaN and takes `inf`. Queue: No stage needs it yet, new: reading a text, a bool or an enum item from outside.

**6. `==` between two types that are never equal compiles** (`[never-equal]`, 1 line). The original's bug, kept:

```
if not gameProcessed and inputObject == activationKeyCode(instance)   -- InputObject == Enum.KeyCode?: always false
```

Rust refuses `==` between two types. Rivet compiles it with the key typed `unknown`, as here, and typed `Enum.KeyCode?` too (tried on main `1f568d85`). Queue: Can run now, new row `never-equal`.

**7. An unknown method of a list or a map compiles to a call of nil** (`[list]`, 1 line). `xs.push(1)`, `xs.clear()` and `m.whatever()` compile with no error and fail in Luau with "attempt to call a nil value", no Rivet line. The port writes `table.clear`. Refused at compile time since 2026-12-13 (list-methods, `tests/types/collection-call-refused.rivet`).

**8. A `let` given its value later is not built** (`[late-let]`, 5 lines). The original's `local detect` is given its value in three arms; each is a function of its own with a `return` in each arm, twice. Queue: No stage needs it yet, new.

**9. A class tested, then taken, checks twice** (`[narrow]`, 5 lines). `instance:IsA("ProximityPrompt")` tells the compiler nothing, so `instance as ProximityPrompt` writes the `IsA` again. Queue: evidence on the waiting item "How `as` is spelt", as in simple-game.

**10. A parameter can't share a function's name** (`[name]`, 1 line). The original's `activation.onActivated` takes a parameter `onActivated`; in one Rivet file both are the file's names, so the parameter is `whenActivated`. Queue: evidence on stage 4 (modules give each its own namespace).

**11. `Instance.new` gives a value of no type** (`[new]`, 2 lines). Queue: evidence on stage 6, as in simple-game.

**12. Attributes are read by name, untyped** (`[attribute]`, 2 lines). The original declares each attribute once with its check and default, `Attribute("Activatable", t.boolean, false)`, and reads it with `Activatable(instance)` and `Activatable:changed(…)`. The port writes a function for each and names the attribute again in `GetAttributeChangedSignal("Activatable")`. Queue: evidence on stage 3's item on a value from an attribute.

Three more from the networking read, below: **13** a kind's case has no name as text (`[case-name]`), and the compiler's help suggests a form it refuses; **14** an `UnreliableRemoteEvent` can't say what it carries, even from the server (`[unreliable]`); **15** a request answered by hand (`[invoke]`).

**Where the port reads better.** A misread attribute can't reach the game as a wrong type: `activatable` is a `bool`, `maxActivationDistance` a `number?`. The behaviour's `match` names every way of switching on in one place. A text with values, `"  pressed {button.Name}"`.

## The networking file, read as a bar

[net/](net/): `net.luau` is the Luau Blink 0.17.2 wrote from `game.blink`, a second kind of bar beside hand-written Luau. It is not ported, since a compiler wrote it; [net/net.rivet](net/net.rivet) carries the same messages of the `towers` scope as a Rivet game would today: a request to start a run, answered with the tower, and the elapsed time sent to all. [net/run.py](net/run.py) plays both on one stand-in at every level of Luau's ([net/blink.out](net/blink.out), [net/rivet.out](net/rivet.out)).

- **The same answers.** Three requests from two players get the same answers on both sides. Blink sends a frame's answers on Heartbeat; Rivet's remote answers each at once.
- **Bytes: Blink's are fewer.** Counted as `tools/measure` counts them (9 a message, a string its length, a number 8), the three requests take 50 bytes in 2 calls with Blink and 116 in 3 with Rivet. Blink sends the run's type as one byte; Rivet's remote carries a kind as a table with its case's name, `{ "Standard" }`, 16 bytes. Blink packs one player's frame into one call; Rivet sends one call a message. Bytes on the wire, with Roblox's own headers, can only be read in Studio. Queue: evidence on networking's large branch point, row 78.
- **Server time: Rivet's is less, in the stand-in.** 60,000 frames of two players sending four requests each ([net/bench.out](net/bench.out)): Blink takes 132% [124%, 136%] of Rivet's time interpreted and 145% [139%, 151%] natively. Blink spawns a thread a request, `pcall`s the handler, saves and loads its send state and makes a buffer a player a frame. The stand-in does not count what Roblox spends on each remote call, where Blink's one call a frame should win.
- **A hostile client.** A run type that is no case, a length that runs past the buffer, a string where the buffer goes: Blink raises inside its handler, so a bad request drops every later request in the same buffer, and that client's answer never comes. Rivet's door refuses each bad message with why, and handles the good one after it.

```diff
  (Bo: a type that is no case, then a good request)
- error: Unexpected enum: 7
+ warn: Bo: not a TowerRunType: towerType is no case of it (net.rivet:14)
+ startTowerRun Bo Standard Tower1
+ to Bo: run 2 gets Tower1
```

**13. A case's name as text** (`[case-name]`, 3 lines). `if towerType == Standard` is refused with help to write `if let Case = value => … end`, which is refused too inside a value's `if`. Queue: No stage needs it yet, beside the message wording item.

**14. An `UnreliableRemoteEvent` can't say what it carries** (`[unreliable]`, 1 line), even sent from the server, where no door is needed: "an `UnreliableRemoteEvent`'s door is not built". So `FireAllClients(elapsed)` sends a value nothing checks. Queue: evidence on stage 3's `client-unreliable`, row 78.

**15. A request answered by hand** (`[invoke]`, 1 line). Blink's `function` is a request with an answer; Rivet refuses a `RemoteFunction` handler that takes values (stage 2's client pick), so the port answers on a second remote with the request's number. Queue: evidence on row 78.

## What it shows about the sheet

Nothing new. Item 6 is criterion 4's own case, and the bytes are criterion 8's.

## What was not ported

The rest of the kit (`kit:tag`, `onLoaded`, the Button script's sound, tween and glow), the client, and `net.luau` itself. `HumanoidStateChanged`, `Interval` and `Node` are TODO in the original and do nothing in both. Not run in Roblox Studio.
