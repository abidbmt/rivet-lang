# Roblox's API, for the compiler

`api.txt` is every class, enum, data type, library and global a game script can use, with Rivet types. The compiler reads it (`src/roblox.rs`) to type Roblox code, so a mistyped property or a wrong value is a compile error. `tools/roblox-api.py` writes it; nobody edits it by hand.

## Where it comes from

`api.txt` follows the Roblox a game's servers run, which is often a build ahead of Studio and players: on 2026-12-15 servers ran 0.751 while Studio was 0.750 ([research/roblox-changes.md](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/roblox-changes.md)). It is of Roblox **0.751.0.7511587**, written 2026-12-15:

- **Roblox's API dump** of that build: classes, their members and exact types, enums. Since 0.750 it names the rights of 57 properties only under `Capabilities`, with `Security` "None" beside it: `PluginOrOpenCloud`, which a game can't set, such as `Workspace.StreamingEnabled`, and `InternalTest`. The tool puts them back (`withhold`), and `tests/cases/withheld.rivet` holds three of them. Open Cloud's own Luau may set them, so asking a server of the test place can't show that a game is refused. From the [Roblox-Client-Tracker](https://github.com/MaximumADHD/Roblox-Client-Tracker), branch `roblox`, commit `c35bde6d5288` (`API-Dump.json`), a community mirror of Studio's files, not run by Roblox, which held 0.751 an hour after Roblox uploaded it. Roblox's own CDN (`https://setup.rbxcdn.com/<version>-API-Dump.json`) names a build only once Studio goes live on it.
- **Roblox Creator Documentation**, [github.com/Roblox/creator-docs](https://github.com/Roblox/creator-docs) at commit `922ac3d7c12a` (2026-12-15), whose `content/en-us/reference/engine/STUDIO_VERSION` names Studio 0.750.0.7502041: the docs follow Studio, two to three days behind a build. Its reference YAML gives the data types (`Vector3`, `Color3`, ...), the libraries (`math`, `task`, ...) and the globals, which the dump lacks, and the element type of lists the dump calls `Objects`. The documentation is © Roblox Corporation, under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/); `api.txt` keeps only names and types from it.

The daily watch moves it ([platform/watch.md](../../platform/watch.md), "Today's server"): it asks a server of the test place for `version()`, and when that is newer than `api.txt`'s first lines, writes it again from that build's dump in the tracker and creator-docs at its newest commit, then checks that every example still compiles:

```sh
python3 tools/roblox-watch.py --api-only
```

By hand, for a build:

```sh
git clone -q --filter=blob:none --no-checkout --single-branch -b roblox https://github.com/MaximumADHD/Roblox-Client-Tracker /tmp/tracker
git -C /tmp/tracker show "$(git -C /tmp/tracker log --format=%H --grep='^<version>$' -1)":API-Dump.json > /tmp/API-Dump.json
git clone --depth 1 --filter=blob:none --sparse https://github.com/Roblox/creator-docs /tmp/creator-docs
git -C /tmp/creator-docs sparse-checkout set content/en-us/reference/engine
python3 tools/roblox-api.py /tmp/API-Dump.json /tmp/creator-docs <version>   # needs PyYAML
```

The version is left out when the dump is of the build the docs name. A member a game called that a build takes away then stops compiling, as `PlaceSettings.GetAvatarType()` did in 0.751, on the day the servers lose it.

`tells.txt` lists the properties that change without their changed signal, and those that never change: a screen reads the first again every frame, and listens to every other (`src/follow/heard.rs`). It is written by hand. `python3 tools/roblox-tells.py` sets every property on a real server in a few seconds, and names each quiet one the list lacks.

`studio-only.txt` lists the classes and properties that only Studio has, each under its beta feature, with Roblox's post and the day it was last read. The API dump lists them like any other, so the compiler warns of a program that makes or sets one (`src/lints/studio.rs`). It is written by hand; `python3 tools/studio-only.py` says which betas may be over.

`rollouts.txt` comes from the same dump: every switch for a change Roblox rolls out, a service's property of type `Enum.RolloutState` that a place file holds, whether or not a script may read it. `rivet test --roblox --next` turns on each one the test place leaves at `Default` (`src/next.rs`).

`values.txt` is what each property of every class is before a game sets it, for Rivet's own test server (`src/standin/values.luau`). `python3 tools/roblox-values.py` asks a real server for all of it in one run of a few seconds and writes it; nobody edits it by hand. A line reads:

```
Beam.Segments = 10 | int 1..1000
DragDetector.Orientation = -0 180 90 | ? > Axis SecondaryAxis WorldAxis ~ SecondaryAxis- Axis- Orientation
```

After `=` is the value of a new one, by the property's type. After `|` is what Roblox keeps a number as (`int`, `int64`, `float`), and how far it goes: a larger one becomes the largest. `?` stands for one that isn't kept as it was given in a way the tool can't tell, so a game that reads it back stops there with a gap. After `>` are the properties that change with it, and after `~` who hears of it, in Roblox's order; a name with a `-` is told by `Changed` alone. `--pairs` prints which two properties undo each other, for `src/standin/worked.luau`, where such things are written by hand.

`takes.txt` lists what each method takes, in the words that Roblox's own errors use, such as `CoordinateFrame` for a CFrame, with a `?` behind what may be left out. The test server makes what a game gives into those kinds as Roblox does, or stops with Roblox's error (`src/standin/types.luau`). `tools/roblox-api.py` writes it with `api.txt`.

`scales.txt` says what grows with a model that is scaled, asked of a real server by `tools/roblox-values.py` too: for each class its properties and the power of the scale, so `Width0 1` twice as large in a model twice as large.

`others.txt` lists what the dump has and a game may not use: old names, and what only a Studio plugin or Roblox itself may. The test server says of one that it can't, and not that there is no such member. What isn't scriptable stays out: Roblox says that there is no such member. The old names of enums' items are there too (`Blacklist>Exclude`), since Roblox still takes them. `tools/roblox-api.py` writes it with `api.txt`.

`services.txt` says what a script gets for a name with `game:FindService` and `game:GetService` where that isn't a service of its own; its first lines say how. A real server was asked for each of the 10,720 names in Roblox's API, and for each word in our own questions, on 2026-12-30 (`tests/standin/named.luau`). Nothing writes it again: a new service that a game may not have is added by hand, once a server was asked.

## What it keeps, and how it types

- What a game script may use, and what only a Studio plugin may (PluginSecurity), its line ending in ` plugin`: the compiler reads those only for a plugin (`roblox::plugin_base`). A property a game may read and a plugin may also set ends in ` plugin-set`. No member that needs Roblox's own security, nothing deprecated, nothing not scriptable. `PlaceSettings` is marked ` plugin` whole, though the dump lets any script use it: its docs ask for `PluginOrOpenCloud`, and a Script on a server gets nil (`NOT_A_GAMES` in the tool; Roblox 0.751.0.7511604, 2026-12-24).
- A property whose type is a class is optional (`Parent: Instance?`), since any of them can be nil. So is what a method gives back when its type is a class (`GetPlayerFromCharacter(...) -> Player?`), except `GetService` and `Animator.LoadAnimation`, whose docs say they always give one (`NEVER_NIL` in the tool).
- Event parameters and method parameters are as the dump says, not optional, unless the docs mark them `?`.
- Where the docs' prose says more than their types, the tool lists the signature Rivet uses, with the sentence it comes from (`OVERRIDES` in the tool, for a library's function, a class's method or a data type's method): `math.random(m: int, n: int) -> int`, `Random.NextInteger(...) -> int`. Two types are there for these alone: `Self`, the class a method is called on (`Clone() -> Self?`, so `part.Clone()` gives a `Part?`), and `event(...)`, an event a method gives with the values it fires (`GetPropertyChangedSignal(property: string) -> event()`, which `on` takes). A method with several forms is listed once for each, and a call takes the one whose count of values fits: `WaitForChild(childName: string) -> Instance`, since its docs say it waits until the child is there, and `WaitForChild(childName: string, timeOut: number) -> Instance?`.
- Data store calls are typed by overrides too: `GetAsync`, `UpdateAsync`, `RemoveAsync` and `IncrementAsync` give the value and its `DataStoreKeyInfo?`, and `UpdateAsync` takes `fn(any, DataStoreKeyInfo?) -> (any, [int], [string: any])?`, the function Roblox calls with the key's value and info. A function type is written `fn(A, B) -> R`, and a map `[K: V]`.
- Luau's own `table` library and `string.split` are typed as Luau types them, from Luau 0.750's `Analysis/src/EmbeddedBuiltinDefinitions.cpp` and `BuiltinDefinitions.cpp` (overrides in the tool, each with Luau's line), since the docs type a table `any`. Such a function names its type parameters after its name, `find[V](haystack: [V], needle: V, init: int = default) -> int?`, and a call learns them as a Rivet generic function's does. A function that takes a list or a map has a form for each, `clone[V](t: [V])` and `clone[K, V](t: [K: V])`.
- A type Rivet cannot say yet, such as a union, is `any`.
- A method the dump tags `Yields` or `CanYield` ends in ` yields`: other code may run before it returns, which the optimizer must know (`WaitForChild`, every `...Async`), and a call of it is written with `await`. `task.wait`, whose docs give no tag, is marked by an override in the tool.

The format, one line each, members indented under their owner:

```
class Part FormFactorPart creatable
  prop Shape: Enum.PartType
  fn GetPlayerFromCharacter(character: Model) -> Player?
  fn WaitForChild(childName: string) -> Instance yields
  fn WaitForChild(childName: string, timeOut: number) -> Instance? yields
  fn UpdateAsync(key: string, transformFunction: fn(any, DataStoreKeyInfo?) -> (any, [int], [string: any])?) -> (any, DataStoreKeyInfo?) yields
  event Touched(otherPart: BasePart)
enum PartType
  item Cylinder 2
datatype Vector3
  new new(x: number = default, y: number = default, z: number = default) -> Vector3
  field X: number
  method Dot(other: Vector3) -> number
  op Vector3 * number -> Vector3
library math
  static random(m: int, n: int) -> int
global workspace: Workspace
```

`saved.txt` comes from the same dump too: every property a place file holds, `Class Property type`, the type it is saved as. `rivet convert` reads Rojo's `$properties` and `.meta.json` with it (`src/place/rojo.rs`), so `"Gravity": 50` goes into the place as the float Roblox saves. A few a place file holds under another name, `Workspace.SignalBehavior` as `SignalBehavior2`, are listed in `rojo.rs` from a place the owner saved.
