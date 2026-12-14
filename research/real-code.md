# Rivet's syntax on real code

The plan's research way 5: Rivet's syntax tried on real code from the collected projects, not only on our own games. Six files from six projects, rewritten in Rivet on 2026-12-14 to do what the original does, then read by Rivet's parser, its formatter and its checker. The Rivet files are in [syntax-map/real/](../syntax-map/real/README.md), each original and its license beside them.

## The answer

The syntax held. All six files parse, sit in `rivet fmt`'s layout, and are 21% shorter in lines and 29% in characters than the Luau. Three things real code needed had no form, and are now planned forms (decisions.md, 2026-12-14):

```rivet
-- a Roblox call's error handled where it happens
match catch await request.store.GetAsync(request.key) {
    Ok((value, info)) => request.done(.Done(value, info))
    Err(message) => await self.retry(request, StoreError.roblox(message))
}

-- a type that holds another
struct Request[T] {
    done: fn(Outcome[T])
}

-- children given to a function that makes an Instance
scroll_area(theme: theme, size: props.size) {
    Frame(Name: "VirtualHost") { ... }
}
```

The checker, run over the six, says which planned forms real code reaches first: methods and generic structs (3 files each), then `for` over a map (2), and tuples, defaults and named values, functions inside functions, `is`, and remotes that give back a value (1 each). Five Roblox API and list gaps came up, and two things that need design: a child found by its name, and a screen function's own state. All of them are briefs under "Start now" in the state file.

## The files

Picked by [forms/pick.py](forms/pick.py): for each kind of project, the licensed files of 80 to 250 lines whose forms are closest to their kind's mean, one per project, two each from games, libraries and frameworks. Tools were left out: Rivet makes games, not plugins or command lines. A file was passed over when a Rivet built-in does its whole job (Knit and DeKnit's frameworks, a DataService that saves, ByteNet and sendbufs's remotes), or when it is far from game code (a Game Boy emulator). The list was run before three counters were added to forms.py (waits, children by name, fields set from a same-named local), which moved a few files; pick.py prints today's.

| Rivet | Original | Kind | What it does | Luau lines, characters | Rivet lines, characters |
|---|---|---|---|---:|---:|
| [treasure-chests.rivet](../syntax-map/real/treasure-chests.rivet) | Vesteria, `treasureChests.client.lua` (Apache-2.0) | game | chests that open with animations and stay open for the day | 197, 6,382 | 169, 4,592 (168, 4,811 before its children were typed, 2026-12-14) |
| [physics.rivet](../syntax-map/real/physics.rivet) | Miner's Haven, `Physics.client.lua` (Apache-2.0) | game | a tycoon's conveyors, teleporters, boosters and cannons | 161, 4,139 | 153, 4,022 |
| [throttle.rivet](../syntax-map/real/throttle.rivet) | Lapis, `Data/Throttle.luau` (MIT) | library | data store requests queued to Roblox's budget, retried | 227, 5,305 | 163, 3,363 |
| [virtual-list.rivet](../syntax-map/real/virtual-list.rivet) | Pantheon, `Components/VirtualList.luau` (MIT) | library | a long list that makes only the rows in view | 124, 2,861 | 86, 1,614 |
| [event-emitter.rivet](../syntax-map/real/event-emitter.rivet) | UpsideEngine, `Classes/Internal/EventEmitter.luau` (Apache-2.0) | framework | listeners by event name, each called on its own thread | 89, 1,852 | 49, 845 |
| [scheduler-group.rivet](../syntax-map/real/scheduler-group.rivet) | luau_scheduler, `src/group.luau` (MIT) | framework | systems sorted by what they depend on, run each frame | 134, 2,757 | 115, 1,962 |
| | | | | **932, 23,296** | **734, 16,617** |

Lines leave out blank lines and comments; characters leave out spaces and comments, as in the syntax map. Lines that hold only a closer (`end`, `}`): 203 in Luau, 168 in Rivet.

## What read better

- **A part's job by its name.** Miner's Haven's `if Object.Name == "ConveyorSpeed" … elseif … elseif` chain over 80 lines is one `match` with guards, and the `return false` that ended some branches early is a guard on the arm:

  ```rivet
  match object.Name {
      "ConveyorSpeed" => { ... }
      "Error" if parent.Name == "Upgrade" and not is_local(object) => { ... }
      "TeleportSend" | "TeleportPad" if is_local(object) => {}
      _ => {}
  }
  ```

- **A new Instance is one call.** `Instance.new("BoolValue")`, `.Name =`, `.Parent =` is `BoolValue(Name: "Tele", Parent: hit)`, six times in the two games.
- **A handler that ends with its part.** `on sender.Touched until sender |hit| { }` where the Luau connects and never disconnects.
- **The last line is the value,** and services are names: no `return`, no `game:GetService`. With no `end` and no metatable class to set up, event-emitter is 45% shorter.
- **`match` found a dead branch, and the checker a nil.** Vesteria's `openTreasureChest` returns at once when the server sends a status, then tests `status and typeof(status) == "number"` further down, where it is always nil, so that branch never runs. A `match` over the server's answer has one arm per answer. The same branch sets `glow.Transparency` where `glow` may be nil; Rivet's `if let glow = glow` is required.
- **Retries read in order.** Lapis's queue resolves Promises in callbacks; with `spawn`, `await` and `catch`, each request is one block that runs top to bottom.

## What read worse, or had no form

