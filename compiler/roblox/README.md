# Roblox's API, for the compiler

`api.txt` is every class, enum, data type, library and global a game script can use, with Rivet types. The compiler reads it (`src/roblox.rs`) to type Roblox code, so a mistyped property or a wrong value is a compile error. `tools/roblox-api.py` writes it; nobody edits it by hand.

## Where it comes from

Both sources are of Studio **0.750.0.7502041** (`version-1c723b482cbb4ba4`), read 2026-12-13.

- **Roblox's API dump** of that build: classes, their members and exact types, enums.
  `https://setup.rbxcdn.com/version-1c723b482cbb4ba4-API-Dump.json`
- **Roblox Creator Documentation**, [github.com/Roblox/creator-docs](https://github.com/Roblox/creator-docs) at commit `f1ece7cb80df667ec3578df1f85fd4581a167278` (2026-12-12), whose `content/en-us/reference/engine/STUDIO_VERSION` names the same build. Its reference YAML gives the data types (`Vector3`, `Color3`, ...), the libraries (`math`, `task`, ...) and the globals, which the dump lacks, and the element type of lists the dump calls `Objects`. The documentation is © Roblox Corporation, under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/); `api.txt` keeps only names and types from it.

To write it again for a new build:

```sh
curl -fsSL -o /tmp/API-Dump.json https://setup.rbxcdn.com/<version>-API-Dump.json
git clone --depth 1 --filter=blob:none --sparse https://github.com/Roblox/creator-docs /tmp/creator-docs
git -C /tmp/creator-docs sparse-checkout set content/en-us/reference/engine
python3 tools/roblox-api.py /tmp/API-Dump.json /tmp/creator-docs   # needs PyYAML
```

The current build's version is at `https://clientsettingscdn.roblox.com/v2/client-version/WindowsStudio64` (`clientVersionUpload`). Use the docs commit whose `STUDIO_VERSION` names it.

## What it keeps, and how it types

- What a game script may use, and what only a Studio plugin may (PluginSecurity), its line ending in ` plugin`: the compiler reads those only for a plugin (`roblox::plugin_base`). A property a game may read and a plugin may also set ends in ` plugin-set`. No member that needs Roblox's own security, nothing deprecated, nothing not scriptable.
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
