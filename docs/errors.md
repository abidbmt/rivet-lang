# Errors explained

Every error says where it is, what is wrong in words, marks the place, and often how to fix it in a `help` line. It starts with its code: `error[no-name]`. This page has a part for each code, and `rivet explain no-name` prints that part in the terminal. The editor shows the code beside the error. Each part shows code that fails, what Rivet says, why, and the fix. Every sample is checked by `cargo test`, so each error is word for word what Rivet says today.

| Code | What went wrong |
|---|---|
| [`syntax`](#syntax-the-text-cant-be-read-as-rivet) | the text can't be read as Rivet |
| [`no-name`](#no-name-a-name-that-isnt-there) | a name that isn't there |
| [`no-member`](#no-member-a-field-method-case-or-child-that-isnt-there) | a field, method, case or child that isn't there |
| [`order`](#order-a-name-used-before-the-line-that-makes-it) | a name used before the line that makes it |
| [`wrong-type`](#wrong-type-a-value-of-one-type-where-another-is-wanted) | a value of one type where another is wanted |
| [`numbers`](#numbers-an-int-that-would-get-a-fraction) | an int that would get a fraction |
| [`same`](#same--with-a-list-map-set-or-struct-just-made-which-is-never-the-same-one) | `==` with a list, map, set or struct just made, which is never the same one |
| [`read-only`](#read-only-a-let-or-a-property-roblox-only-lets-you-read-set) | a `let`, or a property Roblox only lets you read, set |
| [`needs-type`](#needs-type-a-value-whose-type-rivet-cant-tell) | a value whose type Rivet can't tell |
| [`maybe-nil`](#maybe-nil-a-value-that-may-be-nil-used-as-if-it-cant-be) | a value that may be nil, used as if it can't be |
| [`match`](#match-a-match-that-misses-a-case) | a `match` that misses a case |
| [`goes`](#goes-a-state-set-to-a-case-its-case-doesnt-go-to) | a state set to a case its case doesn't go to |
| [`result`](#result-a-result-left-unread-or-try-misplaced) | a Result left unread, or `try` misplaced |
| [`values`](#values-a-call-given-the-wrong-values) | a call given the wrong values |
| [`generic`](#generic-type-parameters-and-traits) | type parameters and traits |
| [`await`](#await-a-call-that-waits-without-await) | a call that waits, without `await` |
| [`flow`](#flow-if-loops-break-and-return) | `if`, loops, `break` and `return` |
| [`event`](#event-events-and-handlers) | events and handlers |
| [`lifetime`](#lifetime-until-defer-and-lifetime) | `until`, `defer` and `Lifetime` |
| [`side`](#side-the-server-and-the-client) | the server and the client |
| [`again`](#again-a-function-that-runs-again-which-keeps-or-reads-what-doesnt-go-back) | a function that runs again, which keeps or reads what doesn't go back |
| [`remote`](#remote-what-a-remote-sends-and-takes) | what a remote sends and takes |
| [`synced`](#synced-a-synced-var-changed-where-it-cant-be) | a synced var changed where it can't be |
| [`save`](#save-what-a-saved-struct-can-keep) | what a saved struct can keep |
| [`player`](#player-player-structs) | player structs |
| [`leaderboard`](#leaderboard-a-field-on-the-leaderboard) | a field on the leaderboard |
| [`product`](#product-a-robux-purchase-product) | a Robux purchase, `@product` |
| [`instance`](#instance-an-instances-block-and-its-children) | an Instance's block and its children |
| [`tag`](#tag-tag-structs-and-attributes) | tag structs and attributes |
| [`entity`](#entity-entity-struct-which-is-a-plain-struct-now) | `entity struct`, which is a plain struct now |
| [`input`](#input-input-structs-and-their-keys) | input structs and their keys |
| [`asset`](#asset-asset-structs-and-the-files-they-name) | asset structs, and the files they name |
| [`screen`](#screen-a-screen-that-follows-values) | a screen that follows values |
| [`rich`](#rich-rich-texts-tags-and-a-rich-where-a-string-goes) | rich text's tags, and a `Rich` where a string goes |
| [`kinds`](#kinds-a-type-of-its-own-type-coins-int-mixed-with-another-kind) | a type of its own, `type Coins: int`, mixed with another kind |
| [`test`](#test-tests-and-benches) | tests and benches |
| [`plugin`](#plugin-a-studio-plugins-names-used-in-a-game-or-a-games-in-a-plugin) | a Studio plugin's names used in a game, or a game's in a plugin |
| [`files`](#files-files-use-pub-and-packages) | files, `use`, `pub` and packages |
| [`twice`](#twice-a-name-or-key-given-twice) | a name or key given twice |
| [`roblox`](#roblox-robloxs-api-used-as-roblox-says-not-to) | Roblox's API used as Roblox says not to |
| [`limits`](#limits-past-what-a-luau-function-can-hold) | past what a Luau function can hold |
| [`planned`](#planned-a-form-that-is-planned-not-built-yet) | a form that is planned, not built yet |

Then the [warnings](#warnings), which have no code and never stop a build, and the [stops](#stops) a game can still make while it runs.

## `syntax`: the text can't be read as Rivet

```rivet,fails
fn heal(amount: int {
    print(amount)
}
```

```text
main.rivet:1:8: error[syntax]: this `(` is never closed
  1 | fn heal(amount: int {
    |        ^
```

A bracket left open, a word Rivet doesn't have, a string with no closing quote. The mark points at where reading stopped making sense, which may be a little before the real slip. `rivet fmt` and the editor's colours show where the text stops reading as you meant.

The rest of the file is still checked, as if the bracket, the `,` or the name were right, so one line that can't be read doesn't hide the mistakes in the others. What may only follow from that line isn't told.

### what Luau or another language writes

```rivet,fails
let names = ["Ana", "Bo"]

fn greet(asleep: bool) {
    for i, name in names {
        print("{i}. {name}")
    }

    if !asleep {
        print("Good morning")
    }
}
```

```text
main.rivet:4:9: error[syntax]: two names in a `for` go in `( )` in Rivet
  4 |     for i, name in names {
    |         ^^^^^^^
   help: a list's items, each after its place: `for (i, name) in names.enumerate() {`; a map's keys and values: `for (i, name) in names {`
main.rivet:8:8: error[syntax]: `!` before a value is `not` in Rivet
  8 |     if !asleep {
    |        ^
   help: write `not asleep`
```

`!`, `&&`, `||`, `~=`, `#list`, `elseif`, `function`, `then` and `end`, `part:Destroy()`, `'text'` and a table's `{ }` each name what Rivet writes. Where there is only one way to write it, `rivet fix` does.

### `??` with more than one value after it

```rivet,fails
fn cut(left: int?, size: int) -> int {
    left ?? size - 2
}

print(cut(nil, 8))
```

```text
main.rivet:2:5: error[syntax]: `??` takes all of `size - 2`, so write its brackets: `left ?? (size - 2)`
  2 |     left ?? size - 2
    |     ^^^^^^^^^^^^^^^^
   help: or `(left ?? size) - 2`, if that is what is meant
```

`??` takes all of what follows it, so `left ?? size - 2` gives `left` whole and never takes 2 from it. It could be read the other way too, so the brackets say which is meant. `rivet fix` writes what the line did.

### a word of Rivet's own as a name

```rivet,fails
struct Lamp {
    on: bool = false
}
```

```text
main.rivet:2:5: error[syntax]: `on` is a word of Rivet's own, so nothing else can be named it
  2 |     on: bool = false
    |     ^^
   help: choose another name, such as `is_on`
```

`on` starts a handler, so a field, a `let` or a function needs another name. The rest of the file is read as if the word were a name, so it is told once. The same goes for `type`, `match`, `in`, `use` and the rest of [Rivet's words](reference/README.md).

## `no-name`: a name that isn't there

```rivet,fails
let coins = 10
print(coin)
```

```text
main.rivet:2:7: error[no-name]: no name `coin` here
  2 | print(coin)
    |       ^^^^
   help: did you mean `coins`?
```

A name is used that was never made, or is spelt differently. Rivet has no globals, so a typo never quietly reads `nil` or makes a new global, as it does in Luau. The `help` names the nearest name there is.

A name made inside a block is gone after it, and a name made on the server is not on a client ([`side`](#side-the-server-and-the-client)).

### a Luau global Rivet writes another way

```rivet,fails
let coins = 40
let shown = tostring(coins)
```

```text
main.rivet:2:13: error[no-name]: `tostring(x)` is `"{x}"` in Rivet
  2 | let shown = tostring(coins)
    |             ^^^^^^^^
   help: a string's `{ }` shows any value as `print` does: a list, a map or a struct too
```

Luau's globals that Rivet has a form for are not there, and the error names the form: `tostring` is `"{x}"`, `tonumber` is `int.parse` or `number.parse`, `typeof` is `is`, `pairs`, `ipairs` and `next` are `for`, `select` and `unpack` are a parameter that takes any number of values and `list...`, `pcall` is `catch`, `wait` is `await task.wait`, `delay` is `after`, and Rivet has no metatables. Luau's `table` and `string` libraries are there, typed as Luau types them.

## `no-member`: a field, method, case or child that isn't there

### `T` has no field `f`

```rivet,fails
struct Kind {
    value: int
}

let gold = Kind(value: 5)
print(gold.valeu)
```

```text
main.rivet:6:12: error[no-member]: `Kind` has no field `valeu`
  6 | print(gold.valeu)
    |            ^^^^^
   help: did you mean `value`?
```

The same for a struct, a tag struct, a saved struct and a Roblox class. In Luau, `gold.valeu` is `nil`.

### an enum item that isn't there

```rivet,fails
let coin = Part(Material: .Neom, Parent: workspace)
```

```text
main.rivet:1:28: error[no-member]: `Enum.Material` has no `Neom`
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
main.rivet:7:11: error[no-member]: `Chest` has no child `Lit`, and Model has no `Lit`
  7 |     chest.Lit.Transparency = 1
    |           ^^^
   help: did you mean `Lid`?
```

A `type` names a model's children, so a child it doesn't name is an error, with the nearest one it does name.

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
main.rivet:10:10: error[no-member]: a line that begins with `.` goes on with the line above it
  10 |         .Rewarded
     |          ^^^^^^^^
    help: write `Opening.Rewarded`
```

A line that starts with `.` goes on from the line before, so `.Rewarded` here reads as `print(ready).Rewarded`. `rivet fmt`, which the editor runs on every save, shows it by indenting the line as a continuation. Write the case in full, `Opening.Rewarded`, at the start of a line.

### a Model has no `entered`

```rivet,fails
let hut = Model(Parent: workspace)

on hut.entered |player| {
    print("{player.Name} came in")
}
```

```text
main.rivet:3:8: error[no-member]: Model has no `entered`
  3 | on hut.entered |player| {
    |        ^^^^^^^
   help: `entered` is a method an `impl` adds to `BasePart`, and a `Model` is none
```

A player is in a part's box, so only a part has `entered` and `players`. For a model, put a part around it with `CanCollide: false` and `CanQuery: false`, and ask that part. [Areas and hits](guides/areas.md) has more.

## `order`: a name used before the line that makes it

```rivet,fails
fn price() -> int {
    BASE * 2
}

print(price())

let BASE = 10
```

```text
main.rivet:2:5: error[order]: `BASE` is made further down, and a function reads only the top-level names made above it
  2 |     BASE * 2
    |     ^^^^
   help: move `let BASE` above `fn price`
```

Top-level lines run in order when the game starts, and a function may be called by any of them, so it reads only the top-level names made above it. Move the `let` above the function. Functions themselves can call each other in any order.

In a game of several files, main.rivet runs last, and each other file in the order its `use` lines say ([files](tour/13-files.md)).

## `wrong-type`: a value of one type where another is wanted

```rivet,fails
fn heal(amount: int) {
    print(amount)
}

heal("lots")
```

```text
main.rivet:5:6: error[wrong-type]: expected int, and this is string
  5 | heal("lots")
    |      ^^^^^^
```

A value of one type is given where another is wanted: to a function, a field, a `let` with a type, or an operator. Change the value, or the type you declared.

## `numbers`: an int that would get a fraction

### `/` gives a number

```rivet,fails
var gold = 40
gold = gold / 3
```

```text
main.rivet:2:8: error[numbers]: expected int, and this is number
  2 | gold = gold / 3
    |        ^^^^^^^^
   help: `/` always gives a number; `//` divides ints into an int: `gold // 3`
```

An `int` is always whole, and `/` always gives a `number`. Divide with `//`, which rounds down, or turn a number into an int with `math.floor`, `math.ceil` or `math.round`. If the value really can have a fraction, declare it a `number`: `var gold: number = 40`.

### a change that makes an int a number

```rivet,fails
var score = 0
score += 1.5
```

```text
main.rivet:2:1: error[numbers]: `score` is an int, and this change makes it a number
  2 | score += 1.5
    | ^^^^^^^^^^^^
   help: `score` holds ints, since it starts as `0`, written whole: `var score: number = 0` holds any number
```

A name holds the type of the value it starts with, and `0` is an `int`. Start it at `0.0`, or write its type, `var score: number = 0`.

## `same`: `==` with a list, map, set or struct just made, which is never the same one

```rivet,fails
let carried: [string: string] = [:]
print(carried == [:])
```

```text
main.rivet:2:7: error[same]: this is always false: `[:]` makes a new map, and `==` asks whether two are the same map
  2 | print(carried == [:])
    |       ^^^^^^^^^^^^^^
   help: to ask whether it is empty: `carried.len() == 0`
```

```rivet,fails
struct Spot {
    x: int
    y: int
}

let start = Spot(x: 1, y: 2)
print(start == Spot(x: 1, y: 2))
```

```text
main.rivet:7:7: error[same]: this is always false: `Spot(...)` makes a new Spot, and `==` asks whether two are the same Spot
  7 | print(start == Spot(x: 1, y: 2))
    |       ^^^^^^^^^^^^^^^^^^^^^^^^^
   help: to compare the fields: `start.x == 1 and start.y == 2`
```

`==` asks whether two are the same value. A number, string, bool, enum case, Vector3 or value struct is the same as another that holds the same. A list, map, set or struct is the same only as itself, as a table is in Luau, so one just made (`[:]`, `[1, 2]`, `Set([])`, `Spot(...)`, `copy()`, `filter`, `map` or `list[a..b]`) is never `==` to another, and `!=` is always true. `contains` and a set's `has` ask `==` too. Ask what you mean: whether it is empty, `carried.len() == 0`, or its items, entries or fields, which the help writes out when they are few. A struct compared by what it holds is a `value struct`.

## `read-only`: a `let`, or a property Roblox only lets you read, set

```rivet,fails
let lives = 3
lives -= 1
```

```text
main.rivet:2:1: error[read-only]: `lives` is a `let`, which never changes
  2 | lives -= 1
    | ^^^^^
   help: declare it with `var lives` to change it
```

Make it with `var` where it is declared. A struct, list or map named with `let` can still change what it holds; only the name can't be set again.

The same for a property Roblox lets you read but not set, such as `Part.Mass`, and for a name that Roblox or Rivet gives, such as `workspace` or `math`.

## `needs-type`: a value whose type Rivet can't tell

```rivet,fails
let names = []
```

```text
main.rivet:1:13: error[needs-type]: an empty list needs its type: `let names: [string] = []`
  1 | let names = []
    |             ^^
```

There is nothing in the list to tell its type, so write it: `let names: [string] = []`. The same goes for an empty map, `[:]`.

## `maybe-nil`: a value that may be nil, used as if it can't be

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
main.rivet:9:12: error[maybe-nil]: expected int, and this is int?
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
main.rivet:2:1: error[maybe-nil]: `found` may be nil (BasePart?), so it has no `Transparency` to set
  2 | found.Transparency = 1
    | ^^^^^
   help: handle the nil where `found` is made: `if let found = workspace.FindFirstChild("Door") as? BasePart { ... }`
```

Handle the `nil` first, or read through it with `?.`, which gives `nil` instead of stopping: `found?.Transparency`.

### `x` may be nil again when it is read

```rivet,fails
struct Rider {
    name: string
    horse: string? = nil
}

fn say(rider: Rider) {
    if rider.horse != nil {
        print("{rider.name} rides {string.upper(rider.horse)}")
    }
}
```

```text
main.rivet:8:49: error[maybe-nil]: expected string, and this is string?
  8 |         print("{rider.name} rides {string.upper(rider.horse)}")
    |                                                 ^^^^^^^^^^^
   help: a field can change after the test, so it isn't sure: name it first, `let horse = rider.horse`, and test `horse`
```

A `let`, a parameter and a loop's name never change, so where a test said one is there, it is ([a name you tested](tour/07-nil.md#a-name-you-tested)). A `var`, a field and a call may give something else the next time. `if let` reads the value once and names it.

### `??` is for a value that may be nil

```rivet,fails
on Players.entered |player| {
    let body = player.Character ?? return
    let humanoid = body.Humanoid ?? return
    humanoid.WalkSpeed = 20
}
```

```text
main.rivet:3:20: error[maybe-nil]: `??` is for a value that may be nil, and this Humanoid never is
  3 |     let humanoid = body.Humanoid ?? return
    |                    ^^^^^^^^^^^^^
   help: write `body.Humanoid`, with nothing after it
```

A character has a `Humanoid`, so there is nothing to handle. The same goes for `!` and `?.` after a value that is always there. `rivet fix` takes them out.

### a field read through `?.` can't be set

```rivet,fails
let found = workspace.FindFirstChild("Door") as? BasePart
found?.Transparency = 1
```

```text
main.rivet:2:1: error[maybe-nil]: a field read through `?.` can't be set: there may be nothing to set it on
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

### a map's entry may be missing

```rivet,fails
let bonus: [string: int] = [:]
bonus["Ana"] *= 2
```

```text
main.rivet:2:1: error[maybe-nil]: a map's entry may be missing, so only `+=` and `-=` change it, from 0
  2 | bonus["Ana"] *= 2
    | ^^^^^^^^^^^^^^^^^
   help: say what a missing one is: `bonus["Ana"] = (bonus["Ana"] ?? 1) * 2`
```

`+=` and `-=` on a map of numbers start a missing entry at 0, so a count kept per key is `counts[k] += 1`. Any other change has no number to start from: say what a missing entry is with `??`, as the `help` shows, or `!` where a missing one is a mistake.

## `match`: a `match` that misses a case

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
main.rivet:8:5: error[match]: this `match` misses `Staff`
  8 |     match tool {
    |     ^^^^^^^^^^^^
   help: add `Staff => ...`, or `_ => ...` for the rest
```

A `match` must handle every case, so a case added later can't be forgotten anywhere. Add the arm, or `_ => ...` for every case not named, if the rest really are all alike.

### `is` asks which case one is

```rivet,fails
enum Goal {
    Walking
    Stunned(ends: number)
}

fn can_act(goal: Goal) -> bool {
    goal != .Stunned
}
```

```text
main.rivet:7:5: error[match]: `is not` asks which case a `Goal` is: `goal is not .Stunned`
  7 |     goal != .Stunned
    |     ^^^^^^^^^^^^^^^^
```

A `Stunned` holds a time, so there are many of them, and `==` asks for one: `goal == .Stunned(ends: 12)`. `is` asks only which case it is. An enum whose cases hold nothing is compared with `==` alone, and `is` there is this error too. `rivet fix` writes the right one ([asking for one case](tour/06-enums.md#asking-for-one-case)).

## `goes`: a state set to a case its case doesn't go to

```rivet,fails
enum Watch {
    Patrol -> Listen | Chase
    Listen -> Chase | Patrol
    Chase -> Patrol
}

struct Guard {
    watch: Watch = .Patrol
}

fn step(guard: Guard) {
    match guard.watch {
        Patrol => guard.watch = .Listen
        Listen => guard.watch = .Chase
        Chase => guard.watch = .Listen
    }
}
```

```text
main.rivet:15:18: error[goes]: `guard.watch` can't go from Chase to Listen: Chase goes to Patrol
  15 |         Chase => guard.watch = .Listen
     |                  ^^^^^^^^^^^^^^^^^^^^^
    help: if it may, name it after `Chase ->` in `enum Watch`
```

An enum whose cases say where they go, with `->`, is a state machine, and every place that holds one goes only where its case says. Where Rivet knows the case, in a `match` arm, after a set, in an `if` that compared it, or in a block tied `until` the place, a wrong move is this error, and a right one costs nothing when the game runs. Elsewhere the move is checked as it happens, and a wrong one [stops](#stops). If the guard may stop chasing to listen, say so: `Chase -> Patrol | Listen`.

```rivet,fails
enum Round {
    Waiting -> Playing
    Playing -> Over
    Over -> Waiting
    Closed
}

var round = Round.Waiting

fn close() {
    round = .Closed
}
```

```text
main.rivet:11:5: error[goes]: `round` can't go to Closed: no case of `Round` goes there
  11 |     round = .Closed
     |     ^^^^^^^^^^^^^^^
    help: a place may start in any case, but goes only where a case's `->` says: name it after each case that may go there
```

A case with no `->` is an end: it goes nowhere. One that no case names after `->` can only be where a place starts, `var round = Round.Closed`.

## `result`: a Result left unread, or `try` misplaced

### a Result nobody looks at

```rivet,fails
fn buy(coins: int, price: int) -> Result[int, string] {
    if price > coins { Err("too poor") } else { Ok(coins - price) }
}

buy(5, 10)
```

```text
main.rivet:5:1: error[result]: this gives back a Result, and nothing looks at it: what went wrong would be lost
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
main.rivet:10:16: error[result]: this fails with Why, and this function's errors are string
  10 |     let left = try buy(coins)
     |                ^^^^^^^^^^^^^^
```

`try` gives back the error as it is, so the function's own error type must be the same. Make both the same type, or `match` the call and give back an error of the function's own type.

## `values`: a call given the wrong values

```rivet,fails
fn heal(amount: int) {
    print(amount)
}

heal(5, 10)
```

```text
main.rivet:5:1: error[values]: `heal` takes 1 value, and is given 2
  5 | heal(5, 10)
    | ^^^^^^^^^^^
   help: it is `heal(amount: int)`
```

The same for a struct made with a field missing or named twice, an enum case with values, and a pattern that names more values than its case holds.

A pattern takes a case's values in order, so a name one of them has stands at its place:

```rivet,fails
enum Step {
    Move(from: Vector3, to: Vector3)
    Rest
}

fn length(step: Step) -> number {
    match step {
        Move(to, from) => (to - from).Magnitude
        Rest => 0
    }
}
```

```text
main.rivet:8:14: error[values]: `to` stands where `Move` holds `from`: values without names are taken in order, so `to` would be its `from`
  8 |         Move(to, from) => (to - from).Magnitude
    |              ^^
   help: write them in order, `Move(from, to)`, or take one by its name, `to: to`
```

A struct's pattern, `let Shot(to, from) = shot`, takes each field by its name, so there the order is free; a case's values may have no names, so a case's pattern goes by place, and a name in the wrong place would quietly swap them.

A function's first lines that stop on its values are worked out where a call writes those values out, so a call they would surely stop is an error, with the function's own message:

```rivet,fails
every(0) {
    print("a turn")
}
```

```text
main.rivet:1:7: error[values]: `every` waits more than 0 seconds from one turn to the next, and this is 0
  1 | every(0) {
    |       ^
   help: `every` checks this before it starts, and stops
```

Lines given after a call go to a function whose last value is a `block`:

```rivet,fails
fn heal(amount: int) {
    print(amount)
}

heal(5) {
    print("healed")
}
```

```text
main.rivet:5:9: error[values]: `heal` takes no block after its call
  5 | heal(5) {
    |         ^
   help: a function given lines after its call names them last: `fn every(seconds: number, turn: block)`
```

## `generic`: type parameters and traits

```rivet,fails
fn first[T](items: [T]) -> T? {
    items[1]
}

let pick = first
```

```text
main.rivet:5:12: error[generic]: `first` is generic, so it is called, not held
  5 | let pick = first
    |            ^^^^^
   help: `|x| first(x)` holds a call of it
```

A generic function is made for each type it is called with, so it can't be held as one value. Hold a call of it instead: `let pick = |items: [int]| first(items)`. The same code covers traits: a bound that names no trait, a type that lacks a method its trait names, and a trait used as a type.

## `await`: a call that waits, without `await`

```rivet,fails
fn rest() {
    await task.wait(2)
}

fn round() {
    rest()
}
```

```text
main.rivet:6:5: error[await]: `rest` can wait, and other code runs meanwhile: write `await` before the call
  6 |     rest()
    |     ^^^^^^
```

While a call waits, other code runs, and the world may have changed when it returns: the player may have left, the part may be gone. So every call that can wait says `await`, and so does every call of a function whose lines wait. Read each `await` as "check your assumptions after this line".

### a line that reads, waits, and then sets

```rivet,fails
saved struct Purse {
    coins: int = 100
}

fn price_of(item: int) -> int {
    await task.wait(1)
    item * 10
}

fn buy(purse: Purse, item: int) {
    purse.coins = purse.coins - await price_of(item)
}

on Purse.added |player, purse| {
    await buy(purse, 2)
}
```

```text
main.rivet:11:19: error[await]: `purse.coins` is read here, then the line waits, so whatever changes it meanwhile is lost
  11 |     purse.coins = purse.coins - await price_of(item)
     |                   ^^^^^^^^^^^
    help: `purse.coins -= await price_of(item)` waits first, and then changes it
```

The line reads 100 coins, waits for the price, and sets what is left of those 100. If 500 coins came in meanwhile, they are gone. `purse.coins -= await price_of(item)` waits first, and then takes the price from what is there, and `rivet fix` writes it. Where no short form says the line, wait on the line before:

```rivet,new
var best = 0

fn score_of(round: int) -> int {
    await task.wait(1)
    round * 100
}

fn play(round: int) {
    let score = await score_of(round)
    best = math.max(best, score)
}

spawn {
    await play(1)
    print(best)
}
```

A name that only its own function sets can't change while the line waits, so it gets no error.

## `flow`: `if`, loops, `break` and `return`

```rivet,fails
fn pay(coins: int) {
    break
}
```

```text
main.rivet:2:5: error[flow]: `break` needs a loop around it
  2 |     break
    |     ^^^^^
```

`break` and `continue` leave a loop, and `return` leaves a function or handler. `break rows` leaves the loop named `rows: for ...` around it, so the name must be on a loop the `break` is inside, in the same function. The same code covers an `if` that gives a value with no `else`, and a function whose last line gives no value though it says it gives one back.

## `event`: events and handlers

```rivet,fails
fn start_match() {
    on RunService.Heartbeat |dt| {
        print(dt)
    }
}
```

```text
main.rivet:2:8: error[event]: this event never ends, and these lines can run more than once: each run adds a handler, and none is ever removed
  2 |     on RunService.Heartbeat |dt| {
    |        ^^^^^^^^^^^^^^^^^^^^
   help: say when it ends, as in `on RunService.Heartbeat until arena |dt| { }`, or move it to the top level
```

Each call of `start_match` would add another handler, and none would ever be removed. Say what it ends with: `on RunService.Heartbeat until arena |dt|`, with an Instance or a `Lifetime` ([lifetimes and cleanup](guides/lifetimes.md)). A handler at the top level runs once, so it needs none.

### an event used as a property

```rivet,fails
client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        TextButton(Text: "Buy", Activated: || print("bought"))
    }
}
```

```text
main.rivet:5:33: error[event]: `Activated` is an event, not a property: `on` hears it
  5 |         TextButton(Text: "Buy", Activated: || print("bought"))
    |                                 ^^^^^^^^^
   help: give it a name, `let button = TextButton(...)`, and on a line after that one `on button.Activated { print("bought") }`
```

An Instance is made with its properties; what happens to it is heard with `on`, which needs to know whose event it is. So the button gets a name first:

```rivet,new
client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        let button = TextButton(Text: "Buy")

        on button.Activated {
            print("bought")
        }
    }
}
```

`on Activated { ... }` in the button's own block, `button.Activated.Connect(...)` and `await tween.Completed` say the same.

## `lifetime`: `until`, `defer` and `Lifetime`

```rivet,fails
for i in 1..3 {
    defer {
        break
    }
}
```

```text
main.rivet:3:9: error[lifetime]: `break` can't leave a `defer`: it runs every line, so all of it cleans up
  3 |         break
    |         ^^^^^
   help: put the lines to skip inside an `if`
```

A `defer` block runs when its block ends, however it ends, to clean up. So it runs to its last line. See [lifetimes and cleanup](guides/lifetimes.md).

```rivet,fails
fn start_round() {
    every(5) {
        print("five seconds more")
    }
}
```

```text
main.rivet:2:5: error[lifetime]: `every` lasts until its `until`, and these lines can run more than once: each run starts one more, and none is ever ended
  2 |     every(5) {
    |     ^^^^^^^^
   help: say when it ends, as in `every(5) until arena { }`, or move it to the top level
```

An `every` runs until its `until` ends, and each call of `start_round` would start one more. Say what it lasts until, `every(5) until arena`, with an Instance or a `Lifetime`. At the top level it runs once, so it needs none.

## `side`: the server and the client

### `x` lives on the server, and this runs on the client

```rivet,fails
var round = 1

client {
    print(round)
}
```

```text
main.rivet:4:11: error[side]: `round` lives on the server, and this runs on the client
  4 |     print(round)
    |           ^^^^^
   help: a `synced var` is sent to every client each time it changes: `synced var round = 1`
```

A name on one side doesn't exist on the other. Send it: a [`synced var`](guides/synced.md) for state every client shows, a [client remote](guides/remotes.md) for a moment, or `client let` for the client's own.

A `let` of a list or struct is on both sides while no code changes it. The top lines of a file run on the server, so a line that changes it, itself or through a method, makes it the server's:

```rivet,fails
struct Field {
    walls: [Vector3] = []

    fn wall(self, at: Vector3) {
        self.walls.push(at)
    }
}

let field = Field()
field.wall(Vector3(0, 0, 9))

client {
    print(field.walls.len())
}
```

```text
main.rivet:13:11: error[side]: `field` lives on the server, and this runs on the client
  13 |     print(field.walls.len())
     |           ^^^^^
    help: `field.wall(...)` changes the server's alone. Make it whole in a function, `let field = made()`, and each side has its own
```

Make it whole in a function, and each side has its own, with the walls in it:

```rivet
struct Field {
    walls: [Vector3] = []

    fn wall(self, at: Vector3) {
        self.walls.push(at)
    }
}

fn made() -> Field {
    let field = Field()
    field.wall(Vector3(0, 0, 9))
    field
}

let field = made()

client {
    print(field.walls.len())
}

print(field.walls.len())
```

What a function makes is on both sides only where each side would make the same. One that rolls a number, reads a clock, an Instance or a `var`, or changes something is the server's:

```rivet,fails
fn rolled() -> [int] {
    [1, 2, 3].map(|_| math.random(1, 6))
}

let dice = rolled()

client {
    print(dice[1])
}
```

```text
main.rivet:8:11: error[side]: `dice` lives on the server, and this runs on the client
  8 |     print(dice[1])
    |           ^^^^
   help: working it out rolls a number, so a client can't make the same: send it in a client remote, or give the client its own with `client let`
```

With a `Random` and a seed, `Random(7).NextInteger(1, 6)`, both roll the same.

### `launch` can't run on the client: `shots` lives on the server

A step of [`rivet.act`](guides/at-once.md) runs on the player's machine too. What stands under `if at.server` runs on the server alone and is in no client's code, so there, and only there, it may name what the server alone has:

```rivet,fails
use rivet.act.{screen_of, Nothing, Press, Rules, Step, Thing}

struct Hands {
    fire: Press = Press()
}

type Gunner = Thing[Nothing, Nothing, Nothing, Hands]
type Now = Step[Nothing, Nothing, Nothing, Hands, string]

let shots: [int] = []

fn launch(gunner: Gunner) {
    shots.push(gunner.id)
}

fn step(gunner: Gunner, at: Now) {
    if gunner.hands.fire.take() {
        launch(gunner)
    }
}

let rules = Rules(near: Nothing(), own: Nothing(), kept: Nothing(), hands: Hands(), step: step)

client let screen = screen_of(rules, Players.LocalPlayer!, |heard| {
    print(heard)
})
```

```text
main.rivet:18:9: error[side]: `launch` can't run on the client: `shots` lives on the server
  18 |         launch(gunner)
     |         ^^^^^^
    help: what only the server does goes under `if at.server { ... }`, which no client is sent
```

```rivet
use rivet.act.{screen_of, Nothing, Press, Rules, Step, Thing}

struct Hands {
    fire: Press = Press()
}

type Gunner = Thing[Nothing, Nothing, Nothing, Hands]
type Now = Step[Nothing, Nothing, Nothing, Hands, string]

let shots: [int] = []

fn launch(gunner: Gunner) {
    shots.push(gunner.id)
}

fn step(gunner: Gunner, at: Now) {
    if gunner.hands.fire.take() {
        if at.server {
            launch(gunner)
        }
    }
}

let rules = Rules(near: Nothing(), own: Nothing(), kept: Nothing(), hands: Hands(), step: step)

client let screen = screen_of(rules, Players.LocalPlayer!, |heard| {
    print(heard)
})
```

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
main.rivet:6:5: error[side]: `cooled` runs on one player's client: name the player first
  6 |     cooled(3)
    |     ^^^^^^^^^
   help: `cooled(player, 3)`, or `cooled.all(3)` for every player
```

The server calls a client remote on one player's client, so it names the player first, or calls `.all` for every player.

## `again`: a function that runs again, which keeps or reads what doesn't go back

```rivet,fails
use rivet.act.{Nothing, Rules, Step, Thing}

struct Near {
    speed: number = 16
}

type Runner = Thing[Near, Nothing, Nothing, Nothing]
type Now = Step[Near, Nothing, Nothing, Nothing, string]

var steps = 0

fn step(runner: Runner, at: Now) {
    steps += 1
    runner.near.speed += math.random()
}

let rules: Rules[Near, Nothing, Nothing, Nothing, string] = Rules(
    near: Near(),
    own: Nothing(),
    kept: Nothing(),
    hands: Nothing(),
    step: step,
)
```

```text
main.rivet:13:5: error[again]: `step` can go back and run this again, and `steps` doesn't go back with it
  13 |     steps += 1
     |     ^^^^^^^^^^
    help: keep it in `runner`, which does; what only the server does goes under `if at.server`
main.rivet:14:26: error[again]: `step` can go back and run this again, and `math.random()` is another number then
  14 |     runner.near.speed += math.random()
     |                          ^^^^^^^^^^^^^
    help: a `Random` made from what it is given gives the same each time: `Random(at.tick).NextNumber()`
```

[`rivet.act`](guides/at-once.md) runs a `step` on the player's machine at once. When the server disagrees, it puts back what the step was given and runs the step again. Anything else it changed stays changed, and a clock, a random number or an Instance says something else the second time. So a step changes only its own thing, and reads the time from `at.now()`, a place from `at.place(thing)` and chance from a `Random` with a seed. What is done once, on the server, goes under `if at.server`.

A map or a set comes in no set order: the same keys can come one way on the server and another way on the player's machine. A step may still go through one for what is the same in any order: each item by itself, a sum, the most or the least. Where the order matters, it is an error:

```rivet,fails
use rivet.act.{Nothing, Rules, Step, Thing}

struct Near {
    charge: int = 40
    foes: [int: int] = [:]    -- each one's health
}

type Tower = Thing[Near, Nothing, Nothing, Nothing]
type Now = Step[Near, Nothing, Nothing, Nothing, string]

fn step(tower: Tower, at: Now) {
    let near = tower.near

    for (id, health) in near.foes {
        let hit = math.min(near.charge, health)
        near.foes[id] = health - hit
        near.charge -= hit
    }
}

let rules: Rules[Near, Nothing, Nothing, Nothing, string] = Rules(
    near: Near(),
    own: Nothing(),
    kept: Nothing(),
    hands: Nothing(),
    step: step,
)
```

```text
main.rivet:14:25: error[again]: `step` can go back and run this again, and a map comes in no set order, so `tower.near.charge` may be another for each item
  14 |     for (id, health) in near.foes {
     |                         ^^^^^^^^^
    help: put its keys in a list, `sort` it, and go through that
```

Whoever comes first takes the most. With the keys in a list that is sorted, that is the same one everywhere:

```rivet
struct Tower {
    charge: int = 40
    foes: [int: int] = [:]
}

fn shoot(tower: Tower) {
    let ids: [int] = []

    for (id, _) in tower.foes {
        ids.push(id)
    }

    ids.sort(|a, b| a < b)

    for id in ids {
        let health = tower.foes[id] ?? continue
        let hit = math.min(tower.charge, health)
        tower.foes[id] = health - hit
        tower.charge -= hit
    }
}
```

The error is told in the function that has the line, also when the step calls that function. A library of your own marks its function with [`@again`](../language.md#functions-that-run-again).

## `private`: a field only its own file reads and sets

```rivet,fails
use rivet.act.{Since}

let reload = Since()
reload.began = 40
```

```text
main.rivet:4:8: error[private]: `began` of `Since` is private: only `rivet.act` reads and sets it
  4 | reload.began = 40
    |        ^^^^^
   help: it has `start()`, `steps()`, `age()`, `age_at()`, `phase()`, `beat()`, `freeze()`, `frozen()`, `tick()`
```

A field marked `@private` is how a struct does its work, not what it is for: the file it is in keeps it right, and any other file asks a method. The help names the fields and methods that are open. In your own struct, give the method that is missing, or take the `@private` away.

## `remote`: what a remote sends and takes

```rivet,fails
server remote fn buy(item: string) {
    print(item)
}
```

```text
main.rivet:1:18: error[remote]: a server remote's first value is the player who called it
  1 | server remote fn buy(item: string) {
    |                  ^^^
   help: `server remote fn buy(player: Player, ...)`
```

Roblox says which player called, so the server always knows, and a client can't claim to be another player. A client calls `buy("sword")`, and the server's function takes `(player: Player, item: string)`. The same code covers what a remote can send: values a client can't fake into something else, and `@limit` on how often it may be called ([remotes](guides/remotes.md)). A remote can give back an Instance by itself, `-> Part`: its `await` waits until the client has it. Inside a list or a struct nothing would wait for it, so that is an error ([an Instance the player may not have yet](guides/remotes.md#an-instance-the-player-may-not-have-yet)).

What a player's hands hold in [`rivet.act`](guides/at-once.md) is sent too, field by field: a `Press`, a bool, a number, a Vector2, a Vector3, or a struct of these. A field that can't be sent is an error where it is written:

```rivet,fails
use rivet.act.{Nothing, Rules, Step, Thing}

enum Gait { Walk, Run }

struct Near {
    speed: int = 16
}

struct Hands {
    gait: Gait = .Walk
}

type Runner = Thing[Near, Nothing, Nothing, Hands]

fn step(runner: Runner, at: Step[Near, Nothing, Nothing, Hands, Nothing]) {
    runner.near.speed = if runner.hands.gait == .Run { 32 } else { 16 }
}

let rules = Rules(near: Near(), own: Nothing(), kept: Nothing(), hands: Hands(), step: step)
```

```text
main.rivet:10:5: error[remote]: `Hands.gait` can't be sent: a player's hands hold no `Gait`
  10 |     gait: Gait = .Walk
     |     ^^^^
    help: they hold `Press`es, bools, numbers, Vector2s, Vector3s and structs of these
```

Here `runs: bool = false` says as much. What the player hasn't chosen yet may be `nil`, `gear: int? = nil`, and is sent as `nil`.

## `synced`: a synced var changed where it can't be

```rivet,fails
synced var round_left = 60

client {
    round_left = 0
}
```

```text
main.rivet:4:5: error[synced]: `round_left` is synced from the server to every client: a change here would be lost at its next send
  4 |     round_left = 0
    |     ^^^^^^^^^^^^^^
   help: change it on the server, from a server remote
```

The server's next send would undo it. Ask the server to change it, through a `server remote fn`.

An Instance it holds may be `nil`, `Model?`: a player may not have it yet, or be too far away for it to be streamed in.

## `save`: what a saved struct can keep

### a data store can't keep it

```rivet,fails
saved struct Garden {
    coins: int = 0
    shed: Part? = nil
}
```

```text
main.rivet:3:5: error[save]: a data store can't keep `shed`: it holds Part
  3 |     shed: Part? = nil
    |     ^^^^
   help: an Instance can't be saved: save what makes it, such as its position
```

A saved field holds what a data store can keep: numbers, strings, bools, enums, `Vector3`, `CFrame`, `Color3`, and lists, sets, maps and structs of these. Save what the game needs to make the Instance again, such as where it was.

### a `saved remote fn` is given what a save can hold

```rivet,fails
saved struct Soldier {
    lives: int = 3
}

saved remote fn strike(soldier: Soldier, by: Player) {
    soldier.lives -= 1
    print("struck by {by.Name}")
}
```

```text
main.rivet:5:42: error[save]: `by` goes to the server that has the save through a data store, which keeps no Player
  5 | saved remote fn strike(soldier: Soldier, by: Player) {
    |                                          ^^
   help: give their user id: `by: int`
```

The server that has the save may be another one, so what goes there lies in the data store for a moment. A Player is only here: send their user id, or their name. What it gives back has the same limits, and no `?`: `nil` is the answer when no server did it.

### a saved field needs a default

```rivet,fails
saved struct Garden {
    coins: int
}
```

```text
main.rivet:2:5: error[save]: `coins` needs a default: a new player starts with it
  2 |     coins: int
    |     ^^^^^
   help: `coins: int = 0`
```

A new player starts with each field's default, so every field has one.

### a saved struct renamed

```rivet,fails
saved struct Garden {
    coins: int = 0
}

@was(Garden)
saved struct Yard {
    coins: int = 0
}
```

```text
main.rivet:5:1: error[save]: `Garden` is the data store of `Garden`, so `Yard` and `Garden` would share each player's save
  5 | @was(Garden)
    | ^^^^^^^^^^^^
   help: a saved struct's old name is one no other saved struct keeps its saves under
```

`@was(Garden)` before a saved struct keeps the saves of a struct renamed from `Garden`, in the data store `Garden`. Another saved struct keeps its saves there already, so the two would share each player's save. An old name is one no other saved struct keeps its saves under.

The game's saves.lock names each data store an earlier build kept saves in, and a store no saved struct keeps now is an error too: `` `Yard` is a new saved struct, and none keeps the saves `Garden` kept in an earlier build ``. If `Yard` is `Garden` renamed, write `@was(Garden)` above it, and every player keeps their save. To let the saves go, take `Garden` out of saves.lock ([saving](guides/saving.md#changing-a-saves-shape)).

## `player`: player structs

### a player's field needs a default

```rivet,fails
player struct Bag {
    coins: int
}
```

```text
main.rivet:2:5: error[player]: `coins` needs a default: each player's starts with it as they join
  2 |     coins: int
    |     ^^^^^
   help: `coins: int = 0`
```

Rivet makes each player's `Bag` as they join, with no values given, so each field starts from its default ([players](guides/players.md)).

### `.mine` can't hold it

```rivet,fails
player struct Cutter {
    swings: int = 0
    log: Part? = nil
}

client {
    print(Cutter.mine.log == nil)
}
```

```text
main.rivet:7:11: error[player]: `Cutter.mine` can't hold `log`, a `Part?`: a client's copy holds what a save can, and players
  7 |     print(Cutter.mine.log == nil)
    |           ^^^^^^^^^^^^^^^
   help: ints, numbers, strings, bools, moments, enums, Vector3, CFrame, Color3, players, and lists, sets, maps and structs of these; send the rest with a client remote
```

The server sends a client the fields of its player struct that the client reads, as it sends a save, and a player as their user id, which the client finds again. A field that holds any other Instance stays on the server, since a client may not have it: send what the client needs of it, such as its name, in a field of its own or a client remote.

A player may have left by the time the copy arrives, so the type says what is there then. `Player?` is `nil`, and a list, a set or a map is without them:

```rivet,fails
enum Trading {
    Alone
    With(who: Player)
}

player struct Trader {
    trading: Trading = .Alone
}

client {
    print(Trader.mine.trading is .Alone)
}
```

```text
main.rivet:11:11: error[player]: `Trader.mine` can't hold `trading`, a `Trading`: in it is a `Player`, who may have left
  11 |     print(Trader.mine.trading is .Alone)
     |           ^^^^^^^^^^^^^^^^^^^
    help: a player may have left: hold a `Player?`, `nil` once they have, or hold them in a list, a set or a map, which they drop out of
```

`With(who: Player?)` is right, and the screen says what it shows of a trade with nobody.

### `until life` goes in a player struct

```rivet,fails
saved struct Guise {
    disguised: bool = false until life
}
```

```text
main.rivet:2:29: error[player]: a saved field is kept between visits, so `disguised` can't go back each life
  2 |     disguised: bool = false until life
    |                             ^^^^^^^^^^
   help: what lasts one life goes in a `player struct`, as `disguised: bool = false until life`
```

A field that lasts `until life` goes back to its default each time a player's character dies or is removed, so it belongs to what a player holds while they are here: a `player struct`. A saved field is kept between visits, and a plain struct has no player. `life` is the only end a field takes for now: a round's fields go back when the round code calls `Guise.reset()` ([players](guides/players.md#what-lasts-one-life-until-life)).

## `leaderboard`: a field on the leaderboard

```rivet,fails
saved struct Stats {
    @leaderboard
    seen: [string] = []
}
```

```text
main.rivet:3:5: error[leaderboard]: the leaderboard shows ints, numbers, strings and bools, and `seen` is [string]
  3 |     seen: [string] = []
    |     ^^^^
   help: show a number worked out from it, with a method: `@leaderboard fn worth(self) -> int`
```

Roblox's player list shows one plain value for each player. Show a number worked out from the field instead, such as how many it holds:

```rivet,new
saved struct Stats {
    seen: [string] = []

    @leaderboard
    fn found(self) -> int {
        self.seen.len()
    }
}
```

## `product`: a Robux purchase, `@product`

```rivet,fails
saved struct Garden {
    seeds: int = 0
}

@product(3485522871)
@limit(per_second: 1)
server remote fn seed_pack(player: Player, garden: Garden) {
    garden.seeds += 5
}
```

```text
main.rivet:5:10: error[product]: a product is named here, not numbered: `rivet products` makes it on Roblox and keeps its id in products.lock
  5 | @product(3485522871)
    |          ^^^^^^^^^^
   help: `@product("250 coins", robux: 25)`: the name players see, and its price
```

A product's function runs once for each purchase Roblox confirms, never because a client asked, so it needs no limit. It can't wait either: Roblox wants its answer at once ([saving](guides/saving.md#robux-purchases)).

## `instance`: an Instance's block and its children

```rivet,fails
let door = Model(Name: "Door", Parent: workspace) {
    Part(Name: "Frame", Parent: workspace)
}
```

```text
main.rivet:2:33: error[instance]: this goes in the Instance whose block it is in, so it takes no `Parent`
  2 |     Part(Name: "Frame", Parent: workspace)
    |                                 ^^^^^^^^^
   help: leave out `Parent`, or make it outside the block
```

What an Instance's block makes are its children, so their `Parent` is already said.

## `tag`: tag structs and attributes

```rivet,fails
tag struct Lava: BasePart {
    damage: int
}
```

```text
main.rivet:2:5: error[tag]: `damage` needs a default: an Instance tagged in Studio may not have it
  2 |     damage: int
    |     ^^^^^^
   help: `damage: int = 0`, or `damage: int?`
```

A tag struct's fields are the tagged Instance's attributes, and a part tagged by hand in Studio may have none set. Give a default, or make it `int?` and handle the `nil` ([tags](guides/tags.md)).

## `entity`: `entity struct`, which is a plain struct now

```rivet,fails
entity struct Mote {
    age: number = 0
}

let mote = Mote.add()

on RunService.Heartbeat |dt| {
    for mote in Mote {
        mote.age += dt

        if mote.age > 4 {
            Mote.remove(mote)
        }
    }
}
```

```text
main.rivet:1:1: error[entity]: `entity struct` is gone: what comes by the thousand is a plain struct in a list
  1 | entity struct Mote {
    | ^^^^^^
   help: write `struct Mote` and `let motes: [Mote] = []`: `motes.push(Mote(...))` adds one, and `motes.retain(|mote| ...)` goes over them and keeps those it gives `true` for
```

`entity struct` is gone (25 December 2026): a plain struct is an array in the Luau now, and steps 50,000 things in 2 ms. The list is yours to name, and one `retain` does what the loop and `remove` did:

```rivet,new
struct Mote {
    age: number = 0
}

let motes: [Mote] = []
motes.push(Mote())

on RunService.Heartbeat |dt| {
    motes.retain(|mote| {
        mote.age += dt
        mote.age < 4
    })
}
```

`Mote.len()` is `motes.len()`. Where another thing keeps one, it can't ask `Mote.has(mote)`: give the struct a `gone: bool = false`, and set it as the mote is taken out ([many things at once](guides/entities.md)).

## `input`: input structs and their keys

```rivet,fails
input struct Controls {
    @keys(.MouseLeftButton, touch: "Swing")
    swing: bool
}
```

```text
main.rivet:3:5: error[input]: `swing` has no gamepad button, so a player with a gamepad or on a console can't use it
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
main.rivet:15:12: error[input]: the game never reads `Controls.of(player).swing`, so no client sends its state
  15 |     expect(Controls.of(ana).swing)
     |            ^^^^^^^^^^^^^^^^^^^^^^
    help: the game hears `Controls.swing` pressed, and no more: test what a press does
```

Each client sends the server what the game hears of an action, and no more: here each press, with no state. A test that reads the state, or hears `Released`, would check what no client sends, so it is an error. Test what the game does with a press: count the swings.

### a limit on a stick

```rivet,fails
input struct Controls {
    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    @limit(per_second: 4)
    lean: Vector2
}

on Controls.lean.StateChanged |player, lean| {
    print("{player.Name} leans {lean.X}")
}
```

```text
main.rivet:3:5: error[input]: `lean` sends each change of its state, and a change dropped would leave the server's state wrong until the next
  3 |     @limit(per_second: 4)
    |     ^^^^^^^^^^^^^^^^^^^^^
   help: a client sends a stick or trigger at most 20 times a second already: `@limit` a button or an `Aim`
```

A button's or an `Aim`'s press can be dropped, and its release then changes nothing. A stick's or trigger's change carries its state, so a change dropped would leave the server's state wrong until the next one, and a client sends them at most 20 times a second already. Limit the buttons the game hears.

### a hand with no reach

```rivet,fails
input struct Body {
    @track(.RightHand)
    right: CFrame
}
```

```text
main.rivet:3:5: error[input]: `right` doesn't say how far it reaches, so the server can't tell a hand from one a client made up
  3 |     right: CFrame
    |     ^^^^^
   help: `@reach(4)`: the studs the hand may be from the head
```

A client sends where its player's head and hands are, and a client can be changed to send anything. With `@reach(4)`, the server pulls a hand more than 4 studs from the head back to 4, and the head to its reach of the character's root, so no player grabs across the map ([heads and hands](guides/input.md#heads-and-hands-for-vr)).

## `asset`: asset structs, and the files they name

```rivet,fails
asset struct Sounds {
    Chop: Sound
}
```

```text
main.rivet:2:5: error[asset]: `Chop` doesn't say which sound it is
  2 |     Chop: Sound
    |     ^^^^
   help: `@id(...)` before it, with the id Creator Hub shows for a sound
```

Each animation and sound is named once, by its id, so it is played by name everywhere else:

```rivet,new
asset struct Sounds {
    @id(9118823106)
    Chop: Sound
}
```

## `screen`: a screen that follows values

```rivet,fails
var names: [string] = []

fn panel() {
    Frame(Parent: workspace) {
        for name in names {
            if name == "stop" {
                return
            }
        }
    }
}

on Players.PlayerAdded |player| {
    names.push(player.Name)
}
```

```text
main.rivet:7:17: error[screen]: this block is made again when `names` changes, so nothing in it can leave the lines around it
  7 |                 return
    |                 ^^^^^^
   help: leave with `return`, `break` or `continue` outside the Instance's block
```

A screen's block follows the values it reads and is made again when they change, long after the function that first made it has returned. So it gives the screen and changes nothing else ([screens](guides/screens.md)).

What a handler in it does comes later, so a row's own button may take the row out of the list:

```rivet
client var things = ["Ring", "Sword"]

client fn bag() -> Frame {
    Frame() {
        for name in things {
            let button = TextButton(Text: name)

            on button.Activated {
                things.retain(|thing| thing != name)
            }
        }
    }
}
```

A plain `if` or `match` that reads the clock, or a property that Roblox changes without telling, such as a Part's `Position`, asks every frame and is made again only when its answer changes. An `if let` or a `match` that names what it read could be made again every frame, and so could a `for` that skips some of its rows, so they are errors. Ask it in a plain `if`, or read it in a property: `Visible: part.Position.Y < 0`.

## `rich`: rich text's tags, and a `Rich` where a string goes

```rivet,fails
fn won(name: string) -> Rich {
    "<b>{name}</b> won <font color='gold'>the crown</font>"
}

print(won("Ana"))
```

```text
main.rivet:2:5: error[rich]: a colour in rich text is `#` and six hex digits, `'#ffd700'`, `rgb(255, 215, 0)`, or a `Color3` as a value, `color={GOLD}`
  2 |     "<b>{name}</b> won <font color='gold'>the crown</font>"
    |     ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
```

A `Rich` is read as Rivet compiles, because Roblox says nothing of a slip in rich text: it shows every tag of a text that leaves one open, or closes them out of order, as written, and leaves out a tag or a colour it doesn't know. Each tag is one Roblox has, in lower case, closed in the order it was opened; each attribute is in quotes or a `{value}`; each `&` is an escape, `&amp;` for `&` and `&lt;` for `<`. A `Rich` put in a plain string is an error too, since its tags would show, and so is one a client sends, since the server can't trust a client's tags: the client sends a string, and the server puts it in a `Rich`, where it is escaped ([text for players](guides/text.md)).

## `text`: a game's lines in each language

```rivet,fails
use rivet.text.{count}

pub text Say in English {
    Eggs(n: int) => "Your basket holds {count(n, "egg")}"
    Empty => "Your basket is empty"
}

text Say in Spanish {
    Eggs(n) => "Tu cesta lleva {count(n, "huevo", "huevos")}"
}
```

```text
main.rivet:8:13: error[text]: the Spanish lines `Say` have no line for `Empty`
  8 | text Say in Spanish {
    |             ^^^^^^^
   help: every language writes every line its declaration has
```

A game's lines are written once in each language, and Rivet checks every language as it compiles: each has every line its first block declares, and each line shows every value, by name, in any order. `count` takes both words in a language whose plural isn't the word with `s` added, and in one with more forms, such as Polish's `One`, `Few` and `Many`, a line writes each with `match plural(n)`. A line is shown in its reader's language, so the server can't show one by itself: it sends it to a player, `tell(player, line)`, keeps it in a synced var a client shows, or names the language, `line.text(.Spanish)` ([text for players](guides/text.md#translations)).

## `kinds`: a type of its own, `type Coins: int`, mixed with another kind

```rivet,fails
type Coins: int
type Tickets: int

fn swing(coins: Coins, won: Tickets) -> Coins {
    coins - 3 + won
}

print(swing(10, 4))
```

```text
main.rivet:5:5: error[kinds]: `+` on Coins and Tickets: one would pass for the other
  5 |     coins - 3 + won
    |     ^^^^^^^^^^^^^^^
   help: Coins and Tickets are two kinds; say how one becomes the other: `(x * RATE) as Coins`
```

`Coins` and `Tickets` are both ints in Luau, and that is how a game ends up adding tickets to coins, a user's id where a place's goes, or degrees where Roblox wants radians: nothing in a bare number says what it counts. A type of its own says it, and Rivet keeps each kind apart: two of a kind add, take away and compare, one is scaled by a plain number, `coins * 2`, and two of a kind divide into a plain number, `coins / price`. A number written out takes the kind it meets, `coins - 3`; a number in a name doesn't, so `coins + count` with `count` an int is an error too, and so is `coins * coins`. Where one kind really becomes another, `as` says so, with the rule written beside it: `(tickets * 2) as Coins`. An int becomes one the same way, `count as Coins`, and a number is rounded first, `math.round(x) as Coins` ([language.md](../language.md), Types).

## `test`: tests and benches

```rivet,fails
expect(1 + 1 == 2)
```

```text
main.rivet:1:1: error[test]: `expect` goes in a `test`
  1 | expect(1 + 1 == 2)
    | ^^^^^^^^^^^^^^^^^^
   help: or in a helper that tests call: `test fn check(run: Run) { ... }`; to stop the game when something is wrong, use `error("...")`
```

`expect` says what a test wants to be true, and `rivet test` reports each one that isn't ([testing](guides/testing.md)). A check that several tests share goes in a [`test fn`](guides/testing.md#a-check-that-several-tests-share), which the game may not call, since it is built without it. The same code covers `bench` blocks, which are written like tests.

## `plugin`: a Studio plugin's names used in a game, or a game's in a plugin

```rivet,fails
print(plugin.Name)
```

```text
main.rivet:1:7: error[plugin]: `plugin` is there only in a Studio plugin
  1 | print(plugin.Name)
    |       ^^^^^^
   help: a Studio plugin is a folder whose rivet.toml has `[plugin]`
```

A Studio plugin is a folder whose rivet.toml has `[plugin]`. Only a plugin has `plugin`, `Selection` and Studio's other tools. `StudioService` and `DraggerService` are among them, and so is `PlaceSettings`: Roblox gives a game's script `nil` for it, so a game can't read its place's switches. A plugin has no players, client or saves, so `client`, `saved struct` and remotes have nothing to do in one.

## `files`: files, `use`, `pub` and packages

```rivet,fails
use rivet.note.{shout}

shout("hi")
```

```text
main.rivet:1:17: error[files]: rivet/note.rivet has no `shout`
  1 | use rivet.note.{shout}
    |                 ^^^^^
main.rivet:3:1: error[no-name]: no name `shout` here
  3 | shout("hi")
    | ^^^^^
```

A `use` names what it brings in, and each name must be there and `pub`. Rivet's own framework has `tell` and `note` in `rivet.note`; `rivet doc rivet.note` lists them. One slip often gives a second error further down, as here: fix the first and run again.

Two files may each have a name, and a file that uses both calls one another way:

```rivet,fails
use rivet.moves.{Way}

struct Way {
    to: Vector3
}
```

```text
main.rivet:1:18: error[twice]: `Way` is already a name in this file
  1 | use rivet.moves.{Way}
    |                  ^^^
   help: call the other another way here: `use rivet.moves.{Way as MovesWay}`
```

An error about two types of one name says whose each is, `expected Way, and this is rivet.moves.Way`. What a save or a place knows by its name, a saved struct, a tag or a remote, has one name in the whole game, and a second is this error too.

## `twice`: a name or key given twice

```rivet,fails
let prices = ["sword": 10, "sword": 12]
```

```text
main.rivet:1:28: error[twice]: `"sword"` is a key twice in this map
  1 | let prices = ["sword": 10, "sword": 12]
    |                            ^^^^^^^
   help: a map keeps one value for each key: take one of them out
```

The same for a field, a method, a case or a value named twice, and for a function that writes every case of an enum again, `fn all() -> [Ore] { [.Stone, .Gold] }`: `Ore.cases` is that list, and `rivet fix` writes it.

## `roblox`: Roblox's API used as Roblox says not to

```rivet,fails
print(tick())
```

```text
main.rivet:1:7: error[roblox]: `tick()` can be off by up to a second and differs between time zones, Roblox's docs say
  1 | print(tick())
    |       ^^^^
   help: `time()` is the game's clock; `os.clock()` times a stretch of code, and `DateTime.now()` gives the date
```

Where Roblox's docs say a function is deprecated or wrong, Rivet turns it away and names the one to use.

## `limits`: past what a Luau function can hold

Luau gives a function at most 200 local names alive at once and 255 registers. Rivet's code stays far under these, so this error comes only from very long generated code, such as a function with hundreds of lines of `let`. Split it into smaller functions.

## `planned`: a form that is planned, not built yet

```rivet,fails
let three = 3 is int
```

```text
main.rivet:1:13: error[planned]: `is` other than from one Roblox class to another is planned, not built yet
  1 | let three = 3 is int
    |             ^^^^^^^^
   help: until then: `shape is .Flat` asks for a case, `x != nil` whether it is there, and `match` goes over an enum's cases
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
| `TextLabel(Text: title)`, where `let title = announce("Round {round}")` changes something | a screen reads a value worked out once, so it won't follow what that value read; so does `label(announce(...))`, and a value given to a parameter that takes many | work the value out without changing anything, or set the property where it can follow what it reads |
| `label.TextColor3 = tint` in a screen, after the label is made | the line runs once, as the screen is made, so the colour won't follow `tint` | `TextLabel(TextColor3: tint)`, which does |
| `if let hp = worst() { ... }` in a screen, where `worst()` reads what the game's code of each frame changes | that is read once a frame, and a block that names what it read would be made again each time, so it is made once | a plain `if`, made again only when its answer changes, or a `var` that holds what it shows |
| `Part(Position: Vector3(x, 0, 0))` in a loop that sets `x` again before anything waits | each Part follows `x`, so all of them end at its last value | the `let` it shows, on the line before, which keeps the value as it is now |
| `TextLabel(Text: line())`, where `let line = \|\| "{coins} coins"` | a screen follows what a function of the file reads, not what a function value reads, nor what a function value that makes an Instance is given | `fn line() -> string` in the file |
| a `loop` that waits and never ends, straight in a file | no line after it runs, and the game's tests never begin | `every(5) { ... }`, or `spawn { loop { ... } }` |
| `if n >= 1 { } else if n >= 5 { }` | the first test takes all of the second's numbers, so that branch never runs | put the narrower test first |
| `list.remove(i)` in a `for` over the same list, itself or in a function it calls | the rest move down a place, so the loop passes over the next one | `list.retain(\|item\| ...)`, or walk a copy, `for item in list.copy()` |
| `list.pop()` in the function of `list.retain`, `list.sort`, `list.filter` or another that goes over the same list | `retain` and `sort` stop there with an error, and the others leave items out | give `false` in `retain` for each item to take out; else take them out once it is done |
| `let had = purse.coins`, a line that waits, then `purse.coins = had - price` | the coins are set from what they were before the wait, so what came in meanwhile is lost | `purse.coins -= price`, or read them after the wait |
| `spare.paint.shine = 1`, where `let spare = gold.copy()` | `copy()` copies one level, so the paint is still the one `gold` holds, and both change | `spare.paint = spare.paint.copy()` on the line before; where both are meant to change, `gold.paint.shine = 1` |
| `part.Color = red` then `part.Color = orange`; `Part(Position: p, CFrame: c)` | the first is lost | remove it, or set what it was meant for |
| a function's `ScreenGui(Parent: gui)` made as a line of another Instance's block | the block puts it in that Instance, so its own `Parent` is lost | make it on a line of its own, before the block |
| `buyer.coins -= cost` then `seller.coins += cost`, two players' saves | a server that stops between the two saves loses the coins or doubles them | `Purse.trade(a, b, \|x, y\| { ... })`, which saves both or neither |
| `Players.CharacterAutoLoads = false` in a game whose server makes the world | Roblox sends a player with no character only what is near the world's middle | the player's `ReplicationFocus`, or scenery each client makes |
| two actions of one `input struct` with the same key or button | one press does both at once | another key for one, or an `input struct` of its own for each when they are never wanted at once, a driver's and a gunner's |
| `UIBlur()`, `InputActionLabel(...)`, `camera.ProjectionType = .Orthographic` | only Studio has it, with one of its beta features on, so you see it and your players don't | what the warning names, `keycap(Keys.open)` for a key; or leave it out until Roblox gives it to players |
| `Moment.now() < (gift ?? Moment.now())` | `Moment.now()` read on both sides: on Roblox the two reads may differ or not | `let now = Moment.now()`, then `now < (gift ?? now)` |
| `hits[(1, 2)] += 1`; a Vector2, a Color3 or a CFrame as a key; `spots[Spot(x: 1)]`, a struct made there | a map finds a key, and a set a value, only by the very one that was put in, and each of these is a new one: two hits leave two entries of 1 | a `value struct`, found by its values: `hits[Cell(x: 1, y: 2)] += 1` |
| a sort's function that is one `>=` or `<=` | it puts a tie both ways, so the sort turns tied items around | `>` or `<`, which `rivet fix` writes |
| `"<b>{name}</b> won"` | a rich text tag in a string shows as written: a string's tags are plain text | a `Rich`: `let line: Rich = "..."`, `fn line() -> Rich`, or a label's `Text` with `RichText: true` |
| `type PlayerId = int` | another name for an int, which any int passes for | a type of its own: `type PlayerId: int` |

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

A sort's function says whether `a` goes before `b`. Items it puts neither way keep the order they had, so a tie must be a no both ways:

```rivet,warns
struct Player {
    name: string
    score: int
}

let board = [Player(name: "Ana", score: 3), Player(name: "Bo", score: 3)]
board.sort(|a, b| a.score >= b.score)
print(board[1].name)
```

```text
main.rivet:7:27: warning: a sort's `>=` puts a tie both ways, so the sort turns tied items around
  7 | board.sort(|a, b| a.score >= b.score)
    |                           ^^
   help: write `>`: items it puts neither way keep the order they had
```

`>=` says yes for Ana before Bo and for Bo before Ana, so Bo comes first. Luau's `table.sort` stops on such a function, "invalid order function for sorting"; Rivet's sort goes on, so the warning says it. `a.score > b.score` keeps Ana first, and `rivet fix` writes it.

## Stops

Some mistakes can only show while the game runs. Rivet stops at the line, naming it, rather than going on with a wrong value:

| The stop | When |
|---|---|
| `` `x` is nil `` | `x!` where `x` is `nil` |
| `no place 3 in a list of 2` | `list[i]` with `i` below 1 or past the last item; a list never gives `nil`. A written `list[0]` is an error before the game runs |
| an int `//` by 0 | an int `//` or `%` by 0, which has no answer |
| a child that is gone | a `type`'s child, not marked `?`, read after it was removed |
| `` `guard.watch` can't go from Chase to Listen `` | a state machine's place set to a case its case doesn't go to, where Rivet couldn't tell the case before the game ran ([`goes`](#goes-a-state-set-to-a-case-its-case-doesnt-go-to)) |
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
