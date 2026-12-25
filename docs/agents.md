# Rivet for coding agents

This page is for an AI coding agent asked to write or change a Rivet game. It is short on purpose: read it whole, then [What Rivet has today](today.md), which shows every form in a few lines of code. Look the rest up when you need it: [style.md](style.md) says which form to write for each job, and [language.md](../language.md) has every form's exact rules, a sentence on each line, so search them for a word instead of reading them. The rest of the docs explain, for people.

You know Luau. Rivet compiles to Luau, runs on Roblox, and uses Roblox's API under the same names, but it is a different language: do not write Luau in it, and do not guess. `rivet` answers every question below faster than a guess, and it is the judge of whether the code is right.

## The loop

1. Write or change `.rivet` files in the game's folder. The game starts in `main.rivet`.
2. Run `rivet check <folder>`. It prints every error, or else every warning, each with the line, a caret and usually a `help:` line that says the fix. Fix them all and run it again, until it prints `no errors, no warnings`.
3. Run `rivet test <folder>`. Every `test` block runs off Roblox, and a test that plays players runs on Rivet's stand-in server. Add tests for the rules you wrote.
4. Run `rivet fmt <folder>`, which puts every file in the one layout.

A game is done when `rivet check` and `rivet test` both pass. A warning is not a style nit: each one is a likely bug or dead code, and `rivet check` fails on it.

## Your tools

| Command | Use it to |
|---|---|
| `rivet check <folder>` | find every mistake, as a build would |
| `rivet test <folder>` | run the tests; `--only "words"` those with the words in their name; `--coverage` lists the lines no test ran |
| `rivet doc <folder>` | list what the game declares, with each doc comment |
| `rivet doc <folder> <name>` | see one name as it was written, with defaults and comments: the game's (`Purse`, `pay`), the framework's (`rivet.melee`, `rivet.melee.Paces`), Roblox's as Rivet types it (`Part`, `Part.Touched`, `Humanoid.MoveTo`, `math.floor`, `Enum.Material`) or Rivet's (`list.sort`) |
| `rivet doc <folder> rivet` | see every part of the framework, a line each: look here before you write what games share |
| `rivet doc <folder> "throw a stone"` | find the part of the framework that does something |
| `rivet doc <folder> --source <name>` | read the code of a name or of a file of the framework |
| `rivet uses <folder> <name>` | list every place that uses a name; for a case, `Verb.Hold`, also each `_` and `else` that takes it unnamed; for an enum, `Verb`, those that would take a new case. Run it before you add a case |
| `rivet fmt <folder>` | lay the files out |
| `rivet run <file.rivet>` | run a file that needs no Roblox and see what it prints |
| `rivet luau <file.rivet>` | see the Luau Rivet writes |

[Built-in names](reference/builtins.md) lists every name a game has without making it: Rivet's functions, lists, maps and sets, the libraries and Roblox's data types. Before using a Roblox class, property, method or event you are not sure of, run `rivet doc <folder> <Class.Member>`: it gives the type Rivet checks against, which says what may be `nil` and which calls wait.

```rivet,new
-- What a player keeps between visits.
saved struct Purse {
    coins: int = 0
}
```

```text
$ rivet doc my-game Humanoid.MoveTo
Humanoid.MoveTo(location: Vector3, part?: Instance)
```

## What is not Luau

| Luau | Rivet |
|---|---|
| `local x = 1` | `let x = 1`, or `var x = 1` when it changes |
| `local function f(a: number): number` | `fn f(a: number) -> number` |
| `if a then ... end` | `if a { ... }` |
| `for i = 1, 10 do` | `for i in 1..10 {` |
| `obj:Method(x)` | `obj.Method(x)` |
| `"a" .. b`, `#list` | `"a{b}"`, `list.len()` |
| `Instance.new("Part")` then properties one by one | `Part(Name: "Floor", Anchored: true, Parent: workspace)` |
| `Vector3.new(1, 2, 3)`, `Enum.Material.Neon` | `Vector3(1, 2, 3)`, `.Neon` where the type is known |
| `x:Connect(function(a) ... end)` | `on x |a| { ... }` |
| `RemoteEvent` and `OnServerEvent` | `server remote fn name(player: Player, ...) { ... }`, called as `name(...)` from a client; for a key or button, an `input struct` |
| `RemoteFunction` and `OnServerInvoke` | `server remote fn name(player: Player, ...) -> (bool, string) { ... }`, called as `await name(...)` from a client |
| `mouse.Hit.Position`, `mouse.Target` | an `Aim` in an `input struct`: `on X.throw.Pressed \|player, aim\|` gives `aim.at` and `aim.part`, on a mouse, a gamepad and touch |
| `task.wait(1)` inside code | `await task.wait(1)`: every call that can wait is marked `await` |
| a table of fields | `struct Name { field: type = default }` |
| strings as enums | `enum Name { A, B(value: int) }` and `match`; for one case, `x is .B`, or `if let B(value) = x` to take what it holds |
| a loop to find, ask, count or pick the nearest | `find`, `any`, `all`, `count`, `least`, each with a function of one item |
| a list of every name an enum has | `Name.cases`, in the order written, when no case holds values |
| `nil` anywhere | `nil` only where a type ends in `?`; `x ?? return`, `x?.y`, `if let`; a `let` tested with `x != nil` is there |
| `pcall` | a function that gives `Result[T, E]`, `try`, `match` |
| DataStoreService, ProfileStore | `saved struct` and `X.of(player)` |
| leaderstats folders | `@leaderboard` on a field |
| a table keyed by player | `player struct` and `X.of(player)` |