1. **Handling a Roblox call's failure where it happens.** `try` passes the error up and is allowed only in a function that gives back a Result, so Lapis's queue needed three helper functions that existed only to turn a failure into a value. Real code writes `pcall` 2.2 times per 1,000 lines and hands it a function 1.3 times ([forms/counts.md](forms/counts.md)). Now planned: `catch`.
2. **A type that holds another.** Lapis's `Request` holds what its transform makes, UpsideEngine's listeners take one value type, the scheduler keeps a `Set[Node]`. The parser read `struct Request[T]`, but language.md showed no such sample. Now planned, as functions already are.
3. **Children for a component.** Pantheon's `VirtualList` gives its rows to a `ScrollArea` component, as React, yaruil and make-jsx pass children to a component function ([screens.md](screens.md)). Rivet's block after a call made only a constructor's children. Now planned: a function that makes an Instance takes a block, and its children go into what it gives.
4. **A child found by its name.** The longest of Rivet's common forms, and the commonest in games after properties: 34.7 per 1,000 game lines in the counts. The chest file reaches a child by name 23 times in Rivet, and each needs its class:

   ```lua
   if chest:FindFirstChild("Glow") then chest.Glow.Transparency = 1 end
   ```
   ```rivet
   if let glow = model.FindFirstChild("Glow") as? BasePart {
       glow.Transparency = 1
   }
   ```

   This is why Miner's Haven came out only 5% shorter: the Luau reads `Object.Parent.Parent.Pad.Position` untyped, Rivet writes `sender.Parent?.FindFirstChild("Pad") as? BasePart ?? return`. Rivet already reads the owner's place file, so it could know a model's children and their classes. That needs design; it is a brief.
5. **Roblox's API, typed by its dump, says nil where Roblox never gives it.** *Fixed 2026-12-14 (decisions.md): `LoadAnimation` gives a track, `Clone` its class, `NextInteger` an int.* Every method that gives an Instance is optional (compiler/roblox/README.md), so `animator.LoadAnimation(a) ?? return` three times, and `template.Clone() as? Model ?? return` where `Clone` gives the class it cloned. `Random.NextInteger` gives a `number`, so `list[random.NextInteger(1, list.len())]` doesn't check. `WaitForChild` needs a timeout: kept, since without one it never gives `nil`, and Rivet's type says it can.
6. **Missing list and map methods:** *built 2026-12-14, with `on` over a property's signal.* `list.remove(i)` (`table.remove`, 1.0 per 1,000), `list.join(", ")` (`table.concat`, 1.1), a map's count. And `on part.GetPropertyChangedSignal("CFrame")` is refused: `on` takes events, and this is a signal from a call.
7. **A screen function's own state.** Pantheon's list keeps `first` and `last` in the function and makes the rows again when they change. Screens follow `var`s at the top level, and "a function's own locals never count", so `for index in first..last` is made once. A brief: the component pattern needs its own state.
8. **Waiting threads.** UpsideEngine resumes threads that wait for an event. Rivet has no form to make a thread wait until a value of its own fires, only Roblox's events. Left out of the Rivet file; noted for the framework step.
9. **`on` is a word.** UpsideEngine's `eventEmitter:On(...)` became `listen`. Calling a Luau library's `x.on(...)` still reads, since any word may follow `.` (checked: `world.entity()`, `p.await()`, `e.on("x")` all parse).
10. **Counting in a map** reads twice: `in_degree[child] = in_degree[child]! + 1`. It stays: `+=` on an optional read would hide the nil.
11. **Whole-client files** repeat `client`: Miner's Haven 12 times, Vesteria 6. In the collection, 787 of 2,838 game files sit under client paths. Kept: each declaration shows its side, and moving a function between files never changes its side unseen. Our own `screen.rivet` files carry 2 to 9 such marks each.

## What the checker said

Each file was built with `rivet build`, beside stub files for the modules it uses. Every error is a planned form, a gap above, or follows from one. *Built since 2026-12-14 (decisions.md): methods, functions on a struct's name, generic structs and enums, `for` over a map, tuples, parameter defaults and named values, functions inside functions, `is`, remotes that give back a value, `catch`, `Set[T]`, children for a component, a function's own state followed per call. physics, event-emitter, scheduler-group and virtual-list build; throttle lost its `start` (an `on` in a method runs once per call, so the game steps it), and event-emitter its `.clone()` (a map is gone over as it was). Since data store calls are typed as Roblox's docs say, throttle builds too, and its `Decision` gives the key's own metadata, since a struct can't hold a map of `any`; compiler/tests/real.rs keeps the five building. What stops the rest: treasure-chests, a Rivet rule (a client's `Attackable.add` stays on that client).*

| File | Planned forms it reaches | Gaps |
|---|---|---|
| treasure-chests | `for` over a map, `is`, a remote that gives back a value | `LoadAnimation`'s `?? return` |
| physics | a parameter's default value, a named value in a call | `NextInteger`, `list.remove`, `on` a property signal |
| throttle | generic structs and enums, methods, tuples, `catch` | |
| virtual-list | a function inside a function, children for a component | a function's own state |
| event-emitter | generic structs, methods, `for` over a map | |
| scheduler-group | methods, `Set[T]` | `list.join` |

## Running it

```sh
cd compiler && cargo build --release
for f in ../syntax-map/real/*.rivet; do target/release/rivet tree $f > /dev/null && echo "$f reads"; done
cargo test --test syntax --test format   # the six are parser and layout tests
```
