# Errors explained

Rivet's errors name the file, line and column, say what is wrong in words, mark the place, and often say how to fix it in a `help` line. This page takes the common ones, grouped by what went wrong: a sample that fails, what Rivet says, why, and the fix. Every sample is compiled by `cargo test`, so each error is word for word what Rivet says today.

Then the [warnings](#warnings), and the [stops](#stops) a game can still make while it runs.

## Names and types

### no name `x` here

```rivet,fails
let coins = 10
print(coin)
```

```text
main.rivet:2:7: error: no name `coin` here
  2 | print(coin)
    |       ^^^^
   help: did you mean `coins`?
```

A name is used that was never made, or is spelt differently. Rivet has no globals, so a typo never quietly reads `nil` or makes a new global, as it does in Luau. The `help` names the nearest name there is.

### `T` has no field `f`

```rivet,fails
struct Kind {
    value: int
}

let gold = Kind(value: 5)
print(gold.valeu)
```

```text
main.rivet:6:12: error: `Kind` has no field `valeu`
  6 | print(gold.valeu)
    |            ^^^^^
   help: did you mean `value`?
```

The same for a struct, a tag struct, a saved struct and a Roblox class. In Luau, `gold.valeu` is `nil`.

### expected A, and this is B

```rivet,fails
fn heal(amount: int) {
    print(amount)
}

heal("lots")
```

```text
main.rivet:5:6: error: expected int, and this is string
  5 | heal("lots")
    |      ^^^^^^
```

A value of one type is given where another is wanted: to a function, a field, a `let` with a type, or an operator. Change the value, or the type you declared.

### expected int, and this is number

```rivet,fails
var gold = 40
gold = gold / 3
```

```text
main.rivet:2:8: error: expected int, and this is number
  2 | gold = gold / 3
    |        ^^^^^^^^
   help: `/` always gives a number; `//` divides ints into an int: `gold // 3`
```

An `int` is always whole, and `/` always gives a `number`. Divide with `//`, which rounds down, or turn a number into an int with `math.floor`, `math.ceil` or `math.round`. If the value really can have a fraction, declare it a `number`: `var gold: number = 40`.

### `x` is a `let`, which never changes

```rivet,fails
let lives = 3
lives -= 1
```

```text
main.rivet:2:1: error: `lives` is a `let`, which never changes
  2 | lives -= 1
    | ^^^^^
   help: declare it with `var lives` to change it
```

Make it with `var` where it is declared. A struct, list or map named with `let` can still change what it holds; only the name can't be set again.

### an empty list needs its type

```rivet,fails
let names = []
```

```text
main.rivet:1:13: error: an empty list needs its type: `let names: [string] = []`
  1 | let names = []
    |             ^^
```

There is nothing in the list to tell its type, so write it: `let names: [string] = []`. The same goes for an empty map, `[:]`.

### `x` is made further down

```rivet,fails
fn price() -> int {
    BASE * 2
}

print(price())

let BASE = 10
```

```text
main.rivet:2:5: error: `BASE` is made further down, and a function reads only the top-level names made above it
  2 |     BASE * 2
    |     ^^^^
   help: move `let BASE` above `fn price`
```

Top-level lines run in order when the game starts, and a function may be called by any of them, so it reads only the top-level names made above it. Move the `let` above the function. Functions themselves can call each other in any order.

## Values that may be nil

### expected T, and this is T?

```rivet,fails
let ages: [string: int] = ["Ana": 9]

fn double(n: int) -> int {
    n * 2
}

fn doubled_age(name: string) -> int {
    let age = ages[name]
    double(age)
}
```

```text
main.rivet:9:12: error: expected int, and this is int?
  9 |     double(age)
    |            ^^^
   help: handle the nil where `age` is made: `let age = ages[name] ?? return 0`
```

The value may be `nil`: a map's key may be missing, a child may not be there. Say what happens then where the value is made, as the `help` shows: `?? return` or `?? continue` to leave, `?? 0` for a value instead, or `if let` for a block that runs only when it is there.

### `x` may be nil, so it has no `f`

```rivet,fails
let found = workspace.FindFirstChild("Door") as? BasePart
found.Transparency = 1
```

```text
main.rivet:2:1: error: `found` may be nil (BasePart?), so it has no `Transparency` to set
  2 | found.Transparency = 1
    | ^^^^^
   help: handle the nil where `found` is made: `if let found = workspace.FindFirstChild("Door") as? BasePart { ... }`
```

Handle the `nil` first, or read through it with `?.`, which gives `nil` instead of stopping: `found?.Transparency`.

### a field read through `?.` can't be set

```rivet,fails
let found = workspace.FindFirstChild("Door") as? BasePart
found?.Transparency = 1
```

```text
main.rivet:2:1: error: a field read through `?.` can't be set: there may be nothing to set it on
  2 | found?.Transparency = 1
    | ^^^^^^^^^^^^^^^^^^^
   help: set it where it is there: `if let found = found { found.Transparency = ... }`
```

There may be nothing to set the field on. Set it inside an `if let`:

```rivet,new
let found = workspace.FindFirstChild("Door") as? BasePart

if let door = found {
    door.Transparency = 1
}
```

## Enums, match and Results

### this `match` misses a case

```rivet,fails
enum Tool {
    Sword
    Bow
    Staff
}

fn reach(tool: Tool) -> int {
    match tool {
        Sword => 4
        Bow => 30
    }
}
```

```text
main.rivet:8:5: error: this `match` misses `Staff`
  8 |     match tool {
    |     ^^^^^^^^^^^^
   help: add `Staff => ...`, or `_ => ...` for the rest
```

A `match` must handle every case, so a case added later can't be forgotten anywhere. Add the arm, or `_ => ...` for every case not named, if the rest really are all alike.

### a Result nobody looks at

```rivet,fails
fn buy(coins: int, price: int) -> Result[int, string] {
    if price > coins { Err("too poor") } else { Ok(coins - price) }
}

buy(5, 10)
```

```text
main.rivet:5:1: error: this gives back a Result, and nothing looks at it: what went wrong would be lost
  5 | buy(5, 10)
    | ^^^^^^^^^^
   help: `try` it, `match` it, or `?? fallback`; `let _ = ...` drops it on purpose
```

What went wrong would be lost. `match` it, pass it on with `try`, give a value for the error with `??`, or, if you really mean to drop it, `let _ = buy(5, 10)`.

### the error types of `try` don't fit

```rivet,fails
enum Why {
    TooPoor
}

fn buy(coins: int) -> Result[int, Why] {
    if coins < 10 { Err(.TooPoor) } else { Ok(coins - 10) }
}

fn buy_two(coins: int) -> Result[int, string] {
    let left = try buy(coins)
    Ok(left)
}
```

```text
main.rivet:10:16: error: this fails with Why, and this function's errors are string
  10 |     let left = try buy(coins)
     |                ^^^^^^^^^^^^^^
```

`try` gives back the error as it is, so the function's own error type must be the same. Make both the same type, or `match` the call and give back an error of the function's own type.

## Calls and functions

### this takes n values, and is given m

```rivet,fails
fn heal(amount: int) {
    print(amount)
}

heal(5, 10)
```

```text
main.rivet:5:1: error: `heal` takes 1 value, and is given 2
  5 | heal(5, 10)
    | ^^^^^^^^^^^
```

### `x` can wait: write `await` before the call

```rivet,fails
fn rest() {
    await task.wait(2)
}

fn round() {
    rest()
}
```

```text
main.rivet:6:5: error: `rest` can wait, and other code runs meanwhile: write `await` before the call
  6 |     rest()
    |     ^^^^^^
```

While a call waits, other code runs, and the world may have changed when it returns: the player may have left, the part may be gone. So every call that can wait says `await`, and so does every call of a function whose lines wait. Read each `await` as "check your assumptions after this line".

### this event never ends

```rivet,fails
fn start_match() {
    on RunService.Heartbeat |dt| {
        print(dt)
    }
}
```

```text
main.rivet:2:8: error: this event never ends, and these lines can run more than once: each run adds a handler, and none is ever removed
  2 |     on RunService.Heartbeat |dt| {
    |        ^^^^^^^^^^^^^^^^^^^^
   help: say when it ends, as in `on RunService.Heartbeat until arena |dt| { }`, or move it to the top level
```

Each call of `start_match` would add another handler, and none would ever be removed. Say what it ends with: `on RunService.Heartbeat until arena |dt|`, with an Instance or a `Lifetime` ([lifetimes and cleanup](guides/lifetimes.md)). A handler at the top level runs once, so it needs none.

### a line that starts with `.`

```rivet,fails
enum Opening {
    Rewarded
    Wait(seconds: int)
}

fn open(now: number) -> Opening {
    let ready = now > 10

    print(ready)
        .Rewarded
}
```

```text
main.rivet:10:10: error: () has no field `Rewarded`
  10 |         .Rewarded
     |          ^^^^^^^^
```

A line that starts with `.` goes on from the line before, so `.Rewarded` here reads as `print(ready).Rewarded`. `rivet fmt`, which the editor runs on every save, shows it by indenting the line as a continuation. Write the case in full, `Opening.Rewarded`, at the start of a line.

## Server and client

### `x` lives on the server, and this runs on the client

```rivet,fails
var round = 1

client {
    print(round)
}
```

```text
main.rivet:4:11: error: `round` lives on the server, and this runs on the client
  4 |     print(round)
    |           ^^^^^
   help: give the client its own with `client let`, or send it in a client remote
```

A name on one side doesn't exist on the other. Send it: a [`synced var`](guides/synced.md) for state every client shows, a [client remote](guides/remotes.md) for a moment, or `client let` for the client's own.

### name the player first

```rivet,fails
client remote fn cooled(seconds: number) {
    print(seconds)
}

on Players.PlayerAdded |player| {
    cooled(3)
}
```

```text
main.rivet:6:5: error: `cooled` runs on one player's client: name the player first
  6 |     cooled(3)
    |     ^^^^^^^^^
   help: `cooled(player, 3)`, or `cooled.all(3)` for every player
```

The server calls a client remote on one player's client, so it names the player first, or calls `.all` for every player.

### a synced var changed on a client

```rivet,fails
synced var round_left = 60

client {
    round_left = 0
}
```

```text
main.rivet:4:5: error: `round_left` is synced from the server to every client: a change here would be lost at its next send
  4 |     round_left = 0
    |     ^^^^^^^^^^^^^^
   help: change it on the server, from a server remote
```

The server's next send would undo it. Ask the server to change it, through a `server remote fn`.

## Saving

### a data store can't keep it

```rivet,fails
saved struct Garden {
    coins: int = 0
    shed: Part? = nil
}
```

```text
main.rivet:3:5: error: a data store can't keep `shed`: it holds Part
  3 |     shed: Part? = nil
    |     ^^^^
   help: an Instance can't be saved: save what makes it, such as its position
```

A saved field holds what a data store can keep: numbers, strings, bools, enums, `Vector3`, `CFrame`, `Color3`, and lists, maps and structs of these. Save what the game needs to make the Instance again, such as where it was.

### a saved field needs a default

```rivet,fails
saved struct Garden {
    coins: int
}
```

```text
main.rivet:2:5: error: `coins` needs a default: a new player starts with it
  2 |     coins: int
    |     ^^^^^
   help: `coins: int = 0`
```

A new player starts with each field's default, so every field has one.

## Roblox

### an enum item that isn't there

```rivet,fails
let coin = Part(Material: .Neom, Parent: workspace)
```

```text
main.rivet:1:28: error: `Enum.Material` has no `Neom`
  1 | let coin = Part(Material: .Neom, Parent: workspace)
    |                            ^^^^
   help: did you mean `Neon`?
```

Every property, method, event and enum item is checked against Roblox's API, so a typo is an error here, not a stop in the middle of a play test.

### a child that isn't there

```rivet,fails
type Chest = Model {
    Lid: BasePart
}

on workspace.ChildAdded |child| {
    let chest = child as? Chest ?? return
    chest.Lit.Transparency = 1
}
```

```text
main.rivet:7:11: error: `Chest` has no child `Lit`, and Model has no `Lit`
  7 |     chest.Lit.Transparency = 1
    |           ^^^
   help: did you mean `Lid`?
```

A `type` names a model's children, so a child it doesn't name is an error, with the nearest one it does name.

### a control with no gamepad button

```rivet,fails
input struct Controls {
    @keys(.MouseLeftButton, touch: "Swing")
    swing: bool
}
```

```text
main.rivet:3:5: error: `swing` has no gamepad button, so a player with a gamepad or on a console can't use it
  3 |     swing: bool
    |     ^^^^^
   help: give it one too, such as `.ButtonX`
```

Every action of an `input struct` names a keyboard or mouse key, a gamepad button, and its touch button or `touch: nil`, so no player is left without a way to play.

### a test that reads what no client sends

```rivet,fails
input struct Controls {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    swing: bool
}

var swings = 0

on Controls.swing.Pressed {
    swings += 1
}

test("a held trigger swings once") {
    let ana = await join("Ana")
    hold(ana, .ButtonR2)
    expect(Controls.of(ana).swing)
}
```

```text
main.rivet:15:12: error: the game never reads `Controls.of(player).swing`, so no client sends its state
  15 |     expect(Controls.of(ana).swing)
     |            ^^^^^^^^^^^^^^^^^^^^^^
    help: the game hears `Controls.swing` pressed, and no more: test what a press does
```

Each client sends the server what the game hears of an action, and no more: here each press, with no state. A test that reads the state, or hears `Released`, would check what no client sends, so it is an error. Test what the game does with a press: count the swings.

### a Model has no `entered`

```rivet,fails
let hut = Model(Parent: workspace)

on hut.entered |player| {
    print("{player.Name} came in")
}
```

```text
main.rivet:3:8: error: Model has no `entered`
  3 | on hut.entered |player| {
    |        ^^^^^^^
   help: a part holds players: `entered` and `players` are a `BasePart`'s
```

A player is in a part's box, so only a part has `entered` and `players`. For a model, put a part around it with `CanCollide: false` and `CanQuery: false`, and ask that part. [Areas and hits](guides/areas.md) has more.

## Planned forms

### `x` is planned, not built yet

```rivet,fails
let whole = 3.0 as int
```

```text
main.rivet:1:13: error: `as` is planned, not built yet
  1 | let whole = 3.0 as int
    |             ^^^^^^^^^^
   help: language.md lists what is built and what is planned
```

Rivet reads every form it is planned to have, so a planned form doesn't clash with a built one later; the checker turns away the ones not built yet. [language.md](../language.md) lists both.

## Warnings

A warning marks code that checks but is likely a slip. It never stops a build, a test or the editor; `rivet check` fails on one, for CI. Nothing turns one off: write what you mean instead.

| Warning | What it means | What to do |
|---|---|---|
| `x` is never read | a name nothing reads | remove it, or name it `_x` if unused on purpose |
| `x` is a `var`, and nothing sets it again | it never changes | make it a `let` |
| `f` is never called | a function, method or remote nothing calls | remove it |
| a `use` of a name the file never uses | | take it out of the `use` |
| a line that never runs | lines after `return`, `break`, `continue` or `error` | remove them |
| this arm never runs | a `match` arm an arm above already takes | remove it, or match what was meant |
| an `else if` that tests what a test above it did | it can never be the one taken | fix the test |
| an `if` whose branches are the same | the test changes nothing | drop the `if` |
| `if true`, `while false` | a test that never changes | drop it, or use `loop` |
| an empty block | | fill it, or remove it |
| `x = x` | sets a name to itself | |
| a swap that loses a value | `a = b` then `b = a` | `let (x, y) = (b, a)` |
| `for i in 10..1` | a range counts up, so this never runs | count down with a `while` |
| a value nothing keeps | a call that only gives back a value | keep it, or drop the call |
| `Color3.new(255, 0, 0)` | `Color3.new` takes 0 to 1 | `Color3.fromRGB(255, 0, 0)` |

```rivet,warns
fn struck(target: Model, power: int) {
    print(target.Name)
}

for i in 10..1 {
    print(i)
}
```

```text
main.rivet:1:4: warning: `struck` is never called
  1 | fn struck(target: Model, power: int) {
    |    ^^^^^^
   help: remove it
main.rivet:1:26: warning: `power` is never read
  1 | fn struck(target: Model, power: int) {
    |                          ^^^^^
   help: take it out of `struck` and its calls, or call it `_power` if `struck` must take it
main.rivet:5:10: warning: this loop never runs: `10..1` counts up, and starts past its end
  5 | for i in 10..1 {
    |          ^^^^^
   help: a range counts up from its first end: write the smaller one first
```

Read each one: `struck` is never called, `power` is never read (call it `_power` if `struck` must take it), and the loop never runs.

## Stops

Some mistakes can only show while the game runs. Rivet stops at the line, naming it, rather than going on with a wrong value:

| The stop | When |
|---|---|
| `` `x` is nil `` | `x!` where `x` is `nil` |
| `no place 3 in a list of 2` | `list[i]` with `i` below 1 or past the last item; a list never gives `nil` |
| an int `//` by 0 | an int `//` or `%` by 0, which has no answer |
| a field of an entity removed | reading or setting a field of an `entity struct` thing after `remove` |
| a child that is gone | a `type`'s child, not marked `?`, read after it was removed |
| `error("...")` | your own |

Off Roblox, `rivet run` shows the stop with its Rivet line:

```rivet,new
let scores = [3, 5]
print(scores[3])
```

```text
$ rivet run my-game/main.rivet
main.rivet:2: no place 3 in a list of 2
stacktrace:
[C] function error
Rivet's own Luau function rivet_past_end
main.rivet:2
```

On Roblox, a stop shows every Rivet line it passed through, where its thread started, and, on the server, the last remote calls the server heard ([shipping](guides/shipping.md#live-errors-by-rivet-line)).