A block's last line is its value, so most functions have no `return`. Code runs on the server unless it is in a `client { }` block or a `client fn`.

## A game, whole

This compiles and passes its test. Build on its shape.

```rivet,new
use rivet.note.{tell}

let FLOOR_SIZE = 60
let PRICE = 5

saved struct Purse {
    @leaderboard
    coins: int = 0
}

Part(
    Name: "Floor",
    Size: Vector3(FLOOR_SIZE, 1, FLOOR_SIZE),
    Position: Vector3(0, -0.5, 0),
    Anchored: true,
    Parent: workspace,
)

-- Pays for a speed boost, or says what is missing.
fn pay(coins: int, price: int) -> Result[int, string] {
    if coins < price {
        return Err("{price - coins} more coins")
    }

    Ok(coins - price)
}

-- B on a keyboard, Y on a gamepad, a "Speed" button on a phone.
input struct Shop {
    @keys(.B, .ButtonY, touch: "Speed")
    speed: bool
}

on Shop.speed.Pressed |player| {
    let purse = Purse.of(player) ?? return

    match pay(purse.coins, PRICE) {
        Ok(left) => {
            purse.coins = left
            let humanoid = player.Character?.Humanoid ?? return
            humanoid.WalkSpeed += 4
        }
        Err(why) => tell(player, why)
    }
}

on Players.entered |player| {
    tell(player, "Welcome, {player.Name}!")
}

test("paying takes the price, or says what is missing") {
    expect(pay(7, 5) == Ok(2))
    expect(pay(3, 5) == Err("2 more coins"))
}
```

```text
$ rivet check my-game
my-game: no errors, no warnings
```

```text
$ rivet test my-game
ok    paying takes the price, or says what is missing
1 test: 1 passed, 0 failed
```

## Rules that save a round of errors

- A value that may be `nil` has a type ending in `?`, and Rivet makes you deal with it before use: `let humanoid = player.Character?.Humanoid ?? return`.
- Mark every call that can wait with `await`, and nothing else. `rivet check` says which.
- Make an Instance with its properties in one call, children in a block after it, `Parent` last: `Model(Name: "Shop", Parent: workspace) { Part(Name: "Counter") }`. Never set `.Parent` afterwards. A part the code keeps is a `let` in the block, seen after it; `shop.PrimaryPart = counter` goes in the block too.
- State every client sees is a `synced var` on the server, not a remote you send by hand. A moment (a sound, a message) is a `client remote fn` the server calls.
- Input is an `input struct`, never `UserInputService`; aiming is an `Aim` in it, never a mouse's `Hit`. Animations and sounds are an `asset struct`.
- A handler or timer that should stop with a round takes `until`: `on part.entered until round |player| { ... }`.
- Time spans on one side use `os.clock()`; a time the server and clients share (a round's end) is a `Moment`, `Moment.now() + 120`, shown with `clock_to` from `rivet.time`; `os.time()` is for a date a save keeps.
- On a client, the local player is `Players.LocalPlayer!`.
- The top level runs in order, from the top: a top-level `on`, `spawn`, `after` or loop may call only functions declared above it. Write the functions first, then the lines that run.
- Put each rule in a function of plain values (counts, prices, cooldowns) and test that function: such a test runs off Roblox in a moment. A test that plays players (`join`) runs the whole game first, its own `spawn` loops too, and runs only on real Roblox (`rivet test --roblox`) when the game hears an event Roblox fires on its own, such as `Touched`; `rivet test` lists it as `skip` and says why.
- Notes go in comments above what they describe, which `rivet doc` and the editor show: `-- Pays for a boost.` above `fn pay`.

When unsure which form a job takes, [style.md](style.md) has one per job, with the Luau habit it replaces. [errors.md](errors.md) explains the errors you will meet most.
