# Rivet's forms

Every form of Rivet, as short code, with its exact rules.
It is long, and for looking up: search for a word, and each line that comes back is one sentence, with its code below it.
To see every form in a few lines first, read [What Rivet has today](docs/today.md).

Any change to how Rivet code looks changes this file in the same pull request, and the games and tests are rewritten with it.
Nothing is stable until the owner says Rivet goes public.

Each form is either **built**, shown as working code, or **planned**, shown as a sample line.
The planned sample lines are parser tests, so a new form that clashes with a planned one fails a test.
The grammar, [compiler/grammar/rivet.y](compiler/grammar/rivet.y), is the formal statement of how all of it is read.
A thread that meets a new likely form adds its sample line here.
The list of forms, and the families B was picked over, are in [syntax-map/](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/syntax-map/README.md).

## Built

Everything in this section compiles today, as one program: a test reads these blocks and compiles them together, a block that starts `-- name.rivet` as a file of its own.
Games 1 to 17 are written in these forms.
`rivet fmt` puts a file in the one layout these blocks are in: four spaces, the spacing shown, the line breaks as written, and a blank line before and after each statement or member that takes more than one line, and before a comment that follows code.
One-line statements stay together as written; a blank line the author put in stays, and a run of them becomes one.

### Lines

A line is a statement.
A line continues when it ends in an operator, a comma or an open bracket, when it starts with `.`, `?.`, `and`, `or`, `??` or `else`, and anywhere inside `( )` and `[ ]`.
`--` starts a comment.
The `--` lines right above a declaration, with no blank line between, are its doc comment, and a declaration with none above may have one at the end of its line: the editor shows it on hover, and `rivet doc` lists them.

```rivet
let total = 1 +
    2

let ok = total > 2
    and not false     -- a comment runs to the end of the line

let loud = ["Ana", "Bo", "Cy"]
    .filter(|name| name != "Bo")
    .map(|name| string.upper(name))
```

### Values and names

`let` names a value that never changes; `var` names one that can.
A number written whole is an `int`; one with a `.` or an exponent is a `number`.
An `int` goes wherever a `number` does.

```rivet
let coins = 40
var score = 0
score = 5
score += coins * 2
score -= 1
score *= 3
score //= 2
score %= 7
var speed = 2.5
speed /= 2
speed ^= 2
let n = 1_000_000
let mask = 0xff + 0b1010
let tiny = 2.5e-3
let label = "coins:\t\"gold\"\n"
let yes = true and not false
```

A string with `{ }` holds values, each written as `print` shows it.
A value that may be `nil` says what to show for `nil` first, since a string is often shown to players.
`\{` writes a brace.

```rivet
let greeting = "{label} has {coins * 2} coins, \{literally}"
let listed = "primes: {[2, 3, 5]}"
```

A string of several lines starts with `"""` and a line break, and ends with `"""` on a line of its own; the closing line's indent is taken off every line.

```rivet
let poem = """
    first line
    second line, {coins}
    """
```

### Operators

From loosest to tightest: `??`, `or`, `and`, `not`, comparisons (`== != < <= > >=`), `+ -`, `* / // %`, `as` and `as?`, unary `-`, `^`, then calls, indexes and fields.
`+` adds numbers and joins strings.
On two ints, `+ - * // %` give an int; `/` and `^` always give a number.
`and`, `or`, `not` and `if` take a `bool`, never a number or a value that may be `nil`.

An int is always a whole number.
An int `//` or `%` by 0 stops, naming the line, and by a written `0` it is a compile error.
`math.floor`, `math.ceil` and `math.round` turn a number into an int, and stop on an infinity or NaN.
A little less than 0 rounds to `0`, and `-n` with `n` 0 is `0`, never Luau's `-0`; a product keeps its sign as a `number` does, so `0 * -3` equals `0` and shows as `-0`.
`math.max`, `min`, `abs`, `clamp` and `sign` give an int when every value given is one.
Every `bit32` call but `btest`, `buffer.len` and `buffer`'s integer reads give an int.

```rivet
let share = -(coins + 2) * 3 / 4
let floor = 7 // 2
let left = 7 % 2
let cube = 2 ^ 3
let full = greeting + label
let near = coins <= 50 and score != 0 or not yes
let each = coins // 3
let price: int = math.round(coins * 1.5)
let most: int = math.max(coins, 10)
```

Values are worked out in the order written, from the left, each one whole before the next begins: a call's values, a list's items, a struct's fields as they are written, both sides of an operator.
So a name keeps the value it had when it was read, even when a call after it sets the name.
`and`, `or`, `??` and `if` work out only the side they take.
A place is set last: `prices[next()] = cost()` works out `prices`, then `next()`, then `cost()`, and only then sets it, so a place past the list's end, an entity removed or a move a state machine refuses stops after `cost()` has run.
`x.f += v` works out `x` once, then `v`, and only then reads `x.f` and sets it, in one go: what changes `x.f` while `v` is worked out stays, a call's own change and what other code does while the line waits.

```rivet
var steps = 3

fn step() -> int {
    steps += 1
    steps
}

print(steps * 10 + step())
```

`==` asks whether two are the same value.
A number, string, bool, enum case that holds nothing, Vector3, Instance or value struct is the same as another that holds the same; a Result is by what it holds.
A list, map, set or plain struct is the same only as itself: two names for one list are `==`, and two lists that hold the same items are not.
So one just made, `[:]`, `[1, 2]`, `Set([])`, `Spot(...)`, `copy()`, `filter`, `map` or `list[a..b]`, is never `==` to another, and comparing with it is an error (`same`) whose help writes what is meant: `carried.len() == 0`, or the items, entries or fields one by one.
`contains` and a set's `has` ask `==` too.
A map's or set's `len()` compared with 0 asks whether it is empty without counting its keys.

`is` asks what kind of thing a value is, and `is not` the opposite: a class or a tag, `part is not Model`, or a case of an enum whose cases hold values, whatever that one holds, `goal is .Stunned` ([Enums and match](#enums-and-match)).
`==` compares values.

```rivet
let carried: [string: string] = [:]
let held = carried
print(held == carried)
print(carried.len() == 0)
let row = [1, 2]
print(row.len() == 2 and row[1] == 1 and row[2] == 2)
```

`print` shows any value as Rivet writes it: a list `[1, 2]`, a map `["Ana": 9]`, a set `Set(["a"])`, a tuple `(1, "one")`, a struct `Row(name: "Ana", points: 3)`, an enum's case `Hitting(wall: Wall(health: 40), next_swing: 3)`, `nil`, and a string inside any of them in quotes.
A map's keys and a set's values come in order, by number when they are numbers and else by their text, so the same value always prints the same.
An Instance shows its name and a Roblox value shows as Roblox writes it.
A generic function's `T` is shown where its type is known, where the function is called.
`error` stops with a message, and gives no value, so it fits where any value goes: `x ?? error("…")` is `x`, or a stop.

```rivet
print(share)
print(full)
print([share, 2])
print(["Ana": 9, "Bo": 4])

if coins < 0 {
    error("out of coins")
}
```

`assert(ok)` stops, naming the line, when `ok` is false: with the message given after it, or else with the check as written, `` `coins >= 0` is false ``.
A test checks with `expect`, which goes on to report.

```rivet
assert(coins >= 0)
assert(share < 0, "the share is never more than nothing: {share}")
```

### Types

A name's type comes from its value, or is written after a `:`.

```rivet
let a: int = 1
let b: number = 1
let c: string = "c"
let d: bool = true
let e: Part? = nil
let g: [string: int] = [:]
let h: buffer = buffer.create(16)
let running: thread = coroutine.running()
```

`type` gives a type a second name.
It is the same type wherever it is written, so a value of one fits where the other is wanted.
A name may take type parameters, as a struct does.
A second name for a struct makes one too, `Field()`, and calls its functions, `Field.of(.Stone)`.
A second name for a bare `int`, `number` or `string` warns, since any of them passes for it: that is a type of its own (below).

```rivet
type Tally = [string: int]
type Pair[T] = (T, T)

let tally: Tally = [:]
tally["Ana"] = 30
let span: Pair[number] = (0.5, 2)

struct Boxes[T] {
    stuff: [T] = []
}

enum Stuff {
    Wood
    Stone
}

type Field = Boxes[Stuff]

let field = Field()
field.stuff.push(.Wood)
```

`type Coins: int` makes a type of its own, made of an int, a number or a string, so that one amount, unit or id never passes for another.
A `Coins` fits wherever an int does, and a number or string written out fits where one is wanted; nothing else does, not an int in a name, nor `Gems`, made of ints too.
`x as Coins` says an int is one, or that `Gems` become `Coins` by the game's own rule; a number is rounded first, `math.round(x) as Coins`.
Two of a kind add, take away and compare, `coins + 5` too; one is scaled by a plain number and stays its kind, `coins * 2`, `coins // 3`; two of a kind divide into a plain number, `coins / price`; `coins * coins`, `coins + gems` and `coins > count` with `count` an int are errors.
`math.max`, `min`, `abs` and `clamp` of one kind give that kind.
Strings of a kind join into a plain string.
It is kept, sent, saved, shown, put on the leaderboard and used as a map's key as its base is; in Luau it is its base, with nothing added.

```rivet
type Coins: int
type Gems: int
type Studs: number

let price: Coins = 25
var purse: Coins = 100
purse -= price * 2
let gems = (purse // 10) as Gems
let tall: Studs = 3.5
let rows = purse / price
let plain: int = purse
```

`string.match` and `string.find` with a written pattern give its captures, each a `string` (an empty `()` an `int`), or the whole match where there are none; `string.find` gives the start and end first.
The result may be `nil`, unless no start is given and every piece of the pattern may be left out, so it always matches.

```rivet
let line = " gold=40 "
let (key, value) = string.match(line, "(%w+)=(%w*)") ?? ("none", "")
let trimmed: string = string.match(line, "^%s*(.-)%s*$")
let (first, last) = string.find(line, "%d+") ?? (0, 0)
```

A `for` over `string.gmatch` goes over every match in the text, each what `string.match` gives, and never `nil`.
The pattern is written in the call when it has several captures, and the matches aren't a value to keep.

```rivet
for word in string.gmatch("rope lamp map", "%a+") {
    print(word)
}

for (key, value) in string.gmatch("gold=40 rope=3", "(%w+)=(%w*)") {
    print("{key}: {value}")
}
```

`int.parse(text)` reads a whole number from text, and gives `nil` when the text holds none, or one past 9,007,199,254,740,991 either way, where whole numbers stop being exact.
`number.parse(text)` reads any number, and gives `nil` for an infinity or NaN.
Both read what Luau's `tonumber` does: spaces around the number, `0x1F`, `1e3`.

```rivet
let typed_id = int.parse("123") ?? 0
let typed_speed = number.parse(" 2.5 ") ?? 1.0
```

Luau's own library takes and gives the types Luau gives it: `table.find(list, x)` gives an `int?`, `table.remove(list)` the item or `nil`, `table.create(4, x)` a list of `x`, and `string.split` a `[string]`, and a list and its item must agree.
Where a list or a map has a method for the job, a `table` call warns and names it: `table.insert(list, x)` is `list.push(x)`.
Luau's globals that Rivet writes another way are errors that name the form: `tostring(x)` is `"{x}"`, `tonumber` is `int.parse` or `number.parse`, `typeof` is `is`, `pairs` and `ipairs` are `for`, `pcall` is `catch`, and `wait` is `await task.wait`.

```rivet
let crates = string.split("rope,lamp,map", ",")
let lamp_at = table.find(crates, "lamp") ?? 0
let empty_slots = table.create(4, "")
table.insert(crates, 1, "flag")
```

### Functions

The last line of a block is its value; `return` leaves early.
A line at the top level runs in order, so it can only call functions declared above it.
Functions call each other in any order.

```rivet
fn add(a: int, b: int) -> int {
    a + b
}

fn sign(x: number) -> int {
    if x < 0 {
        return -1
    }

    if x == 0 { 0 } else { 1 }
}

let doubled = add(2, 3) * 2
```

A function value is written `|x| ...`, and its type `fn(T) -> U`.
Where the place doesn't say its values' types, they are written, `|x: int|`, and what it gives back after `->` when it has a block.
A function given a name can be passed as one.

```rivet
fn sum_of(items: [int], value: fn(int) -> int) -> int {
    var sum = 0

    for item in items {
        sum += value(item)
    }

    sum
}

let tripled = sum_of([1, 2], |n| n * 3)
let summed = sum_of([1, 2], sign)
let double = |x: int| x * 2
let shout = |text: string| -> string { "{string.upper(text)}!" }
let positive: fn(int) -> bool = |n| n > 0
let on_hit: (fn(Part) -> ())? = nil
```

A `fn` inside a block is a function value in a name, as Luau's `local function`: the lines after it and its own body call it, and it reads and sets the names above it.
It can wait when it is only ever called, as a file's `fn` can; one that waits can't be passed as a value.
It has no type parameters or defaults yet.

```rivet
fn tally(items: [int]) -> int {
    var total = 0

    fn keep(n: int) {
        if n > 0 {
            total += n
        }
    }

    for item in items {
        keep(item)
    }

    total
}

client {
    fn greet(player: Player) {
        let gui = await player.PlayerGui ?? return
        print("{player.Name} has {gui.Name}")
    }

    await greet(Players.LocalPlayer!)
}
```

A generic function names its type parameters in `[ ]`.
Each call learns them from the values given, then from where its value goes, and from what a function value given to it gives back, and a type parameter stands for a type that is never `nil`.
Inside, a `T` is passed, kept and compared with `==`, and calls the methods of the traits that bind it (Structs), nothing more.

```rivet
fn best[T](items: [T], score: fn(T) -> number) -> T? {
    var top: T? = nil
    var high = 0.0

    for item in items {
        if top == nil or score(item) > high {
            top = item
            high = score(item)
        }
    }

    top
}

let biggest = best([3, 9, 4], |n| n) ?? 0
let longest = best(["a", "abc"], |s| string.len(s)) ?? ""

fn none[T]() -> [T] {
    []
}

let nothing: [string] = none()
```

A tuple holds a few values of their own types, `(int, string)`.
`let (a, b) = ...` takes one apart, and `var (a, b) = ...` into names that can change; `_` skips a value, and a pattern does the same inside a case, `Ok((value, info))`, or after `for`.
A function that gives back a tuple gives Luau's several values, so a Roblox method that gives two, such as `GetBoundingBox`, gives a tuple.
One that gives an optional tuple, `(int, string)?`, gives its values or one `nil`, as a function Roblox calls must.
`if let (a, b) = ...` takes one apart when it is there.
Tuples are told apart by their values, not with `==`, and a type parameter never stands for one.

```rivet
fn low_high(items: [int]) -> (int, int) {
    var low = items[1]
    var high = items[1]

    for n in items {
        low = math.min(low, n)
        high = math.max(high, n)
    }

    (low, high)
}

let (low, high) = low_high([4, 9, 2])
var (least, most_seen) = low_high([1, 7])
least -= 1
let pair: (int, string) = (1, "one")
let (_, word) = pair

for (who, points) in [("Ana", 3), ("Bo", 5)] {
    print("{who}: {points}")
}

fn seat(row: int) -> (int, string)? {
    if row < 1 {
        return nil
    }

    (row, "row {row}")
}

let (at, label) = seat(3) ?? (0, "none")

if let (row, name) = seat(2) {
    print("{name}: {row}")
}
```

A parameter can have a default, which a call leaves out.
A call gives its values in order, then names any after that; named values come in the order the function names them, so they run as written.
A default is worked out at each call, so `[]` is a new list every time.
It can read a `let` whose value is written out, such as `let RINGS = 8`, of its own file or one it names with `use`, and no other name.
A function value's parameters have no defaults and its values no names, and neither has a remote's.

```rivet
let RADIUS = 10

fn spread(count: int, radius: number = RADIUS, label: string = "ring") -> string {
    "{label}: {count} at {radius}"
}

let ring = spread(8)
let wide = spread(8, radius: 20)
let stars = spread(8, label: "star")
```

The last parameter can take any number of values, `prices: int...`.
Inside, it is a list of them, `[int]`, new at each call.
A call gives them in order after the others, or a list's values with `...` after it, `total_cost(basket...)`, which gives a copy.
A function that takes them is called, not held as a value, and a remote, an event or a trait's method takes none yet.

```rivet
fn total_cost(prices: int...) -> int {
    var sum = 0

    for price in prices {
        sum += price
    }

    sum
}

fn say_to(who: string, words: string...) -> string {
    "{who}: {words.join(" ")}"
}

let free = total_cost()
let three_items = total_cost(1, 2, 3)
let basket = [4, 5]
let basket_cost = total_cost(basket...)
let hello = say_to("Ana", "hello", "there")
```

A function's first lines that stop on its values, `if test { error("...") }`, are worked out at each call that writes those values out: a call they would surely stop is a compile error, with the function's own message.
So `every(0)` is one, from `every`'s own first lines.

A function can be given lines after its call: its last parameter is a `block`, or a `block(Player, Lifetime)` that is given those values.
The call writes them after it, `twice() |n| { ... }`, as an `on` does.
The function runs them with `await turn(n)`: they can wait, a stop in them ends that run alone, and they give nothing.
A function value `|x| ...` can't wait, so a function whose lines given can, takes a `block`.
A call that waits is `await twice() |n| { ... }`.

A function that starts something that outlasts its call says what it lasts until, `until life` after its values.
Inside, `life` is a `Lifetime` the call gives: the call's own `until`, `patrol(stops) until arena |stop| { ... }`; or without one, the Instance a method is called on; or, at the top level, one that never ends.
Inside another function, a call without `until` is an error, since each run would start one more.
`life` is the caller's, so ending it inside is an error: `Lifetime(within: life)` makes one that can end sooner.

```rivet
fn twice(turn: block(int)) {
    await turn(1)
    await turn(2)
}

fn patrol(stops: [string], seconds: number, at: block(string)) until life {
    spawn until life {
        loop {
            for stop in stops {
                await at(stop)
                await task.wait(seconds)
            }
        }
    }
}

let arena = Folder(Name: "Arena", Parent: workspace)

patrol(["gate", "tower"], 2) until arena |stop| {
    print("at the {stop}")
}

spawn {
    await twice() |n| {
        print("turn {n}")
    }
}
```

### Control flow

`if` gives a value.
`1..10` counts from 1 to 10, both ends included.
`while let` runs while a value that may be `nil` is there, taking it, or a tuple's parts, each time, or while a value is the case it names.
A loop named before it, `rows: for ...`, is left with `break rows` and goes on to its next turn with `continue rows`, from a loop inside it too.

```rivet
if coins > 10 {
    print("rich")
} else if coins > 0 {
    print("some")
} else {
    print("none")
}

let coin_name = if coins > 30 { "RareCoin" } else { "Coin" }

while score < 100 {
    score += 1
}

fn next_turn() -> (string, int)? {
    if score > 120 {
        return nil
    }

    score += 10
    ("Ana", score)
}

while let (who, points) = next_turn() {
    print("{who}: {points}")
}

loop {
    score -= 7
    if score < 0 { break }
}

for i in 1..10 {
    if i % 2 == 0 { continue }
    print(i)
}

for _ in 1..3 {
    print("again")
}

rows: for row in [[1, 2], [3, 0]] {
    for cell in row {
        if cell == 0 {
            break rows
        }

        if cell > 2 {
            continue rows
        }
    }
}
```

### Structs

A struct is made with its fields named, in any order.
A field with a default can be left out.
A default is worked out each time a struct is made, and reads a `let` whose value is written out, as a function's does.

```rivet
let BASE_SIZE = 2.5

struct Kind {
    value: int
    size: number = BASE_SIZE
    color: Color3
}

let common = Kind(value: 1, color: Color3.fromRGB(255, 200, 40))
let rare = Kind(value: 5, size: 4, color: Color3.fromRGB(230, 40, 40))
print(common.size + rare.value)
```

A struct's fields can change.
A struct is shared, as a map is: every name for it sees the change.
`copy()` makes a new struct with the same field values; a list, map or struct in a field is still the one both share, so a write to it through the copy, `spare.paint.shine = 1`, warns: give the copy its own first, `spare.paint = spare.paint.copy()`.
A saved struct can't be copied.

```rivet
let same = rare
same.size += 1
print(rare.size)
let spare = rare.copy()
spare.size = 1
print(rare.size - spare.size)
```

A struct's functions go inside it.
One whose first value is `self` is a method, called on a struct: `token.worth(2)`.
One with no `self` is called on the struct's name: `Token.gold()`.

```rivet
struct Token {
    value: int
    spent: bool = false

    fn worth(self, bonus: int) -> int {
        if self.spent { 0 } else { self.value + bonus }
    }

    fn gold() -> Token {
        Token(value: 10)
    }
}

let token = Token.gold()
print(token.worth(2))
```

`@private` before a field keeps it to the file the struct is in: no other file reads it, sets it or gives it where one is made.
What others may know or do is a method.
A library's is open to all of that library's files, a package's or `rivet`'s own.
It is saved, sent and copied as any other.

```rivet
struct Fuel {
    @private
    litres: number = 0

    fn fill(self, litres: number) {
        self.litres = math.min(self.litres + litres, 50)
    }

    fn burn(self, litres: number) -> bool {
        self.litres = math.max(self.litres - litres, 0)
        self.litres > 0
    }
}

let tank = Fuel()
tank.fill(80)
print(tank.burn(12))
```

A struct or enum names what an operator does to it with a method named by the operator: `fn +(self, other: Money) -> Money` makes `a + b`, and `a += b` with it.
`+ - * / // % ^` take `self` and the value on their right, of any type; `fn -(self)` makes `-a`.
The struct comes first: `wage * 2`, never `2 * wage`.
`==` is a value struct's own, and `<` and the rest of the comparisons are planned.

```rivet
value struct Money {
    coins: int

    fn +(self, other: Money) -> Money {
        Money(coins: self.coins + other.coins)
    }

    fn *(self, times: int) -> Money {
        Money(coins: self.coins * times)
    }

    fn -(self) -> Money {
        Money(coins: -self.coins)
    }
}

let wage = Money(coins: 5)
var purse = wage * 2 + Money(coins: 3)
purse += wage
let owed = -purse
```

A struct or enum takes type parameters, as a function does.
Where one is made, its types come from its values, or from the type it should have.

```rivet
struct Signal[T] {
    listeners: [fn(T)] = []

    fn fire(self, value: T) {
        for listener in self.listeners {
            listener(value)
        }
    }
}

let clicks: Signal[int] = Signal()
clicks.listeners.push(|n| print(n))
clicks.fire(2)
```

A `value struct` is its values.
Its fields are fixed once it is made, and two made with the same values are the same one, so `==`, a map's keys and a set's values go by value.
A change is a new one.
Its fields hold ints, numbers, strings, bools, enum cases that hold nothing, Vector3s, Instances and other value structs; anything else that can change goes in a plain struct.

```rivet
value struct Tile {
    x: int
    y: int

    fn right(self) -> Tile {
        Tile(x: self.x + 1, y: self.y)
    }
}

let claims: [Tile: string] = [:]
claims[Tile(x: 1, y: 2)] = "Ana"
print(claims[Tile(x: 0, y: 2).right()] ?? "nobody")
print(Tile(x: 1, y: 2) == Tile(y: 2, x: 1))
```

`let Tile(x, y) = tile` takes a struct apart into names: each name is the field of that name, and `y: row` puts the field `y` in `row`.
A pattern takes the fields it names and leaves the rest.
It goes where a tuple's does: after `let`, `for` and `if let`, and among a case's values, `Ok(Tile(x, y))`.

```rivet
fn spot_text(tile: Tile) -> string {
    let Tile(x, y: row) = tile
    "{x}, {row}"
}

for Tile(x: across, y: down) in [Tile(x: 4, y: 7), Tile(x: 1, y: 1)] {
    print(across * down)
}
```

A trait names methods that several types have.
A struct says it is one after `:`, `struct Ware: Priced`, and `+` before each more; it has each method the trait names, as the trait writes it, with the struct for `Self`.
A method the trait writes with a body is a default, which a struct that writes none of its own takes.
A type parameter bound by a trait, `[T: Priced]`, stands only for a type that is one, and calls its methods; `+` binds it by more.
A trait is not a type: a list holds one type, and things of several kinds in one list are an enum's cases.

```rivet
trait Priced {
    fn price(self) -> int

    fn label(self) -> string {
        "{self.price()} coins"
    }

    fn dearer(self, other: Self) -> bool {
        self.price() > other.price()
    }
}

struct Ware: Priced {
    name: string
    cost: int

    fn price(self) -> int {
        self.cost
    }
}

struct Crate: Priced {
    wares: [Ware]

    fn price(self) -> int {
        var sum = 0

        for ware in self.wares {
            sum += ware.price()
        }

        sum * 9 // 10
    }

    fn label(self) -> string {
        "a crate for {self.price()}"
    }
}

fn cheapest[T: Priced](items: [T]) -> T? {
    var low: T? = nil

    for item in items {
        if item.price() < (low?.price() ?? math.huge) {
            low = item
        }
    }

    low
}

let wares = [Ware(name: "rope", cost: 4), Ware(name: "lamp", cost: 9)]
print(cheapest(wares)?.name ?? "none")
print(cheapest([Crate(wares: wares), Crate(wares: [])])?.label() ?? "")
print(wares[1].label())
```

`for` walks a struct that is an `Iterator`, a trait of Rivet's own: it names `fn next(self) -> T?`, and `for` calls it for each value, until it gives `nil`.
A struct that doesn't say so is never walked, whatever its methods are named.
Each `for` goes on from where the struct is, so a walk that ended gives no more.
`Iterator` can't bound a type parameter yet.

```rivet
struct Countdown: Iterator {
    left: int

    fn next(self) -> int? {
        if self.left == 0 {
            return nil
        }

        self.left -= 1
        self.left + 1
    }
}

for n in Countdown(left: 3) {
    print(n)
}
```

### Lists

`[a, b]` makes a list; an empty one needs its type.
`list[i]` counts from 1 and stops with an error past either end, so it gives a value, never `nil`; a written `list[0]` or `list[-1]` is a compile error.
A list cannot hold `nil`.
`list[i] += x` changes a place in place, as `x += 1` does a name, with each of `-= *= /= //= %= ^=`: `list` and `i` are worked out once, and the place stops past either end as `list[i]` does.
`retain` keeps the items its function says yes to; what that function pushes into the list stays, after them and without being asked about, and one that takes items out of the list stops with an error, as `sort`'s does.
`remove(i)` takes the item at `i` out and gives it, moving the rest down, and stops past either end as `list[i]` does.
`pop()` takes the last item out and gives it, or `nil` when there is none.
`join(sep)` makes one string of a list of strings.
`copy()` makes a new list of the same items, and `list[a..b]` a new list of the items at `a` to `b`, as `for i in a..b` counts them: a range that counts nothing gives an empty list, and past either end it stops as `list[i]` does.
`sort(|a, b| ...)` puts the list in order, `a` before `b` where the function says yes; items it puts neither way keep the order they had.

`first()` and `last()` give the item at that end, or `nil` when there is none.
`contains(x)` asks whether an item is `==` to `x`, `any(|x| ...)` whether its function says yes to one, `all(|x| ...)` whether it does to each, and yes for an empty list, and `count(|x| ...)` gives how many it says yes to.
`find(|x| ...)` gives the first item its function says yes to, or `nil`, and `least(|x| ...)` the item its function gives the least number for, the first of equals, or `nil` when there is none: one it gives `nil` or `math.huge` for doesn't count, and a `-` before the number finds the greatest.
`filter(|x| ...)` makes a new list of the items its function says yes to, and `map(|x| ...)` a new list of what it gives for each, in order.
Each goes over the list as `for` does, and a function written in place runs in place, as a loop's body, so it costs what the loop would.
`find(...) != nil`, `filter(...).len()` and `find(|_| true)` warn, and `rivet fix` writes the word there is.

`for x in list` walks the items.
`for (i, x) in list.enumerate()` walks each item with its place, counted from 1, so `list[i]` is `x`: the same walk, an item pushed on the way reached at its place.
Either half may be `_`, and the item may be taken apart, `(i, (name, score))`.
`enumerate()` is a walk, not a list, so it is written only after `for ... in`.

```rivet
let primes = [2, 3, 5, 7]
let spots: [Vector3] = []
spots.push(Vector3(0, 1, 0))
print(primes[2])
primes[1] = 1
primes[2] += 10
var sum = 0

for p in primes {
    sum += p
}

primes.retain(|p| p > 2)
print(primes.len())
let first = primes.remove(1)
let kept = primes.copy()
kept.push(11)
kept.sort(|a, b| a > b)
let names = ["Ana", "Bo"]
print(names.join(", "))
spots.clear()
let prices = ["wall": 5, "turret": 20]
let big = kept.find(|p| p > 5) ?? 0
let has_bo = names.contains("Bo")
let has_long = names.any(|name| string.len(name) > 9)
let all_odd = kept.all(|p| p % 2 == 1)
let large = kept.count(|p| p > 5)
let opener = names.first() ?? "nobody"
let nearest = spots.least(|spot| spot.Magnitude)

let shortest = names.least(|name| {
    if name == "Bo" {
        return nil
    }

    return string.len(name)
})

let odd = kept.filter(|p| p % 2 == 1)
let shouts = names.map(|name| "{name}!")
let newest = kept.pop() ?? 0
let middle = kept[2..3]
let all_but_last = names[1..names.len() - 1]

for (place, name) in names.enumerate() {
    print("{place}. {name}")
}
```

### Enums and match

An enum's cases can hold values.
A case is made as `Goal.Stunned(ends: 2)`, or `.Walking` where the type is known; values go in order, and their names may be written.
`goal is .Stunned` asks which case a value is, whatever the case holds, and `is not` the opposite; `goal == .Stunned(2)` asks whether it is that case with just that in it.
An enum whose cases hold nothing is compared as a number is, `side == .South`, and each form written for the other's enum is an error whose fix writes the right one.
`if let Stunned(ends) = goal { ... }` takes what one case holds, with an `else` for every other value, a `nil` among them, and `else if let` for the next case; its pattern is one a `match` takes, a Result's `Err(why)` too.
`match` picks the first arm that fits, and must cover every case;
an arm can bind a case's values, in order or by name, `Hitting(next_swing: t)`, which takes only those it names;
a name one of the case's values has, written alone, stands at that value's place, so `Hitting(next_swing, wall)` is an error, where a struct's pattern would take each by its name;
test with `if`;
and join patterns with `|`.
Among a case's values, a case of that value's enum is named alone too, as in `Hitting(Sword, swing)` or `Err(TooPoor)`, and any other name takes the value; a capitalised name that is no case is an error.
`match` gives a value.
An enum's functions go inside it, after its cases, as a struct's do: `self` is the case, and one without `self` is called on the enum's name.
`Tool.cases` is every case of an enum whose cases hold nothing, in the order written: a new list each read, which `for` walks without making it.
A list of every case written out warns, and `fn cases` is Rivet's own.
Before a case is added to a game's enum, `rivet uses <game> Tool` lists each `_`, `else` and test that would take it without a word.
An enum is a trait's as a struct is, `enum Rank: Priced`.

```rivet
enum Tool {
    Sword
    Bow

    fn reach(self) -> int {
        match self {
            Sword => 4
            Bow => 30
        }
    }
}

enum Rank: Priced {
    Common
    Rare

    fn price(self) -> int {
        match self {
            Common => 1
            Rare => 9
        }
    }
}

struct Wall {
    health: number = 40
}

enum Goal {
    Walking
    Hitting(wall: Wall, next_swing: number)
    Stunned(ends: number)
}

let wall = Wall()
var goal = Goal.Hitting(wall, next_swing: 3)
goal = .Walking

if goal is .Walking {
    goal = Goal.Stunned(ends: 2)
}

if let Stunned(ends) = goal {
    print(ends)
} else if let Hitting(target, _) = goal {
    print(target.health)
}

print(goal is not .Hitting and goal == .Stunned(2))

match goal {
    Walking => print("walking")
    Hitting(target, next_swing) if next_swing > 2 => print(target.health)
    Hitting(next_swing: swing) if swing > 1 => print(swing)
    Hitting => print("waiting")
    Stunned(ends) => print(ends)
}

let reach = Tool.Bow.reach()
let reaches = Tool.cases.map(|tool| tool.reach())
let dear = cheapest([Rank.Rare, Rank.Common])

let size = match score {
    0 => "none"
    10 | 20 | 30 => "round"
    _ => "other"
}

enum Outcome[T] {
    Done(value: T)
    Failed(error: string)
}

let saved = Outcome.Done(5)
let lost: Outcome[string] = .Failed("busy")
```

A case says where it may go with `->`: `Patrol(stop: int) -> Listen | Chase`.
An enum whose cases say so is a state machine, and a case without `->` is an end, which goes nowhere.
Every set of a field, a `var` or a list's place that holds one is a move, checked: where Rivet knows the case, in a `match` arm, after a set, in an `if` that asked with `is` or `==`, or in a block tied `until` the place, a move its case doesn't name is an error (`goes`), and a right one costs nothing.
Elsewhere the place may hold any case: a move every case may make is right, one no case makes is an error, and the rest are checked as they happen, a wrong one stopping at its line, `` `guard.watch` can't go from Chase to Listen: Chase goes to Search or Patrol ``.
A map's entries are not checked.
A move to its own case is named too, `Ringing -> Ringing`.

```rivet
enum Watch {
    Patrol(stop: int) -> Patrol | Listen | Chase
    Listen(at: Vector3) -> Search | Chase
    Chase(thief: Player) -> Search | Patrol
    Search(at: Vector3) -> Chase | Patrol
}

struct Guard {
    watch: Watch = .Patrol(stop: 1)
}

fn hear(guard: Guard, at: Vector3) {
    match guard.watch {
        Patrol(_) => guard.watch = .Listen(at)
        Listen(_) | Chase(_) | Search(_) => {}
    }
}

fn give_up(guard: Guard, at: Vector3) {
    guard.watch = .Search(at)
}
```

### Optional values and maps

`T?` is a `T` or `nil`.
Where a test said a `let`, a parameter or a loop's name isn't `nil`, it is a `T`, with no `!`: inside `if mate != nil { ... }`, past `if mate == nil { return }`, after the `and` of `mate != nil and mate.near`, and past `assert(mate != nil)`.
Such a name never changes, so what was asked holds.
A `var`, a field and a call may give something else the next time, so a test says nothing of them: `if let best = best { ... }` takes the value once, and the error where one is used says so.

There are three ways to handle one that is missing.
`let mate = nearest(at) ?? return` where nothing else happens then, `if mate == nil { ... return }` where something does, and `if let` for a `var`, a field or a call, or where both sides do something.

Reading a map gives an optional value; `remove` takes one key out, and `clear` all of them.
`m[k] += x` and `m[k] -= x` change a map of ints or numbers in place, and a missing entry starts at 0, so a count kept per key is one line; any other change reads the entry first, `m[k] = (m[k] ?? 1) * 2`.
`len` counts its keys, one by one, but `len() == 0` asks whether it is empty without counting, and `copy()` makes a new map of the same entries.
`for (key, value) in m` goes over each entry, in no set order, and over the map as it was when the loop began, so the loop can set and remove keys.
`??` gives a value for a `nil`, and what it gives is worked out in brackets, `left ?? (size - 2)`, unless it is one value, `left ?? size`; or it leaves with `return`, or with `continue` or `break` in a loop, or stops with `error`.
A map named with `let` can still change its entries: the name always holds the same map.
A key written twice in one map is an error.
A key made of parts is a `value struct`, found by its values: a tuple, a Vector2, a Color3 or another of Roblox's kinds of values but Vector3 is a new one each time it is made, so a map never finds it again, and one as a key warns, as does a plain struct, a list or a case with values made where the map is read.

```rivet
let ages: [string: int] = [:]
ages["Ana"] = 9
print(ages["Ana"] ?? 0)
ages.remove("Ana")
print(ages.len())
ages["Bo"] = 4
ages["Bo"] += 1
ages["Cy"] += 1

for (name, age) in ages {
    print("{name}: {age}")
}

let before = ages.copy()
ages.clear()
print(before.len())
var best: Part? = nil

fn age_next_year(name: string) -> int {
    let age = ages[name] ?? return -1
    age + 1
}

fn age_of(name: string) -> int {
    ages[name] ?? error("no age for {name}")
}

for name in ["Ana", "Bo"] {
    let age = ages[name] ?? continue
    print(age)
}

if let age = ages["Ana"] {
    print(age)
} else {
    print("no age")
}

fn older(one: string, other: string) -> bool {
    let a = ages[one]
    let b = ages[other]

    if a == nil {
        print("no age for {one}")
        return false
    }

    b == nil or a > b
}
```

### Sets

`Set[T]` holds each value once, in no set order.
`Set(list)` makes one of a list's values; `Set([])` makes an empty one, whose type comes from where it goes.
`add` puts a value in, `remove` takes one out, `has` asks whether it holds one, `len` counts them one by one, `copy()` makes a new set of the same values, and `clear` empties it.
`for x in set` goes over each value, over the set as it was when the loop began.
A set cannot hold `nil`.
In the Luau it is the table people write, `{[value] = true}`.

```rivet
let visited: Set[string] = Set(["spawn"])
visited.add("cave")
visited.add("cave")
visited.remove("spawn")
print(visited.has("cave"))
print(visited.len())

for room in visited {
    print(room)
}

let colours = Set(["red", "blue", "red"])
print(colours.len())
let seen = visited.copy()
visited.clear()
print(seen.len())
```

### Roblox

Services and `workspace` are names.
An Instance is made with its properties, which are set in the order written, `Parent` last.
`.Neon` names an enum item where the type is known.
Methods are called with `.`, their values in order; of a Roblox function's or method's several forms, the one the written values fit is taken, so `BrickColor.new("Really red")` takes a name and `dice.NextNumber()` takes no values.
Types come from Roblox's API: a property or method that gives an Instance gives it optional, since it can be `nil`, unless Roblox's docs say it never is (`LoadAnimation`, and `WaitForChild` given a name alone, which waits until the child is there; given a time out too, it may give `nil`).
`x.Clone()` gives the class of `x`, optional.
Two Instances of different classes meet at the nearest class both are, so `model ?? coin` is a `PVInstance`.
`as?` checks the class of an Instance, and `x is T` asks, as a `bool`, whether `x as? T` would give one.

`time()` is the seconds since the game started.
`tick()` is an error: Roblox's docs say it can be off by up to a second.
`require(module)` runs a `ModuleScript` and gives what it gives back, as `any`, which `as?` reads.
`UserSettings()` is Roblox's function for the player's own settings, not a class made: `UserSettings().IsUserFeatureEnabled("UserNoUpdateOnLoop")`.

```rivet
let coin = Part(
    Name: "Coin",
    Shape: .Cylinder,
    Material: Enum.Material.Neon,
    Anchored: true,
    Position: Vector3(0, 3, 0),
    Parent: workspace,
)

let up = Vector3(0, 1, 0)
coin.Position += up * 2
coin.Color = Color3.fromRGB(255, 200, 40)
let spot = Vector3(math.random(-48, 48), 3, math.random(-48, 48))

for child in workspace.GetChildren() {
    print(child.Name)
}

let found = workspace.FindFirstChild("Coin")
let model = found as? Model
let is_part = found is BasePart
best = coin
let head = model?.FindFirstChild("Head") as? BasePart
let at = head?.Position ?? coin.Position
let facing = head?.CFrame.LookVector
head?.Destroy()
let sure = model!
let holder = model ?? coin
let dice = Random.new(7)
let roll = dice.NextNumber()
let started = time()

if let settings_module = ReplicatedStorage.FindFirstChild("Settings") as? ModuleScript {
    let settings = require(settings_module) as? [string: any] ?? [:]
    print(settings["speed"] as? number ?? 16)
}

if let copy = coin.Clone() {
    copy.Parent = workspace
}
```

`impl BasePart { ... }` adds methods to a Roblox class and to each class that is one.
Each takes `self` first and is named in lower case, so it never meets Roblox's own, which start with a capital: a name the class has already is an error.
They are the game's in every file.
A method whose last value is a `block` takes its lines after the call, as a function's does (Functions), and `on pad.entered |player, stay|` calls one as a handler, `pad.entered() |player, stay| { }` written as `on` writes events.
Rivet's framework gives a part `entered` and `players()` this way (Areas and hits), `Players` its `entered`, `playing()` and `spawned`, and a `Player` its `life()` (Players).

```rivet
impl BasePart {
    fn top(self) -> Vector3 {
        self.Position + Vector3(0, self.Size.Y / 2, 0)
    }
}

impl Instance {
    fn path(self) -> string {
        self.GetFullName()
    }
}

let stand = Part(Parent: workspace, Anchored: true)
print(stand.top())
print(stand.path())
```

A Roblox callback, a function Roblox calls for an answer, is an error that names Rivet's form for the job: `OnServerInvoke` is a `server remote fn` that gives back a value, `ProcessReceipt` is `@product`, and `OnInvoke` is a call to a file's `pub fn`.
`OnClientInvoke` has none, since the server would wait on a client.
Chat's callbacks are planned.

`?.` reads a field or calls a method through a `nil`, giving `nil`, and skips the rest of the chain after it: `head?.CFrame.LookVector` is a `Vector3?`.
`!` takes the value out of an optional, and stops with an error naming the expression when it is `nil`: `` `model` is nil ``.

Roblox's own children are typed.
`player.Character` is a `Character`, what Roblox makes every player's character hold: a `Humanoid`, a `HumanoidRootPart` and a `Head?`.
A read looks at them as `as?` does, so it is `nil` while there is no character or one of them is missing.
A player's `PlayerGui` and `Backpack` are children marked `?`: Roblox puts the first in when the player joins, and makes a new `Backpack` for each new character.
A game whose characters are its own, with no `Humanoid`, reads `player.Character as? Model`, or `player?.Character as? Model`: the character as it is.

```rivet
fn root_of(player: Player) -> Vector3? {
    let character = player.Character ?? return nil

    if character.Humanoid.Health <= 0 {
        return nil
    }

    character.Head?.Position ?? character.HumanoidRootPart.Position
}

fn hitbox_of(player: Player) -> BasePart? {
    let body = player.Character as? Model ?? return nil
    body.PrimaryPart
}
```

A `type` with children names what an Instance holds: its class, then each child by name with its type, a class or a block of its own children.
`x as? Chest` checks the class and every child not marked `?`, the first of that name as `FindFirstChild` finds it, and their children; it looks once and does not wait.
Then `chest.Open` reads the child.
A child marked `?` reads `nil` when it is missing or of another class; one not marked `?` stops, naming the line, if it is gone by then.
`(x as? Chest)!` stops where `x` isn't one, naming the first child missing or of another class and its class there: ``main.rivet:12: `x as? Chest` is nil: `Chest.Lid.Hinge` is a Motor6D, not a HingeConstraint (Workspace.Chest.Lid.Hinge)``.
A misspelt child is an error, as are a child named like a member of the class and setting a child.
Such a type fits wherever its class does.
Sending one through a remote is planned.

```rivet
type Chest = Model {
    Controller: AnimationController {
        Animator: Animator
    }

    Open: Animation

    Glow: BasePart? {
        Sparks: ParticleEmitter?
    }
}

on workspace.ChildAdded |child| {
    let chest = child as? Chest ?? return
    let track = chest.Controller.Animator.LoadAnimation(chest.Open)
    track.Play()
    chest.Glow?.Sparks?.Emit(10)

    if let glow = chest.Glow {
        glow.Transparency = 1
    }
}
```

### Game forms

`on` runs its block each time an event fires, with the event's values named between bars.
The event may be one a method gives, such as `GetPropertyChangedSignal` or `GetAttributeChangedSignal`.
An event that gives any count of values, as a `BindableEvent`'s or a Luau `RemoteEvent`'s does, gives each name an `any`, and a method that takes any count, such as `Fire` or `FireAllClients`, takes them as written.
Blocks that hear one event of Roblox's run newest first, the last one connected before the others, as Roblox runs any event's handlers: lines that must run in an order go in one block.
`after(n)` runs its block once, `n` seconds later.

`every(n)` runs its block every `n` seconds, the first `n` seconds on, on a schedule kept from its start: each turn runs in the first frame after it is due, so the 40th turn of `every(0.25)` is as close to 10 seconds as the first is to 0.25.
One turn runs at a time: a turn that waits holds up the next, and the next is the first due after it ends, so turns that a stall or a long turn missed are skipped, not run in a heap.
A stop in one turn ends that turn alone, as in an `on` block.
`n` is read once, and must be more than 0.
It never ends by itself, so inside a function it says `until` what it lasts.
It is Rivet's framework's, written in Rivet as a function given a block that lasts `until` (Functions), and every game reads it without `use`.

```rivet
on coin.entered |player| {
    print(player.Name)
    coin.Parent = nil

    after(5) {
        coin.Parent = workspace
    }
}

on coin.Touched |hit| {
    print("{hit.Name} bumped the coin")
}

on Players.PlayerAdded |player| {
    print(player.Name)
}

on coin.GetPropertyChangedSignal("Position") {
    print(coin.Position.Y)
}

on coin.GetAttributeChangedSignal("Value") {
    print(coin.GetAttribute("Value") as? int ?? 0)
}

let hits = BindableEvent(Name: "Hits", Parent: workspace)

on hits.Event |who, at| {
    let player = who as? Player ?? return
    let spot = at as? Vector3 ?? Vector3(0, 0, 0)
    print("{player.Name} at {spot.X}")
}

hits.Fire(Players.playing()[1], Vector3(1, 2, 3))

every(60) {
    for player in Players.playing() {
        print("{player.Name} is still here")
    }
}
```

A game's own event is `event fn`, with its values and no body, at the top of a file.
Calling it runs every `on` block that hears it, oldest first, before the call returns; `await` waits for its next call and gives its values.
A stop in one block ends that block alone, and the call goes on to the next.
A block that can wait runs on its own thread, so the call never waits.
A block that starts during a call hears the next one.
An event never ends, so `on` inside a function says `until` what it lasts.

```rivet
pub event fn scored(player: Player, points: int)

var points_in_all = 0

on scored |player, points| {
    print("{player.Name} +{points}")
}

on scored |_, points| {
    points_in_all += points
}

on Players.PlayerAdded |player| {
    scored(player, 3)
    let (who, points) = await scored
    print("{who.Name} scored {points} next")
}

fn watch(player: Player) {
    on scored until player |who, points| {
        print("{who.Name} scored {points} while {player.Name} watched")
    }
}
```

### Waiting and lifetimes

A call that can wait is written with `await`: while it waits, other code runs, and the world may have changed when it returns.
That is every Roblox method that yields (`WaitForChild`, the `...Async` ones), `task.wait`, and any function whose own lines wait.
`await` before a call that never waits is an error too, and a function value `|x| ...` cannot wait; a `fn` inside a block can, when it is only called.

A change that waits loses nothing.
`purse.coins -= await price_of(id)` waits first, and then reads the coins and sets them in one go, so what a player earns meanwhile stays; so does each of `+= *= /= //= %= ^=`, on a name, a field, a list's place, a map's entry or an attribute.
Which place it is, `list` and `i` of `list[i]`, is worked out before the wait, once.
`purse.coins = purse.coins - await price_of(id)` reads the coins before the wait and would lose it, so it is an error, and `rivet fix` writes the line above.
`coins = math.max(coins, await best())` is the same error, whose fix waits on a line of its own; a name that only its own function sets can't lose anything, and is fine.

Something that may not be there yet is waited for with `await` too.
`await x as? Chest` waits until `x` holds every child `Chest` names, down the tree, and `await chest.Glow` until a child marked `?` is there: a character whose parts are still on their way to a client, a model a client sees before its parts stream in, a player's new `Backpack`.
Each gives `nil` if `x` is destroyed first, so a wait never outlives what it waits on.
One still waiting after 5 seconds warns once, as Roblox's `WaitForChild` does, with its Rivet line and what is missing: `cove.rivet:12: still waiting after 5 s: Workspace.Chest has no Lid`.
`await` before a child not marked `?` is an error, since `as?` found it already.

```rivet
type Lamp = Model {
    Bulb: BasePart {
        Light: PointLight
    }

    Shade: BasePart?
}

on Players.PlayerAdded |player| {
    on player.CharacterAdded |body| {
        let character = await body as? Character ?? return
        let pack = await player.Backpack ?? return
        print("{pack.Name} for {character.Name}, at {character.Humanoid.WalkSpeed} studs a second")
    }
}

on workspace.ChildAdded |child| {
    let lamp = await child as? Lamp ?? return
    lamp.Bulb.Light.Enabled = true
    let shade = await lamp.Shade ?? return
    shade.Transparency = 0.5
}
```

`spawn` runs its block at once, on its own thread, so the lines after it go on while it waits.

A stop in a handler, a timer, a `spawn` block or a remote is shown on Roblox with the Rivet lines it passed through and where the thread started:

```text
rules.rivet:129: an int // by 0
  at rules.rivet:129, in share
  at market.rivet:27, in share_chest
  in the `spawn` at market.rivet:73
```

On Roblox, Luau makes a small function part of the one that calls it.
A stop in one reads `at rules.rivet:129, called in share_chest`: the line is the small function's, and the name is its caller's.
`rivet test` keeps them apart, so a stop in a test names every line it came through.

On the server, a stop also lists the last calls the server heard, to remotes and presses of an `input struct`, each with who sent it and its values, so a bug that needs two players can be played again.
In a remote, or a handler of a press, the stop names its own call:

```text
digging.rivet:7: the body is gone
  at digging.rivet:7, in near
  at digging.rivet:18, in strike
  in the remote `strike`, sent by Cy (9943): strike(Workspace.Quarry.Rock)
  the last calls the server heard, oldest first:
    Bo (9942): pay(Workspace.Quarry.Iron Gate), 3.1 s before
    Ava (9941): sell(Workspace.Quarry.Cart), 2.2 s before
    Cy (9943): strike(Workspace.Quarry.Rock), 0.0 s before
```

A press is written by its event, an `Aim`'s with its point and part: `Ava (9911): Fishing.cast.Pressed(at: Vector3(12, 0.5, -90), part: Workspace.Harbor.Sea)`.
A `number`'s or `Vector2`'s changes, up to 20 a second, aren't among the last calls, though a stop in a `StateChanged` handler names its own, `Net.jar.StateChanged(0.5)`.

On Roblox the error is the first line alone, so the Error Report counts each stop's repeats together; all of it is the warning just before.
`rivet errors` shows them as one, with the last stop's calls.

A handler, timer, `spawn` block or remote that can't wait is timed: a run past 4 ms is reported as a warning, once in 30 seconds or sooner when it runs twice as long, and shows in the MicroProfiler under the same name.
A server remote with no loop and no call but `math`'s can't run that long, and isn't timed:

```text
slow: the remote `crunch` ran 17.6 ms in one go (a frame has 16.7 ms)
```

What a client's screens read once a frame is timed together, under the name `screens`, and each loop of 32 rows or more in it by its place.
It is reported when it takes over 1 ms in more than 100 of 120 frames, and again when it takes twice as long:

```text
slow: the screens take 2.9 ms of every frame (a frame has 16.7 ms), most of it the `for` at map.rivet:181
```

`rivet profile` reads a profile in the same names, with Rivet's lines: an export from Studio's Script Profiler, or, off Roblox, `luau --profile`:

```text
$ rivet profile examples/wave-defense wave-defense.json
1.20 s profiled by Studio's Script Profiler
   all   self
 83.3%  16.7%  the `on` at main.rivet:379
 66.7%  66.7%  step, main.rivet:190
  8.3%   8.3%  the `on` at main.rivet:396
         1.1%  Luau's collector, freeing what the game no longer holds
```

`until owner` ends a handler, timer or `spawn` block when that Instance is destroyed: an arena, a player, a character.
It can be a `Lifetime` too, below.
Roblox tells Rivet of the destroy at the end of the moment it happened in (signals are deferred), so a handler already due in that moment still runs once.
Inside a function, a handler on an event that never ends, a service's or `workspace`'s, must say `until`, or it is an error: each call would add one more.
So must a call of a function that lasts `until` its caller says, such as `every`.
After a call, `until` ends what the call started: `Heavy.animate(body) until log` (Assets), `patrol(stops) until arena` (Functions).
After an Instance made, `until` destroys it when the owner ends: `let glow = Highlight(Parent: body) until round`, or on a line of its own.
It goes before the Instance's children, `Model(Parent: workspace) until round { ... }`, and after a copy, `part.Clone() until round`, which it destroys if there is one.
One made `until` what has ended is destroyed at once.
Anything else before `until` is an error.

```rivet
fn match_of(seconds: int) {
    let arena = Folder(Name: "Arena", Parent: workspace)

    on RunService.Heartbeat until arena |dt| {
        print(dt)
    }

    after(30) until arena {
        print("never, if the match ends first")
    }

    every(5) until arena {
        print("five seconds more")
    }

    spawn until arena {
        await task.wait(1)
        print("a second in")
    }

    await task.wait(seconds)
    arena.Destroy()
}

spawn {
    await match_of(60)
}
```

A `Lifetime` is one that code ends.
`Lifetime()` makes one, and `Lifetime(within: owner)` makes one that also ends with an Instance or another `Lifetime`.
`until life` ties a handler, timer or `spawn` block to it, as `until arena` does, and `on life.ended` runs once it ends.
`life.end()` ends it at once: what is tied to it ends last tied first, an Instance made `until life` destroyed in its turn, the lifetimes within it end too, and a `spawn` block's `defer`s run.
Ending it again does nothing.
Anything tied to it after it ended ends at once: a `spawn` block never starts, and an `ended` block runs.

```rivet
fn light_up(lamp: Model, lit: Lifetime) {
    let glow = PointLight(Parent: lamp) until lit

    on RunService.Heartbeat until lit {
        glow.Brightness = 1 + math.sin(time() * 4)
    }

    on lit.ended {
        print("the lamp is dark")
    }
}

fn switch_lamp(lamp: Model, button: ClickDetector) {
    var lit: Lifetime? = nil

    on button.MouseClick {
        if let now = lit {
            now.end()
            lit = nil
        } else {
            let fresh = Lifetime(within: lamp)
            light_up(lamp, fresh)
            lit = fresh
        }
    }
}
```

`until idol.hold` ties a handler, timer or `spawn` block to the case a state machine's place holds now: it ends when the place is set again, to any case, its own too.
The place is a struct's field or a top-level `var`.
Inside, Rivet knows the case, so its moves are checked before the game runs.

```rivet
enum Hold {
    Stand -> Carried
    Carried(by: Player) -> Dropped
    Dropped(at: Vector3) -> Carried | Stand
}

struct Idol {
    hold: Hold = .Stand
}

fn drop(idol: Idol, at: Vector3) {
    match idol.hold {
        Carried(_) => {
            idol.hold = .Dropped(at)

            after(12) until idol.hold {
                idol.hold = .Stand
            }
        }
        Stand | Dropped(_) => {}
    }
}
```

`defer` runs its block when the block it is in ends, however it ends: at its last line, at a `return`, `break`, `continue`, `?? return` or `try` that leaves it, at a stop, or when `until` ends its thread.
Several run last first, after the value the block gives back is worked out, and each reads its names as they are when it runs.
A `defer` can't wait, and nothing in it leaves it, though a loop inside it can be left with `break`.
It goes in a function, a handler, a timer, a `spawn` block or a block inside one, never straight in the top level, which ends while the game goes on.

```rivet
fn shield(character: Model, arena: Folder) {
    spawn until arena {
        let bubble = ForceField(Parent: character)

        defer {
            bubble.Destroy()
        }

        await task.wait(10)
    }
}
```

When the thread stops, what it deferred runs before the stop is shown; a `defer` that stops too is shown after it, as `then, cleaning up: ...`.
One that stops as `until` ends its thread is shown on its own, and the rest still run.

### The clock

A `Moment` is a point on the clock that every side shares: the server and each client read the same `Moment.now()`, which Roblox keeps in step, so a moment the server sends, syncs or saves means the same time on a client and in a later server.
It is Roblox's `workspace:GetServerTimeNow()`, seconds since 1970, which Rivet code reads as `Moment.now()`: `GetServerTimeNow()` written out warns.
A number of seconds added to or taken from a moment gives a moment; a moment taken from another gives the seconds between them; two moments compare with `<` and `==`.
A moment plus a moment, a moment times a number, and a moment beside a number or `os.clock()` are errors.
A moment is shown as the time to it or since it, through `rivet.time` (see "Rivet's framework"), never as its own number.
`Moment.now()` moves on as code runs, within a frame too, so two reads that must agree read it once, into a `let`.
`os.clock()` still measures how long something takes on one side; `os.time()` is the whole seconds of the wall clock.

```rivet
use rivet.time.{clock_to, clock_since}

synced var ends = Moment.now()

server remote fn start(player: Player) {
    ends = Moment.now() + 180
}

client {
    TextLabel(Text: "{clock_to(ends)} left", Visible: Moment.now() < ends)
}

fn took(started: Moment) -> string {
    "{clock_since(started, places: 1)} s"
}
```

### Server and client

The top level runs on the server.
`client { }` runs on each player's client, and `client let`, `client var` and `client fn` live there; `server fn` stays on the server.
A `let` of a plain value, such as a number, a string or an enum, is on both sides, and so is a `let` of a list, map, set or struct written out of plain values, such as a game's moves, or out of functions too, or made by a function, `let field = farm()`, each side its own copy, while no code changes it:
one that code pushes to or sets a field of is the server's, and so is one that a function or method changes in the server's code alone, `field.box(6)`;
one that the client's changes that way alone is the client's.
What both sides' code changes the same way, such as a shell that works out how far it falls when it is first asked, each keeps for itself.
What a function makes is on both sides only where each would make the same: one that reads a clock, an Instance or a `var`, rolls a number without a seed, or changes what was there before, is the server's.
Any other name is the server's.
A function with neither mark runs on the side that calls it.
Using a name on the wrong side is an error.

A game can run under Roblox's Server Authority: the server runs every character, and a client only predicts its own, so a client that moves faster or further than the server lets it is put back, with no game code.
It changes how a game must be written (streaming, prediction and rollback, deferred signals), so a game asks for it in its `rivet.toml`, beside its packages:

```toml
[place]
authority = "server"
```

A `server remote fn` is called from a client without its first value, the player; the server checks every value's type before the function runs, all the way in: each field of a struct, each item of a list or map, each case and its values.
A number must be a real one, not NaN or an infinity, as must each number of a `Vector3`, `Vector2`, `CFrame` or `Color3`, and a vector's length, which `Vector3(1e30, 0, 0)` doesn't have in Roblox's 32 bits; a string must be valid UTF-8 of at most 200 characters, and a list or map hold at most 200 items.
A call that fails a check is dropped, and in Studio and in a test the server says so, the first time for each remote: `the server dropped Ana's call of the remote "say": it holds a text of more than 200 characters`.
A remote's values are ints, numbers, strings, bools, Roblox's values and Instances, enums, and lists, structs and maps keyed by strings or enums of these, `nil` where the type has `?`; a generic struct or enum goes when what it holds there does, `Row[Spot]`; a client can't send a saved struct or an entity.
A client remote's function runs once the player has every Instance its types say it is given, so `chest: Model` is never `nil`: one made in the same moment, or too far away to be streamed in, is waited for, 10 seconds, and then the call is left out, with a warning for the first of each remote.
The calls after it don't wait.
`chest: Model?` runs at once, with `nil` for one the player doesn't have.
The compiler packs a remote's values into one buffer when that sends fewer bytes, and unpacks them on the other side; the code doesn't change.
A `client remote fn` is called from the server with the player first, or with `.all` for every player.
`@limit(per_second: n)` lets each player call a server remote n times a second; a call past that is dropped before anything else runs.
`@limit(text: n)` lets the string value `text` hold up to n characters instead of 200, and `@limit(marks: n)` the list or map value `marks` up to n items; what they hold keeps the usual caps.
`@latest` before a `client remote fn` sends it unreliably, for state where only the newest value matters and that changes every frame, such as a gust the server makes up as it goes (a time every side counts to is a `Moment`, below): a call may be lost, and the client runs only a call newer than the last it ran.
The newest still arrives, sent again reliably within 2 seconds, a player's first call goes reliably, and a player who joins gets the last `.all` call.
A remote whose values always pack past 997 bytes can't be `@latest`, and a call that does goes reliably.

```rivet
use rivet.typed.{filtered}

client let label = TextLabel(Text: "Click to build")

server remote fn place_wall(player: Player, at: Vector3) {
    show_text(player, "placed at {at.X}")
    show_text.all("{player.Name} built a wall")
}

client remote fn show_text(text: string) {
    label.Text = text
}

@latest
client remote fn show_wind(wind: Vector3) {
    label.Text = "the wind blows {wind.Magnitude}"
}

var wind = Vector3(0, 0, 0)

on RunService.Heartbeat |dt| {
    wind += Vector3(math.random() - 0.5, 0, math.random() - 0.5) * dt
    show_wind.all(wind)
}

@limit(per_second: 4)
server remote fn wave(player: Player) {
    show_text.all("{player.Name} waves")
}

@limit(per_second: 1, text: 500)
server remote fn shout(player: Player, text: string) {
    let shown = await filtered(player, text) ?? return
    show_text.all("{player.Name}: {shown}")
}

enum Piece {
    Wall(height: int)
    Door(color: Color3)
    Torch
}

struct Plan {
    name: string?
    pieces: [Piece]
}

@limit(per_second: 1, pieces: 50)
server remote fn build(player: Player, plan: Plan, pieces: [Piece]) {
    show_text(player, "{plan.pieces.len() + pieces.len()} pieces")
}

client {
    let me = Players.LocalPlayer ?? return
    print(me.Name)
    build(Plan(name: "Hut", pieces: [.Wall(height: 3), .Torch]), [.Door(color: Color3(1, 0, 0))])
    let button = TextButton(Text: "Build", Parent: label)

    on button.Activated {
        place_wall(Vector3(0, 0, 0))
    }
}
```

`@sent(nearest: 1 / 256)` before a field says how fine it is sent: to the nearest 256th.
The side that sends keeps its own value as it is; only the copy on the other side is rounded.
A number then takes one to four bytes, by how large it is, instead of eight, so a small number that is sent often costs little.
It goes before a `number`, a `Vector3`, a `Vector2` or a `CFrame`, and before a list, a map or an optional of them.
A CFrame says how fine its turn is too, within so many radians: `turn: 1 / 1000`; without it the turn goes whole.
How fine is a number written out, or a `let` of the file that is.
An int needs no word: it is sent whole, in the fewest bytes.
`@sent(never)` leaves a field out: the other side has its default, written out, whatever the sender's holds.
Both words hold in every remote and `synced var` that carries the struct, and in all that [`rivet.act`](framework/act.md#what-is-sent) sends, where a player's own machine keeps what its steps made of a field that is never sent.
What a server remote gives back isn't packed, so it goes with every number whole, and it can't hold a field that is never sent.

```rivet
let FINE = 1 / 256

struct Glider {
    @sent(nearest: FINE, turn: 1 / 1000)
    frame: CFrame

    @sent(nearest: FINE)
    speed: Vector3 = Vector3(0, 0, 0)

    @sent(nearest: 0.01)
    heat: number = 0

    -- For the server's own sums.
    @sent(never)
    pushed: Vector3 = Vector3(0, 0, 0)
}

@latest
client remote fn show_glider(glider: Glider) {
    print("at {glider.frame.Position}, {glider.heat} hot")
}
```

A server remote can give back a value, or several as a tuple, `-> (bool, string)`, none of them optional.
Its client waits for it with `await`, and the call stops, naming the line, if the server dropped it or stopped in it.
What the server sent that player before the answer arrives first.
An Instance given back alone, `-> Model`, is waited for as a client remote's is, and the call stops if it never comes; inside a list or a struct it is `Model?`.
The server never waits on a client, so only a test calls a `client remote fn` that gives back a value, `let bag = await her_bag(ana)`, which reads what that player's side holds; what it gives back follows the same rules, and it isn't in the live game.

```rivet
enum Opening {
    Rewarded
    Wait(seconds: int)
}

@limit(per_second: 4)
server remote fn open_chest(player: Player, name: string) -> Opening {
    if name == "gold" { Opening.Rewarded } else { Opening.Wait(5) }
}

client fn open(name: string) {
    match await open_chest(name) {
        Rewarded => print("opened")
        Wait(seconds) => print("wait {seconds} s")
    }
}
```

A `synced var` is the server's, and every client reads it as the server last sent it: a round, a scoreboard, the lot on sale.
The server changes it as any `var`, through its name or any other that holds what it holds, and once the code running now is done each one that changed goes to every client, packed as a remote's values, only if it differs from what was sent last.
A player who joins gets it at once.
A client starts with it as declared, so its value can use only what both sides have, and can't change it: the server's next send would undo that.
Screens follow it on a client as they follow a `var`.
It holds what a client remote sends, an Instance only as one that may be `nil`, `Model?`.
What is one player's own, such as their cooldowns or their side, is a field of a `player struct`, which only their client reads, as `Ready.mine` (see Players).

```rivet
struct Lot {
    name: string = "nothing yet"
    bid: int = 0
    leader: string? = nil
}

synced var lot = Lot()
synced var sales: [string] = []

@limit(per_second: 4)
server remote fn raise(player: Player, by: int) {
    lot.bid += by
    lot.leader = player.Name
}

fn sell() {
    sales.push("{lot.name} for {lot.bid}")
    lot = Lot(name: "a brass key")
}

client {
    let me = Players.LocalPlayer ?? return
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Lot", Parent: gui) {
        TextLabel(Text: "{lot.name}: {lot.bid} by {lot.leader ?? "nobody"}")

        for sale in sales {
            TextLabel(Text: sale)
        }
    }
}
```

### Saved data

A `saved struct` is kept for each player between visits.
Each field has a default, which a new player starts with.
A field holds ints, numbers, strings, bools, enums, with whatever their cases hold, `Vector3`, `CFrame`, `Color3`, optional values, lists, maps keyed by ints, strings or an enum's cases, sets of what such a map's keys are, and structs of these; anything else, such as an Instance, is a compile error.
It loads when the player joins and is saved when they leave, every minute, at once when Roblox says the server will restart (for an update or its own maintenance, usually minutes ahead), and when the server shuts down.
A game hears that notice through Roblox's own event, to end its round or move its players first.
`Garden.of(player)` gives it once loaded, and `on Garden.added` runs as each player's loads, as `on X.added` does for a player struct and a tag struct.
On a client, `Garden.mine` is its own player's, as the server last sent it (see Screens).

`await Garden.save(player)` writes the save now and gives `true` once the store has all it held when asked.
It keeps trying while the store fails, and gives `false` only when this server doesn't have the save: it hasn't loaded, the player left and it couldn't be written, or another server took it over.
An answer nobody reads is an error.
A save is written up to five times in a row, then once every 6 seconds; everyone who asks meanwhile shares the next write.

A save that can't be loaded is never a new player's: `Garden.of(player)` stays `nil` while the server keeps asking, and after a minute the player is let go with a message that asks them to join again.
`on Garden.not_loaded |player, why|` runs once, when the first tries have failed; a game that hears it keeps the player and tells them itself.

A player let go over a save reads why in the language of their Roblox account: Rivet has the words in 18 languages, and English is for the rest.
`text SentAway in English { ... }` gives the game's own in place of Rivet's in that language, a line for each reason: `Elsewhere`, when another server has the save; `OldServer`, when this one runs an older version of the game than the save; and `Unreachable`, when Roblox can't load it.
Each is text alone, of 500 bytes at most.

```rivet
text SentAway in English {
    Elsewhere => "Your garden is still open on another server. Come back in a few minutes!"
    OldServer => "We've just updated, and this server hasn't. Join again!"
    Unreachable => "Your garden is safe, but Roblox can't open it now. Come back in a few minutes!"
}
```

While one server has a player's save, no other loads it: a second server waits for the first to let go, and takes it over after 30 seconds; the first then lets its player go, since nothing more they do there is kept.
A saved value that no longer fits its field, after the struct changed, loads as the field's default, and stays saved as it was until the game sets the field; an item of a list, map or set that doesn't fit is left out of what the game reads, and stays saved; a field the struct no longer has is kept in the save.
A server that runs an older version of the place than the save's takes it only when it can read all of it: else it leaves the save alone, `on Garden.not_loaded` hears why, and a game that doesn't hear it lets the player go, to join a newer server.
`@was(old)` loads a renamed field from its old name.
`@was(Plot)` before `saved struct Garden` keeps the saves of a struct renamed from `Plot`: they stay in the data store `Plot`, so servers on the game before the rename and after it share them.
Each build writes the game's saves.lock, which names every saved struct's data store: a store an earlier build had that no saved struct keeps now is an error, so a rename without `@was` is caught before the game runs, and a store's line taken out of the lock lets its saves go.
In Studio, saves are kept apart from players': every saved struct and trade lives in the data stores' scope `"studio"`, so a playtest never loads, holds or writes a live player's save, and `rivet data … --studio` reads them.
Studio without access to data stores (File, Experience Settings, Security) keeps a playtest's saves in memory and says so once, `Studio has no access to data stores (File, Experience Settings, Security), so this playtest's saves go when it ends`.
An enum's case is saved by its name, and its values by theirs.
A set is saved as the map it is in Luau, each value a key to `true`, so a field that was a map to `bool` loads as a set of the keys that were `true`, and one that was a list as a set of its items.

```rivet
struct Plant {
    seed: Tool
    spot: Vector3
}

enum Weather {
    Clear
    Rain(ends: Moment)
}

@was(Plot)
saved struct Garden {
    @was(gold)
    coins: int = 40

    best_wave: int = 0
    plants: [Plant] = []
    seeds: [Tool: int] = [.Sword: 1]
    badges: Set[Tool] = Set([])
    weather: Weather = .Clear
}

on Garden.added |player, garden| {
    print(garden.coins)
}

fn pay(player: Player, amount: int) {
    let garden = Garden.of(player) ?? return
    garden.coins += amount
}

fn win(player: Player) {
    pay(player, 500)

    if await Garden.save(player) {
        print("{player.Name} has the prize, whatever happens to this server")
    }
}

on Garden.not_loaded |player, why| {
    print("{player.Name} waits for their garden: {why}")
}

on game.ServerRestartScheduled |at, source, attributes| {
    print("this server restarts in {at.UnixTimestamp - DateTime.now().UnixTimestamp} s")
}
```

`@product("250 seeds", robux: 25)` before a `server remote fn` makes it a developer product: the name players see in the purchase prompt, its price, and a `description:` if it has one, each written out, and no two products of a game named alike.
`rivet products <game> <place>` makes each product in the place's game through Open Cloud, or changes the one there to match the code, and keeps its id in products.lock, where every build reads it; `rivet publish` does it first.
A product already made by hand with the same name is taken up, not made again, and one the code no longer declares is taken off sale.
On a client, `seed_pack.buy()` opens Roblox's purchase prompt; a plain call is an error, since it runs nothing until the player pays.
Once the player pays, the server runs it with their saved struct, exactly once for each purchase: the purchase is recorded in the save, and the save is written before Roblox hears it was given, so a purchase Roblox asks about again, on this server or another, is never given twice.
Its lines can't wait.

```rivet
@product("250 seeds", robux: 25)
server remote fn seed_pack(player: Player, garden: Garden) {
    garden.coins += 250
}

client {
    seed_pack.buy()
}
```

`await Garden.hold(user, until: body)` keeps a save on this server until `body`, an Instance or a `Lifetime`, ends, with its player here or not, and gives it.
It takes the player or a user id, as `of` and `save` do, and loads a save nobody has.
It gives `nil` when this server can't have it now: another server has it, or the store doesn't answer.
A player who comes back to this server has the same garden, and `on Garden.added` runs again.
A server they join meanwhile waits until the hold ends, or until this one has written nothing for 90 seconds; there `on Garden.not_loaded` runs at once, and a game that doesn't hear it lets them go after two minutes.

```rivet
fn weed(user: int) -> bool {
    let visit = Lifetime()

    defer {
        visit.end()
    }

    let garden = await Garden.hold(user, until: visit) ?? return false
    garden.coins += 5
    await Garden.save(user)
}
```

`Garden.trade(a, b, |x, y| { ... })` changes two players' saves together: the function runs with both, and the trade waits until both are written, so wherever the server stops, both saves hold it or neither does.
It is marked "pending" in the `RivetTrades` data store, each save is written holding it with what it changed as it was before, then it is marked "done" and the mark removed; a save holding a trade not done loads as it was before it, and a server that loads one while its trade is pending marks it "undone" first.
The function runs once neither save is in another trade, with both as they are then, and can't wait; a function that changes nothing refuses the trade.
It gives `true` once both saves are written, and `false` when it was refused, a player left, or a save couldn't be written.
What it takes is gone at once; what it gives (more of a number, an item, an entry, a value where there was none) comes once it is done, so nothing is used that may have to go back.
A trade that isn't done gives back what it took, and leaves what else the game did meanwhile.
A save asked for while a trade is under way is answered once it has ended.
It is the server's.

```rivet
fn sell_garden(seller: Player, buyer: Player, price: int) -> bool {
    await Garden.trade(seller, buyer, |from, to| {
        if to.coins < price or from.best_wave == 0 {
            return
        }

        from.coins += price
        to.coins -= price
    })
}
```

A `saved remote fn` changes a player's save wherever it is.
It is written with the save as its first value and called with the player, or a user id, in its place.
It runs on the server that has the save, this one or another; when none has it, this one loads the save, runs it there and lets the save go.
`await strike(user, ...)` gives what the function gave, once the store holds what it did.
It gives `nil` when no server did it: nothing was changed then, and nothing will be later.
This server's log says why: the server that has the save didn't answer in 30 seconds, its version of the game has no `saved remote fn`, or the function stopped with an error there.
One that gives nothing back answers with a `bool`, whether it was done.
Its lines can't wait.
What it is given and what it gives back is what a saved field can hold, and what it gives back has no `?`, since `nil` is the answer of no server.
`on strike |player, garden, ...|` runs on the server that did it, once the store holds it, when the save changed; `player` is `nil` when they aren't there.
What is asked, what it did and its answer all lie in the save's own key, so one write holds them or none does, wherever a server stops.
Until that write is there, what the function takes from the save is gone, and what it gives (more of a number, an item, an entry) isn't there yet, as in a trade; a field or a place it sets has its new value.
An answer from another server takes about half a second.
All that is asked of one save at the same time goes in one write, and a save is written five times in a row, then once every 6 seconds.

```rivet
saved remote fn strike(garden: Garden, crop: Tool, why: string) -> int {
    let left = garden.seeds[crop] ?? 0
    garden.seeds[crop] = math.max(0, left - 1)
    garden.seeds[crop]!
}

on strike |player, garden, crop, why| {
    print("{player?.Name ?? "somebody who left"} lost a seed: {why}")
}

fn rule(judge: Player, user: int) {
    if let left = await strike(user, .Sword, "it was stolen") {
        print("{judge.Name}, it is done: {left} left")
    } else {
        print("{judge.Name}, no server did it. Try again.")
    }
}
```

Roblox's data stores can be called by hand too, typed as Roblox's docs say.
`GetAsync`, `UpdateAsync`, `RemoveAsync` and `IncrementAsync` give the key's value and its `DataStoreKeyInfo?`, which is `nil` for a key that isn't there and always in an `OrderedDataStore`.
The value is `any`, so a `let` names its type.
`UpdateAsync`'s function is given the same two and gives back the new value, the key's user ids and its metadata, or `nil` to leave the key as it was: a value given back alone would clear the other two.

```rivet
let store = DataStoreService.GetDataStore("Coins")!

let (coins, info) = await store.UpdateAsync("player-1", |old, info| {
    let had: int = old ?? 0
    (had + 10, info?.GetUserIds() ?? [], info?.GetMetadata() ?? [:])
})

let (saved, _) = await store.GetAsync("player-1")
let now: int = saved ?? 0
```

`as?` asks an `any` what it holds: an `int`, a `number`, a `string`, a `bool`, an item of one of Roblox's enums, a list `[any]` or a table `[string: any]`, whose values are `any` again, an Instance of a class, or one of Roblox's data types such as `Vector3`.
A save written by an older game, an attribute, or what a Luau module sends, is read so.

```rivet
let (old, _) = await store.GetAsync("player-2")

if let coins = old as? int {
    print("an old save: {coins}")
} else if let fields = old as? [string: any] {
    print("a new save: {fields["coins"] as? int ?? 0}")
}

let speed = workspace.GetAttribute("Speed") as? number ?? 16
let key = workspace.GetAttribute("Key") as? Enum.KeyCode ?? Enum.KeyCode.E
let spot = workspace.GetAttribute("Spot") as? Vector3
```

### Players

A player can play once they have loaded: `on Players.entered` runs then, once a join, on a thread of its own, first for everyone who can play already when the `on` starts.
`stay` is a `Lifetime` that ends when they leave.
`Players.playing()` is who can play now, in the order they came in.
Roblox's `PlayerAdded` fires as a player starts joining, before that: their device may still be loading, or showing a pre-roll ad, which some mobile players in free games watch before they come in, with their character standing in the world already.
`Players.GetPlayers()` counts them too.
So play starts on `entered`, and a round counts `Players.playing()`; what a player needs before they can play, a tool or a board's row, may come on `PlayerAdded`.
On Roblox, it is `Player.Presence` turning `Connected`.

```rivet
on Players.PlayerAdded |player| {
    print("{player.Name} is joining")
}

on Players.entered |player, stay| {
    print("{player.Name} can play, one of {Players.playing().len()}")

    on stay.ended {
        print("{player.Name} left")
    }
}
```

A character lives from its spawn until it dies, it is removed (a respawn, `LoadCharacterAsync`) or its player leaves, whichever comes first.
`on Players.spawned |player, character, life|` runs once each life of a player who can play, on a thread of its own, first for each life there already when the `on` starts; `life` is a `Lifetime` that ends then, before the body is destroyed, so what is tied to it stops at the death, not seconds later at the next spawn.
`player.life()` is the life now, or `nil` while their character is dead or not there.
Dying is the Humanoid's health reaching 0, or its `Died`.
`character` is a `Character`: a body whose `Humanoid` or `HumanoidRootPart` is still to come begins its life when they come.
`until` a body heard from `CharacterAdded`, or a part named from it, warns (`until_body`), naming `life`; what lasts as long as the body itself, a corpse's glow, goes `until` it outside such a handler.
In a test, `ana.Character!.Humanoid.Health = 0` ends Ana's life, and `await ana.LoadCharacterAsync()` gives her a new body where the old one stood.
`entered`, `playing()`, `spawned` and `life()` are Rivet's framework's, written in Rivet as methods of `Players` and `Player` (`impl`, Roblox), which a game that names them reads without `use`.
Both sides hear joins and lives from the start, and `playing()` and `life()` only read, so a screen may show them: `Text: "{Players.playing().len()} here"` follows who comes and goes.

```rivet
on Players.spawned |player, character, life| {
    on RunService.Heartbeat until life |dt| {
        character.Humanoid.Health += dt
    }

    on life.ended {
        print("{player.Name}'s life ended")
    }
}

fn brace(player: Player) {
    let life = player.life() ?? return
    let humanoid = player.Character?.Humanoid ?? return
    humanoid.WalkSpeed = 8

    after(2) until life {
        humanoid.WalkSpeed = 16
    }
}
```

A `player struct` is each player's own while they are in the game: made with its defaults as they join, and gone when they leave.
`Ready.of(player)` gives it, or `nil` for a player who isn't here.
`on Ready.added` runs for each player as theirs is made.
`Ready.reset()` puts every player's back to its defaults, for a new round.
It is the server's, and it can't be made with `Ready()`, copied, sent or given types.
On a client, `Ready.mine` is its own player's, as the server last sent it: read-only, never `nil`, and followed by screens, as a saved struct's `.mine` is.
Only the fields client code reads are sent, once the code that changed them is done and only where they differ, and all of them as the player joins; each must hold what a saved field can, or a `Player`, or reading it there is an error.
A player goes as their user id, and the client finds them again.
One who has left by then is `nil` where the type is `Player?`, and drops out of a list, a set or a map, together with an item that holds them as a `Player`.
So each `Player` in it stands in one of those: in a case, `Of(who: Player)`, it is an error, and `Of(who: Player?)` is right.

```rivet
player struct Ready {
    bolt: Moment = Moment.now()
    takedowns: int = 0
    combo: int = 0 until life
}

on Ready.added |player, ready| {
    print("{player.Name} has taken down {ready.takedowns}")
}

@limit(per_second: 4)
server remote fn bolt(player: Player) {
    let ready = Ready.of(player) ?? return
    let now = Moment.now()

    if now < ready.bolt {
        return
    }

    ready.bolt = now + 2
    ready.takedowns += 1
}

fn new_round() {
    Ready.reset()
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Bolt", Parent: gui) {
        TextLabel(Text: if Moment.now() < Ready.mine.bolt { "Bolt charging" } else { "Bolt ready" })
    }
}
```

A field that ends `until life`, as `combo` above, lasts one of the player's lives: it goes back to its default when their character dies, is removed (a respawn or `LoadCharacter`) or goes as they leave, once each life, after every handler of that end has run, so those still read it.
A client's copy and the leaderboard follow it back.
A round's fields go back when the game's round code calls `Ready.reset()`, which sets every field back, `until life` ones too; what must outlast a round goes in a player struct of its own.

`@leaderboard` before a field of a saved struct or a player struct puts it on Roblox's leaderboard, the list of players in the top corner, in a column that follows the field.
The column is named from the field, `best_wave` as "Best wave", or as `@leaderboard("Fish")` says, and the columns come in the order of the fields.
The field is an `int`, a `number`, a `string` or a `bool`.
A method that takes `self` alone can be a column too, worked out again when a field changes.

```rivet
saved struct Angler {
    @leaderboard
    coins: int = 0

    @leaderboard("Fish")
    landed: int = 0

    @leaderboard
    best_wave: int = 0

    nets: int = 1

    @leaderboard
    fn worth(self) -> int {
        self.coins + self.nets * 25
    }
}
```

### Tags and attributes

A `tag struct` names a Roblox class: any Instance of that class with the struct's name as its tag is one, whether the game tagged it or someone did in Studio.
Its fields are the Instance's attributes, which Roblox copies to every client.
Each field holds an int, number, string, bool, `Vector3`, `Vector2`, `CFrame`, `Color3`, `UDim`, `UDim2` or an enum whose cases hold nothing, and has a default, which a read gives when the attribute is missing or holds something else.
A field may also hold an Instance, of a class or a tag struct, written optional (`hub: Part?`): a read gives it while it is in the game and on this side, and `nil` when the field is empty, the Instance is destroyed, or it has not streamed in yet; `await spinner.hub` waits until it is there.
The class's own properties and methods are there too.
`Spinner.add(part, speed: 120)` sets the fields given, then the tag; `Spinner.remove(x)` takes the tag off.
`on Spinner.added` runs for every one there already, then for each new one.
`x as? Spinner` checks the class and the tag.
A remote checks both too.
Only the server changes them: a change on a client is an error, since nobody else would see it.
A property that reads a field follows it (see Screens), on either side.
`@was(old)` reads a renamed field from its old name, and `@was(Wheel)` before `tag struct Spinner` keeps the tag `Wheel` of a struct renamed from it, so what was tagged in Studio is still its own.
An Instance has at most 64 attributes, with names and strings of at most 50 bytes, and they hold 1,024 together: a tag struct with more fields, a longer name or a longer string written out is an error, and so is one whose fields take more bytes once all are set.
Where only the strings' lengths decide it, or an attribute that something else set, the line that sets one with no room stops while the game runs.

```rivet
@was(Wheel)
tag struct Spinner: BasePart {
    @was(rate)
    speed: number = 90

    turns: int = 0
    hub: Part?
}

let wheel = Spinner.add(Part(Name: "Wheel", Anchored: true, Parent: workspace), speed: 120)
wheel.turns += 1
wheel.CFrame *= CFrame.Angles(0, math.rad(wheel.speed), 0)
wheel.hub = Part(Name: "Hub", Anchored: true, Parent: workspace)

if let hub = wheel.hub {
    print("{wheel.Name} turns around {hub.Name}")
}

on Spinner.added |spinner| {
    print("{spinner.Name} turns at {spinner.speed}")
}

for spinner in Spinner {
    spinner.speed *= 2
}

on workspace.ChildAdded |child| {
    let spinner = child as? Spinner ?? return
    Spinner.remove(spinner)
}

server remote fn slow_down(player: Player, spinner: Spinner) {
    spinner.speed /= 2
}

client {
    on Spinner.added |spinner| {
        BillboardGui(Size: UDim2(0, 100, 0, 30), Parent: spinner) {
            TextLabel(Text: "{spinner.turns} turns", Size: UDim2(1, 0, 1, 0))
        }

        let hub = await spinner.hub ?? return
        print("{spinner.Name} turns around {hub.Name}")
    }
}
```

### Areas and hits

A player is in a part while their body overlaps the part's box: the body is a box as wide and deep as their character's root part, from half a stud under their feet up to their head, so standing on a part counts, and only a living character of a player who can play does (see Players).
`on pad.entered |player, stay|` runs when a player comes into `pad`, any `BasePart`, on either side, once until they leave: `stay` is a `Lifetime` that ends when they step out, when their character dies or goes, when they leave the game, or when the part or the `on` ends.
`pad.players()` is who is in it now.
Both are Rivet's framework's, written in Rivet as methods of `BasePart` (`impl BasePart`, Roblox), which a game that names them reads without `use`.
Rivet works it out each frame from where the bodies and the part are, and where each body went since the last frame, never from `Touched` and never from Roblox's physics, so a part that is anchored, moved by code, `CanTouch: false` or `CanCollide: false` counts the same, and tests that move players run alike off Roblox and on it.
A body that went through a part between two frames, as a fall, a dash or a car does, comes in and goes out in the frame it is past it: `entered` runs and its `stay` ends at once.
A body put somewhere by code, by `PivotTo` or a spawn, moves without the speed to get there, so it goes through nothing on the way.
A part is its box: a ball or a cylinder counts as the box around it.
A part that marks an area and should not stop rays says `CanCollide: false` and `CanQuery: false`.

```rivet
tag struct Lava: Part {
    burn: number = 40
}

on Lava.added |lava| {
    on lava.entered |player, stay| {
        let body = player.Character ?? return

        on RunService.Heartbeat until stay |dt| {
            body.Humanoid.TakeDamage(lava.burn * dt)
        }
    }
}

let crown = Part(
    Size: Vector3(14, 6, 14),
    Anchored: true,
    CanCollide: false,
    CanQuery: false,
    Parent: workspace,
)

fn holder() -> Player? {
    let inside = crown.players()

    if inside.len() == 1 {
        inside[1]
    } else {
        nil
    }
}
```

`rivet.hits` (Rivet's framework) has the rest:
`ray(from, to, except: [body])` gives the first part a ray meets, as a `Hit` with the `part`, the point it met, `at`, the face's `normal`, and the `player` whose body it is, or `nil`, skipping each Instance in `except` and all inside it;
`player_of(part)` is the player whose character holds a part, however deep;
`players_near(at, reach, except: [player])` is every living player whose root is within `reach` studs of `at`, nearest first.
`workspace.Raycast` and the shapecasts give a `RaycastResult?`, and a `RaycastParams`' fields are set as an Instance's are.

```rivet
use rivet.hits.{ray, players_near}

fn sling(player: Player) {
    let body = player.Character ?? return
    let from = body.HumanoidRootPart.Position
    let hit = ray(from, from + body.HumanoidRootPart.CFrame.LookVector * 90, except: [body]) ?? return
    print("met {hit.part.Name} at {hit.at}")

    if let other = hit.player {
        print("{player.Name} hit {other.Name}")
    }
}

fn shove(player: Player) {
    let root = player.Character?.HumanoidRootPart ?? return

    for other in players_near(root.Position + root.CFrame.LookVector * 3, 3.5, except: [player]) {
        print("{player.Name} shoves {other.Name}")
    }
}
```

### Entities

An `entity struct` is for things a game makes by the thousand and throws away: motes, bullets, enemies.
Each field is one column, so a hundred thousand of them are a few tables, and a thing keeps its place while it lives: the collector has nothing new to sweep each frame.
`Spark.add(...)` gives a handle, a whole number never reused, with the fields given and the defaults; `Spark.remove(x)` takes one out, and does nothing for one already out.
`Spark.has(x)` asks whether it is still there, and `Spark.len()` counts them.
`for x in Spark` goes over every one, in no set order: one removed is skipped, and one added during the loop may take a removed one's place and be visited.
Reading or setting a field of one removed stops, naming the line; a screen that shows one keeps its last words instead (below).
A loop over them can't wait.
They live on the server, or on each client with `client entity struct`, and can't be saved or sent: send what they hold.

```rivet
entity struct Spark {
    at: Vector3
    speed: Vector3 = Vector3(0, 10, 0)
    age: number = 0
}

client entity struct Glow {
    life: number = 1
}

let spark = Spark.add(at: Vector3(0, 5, 0))
spark.age += 1

on RunService.Heartbeat |dt| {
    for one in Spark {
        one.age += dt

        if one.age > 3 {
            Spark.remove(one)
            continue
        }

        one.at += one.speed * dt
    }
}

print("{Spark.len()} sparks, the first still here: {Spark.has(spark)}")

client {
    let glow = Glow.add()
    glow.life -= 0.5
}
```

### Screens

An Instance's children go in a block after it.
A line or `let` there whose value is an Instance made there, or given by a function, goes in it, and the whole tree goes into its parent at once, after its children.
A name made in the block, or in a child's block, is seen after the tree too, as one made on the tree's own line would be, so a model's parts the game keeps are named where they are made; a line there sets the Instance's own properties before it goes in, `crate.PrimaryPart = lid`.
A function whose last line makes an Instance with a block gives it.
A call of a function that gives an Instance takes a block of children too: they go in after the function's own.

A `UIListLayout` or `UIGridLayout` shows its Instance's children in the order written, and still does after rows come, go or move and an `if` is made again: Rivet gives them their `LayoutOrder`.
Where the code gives any of them one, it orders them all itself.
`SortOrder: .Name` sorts them by name, as Roblox does unless told.

A property follows what its value reads, through the functions it calls: when a `var` it reads changes, or what it reads in a struct, list or map, the property is set again, whatever name the change is made through: `coins = 5`, `names.push(x)`, `stats.coins += 1`, a loop's `row.coins += 1`, or a function given one of the rows.
The name it reads that struct, list or map by may be any: a `var`, a `let`, a loop's name, or a parameter, so `tag(foe)` shows its own foe's health.
What the game's code of each frame changes, `on RunService.Heartbeat`, is read once a frame instead, and set where it differs; so is what a loop's name or a parameter holds.
An `if` or `match` in the block is made again when its answer changes: what `if picked.len() > 0 { ... }` made stays while more are picked.
One that names what it found, `if let deal = offer`, is made again when that holds something else, or is another entity.
A `for x in list` keeps each row whose item is the same as before, a `for (i, x) in list.enumerate()` each row whose item is the same at the same place, and a `for i in a..b` each row whose `i` is still in the range.
An entity that is removed while a screen shows it stops nothing: after `Foe.remove(target)` the label keeps its last words, and so do the blocks and rows about that foe, until `target` is set or the list no longer holds it.
A block or a row made new for one that is gone already is left out, with a warning.
Where a line of the block or row that is no property reads what changes, `label.Text = "{coins}"`, all of it is made again after each change; where a handler in it changes its item, `item.count += 1`, also when the item is another one that holds the same.
While it is made the block can't change what it is made from; a handler in it runs later, so a row's own button may take the row out of the list: `on button.Activated { things.retain(|x| x != name) }`.
A `var` in a function is followed for the Instances that call makes: each call has its own, and it ends with them.
A function that gives an Instance follows what it is given, as it would written in place: `caption("{Garden.mine.coins} coins")` sets the label's `Text` again when the coins change, through every such function that passes it on.
A `let` in such a function, or in an Instance's block, follows what it read, so `if rich` is made again when `Garden.mine.coins >= 100` changes; a `let` anywhere else, and a `Moment` anywhere, keeps the value it was given, and what changes in a struct, list or map it holds is followed.
A line that sets a property after the Instance is made, `text.TextColor3 = tint`, is a line like any other and runs once: where the screen is made it warns, naming what it won't follow, unless other code sets that property too.
`TextLabel(TextColor3: tint)` follows.
A value that changes something as it is worked out is worked out once, and a property that reads it warns.
Changes one after another, `first = top` then `last = bottom`, run what follows them once, after both.
On a client, `Garden.mine` is its own player's saved struct, and `Ready.mine` its player struct, as the server last sent it: read-only, never `nil`, and followed as a `var` is.
A property of a Roblox service is followed too, so a screen fits the device: `UserInputService.PreferredInput` (keyboard and mouse, gamepad or touch, whichever the player used last) and `GuiService.ViewportDisplaySize` (`Small` for a phone, `Large` for a TV) set it again when they change.
So is a property of any Instance it reads: `"{humanoid.Health}"` is set again when the health changes, and `me.Character?.Humanoid.Health ?? 0` goes on with the next character.
The few that Roblox changes without telling, such as a Part's `Position`, a sound's `TimePosition` and `mouse.X`, are read again every frame, as the clock is.
A property that reads `Moment.now()`, through the functions it calls, follows the clock: it is worked out again every frame, and set only when what it shows changed, so `"{clock_to(ends)} left"` is set once a second.
An `if` or `match` whose head reads the clock, or what Roblox changes without telling, asks every frame, and is made again only when its answer changes: `if Moment.now() < ends { ... }`.
An `if let` or a `match` that names what it read, and a `for` that skips some rows, could be made again every frame, so they are errors there, unless what they name is an entity.
What is read once a frame waits while the `ScreenGui` it is in has `Enabled` false, and is worked out before the picture that shows it, or before a line reads it from there.
A `Sound`, the `ScreenGui`'s own properties, a block whose lines do more than show, and what is in no `ScreenGui` don't wait ([a window that is switched off](docs/guides/screens.md#a-window-that-is-switched-off)).
A client remote can send lists, structs, maps keyed by strings or enums, and enums with values.

What is built in the world stays as it was built: a Part, a light or a sound follows a name at the top of a file, or a `var` a handler sets, `on prompt.Triggered { is_open = not is_open }`, a synced name, `Garden.mine`, a tag's field, a service's property and the clock.
It keeps the rest as it was then: a function's or a loop's own `var` or `let`, what a function was given, and a field of a struct it got, so `Part(Position: soldier.at)` stays where the soldier stood.
What shows follows all it reads, as above, wherever it is made: a Gui with all in it, a `ProximityPrompt`, and a value on Roblox's leaderboard (an `IntValue`).
Any `IntValue`, `NumberValue` or the like keeps what it read through a function's own `let` or parameter, or a loop's name.

```rivet
var round = 1

SurfaceGui(Name: "Round", Parent: workspace) {
    TextLabel(Text: "Round {round}")
}

round += 1

let crate = Model(Name: "Crate", Parent: workspace) {
    let lid = Part(Name: "Lid", Size: Vector3(4, 1, 4), Anchored: true)
    Part(Name: "Box", Size: Vector3(4, 3, 4), Anchored: true)
    crate.PrimaryPart = lid
}

lid.Transparency = 0.5

client var picked = Tool.Sword
client var names: [string] = []

client remote fn show_names(list: [string]) {
    names = list
}

client fn name_row(name: string) -> Frame {
    Frame(Size: UDim2(1, 0, 0, 30)) {
        TextLabel(Text: name)
    }
}

client fn caption(text: string) -> TextLabel {
    TextLabel(Text: text, TextScaled: true)
}

client fn wallet() -> Frame {
    let rich = Garden.mine.coins >= 100

    Frame(Size: UDim2(1, 0, 0, 60)) {
        caption("{Garden.mine.coins} coins")

        if rich {
            caption("Rich")
        }
    }
}

client {
    let me = Players.LocalPlayer ?? return
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Shop", ResetOnSpawn: false, Parent: gui) {
        wallet()

        let bow = TextButton(Text: "Bow", Visible: picked != .Bow) {
            UICorner(CornerRadius: UDim(0, 8))
        }

        on bow.Activated {
            picked = .Bow
        }

        Frame(Visible: names.len() > 0) {
            UIListLayout()

            for name in names {
                name_row(name)
            }
        }

        if names.len() == 0 {
            TextLabel(Text: "Nobody yet")
        }
    }

    ScreenGui(Name: "Fit", Parent: gui) {
        UIScale(Scale: if GuiService.ViewportDisplaySize == .Large { 1.6 } else { 1 })
        TextLabel(Text: "Buy", Visible: UserInputService.PreferredInput != .Touch)
    }
}

on Players.PlayerAdded |player| {
    show_names(player, ["Ana", "Bo"])
}

client fn card(title: string) -> Frame {
    Frame(Size: UDim2(0, 200, 0, 100)) {
        TextLabel(Text: title)
    }
}

client fn pages(count: int) -> Frame {
    var page = 1

    card("Pages") {
        for i in page..math.min(page + 2, count) {
            TextLabel(Text: "page {i}")
        }

        let next = TextButton(Text: "Next")

        on next.Activated {
            page = math.min(page + 1, count)
        }
    }
}
```

### Text for players

A `Rich` is text with Roblox's rich text tags: `<b>`, `<i>`, `<u>`, `<s>`, `<br/>`, `<font>`, `<stroke>`, `<mark>`, `<uppercase>` (`<uc>`) and `<smallcaps>` (`<sc>`).
A string written where a `Rich` is wanted is read as one as Rivet compiles: each tag must be one Roblox has, in lower case, closed in the order it was opened, with its attributes in quotes, `size='24'`, and each `&` an escape, `&lt;`, `&gt;`, `&amp;`, `&quot;`, `&apos;` or `&#65;`.
A slip is an error, since Roblox shows every tag of a text that leaves one open as written, and leaves out a tag it doesn't know with nothing said.
A `{value}` in it is shown as itself: a string's `<` and `&` are escaped as the game runs, so a player's name can't change the text; a `Rich` goes in as it is; a number as it is.
An attribute takes a `{value}` too: `color={GOLD}` writes a `Color3` as `#ffd700`, and so does `color='{GOLD}'`, in quotes as Luau writes it; a `Color3` beside other text in the quotes, `color='#{GOLD}'`, is an error.
A string given where a `Rich` is wanted is escaped the same way, and a string joined to a `Rich` with `+` too.
A label given a `Rich`, as its `Text` or by `label.Text = line`, has `RichText` turned on; `RichText: true` written reads its `Text` as a `Rich`.
A `Rich` in a plain string is an error, since its tags would show; a client can't send one, since the server can't trust a client's tags.
Roblox's chat shows rich text, so `DisplaySystemMessage` and `DisplayBubble` take a `Rich`, and a chat message's `Text` and `PrefixText` are one (a player's `<` is `&lt;` in it); `SendAsync` takes a string, which Roblox escapes.
In Luau a `Rich` is a string.

`rivet.typed`'s `filtered(player, text)` is what a player typed as others may see it, by Roblox's filter: it waits, and is `nil` when Roblox can't be asked, as in a test.
`rivet.text` writes numbers and counts as players read them (see "Rivet's framework"): `grouped(12345)` is `"12,345"`, `short(45600000)` is `"45.6M"`, `count(eggs, "egg")` is `"1 egg"` or `"3 eggs"`, `ordinal(2)` is `"2nd"`, and `listed(names)` is `"Ana, Bo and Cy"`.

```rivet
use rivet.text.{grouped, short, count}

let GOLD = Color3.fromRGB(255, 206, 84)

fn hatched(player: Player, odds: int) -> Rich {
    "<b>{player.DisplayName}</b> hatched <font color={GOLD}>a Phoenix</font>, 1 in {grouped(odds)}"
}

fn price_line(price: int) -> Rich {
    "A bigger basket costs <b>{short(price)}</b> coins &amp; holds 2 more"
}

client fn basket(eggs: int) -> TextLabel {
    TextLabel(Text: "<i>{count(eggs, "egg")}</i>", RichText: true)
}

client fn leveled(chat: TextChannel, name: string) {
    chat.DisplaySystemMessage("<font color={GOLD}><b>{name}</b> has levelled up</font>")
}

let sign = TextLabel(Text: price_line(64_800), Parent: workspace)
sign.Text = hatched(Players.playing()[1], 444)
```

A game's lines are a `text` block, `pub text Say in English { ... }`: each line a name with its values' types, `=>`, and its text, a `Rich`.
Another language is a block of the same lines, `text Say in Spanish { ... }`, in any file, with each line's values named in any order and no types.
Rivet checks each as it compiles: every language has every line, every line shows every value, the language is one of Roblox's 46, and its tags are read.
In a block, `rivet.text`'s calls follow its language, as if given `language: .Spanish`:
`grouped` writes `1.234,50`, `ordinal` `2.º`, `listed` `Ana, Bo y Cy`, and `count` takes both words, or is an error in a language with more forms than one and many, which writes each with `match plural(n) { One => ... Few => ... Many => ... }`, naming exactly the forms the language gives a whole number (CLDR 48).
The lines are an enum, `Say`, so a line is a value, `Say.Full(holds: 3)`, that a remote sends and a synced var holds.
Where a `Rich` is wanted it is shown in its reader's language, the one their Roblox is set to (`Player.LocaleId`), or the first block's when the game has none of theirs: on a client, its own player's; in a client remote's values on the server, the player's it goes to.
The server shows none by itself, since nobody reads it there: `line.text(.Spanish)` names the language.
A label given a `Rich` has Roblox's translation turned off, `AutoLocalize = false`, since it takes the tags out.

```rivet
-- say.rivet
use rivet.text.{count}

pub text Say in English {
    Full(holds: int) => "Your basket holds <b>{count(holds, "egg")}</b>"
    Empty => "Your basket is empty"
}
```

```rivet
-- spanish.rivet
use rivet.text.{count}

text Say in Spanish {
    Full(holds) => "Tu cesta lleva <b>{count(holds, "huevo", "huevos")}</b>"
    Empty => "Tu cesta está vacía"
}
```

```rivet
use say.{Say}
use rivet.note.{tell}

on Players.entered |player, _| {
    tell(player, Say.Full(holds: 3))
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        TextLabel(Text: Say.Empty)
    }
}

print(Say.Full(holds: 1).text(.Spanish))
```

### Input

An `input struct` is what a player does, written once for every device.
Each field is an action, and its type says what kind: a `bool` is a button, a `number` from -1 to 1 is two keys or a trigger, a `Vector2` is four keys or a stick, and an `Aim` is a button that says where the player aims.
`@keys` names the keys and buttons that do it: a key or button (`.Space`, `.MouseLeftButton`, `.ButtonR2`), two keys for a `number` (`(.Q, .E)`: -1, then +1), four for a `Vector2` (`(.W, .A, .S, .D)`: up, left, down, right) or a stick (`.Thumbstick1`).
Every action names a keyboard or mouse key and a gamepad button, and says what its touch button reads, `touch: "Swing"`, or `touch: nil` for none.
A `Vector2` has no touch button: Roblox's own thumbstick moves on a phone.
Each is a compile error when missing, and so is a key no game can have, such as `.Escape` and `.ButtonStart`, which open Roblox's menu.
A game that binds Shift has no shift lock: Rivet turns it off.

Rivet makes Roblox's own input actions from it on each client: `Net` is the InputContext, and `Net.swing` its InputAction, so `keycap(Net.swing)` of `rivet.keycap` draws the key or button for the device in hand, and `Net.Enabled = false` turns them all off.
The touch buttons are Rivet's: at the right of the screen above Roblox's jump button, three high and as many columns as they need, shown only while the player plays by touch and the struct is on, `Net.Enabled`.

On the server, `on Net.swing.Pressed |player|` runs when a player presses it, `Released` when they let go, `StateChanged |player, value|` on any change, and `Net.of(player).swing` is its state now.
Each client sends the server what the game hears of each action, and no more: each press alone, with no state, for an action the server hears only `Pressed`; each release alone for one it hears only `Released`; each change with its state for one whose state it reads, whose `StateChanged` it hears, or both `Pressed` and `Released`; nothing for one the server never names.
The server checks what a client sends: a `bool` that isn't one, a number that isn't between -1 and 1, and more than 60 calls a second over the struct are dropped.
`@limit(per_second: n)` before a button or an `Aim` lets each player press it n times a second, as a remote's does: a press past that is dropped before any handler runs, so its release changes nothing.
A `number` or `Vector2` takes no limit, since a change dropped would leave its state wrong until the next.
A client sends a `number` or `Vector2` at most 20 times a second, the newest last.

A `client input struct` stays on the client: its screens alone hear it, and the server can't.
On a client, `Net.swing.GetState()` is its own player's state, and a screen that reads it follows it.

An `Aim`'s press says where the player aims: `on Throwing.throw.Pressed |player, aim|` on the server, `|aim|` on a client.
`aim.at` is the point a ray from the camera meets, 1,000 studs long and past the player's own character, as Roblox's `Mouse.Hit` is, or the ray's end when it meets nothing; `aim.part` is the part there, or `nil`.
The ray goes through the mouse with a keyboard and mouse, and through the middle of the screen with a gamepad, where Rivet shows a dot.
On touch a tap on the world presses it, through the tap, so an `Aim` needs no `touch:`; a struct with several gives each a touch button, which picks the one a tap presses, the first until then.
Its state is whether it is held, a `bool`.
The server drops a press whose point isn't a finite `Vector3` or whose part isn't a `BasePart`; what is near enough is the game's to check.

A `CFrame` is a head or hand the player moves, for VR: `@track(.Head)`, `.LeftHand` or `.RightHand` names it, and `@reach(4)` how many studs it may be from the head, or the head from the character's root.
On a client, `Body.right.GetState()` is where it is in the world: in a headset, where the player holds it (`VRService`'s pose, through the camera and its `HeadScale`); without one, Rivet stands in for it, the head at the camera, the right hand 2.2 studs along the aim (through the mouse, or the middle of the screen), the left low before the camera.
On the server, `Body.of(player).right` is where it was last sent, and `on Body.right.StateChanged |player, at|` runs on each change.
A client sends the poses the server reads before each press and release of the struct's other actions, so a press finds the hand where it was, and between them at most 20 times a second when one moves, numbered so an older one never replaces a newer.
The server drops a pose that isn't a finite `CFrame`, and pulls one past its reach back: the head to its reach of the root, a hand to its reach of the head.
Until a player's client sends one it rests by their character.
A pose takes no `@keys` or `@limit`.
Since a headset's controllers report as a gamepad, `vr: .ButtonR1` in `@keys` binds that button in place of the action's gamepad ones while a headset is worn, and `vr: nil` none.

```rivet
-- vr/main.rivet
input struct Body {
    @track(.Head)
    @reach(3)
    head: CFrame

    @track(.RightHand)
    @reach(4)
    right: CFrame

    @keys(.MouseLeftButton, .ButtonR2, vr: .ButtonR1, touch: "Grab")
    grab: bool

    @keys(.R, .ButtonX, vr: nil, touch: "Reload")
    reload: bool
}

on Body.grab.Pressed |player| {
    let hand = Body.of(player).right
    print("{player.Name} grabs at {hand.Position.X}")
}
```

```rivet
use rivet.keycap.{keycap}

input struct Net {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    swing: bool

    @keys((.Q, .E), (.ButtonL1, .ButtonR1), touch: nil)
    jar: number

    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    lean: Vector2
}

client input struct Menu {
    @keys(.B, .ButtonX, touch: "Scores")
    scores: bool
}

on Net.swing.Pressed |player| {
    print("{player.Name} swings, leaning {Net.of(player).lean.X}")
}

on Net.jar.StateChanged |player, value| {
    print("{player.Name} turns the jar {value}")
}

input struct Throwing {
    @keys(.F, .ButtonL1)
    @limit(per_second: 4)
    throw: Aim
}

on Throwing.throw.Pressed |player, aim| {
    print("{player.Name} throws at {aim.at.X}, {aim.at.Z}")

    if let part = aim.part {
        print("and hits {part.Name}")
    }
}

client var showing = false

client {
    let me = Players.LocalPlayer ?? return
    let gui = await me.PlayerGui ?? return

    on Menu.scores.Pressed {
        showing = not showing
    }

    ScreenGui(Name: "Hints", Parent: gui) {
        keycap(Net.swing)
        TextLabel(Text: "Jar {Net.jar.GetState()}", Visible: showing)
    }
}
```

### Assets

An `asset struct` names a game's animations, sounds and images once, each by its id on Roblox: a number, or a `"rbxasset://..."` path for one of Roblox's own files.
`@id` takes options after it.
An `Animation` takes `priority:` (`.Core`, `.Idle`, `.Movement`, `.Action` to `.Action4`) and `looped:`.
A `Sound` takes `volume:` (0 to 10), `looped:`, `speed:` (0.01 to 20) and `range:`, how far away it is heard in studs.
A field without `@id`, an id written `"rbxassetid://..."`, or an option out of range is a compile error.
A sound, an image, an animation or a model the game has as a file is `@file("sounds/chime.wav")`, its path in the game's folder, or for a Rivet package in the package's, with the same options;
`rivet assets <game> <place id>` uploads it and keeps its id in `assets.lock`, and until then it warns;
in `rivet dev` and `rivet play` alone, Studio shows it from a copy in Studio's content folder, `rbxasset://rivet/<game>/<path>`, which no place built to publish holds.
An `Image` field is the image's id, a `string`: `Bell.coin`.
`rivet test --roblox` asks Roblox about every id an asset struct names, and fails on one Roblox doesn't have, or has as another kind than its field's.

`Axe.of(x).chop` is the animation loaded on a character or rig, an `AnimationTrack`, the first time it is read and the same track after: it finds the rig's `Animator`, and the server makes one when there is none.
A sound is put inside `x`, any Instance, once, so it plays from there and goes when `x` goes: `Wood.of(tree).thunk` is a `Sound`.
Played again while it still plays, it is heard twice: a copy of it as it is now plays beside it, and goes when it ends, so quick swings, steps or shots overlap.
`Stop()` ends its copies too; a looped sound starts over.
`Axe.chop` is the `Animation` or `Sound` itself, made once, never loaded.

A `Model`, `MeshPart` or `Folder` field is what a `.glb` or `.rbxm` file holds, with the file's names and classes: `Armory.gun.Body.Muzzle` is an `Attachment`, and a name the file hasn't is an error.
`Armory.gun` is the one kept in ReplicatedStorage, `Armory.gun.Clone()` a copy, and as a type `Armory.gun` is such a copy and `Armory.gun.Body` that part of one.
`Armory.reload.moments.mag_out` is the second a moment of an animation comes at, as its file says, `Armory.reload.moments` a list of each name and second, `Armory.reload.length` when it ends, and `on Armory.of(hands).reload.moments.mag_out` runs as it comes.
Each file has a line in the game's `credits.toml`: maker, source, license, the day it was taken.
A build for players stops at a file without one, one changed since its upload, or one past `[limits]` in `rivet.toml`; `use rivet.credits.{credits}` is the list to show.

A character's moves are Roblox's own: its `Animate` script walks, runs and idles with the animations it holds.
An asset struct that says it is `Moves`, `asset struct Heavy: Moves`, holds a character's moves, each an `Animation` named as `Animate` names it (`idle`, `walk`, `run`, `jump`, `fall`, `climb`, `swim`, `swim_idle`, `sit`); any other field is an error.
It gives them to a character: `Heavy.animate(body) until log` swaps them into the character's `Animate`, and puts its own back when `log` is destroyed or a `Lifetime` ends; without `until`, they last as long as the character.
Several at once take turns: the newest given wins each move, and the next shows when it ends.
`Heavy.animates(body)` asks whether they are given now.
Both run on the server, since every player sees a character's moves.

```rivet
asset struct Axe {
    @id(522635514, priority: .Action)
    chop: Animation

    @id(9120972444, volume: 0.6, range: 60)
    swish: Sound

    @id("rbxasset://sounds/swordslash.wav")
    slash: Sound
}

asset struct Heavy: Moves {
    @id(616168032)
    walk: Animation

    @id(616163682)
    run: Animation

    @id(616158929)
    idle: Animation
}

asset struct Bell {
    @file("sounds/chime.wav", volume: 0.8)
    chime: Sound

    @file("images/coin.png")
    coin: Image
}

asset struct Armory {
    @file("art/carbine.glb")
    gun: Model

    @file("art/carbine.glb")
    reload: Animation
}

fn draw_gun_at(at: CFrame) -> Armory.gun {
    let gun = Armory.gun.Clone()

    gun.PivotTo(at)
    return gun
}

fn swing(body: Character) {
    Axe.of(body).chop.Play()
    Axe.of(body).swish.Play()
}

fn lift(body: Character, log: Part) {
    Heavy.animate(body) until log
    body.Humanoid.WalkSpeed = 9
}

client {
    Axe.of(SoundService).slash.Play()
}
```

### Files

A game is a folder of `.rivet` files, each a module with names of its own.
`pub` lets other files use a name; `use file.{names}` brings them in, and `use shared.look.{GOLD}` reads `shared/look.rivet`.
A file runs after the files it uses, every file is part of the game, and `main.rivet` runs last.
Functions, structs and enums can be used both ways around a circle of `use`s; a value, or a line that runs at the start, only from a file that ran before.
Each name is its file's own, `pub` or not, so two files can each have a `Way`, and a game's `Way` never clashes with one of Rivet's framework.
A file that uses both calls one another way, `use rivet.moves.{Way as BladeWay}`, and an error says whose it means: `expected Way, and this is rivet.moves.Way`.
Only what a save or a place knows by its name has one name in the whole game: `saved`, `tag`, `input` and `asset` structs, remotes, `synced` names, and a game's lines.
No file or folder of a game is named `rivet`: that is Rivet's framework.

```rivet
-- gems.rivet
pub enum Gem {
    Ruby
    Opal
}

pub fn gem_price(gem: Gem) -> int {
    match gem {
        Ruby => 40
        Opal => rarity() * 10
    }
}

fn rarity() -> int {
    3
}

pub var gems_sold = 0
```

```rivet
use gems.{Gem, gem_price, gems_sold}
gems_sold += gem_price(.Opal)
```

```rivet
use rivet.moves.{way_in, Kit, Way as BladeWay}

struct Way {
    to: Vector3
    pace: number = 16
}

fn blade_of(kit: Kit, age: number) -> BladeWay {
    way_in(kit, 1, age, BladeWay(left: 0, up: 90))
}
```

Luau code in the place uses a file with its types.
A game has such code when a script is under its `place/`, or when its `rivet.toml` says `luau = true` under `[place]`.
In any other game a script that requires a file stops, and the error gives that line.
Beside `main`, Rivet writes a typed module for each file but `main.rivet`: `Rivet.gems` for `gems.rivet`, `Rivet.shared.look` for `shared/look.rivet`, on the server and on the client.
It gives the file's `pub` functions, its structs' and enums' functions, and the cases of an enum whose cases hold no values; its `pub` structs and enums are its types.
Studio, luau-analyze and luau-lsp check each call from Luau as Rivet checks one from Rivet.
A remote, an event, a test and a generic function stay Rivet's, and so do saved, player, tag, entity and generic structs.
The game runs once, whichever requires it first.

```luau
--!strict
local gems = require(game.ServerScriptService.Rivet.gems)

local price: number = gems.gem_price(gems.Gem.Opal)
```

```luau
-- ServerScriptService.Rivet.gems, as Rivet writes it
export type Gem = number

local gems: {
	gem_price: (gem: Gem) -> number,
	Gem: {
		Ruby: Gem,
		Opal: Gem,
	},
} = (require("./main") :: any)["gems"]

return gems
```

A game of several places, such as a lobby and its matches, is one folder.
Its `rivet.toml` names the places, each a folder with its own `main.rivet`; the game's other files are shared, and every place reads them as if they were in its own folder, so a saved struct, a remote or a screen written once is the same in each.
Each place builds into a place of its own, in its folder's `build/`, carrying the game's name and the place's, `hill/lobby`.
`rivet build`, `place`, `check`, `test` and `dev` given the game's folder do every place; `rivet publish` takes a place's folder.
Packages are the game's; a place's own `rivet.toml` holds only its `[place]` settings.

```text
hill/
  rivet.toml          places = ["lobby", "match"]
  places.rivet        shared: pub fn send(players: [Player], to: Place)
  record.rivet        shared: pub saved struct Record
  lobby/main.rivet    use places.{send}
  match/main.rivet    use places.{send}
                      use record.{Record}
```

### The Rivet a game needs

A game names the Rivet it needs, or newer, at the top of its `rivet.toml`.
`rivet new` writes the Rivet that made it.
An older Rivet stops before reading any code, with the command to run:

```toml
rivet = "0.2.14"
```

```
this game needs Rivet 0.2.14 or newer, and this is Rivet 0.2.9: run `rivet update`
```

### Built in Studio

A map, a model or anything else built in Studio that the game keeps is a file in `place/`, at the path where it sits.
`rivet place` and `rivet dev` put each in the place whole.
While `rivet dev` runs, a change made to it in Studio is written back to its file, and Rivet's Keep button in Studio starts keeping the instance selected.
The file is Roblox's own XML, one property a line, so a change reads in a diff.
A world too big for that, over 2 MB as XML, is Roblox's binary `.rbxm` instead, which `rivet convert` writes for it; Rivet reads and writes both the same way.

```text
place/Workspace/Map.rbxmx          -- workspace.Map
place/ReplicatedStorage/Tree.rbxmx -- the Tree a game clones
```

```xml
<Item class="Part" referent="RBX2">
  <Properties>
    <string name="Name">Floor</string>
    <bool name="Anchored">true</bool>
    <CoordinateFrame name="CFrame"><X>12</X><Y>0.5</Y><Z>0</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>
```

### Packages

`rivet add` puts a package in a game with one command: a Luau one from Wally's registry or pesde's (`pesde:scope/name`), or a Rivet one from a folder, a git address, or a Rivet registry (`rivet:scope/name`).
`rivet.toml` names each by the name the game's code gives it, `rivet.lock` holds the exact version and a hash of its files, and `packages/` holds the files, so a build needs no network and the same lock always builds the same game.
A package named without a version takes its newest, and any later one in that line.
Two packages that need two versions of a third, such as `0.1` and `1.2`, each get their own.

```text
$ rivet add examples/hedge daemon6109/astar-pathfinding as astar
fetching daemon6109/astar-pathfinding@1.1.8
added astar = "daemon6109/astar-pathfinding@1.1.8" to rivet.toml
daemon6109/astar-pathfinding@1.1.8: `use astar`, then astar.AStar(), astar.Grid(), astar.Node(), astar.containsNode(), astar.getHeuristic()
  types: astar.NodeProps, astar.Node, astar.GridProps, astar.Grid, astar.AStarProps, astar.AStar
  left out: astar.version: a table of its own
$ rivet add examples/hedge ../shapes
$ rivet remove examples/hedge shapes
$ rivet add tests/cases/kits pesde:dancodesrbx/math as numbers
added numbers = "pesde:dancodesrbx/math@0.1.1" to rivet.toml
```

`rivet outdated` lists each package that is behind: the version the lock holds, the newest its requirement fits, and the latest.
`--update` moves each to what fits; `--latest` raises its requirement in `rivet.toml` first.
Names pick packages.

```text
$ rivet outdated my-game
package  from                    locked  fits   latest
signal   sleitnick/signal@2.0.0  2.0.0   2.0.3  3.0.0
dice     rivet:you/dice@0.1.0    0.1.0   0.1.0  0.2.0
$ rivet outdated my-game --update
updated
sleitnick/signal 2.0.0 → 2.0.3
$ rivet outdated my-game dice --latest
updated
dice = "rivet:you/dice@0.2.0" in rivet.toml, which was "rivet:you/dice@0.1.0"
dice 0.1.0 → 0.2.0
```

A Luau package is used whole: `use astar`, then `astar.name`, in each file that uses it.
Its functions, fields, methods and types come from its own Luau type annotations, so a wrong call is a compile error; a value with no annotation is `any`, and what Rivet can't read yet, such as a function that gives back several values, is left out, and `rivet add` lists it with why.
A function whose one value is a table of fields takes them named, and a type of fields alone is made the same way.
A method is called with `.`; a field can be set.

```rivet
use astar

let grid = astar.Grid(width: 8, height: 8, blockProbability: 0)

if let wall = grid.getNode(2, 2) {
    wall.walkable = false
}

let path: [astar.Node] = astar.AStar(grid: grid).findPath(1, 1, 8, 8) ?? []
print(path.len())
```

A generic function or type of a Luau package is a Rivet generic one: `function Signal.new<T...>(): Signal<T...>` is `fn new[T]() -> signal.Signal[T]`.
A type pack `T...` is one type.
Each call learns its types from its values, or from where it is put; a type takes its types where it is named.

```text
$ rivet add tests/cases/kits sleitnick/signal
sleitnick/signal@2.0.3: `use signal`, then signal.Is(), signal.Wrap(), signal.new()
  types: signal.Signal[T], signal.Connection
```

```rivet
use signal

var heard: [int] = []
let hits: signal.Signal[int] = signal.new()
let c = hits.Connect(|n| heard.push(n))
hits.Fire(2)
c.Disconnect()
```

A package's other files go in as Rojo makes them: `.json` and `.toml` as a module giving the table, `.txt` as a StringValue, `.rbxm` and `.rbxmx` as the model's one instance.
A `.csv` localization table is left out, and named.

A Luau module of the game's `place/` folder is used by its path from `@game/` and a name: Rivet reads its Luau, following each `require` it makes (by a string, by `script.Parent.Types`, or by `game:GetService("ReplicatedStorage").Pets`), and calls are checked against the module's own types.
Its functions take and give what their annotations say, and a module that gives back one function is called by its name.
Each `export type` is the module's, named after it: `types.Pet`.
A table type is a value with fields, read and set by name, and methods, its function fields that take it first, as `(Pet, food: Food) -> boolean` says; a table of fields alone is made with its fields named, `types.Food(Name: "bone", Bites: 2)`, and so is the one table a function or a method takes, `rex.Feed(Name: "bone", Bites: 2)`.
Any other alias is the type it stands for: strings for a union of strings, the class they share for a union of classes (`BasePart | Model` is a `PVInstance`), the class for `Instance & { ... }`, and `any` for what Rivet can't say.
A value whose type the Luau doesn't say, one worked out as the module runs, is an error where the game names it, which says why; `M.x = value :: T` gives it one.
Two files with the same text, such as a types file kept in two places, are one module, so their types are one.
A test that calls one runs only on Roblox, with `rivet test --roblox`.

```luau
-- place/ReplicatedStorage/Pets/Types.luau
export type Mood = "Happy" | "Hungry" | "Asleep"

export type Food = {
	Name: string,
	Bites: number,
	Treat: boolean?,
}

export type Pet = {
	Name: string,
	Bites: number,
	GetMood: (Pet) -> Mood,
	Feed: (Pet, food: Food) -> boolean,
}

return nil
```

```rivet
-- kennel.rivet
use "@game/ReplicatedStorage/Pets" as pets
use "@game/ReplicatedStorage/Pets/Types" as types
use "@game/ReplicatedStorage/Tame" as tame

fn describe(pet: types.Pet) -> string {
    let mood: types.Mood = pet.GetMood()
    "{pet.Name} is {mood}"
}

let rex = pets.new("Rex")
rex.Feed(Name: "bone", Bites: 2)
print(describe(rex))
print(tame(rex))
```

A Luau module the place holds and the game's folder doesn't, such as one built in Studio, is used by its path with what the game uses of it written out after: each function with its types, and each value.
Calls are checked against them.
When the game starts, it stops if the module is missing or has no function of one of those names, naming the module.
It takes and gives Luau's own values, so no struct, enum, set or Result of Rivet's.

```rivet
use "@game/ServerScriptService/Modules/ShopManager" as shop {
    fn init()
    fn applyUpgrades(player: Player, character: Model)
    let VERSION: string
}

shop.init()
print(shop.VERSION)
```

A module the game only starts, and calls nothing of, is named by its path alone: the server requires each as the game starts, in the order written, before the game's own lines run.
A Luau game's server script that is a list of `require`s is this list.
A test runs without them.

```rivet
use "@game/ServerScriptService/RoundHandler"
use "@game/ServerScriptService/Chat/FilterDead"
```

A game's own Luau goes in its `place/` folder, beside what it keeps that was built in Studio, laid out as the place is, with Rojo's names: `place/ServerScriptService/Modules/ShopManager.luau` is a ModuleScript there, `.server.luau` a Script and `.client.luau` a LocalScript, and a folder of the place's own, such as `StarterPlayerScripts`, has its class.
`rivet place` puts each one in where it sits, after what the game keeps from Studio, in place of any script of the same name, whose children it takes, so the game uses it by its `@game/` path.
`rivet convert` writes the Luau it can't turn into Rivet there.
A ModuleScript with children is `Name/init.luau` beside them.
A service's own settings, such as `Workspace.Gravity`, are kept as `place/Workspace.rbxmx`, the service with its properties and no children.

```text
my-game/
    main.rivet
    place/ServerScriptService/Modules/ShopManager.luau
```

`rivet convert <luau game> <folder>` turns a Luau game, laid out for Rojo or saved as a place file (`.rbxl` or `.rbxlx`), into a Rivet game: a file of Rivet for each script and module, and a `place/` file for each one Rivet can't write yet, with why.
From a place file, the rest of the place is kept in `place/` beside its Luau, each child of a service a file, so the game builds into the place it came from; a script that holds parts of the world becomes a folder of them, and a module that Luau it keeps requires stays Luau too.
The Rivet checks and builds.
Its warnings are listed `by hand`: each names a form of Rivet's to rewrite a part in.
A RemoteFunction the game sets up by hand becomes a `server remote fn`, and a module's field first set inside a function a `var`, with a note where its start differs from Luau's `nil`.
Luau's `x :: C` says `x` is a `C`, so Rivet checks it once, `x as? C ?? return`, and it is one after: `?? continue` in a loop, and a stop that names the line, `(x as? C)!`, where nothing can leave.
A list of connections, `table.insert(conns, event:Connect(f))`, is a `Lifetime`: each handler is `on event until conns`, and a loop that disconnects them `conns.end()`.
A test of what is never `nil`, or of a class a name already is, is dropped.
An Instance built by hand, made with no parent, its children put in it, then it put in its parent, is one tree: `Frame(..., Parent: gui) { UICorner(CornerRadius: UDim(0, 8)) }`, each child's properties given as it is made, and a name the code reads after made in the block.

```text
$ rivet convert simple-game simple-game-rivet
wrote coin_manager.rivet, 95 lines
wrote game_logic.rivet, 76 lines
wrote shop_manager.rivet, 51 lines
wrote client_coin_animator.rivet, 65 lines
left ServerScriptService/Modules/CoinManager.spec: a test or story, left out
note src/StarterPlayer/StarterPlayerScripts/Modules/MusicPlayer.lua:13: `currentTrackIndex` is first set inside a function: Rivet's `var current_track_index` starts at `0`, where Luau's field starts as `nil`
by hand game_logic.rivet:74: a leaderboard made by hand: write `@leaderboard` before each saved or player struct field it shows; its column follows the field
```

A Rivet package is a folder with `lib.rivet`, used as files of the game are: `use shapes.{area}` reads its `lib.rivet`, `use shapes.geo.{times}` its `geo.rivet`.
Inside it, `use` names its own files, `lib` among them, and the framework's, `use rivet.metre.{METRE}`.

```rivet
-- packages/shapes/lib.rivet
use geo.{times}

pub fn area(w: int, h: int) -> int {
    times(w, h)
}
```

```rivet
-- packages/shapes/geo.rivet
pub fn times(a: int, b: int) -> int {
    a * b
}
```

```rivet
use shapes.{area}
use shapes.geo.{times}
print(area(3, 4) + times(1, 2))
```

A Rivet package may name packages of its own in its own `rivet.toml`.
They install beside the game's; one the game names the same way, at the same version, is shared, and any other is the package's alone.
Its names stay its own: the game uses one only after naming it too.

```toml
# tests/packages/tally/rivet.toml
[packages]
numbers = "pesde:dancodesrbx/math@0.1.1"
events = "sleitnick/signal@2.0.3"
```

```rivet
-- tests/packages/tally/lib.rivet
use numbers
use events

pub fn share(total: number, parts: int) -> number {
    numbers.roundDown(total / parts, 0.5)
}

pub fn counter() -> events.Signal[int] {
    events.new()
}
```

`rivet publish <package>` puts a Rivet package in the Rivet registry its `rivet.toml` names: a git repository, or a folder, of plain files.
A version, once published, never changes, and a published package names its own packages by registry.
A game names the same registry and adds from it.

```toml
# dice/rivet.toml
[package]
name = "you/dice"
version = "0.2.0"

[registry]
rivet = "https://github.com/you/rivet-packages.git"
```

```text
$ rivet publish dice
fetching the registry https://github.com/you/rivet-packages.git
published you/dice 0.2.0 to https://github.com/you/rivet-packages.git
a game with `[registry] rivet = "https://github.com/you/rivet-packages.git"` adds it: rivet add rivet:you/dice
$ rivet add my-game rivet:you/dice
fetching the registry https://github.com/you/rivet-packages.git
fetching rivet:you/dice@0.2.0
added dice = "rivet:you/dice@0.2.0" to rivet.toml
a Rivet package: `use dice.{name}` reads packages/dice/lib.rivet
```

### Rivet's framework

What every game wrote again comes with Rivet, written in Rivet.
`use rivet.note.{tell}` reads it as `use` reads a file of the game, and only the files a game uses are in its Luau.
`every` (Game forms) is the prelude's, `rivet.prelude`, which every game reads without `use`, a part's `entered` and `players()` (Areas and hits) are `rivet.parts`', `Players.entered` and `Players.playing()` (Players) are `rivet.players`', and `Players.spawned` and `player.life()` are `rivet.lives`', which a game that names them reads without `use`.

| `use` | What it gives |
|---|---|
| `rivet.note.{tell, note}` | `tell(player, text)`, a client remote that shows a player a line, a `Rich`, for 4 seconds of having the game before them, `tell.all(text)` for everyone; `note`, a client's line, `""` when there is none |
| `rivet.round.{count_down, wait_for_players}` | `count_down(seconds, shown)` gives `shown` what is left at each whole second from its start, 0 last, so it ends on time; `wait_for_players(count)` waits until that many players can play (`Players.playing()`) |
| `rivet.random.{pick}` | `pick(items, chance, roll)`, one of `items`, each as likely as `chance(item)` says, from a `roll` between 0 and 1 (`math.random()`, or a number in a test); `nil` only for an empty list. A shuffle is Roblox's own, `Random.new().Shuffle(list)`, in place |
| `rivet.each.{each}` | `each(guards, \|guard\| guard.think())` runs it for each of a list. An error in one ends that one's turn, and the next has theirs, where a `for` would leave everybody after it standing still. `return` ends one's turn, as `continue` does in a `for` |
| `rivet.hits.{ray, player_of, players_near, Hit}` | `ray(from, to, except: [body])`, the first part a ray meets, as a `Hit` (`part`, `at`, `normal`, `player`), or `nil`; `player_of(part)`, the player whose character holds it; `players_near(at, reach, except: [player])`, the living players who can play whose root is within `reach`, nearest first (see "Areas and hits") |
| `rivet.holds.{always, grows}` | What has to hold while a game is tried. `always("the tank is never below empty", \|\| if fuel < 0 { "{fuel} litres" } else { nil })` asks once a frame, in tests, in random play and in Studio, and what is wrong stops the code there; a live game asks nothing. `grows("gas", [0, 0.5, 1], drive, by: 1)`, in a test, stops where an amount doesn't do so much more than the one before it. [The guide](docs/guides/testing.md#what-always-holds) |
| `rivet.causes.{Causes, Cause, Change, Sum, Answers}` | A number made of named causes. `Causes(all: \|\| [Cause(name: "Glass ring", changes: [Change(of: .Harm, share: 0.3)])])` holds all there are; `total(holds, .Harm, 20)` is the number with those that hold now, a list of their places, and `sum(holds, .Harm, 20).shown()` its text and a line for each cause, which add up to it. `add` comes first, then `share`, `times`, `least` and `most`, so the same causes give the same number to the last digit in any order. `Sum.of("the blow", 30).times("your shield", 0.5)` is one of a moment. `Answers(make:)` remembers what is worked out from such a list. [The guide](docs/guides/causes.md) |
| `rivet.sound.{Recording, Gunshot, Says, play, play_shot, keep, stop, SteadySound, hear_from, shut_in, load_sounds, heard, HeardSound, sound_out}` | What a player hears, in `client` code. A `Recording` says which stretches of a `Sound` file play, how loud, how many metres it `carries` and how much it `says`; `play(recording, at)` plays one from a place, `follow: \|\| body.Position` with a body, and without either in the player's own head; `play_shot(gunshot, at, way, flies: 80, by: id)` plays somebody's shot, the crack of the bullet first; `keep(recording, place)` gives a `SteadySound` that goes on, with `set(loud, speed)` and `end()`; `stop(recording, id)` breaks off what plays of it for somebody; `hear_from(place)` puts the ears at a head instead of the camera; `shut_in(2)` puts two walls round it, as in a tank, for all but what is `aboard: true`. Each comes as late as sound does, to both ears as on a head, duller through walls; at most 24 from a place play at once, those that say most. `heard` is the last hundred, for a test ([the guide](docs/guides/sounds.md)) |
| `rivet.motor.{Motor, Held, run_motor, MotorSound}` | A motor's voice, for a car, a tank or a boat, in `client` code: recordings each `Held` at its own turns a minute, on the gas (`pulls`) and off it (`coasts`), that fade into each other. `run_motor(motor, place)` gives a `MotorSound`, with `set(turns, load, loud: 0.8, misses: 0, knocks: 0)` in each frame and `end()` ([the guide](docs/guides/sounds.md#a-motor)) |
| `rivet.spring.{Glide, Follower, Curve, Ease, eased, Spring, settled}` | Motion as a value. `Glide(answer: 6, damping: 0.4)` is a number on its way: `go(to)` gives it a goal from where it is, `push(speed)` a knock, `now()` says where it is, so a `synced var` of one plays all of the way on each screen from one message. `Follower(answer: 12)` goes after a goal that moves in every frame, `frame(goal, dt)`. `Curve(keys: [(0, 0), (0.1, 1)])` goes through its keys, `at(seconds)`; `eased(t)` goes from 0 to 1, `.Smooth`, `.In`, `.Out`. `settled(spring, answer, damping, to, dt)` moves a `Spring` of a `Vector3` on by hand. `answer` is in radians a second, and `damping` is 1 for no swing past the goal |
| `rivet.seen.{seen, seen_for}` | In `client`, `await seen_for(4)` waits until the player has had the game before them for 4 seconds, and `seen()` is how long so far: what Roblox still loads and a frame that froze don't count. `tell` and `teach` go by it |
| `rivet.loading.{load, breathe, show_ahead, loading, loaded, loading_says}` | In `client`, the screen is dark until the shapes and pictures of every `asset struct` are there and each `load() { ... }` is done, and the keys wait as long. `await breathe()` in a loop that builds goes on while the frame has time left. `show_ahead([flash, smoke])` draws what is first seen later. `loading` is true while it is dark, `await loaded()` waits for the first picture, and `loading_says("The islands are being painted")` sets the words. After 20 seconds it opens whatever is missing |
| `rivet.window.{Window, window, fit, room, finger}` | Screens that fit. `fit()` in a ScreenGui draws all of it half as large again on a TV; `room()` is the screen's width and height in its own pixels, so `if room().X < 600` lays out a phone held upright; `finger()` is the least height of a button, 44 by touch. `client let bag = Window(keys: Keys)` opens over the game with `bag.show()`, `hide()` and `toggle()`: the mouse is free and the game's `Keys` are off while it is open, a gamepad is always on something in it, and B or Backspace closes it. `window("Bag", bag) { ... }` is its ScreenGui |
| `rivet.keycap.{keycap}` | In `client`, `keycap(Keys.climb)` is a `Frame` with the action's key drawn as the key it is: a cap that says `Space`, a mouse with its right button lit, a gamepad's own picture, or `Q` and `E` side by side. `high: 24` draws it smaller than 32. By touch it is empty: the button is on the screen |
| `rivet.goals.{Ask, goals, teach}` | What a game asks in the first minutes, one goal for each case of its own `enum`. `let lessons = goals(Lesson.cases, \|lesson\| "{lesson}")` keeps who has done what, saved with the player; `lessons.finish(player, .Chest)` ends one on the server, and `lessons.knows(player, .Chest)` asks. In `client`, `teach(Lesson.cases, ask)` takes a function from each to its `Ask(text: Taught.Shield, key: Keys.guard, needed: strikes_near)`: the key and the words show when it is first needed and go when it was used, or when `done:` is true. `after:` puts one behind another, `wait:` is how long it is needed before it is said, 3 seconds, and with `stays: true` it stays until it is done. How many come to each and how many do it is counted in Roblox's analytics |
| `rivet.camera.{View, Views, Above, ground_at, level, heading, in_the_way}` | One camera that several rules can ask. A rule is a function that gives the `View` it wants now or `nil`: `View(from: head, way: gaze.frame(), aside: 2.5, back: 11)`, or an eye without `aside` and `back`. `Views(rules: [("dead", dead), ("foot", foot)])` ranks them, and with `views.draw(dt)` once a frame the first that wants the picture has it. From one to the next it glides, in about `comes` seconds; the hand's turn is seen in the same frame; and it is never in a wall. Parts with the tag `clears: "Pillar"` turn see-through while they stand before the player, or before a place in `views.sees`. `rides` is what turns the player without their hand, a car, and `lags` lets the picture come after it. `views.at` is the eye to aim along, and `views.explain()` shows in Studio which rule has the picture. `Above` is the view from above, `ground_at(point)` the ground under a point of the screen |
| `rivet.effect.{Effect, Burst, Flare, Scar, Matters, show, sparks, smoke, fire, flinch, shaken, Moments, budget}` | What a hit is, said once: `Effect(matters: .Much, bursts: [sparks(40)], flare: Flare(), scar: Scar(picture: id), sound: play_it, shake: 0.8)`. `show(PARRIED, at, way, who: id, shake: 1.6)` lets all of it happen in one frame, and gives a `Happening`, which `take_back()` ends at once. `flinch(id)` is 1 in the frame of a hit on `id` and fades; `camera.CFrame = eye * shaken()` shakes the picture alone, and not for a player who asked Roblox for less motion. `budget` is the most particles, lights and marks at once: `.Little` goes first and a `.Warning` never. With `no_smaller: 100` an effect looks no smaller from farther than 100 studs. `Moments[E]` keeps what was shown for each of `rivet.act`'s events, for `screen.undone` to take back |
| `rivet.text.{grouped, short, count, ordinal, listed, plural, language_of, language_here}` | `grouped(n)` is `"12,345"`, and `grouped(n, places: 2)` `"1,234.50"`; `short(n)` is three digits and a suffix, `"999"`, `"1.23K"`, `"45.6M"`, `"789B"`, then `T`, `Qd`, `Qn`, `Sx`, `Sp`, `Oc`, `No`, `Dc`, rounded down so it never shows more than there is, and `short(n, places: 1)` `"1.2K"`; `count(n, "egg")` is `"1 egg"`, `"0 eggs"` or `"1,200 eggs"`, and `count(n, "goose", "geese")` names a plural that isn't `s` added; `ordinal(n)` is `"1st"`, `"12th"`, `"22nd"`; `listed(names)` is `"Ana"`, `"Ana and Bo"` or `"Ana, Bo and Cy"`; each takes `language: .Spanish` and writes as it does, `"1.234,50"`, `"2.º"`, `"Ana, Bo y Cy"`; `plural(n, .Polish)` is the form `n` takes, `.Few` for 3; `language_of(player)` is the language their Roblox is set to, `.English` for one Rivet has no rules for, and `language_here()` a client's own player's |
| `rivet.typed.{filtered}` | `await filtered(player, text)` is what a player typed as others may see it, by Roblox's filter, or `nil` when it can't be asked |
| `rivet.language.{Language, Plural, language_of_locale, plural_of}` | `Language`, Roblox's 46 languages, `.English` to `.Vietnamese`; `Plural`, CLDR's forms, `.Zero`, `.One`, `.Two`, `.Few`, `.Many`, `.Other`; `language_of_locale("es-mx")` is `.Spanish`, or `nil`; the rules are CLDR 48's, written by `tools/cldr.py` |
| `rivet.time.{clock, clock_to, clock_since}` | `clock(seconds)` is `"2:05"`, or `"1:02:05"` past an hour, and `clock(seconds, places: 1)` is `"2:05.3"`; `clock_to(ends)` counts down to a `Moment`, rounding up, so it shows `"0:00"` only once `ends` is here; `clock_since(start)` counts up from one |

```rivet
-- start.rivet
use rivet.note.{tell, note}
use rivet.round.{count_down, wait_for_players}

synced var countdown = 0

fn start_round() {
    await wait_for_players(2)
    await count_down(10, |left| { countdown = left })
    tell.all("Go!")
}

client {
    TextLabel(Text: note, Visible: note != "")
}
```

### Functions that run again

A library that guesses ahead runs a game's function, goes back when the guess was wrong, and runs it again.
`@again` before the field that holds the function says so, and `@once` before a bool says that the function never runs again where that bool is true.
`rivet.act` marks its `step` and `at.server` so.
A game that uses the library writes nothing.

```rivet
struct Lap {
    @once
    server: bool

    tick: int
}

struct Racing[T] {
    @again
    step: fn(T, Lap)
}
```

A function given to such a field, and each function it calls by name, changes only what it is given.
It is an error to change anything else there, to read a clock, `math.random()` or an Instance, to make, change or send something, and to start `after`, `on` or `spawn`.
Under an `if` on the `@once` bool, all of that is fine.
It may read a `let`, a `Random` made from a seed it is given, what a ray meets, a player's `UserId` and `Name`, `Players.LocalPlayer` and `workspace.Gravity`.

The bool is true on the server alone, so what stands under `if lap.server` is in no client's code, and may name what only the server has: its lists, a `server fn`, a remote to every client.
So is what comes after `if not lap.server { return }`, and what stands behind `lap.server and`.
A client makes the bool `false`, and it is an error to give it anything else there.
Naming the server's things outside such an `if` is an error at the line that needs one.

```rivet
struct Car {
    at: number = 0
    speed: number = 0
}

let marks: [number] = []

fn drive(car: Car, lap: Lap) {
    car.at += car.speed / 60

    if lap.server {
        marks.push(car.at)
    }
}
```

A `for` over a map or a set comes in no set order, so there it may do what is the same in any order: change each item by itself, add up, keep the most or the least, fill a list that is sorted after.
It is an error when the order matters: the last one stays, the first one is taken, or what one item left is read for the next.

The rule doesn't look into a function value that comes from outside, a trait's method or a Luau package.

A library that sends its own messages holds a `Sending[T]` for each type it sends.
Rivet writes its functions by the type's fields and what `@sent` says of them.
`write` puts a value into a buffer as what differs in it from another that both sides hold, or whole where they hold none; `read` turns the bytes back into the value; `agrees` says whether a value worked out here may be the one that was told.
In a struct whose field is a `Sending`, the field is left out where the struct is made: Rivet fills it in.
`rivet.act` sends all it sends with it, so a game never writes one.

```rivet
use rivet.sending.{Sending}

struct Kite {
    @sent(nearest: 1 / 64)
    at: Vector3 = Vector3(0, 0, 0)

    colour: string = "red"
}

let kites: Sending[Kite] = Sending()

-- `held` is the kite as the other side has it.
fn packed(kite: Kite, held: Kite?) -> buffer {
    kites.taken(kites.write(0, kite, held))
}

fn unpacked(data: buffer, held: Kite?) -> Kite {
    let (kite, _) = kites.read(data, 0, held)
    kite
}
```

### Studio plugins

A folder whose `rivet.toml` has `[plugin]` is a Studio plugin, not a game.
It may use what Roblox lets only a plugin use, such as `plugin`, `Selection.Get()` and `ChangeHistoryService`; a game that does is told so.
A plugin runs in Studio's editor, so `client`, remotes, `saved`, `player`, `synced` and `input` are errors in one.
`rivet place` builds `build/plugin.rbxm`, and `rivet dev` puts each build in Studio's plugins folder, named for the folder.
Its tests run off Roblox as a game's do.

```toml
# rivet.toml
[plugin]
```

```rivet
-- tidy/main.rivet
fn snapped(at: Vector3, grid: number) -> Vector3 {
    Vector3(math.round(at.X / grid) * grid, at.Y, math.round(at.Z / grid) * grid)
}

let toolbar = plugin.CreateToolbar("Tidy")!
let snap = toolbar.CreateButton("TidySnap", "Move each selected part onto the grid", "", "Snap")!

on snap.Click {
    let id = ChangeHistoryService.TryBeginRecording("Snap", "Snap") as? string

    for picked in Selection.Get() {
        if let part = picked as? BasePart {
            part.Position = snapped(part.Position, plugin.GridSize)
        }
    }

    if let recording = id {
        ChangeHistoryService.FinishRecording(recording, .Commit, nil)
    }
}
```

### Errors

`Result[T, E]` holds a value, `Ok(v)`, or an error, `Err(e)`.
`try` gives back the error at once, and gives the value otherwise.
Before a Roblox call, `try` catches the call's error as a `string`.
`??` gives a value for an error, as for a `nil`.
`match` takes `Ok` and `Err` apart.
A call that gives back a Result nobody looks at is a compile error; `let _ =` drops it on purpose.

```rivet
enum BuyError {
    Locked
    TooPoor
}

fn buy(coins: int, price: int) -> Result[int, BuyError] {
    if price > coins {
        return Err(.TooPoor)
    }

    Ok(coins - price)
}

fn buy_two(coins: int) -> Result[int, BuyError] {
    let left = try buy(coins, 10)
    buy(left, 10)
}

match buy_two(25) {
    Ok(left) => print("left: {left}")
    Err(TooPoor) => print("too poor")
    Err(Locked) => print("locked")
}

let after = buy(5, 10) ?? 0
let _ = buy(5, 10)

fn name_of(id: User) -> Result[string, string] {
    Ok(try await Players.GetNameFromUserIdAsync(id))
}
```

`catch` before a Roblox call gives its error where the call is made, as a `Result[T, string]`, where `try` would pass it up.
Both take in the Roblox calls that give it its object and its values: `catch await DataStoreService.GetDataStore("coins")!.GetAsync(key)` catches a stop in `GetDataStore` too.
A call that gives several values gives them as a tuple.
`warn` prints a warning.

```rivet
fn save_coins(store: DataStore, key: string, coins: int) {
    match catch await store.SetAsync(key, coins) {
        Ok(_) => print("saved")
        Err(message) => warn("not saved: {message}")
    }
}

fn shown_name(id: User) -> string {
    catch await Players.GetNameFromUserIdAsync(id) ?? "someone"
}
```

### Tests

`test("what it checks") { ... }` at the top level of a file is a test: the game never runs it, and `rivet test` runs each one off Roblox, on Luau's own runtime, in a fresh copy of the program.
`expect(ok)` fails the test there when `ok` is false; for a comparison, the failure shows both sides, and for `expect(a and b)` it names the one that isn't so.
A test starts once the game's top lines have run, as on a server: `for i in 1..4 { bots.push(Bot()) }` at the top of a file gives each test four bots, and `every(1) { clock += 1 }` counts while a test waits.
Those that change nothing the test reads are left out.
A test that reaches anything only Roblox has, such as `workspace`, a new Instance, a property, a remote, an `on` handler or a player's saved struct, itself or through one of those lines, runs on a Roblox server instead (below).

```rivet
fn pick_side(red: int, blue: int) -> Tool {
    if blue < red { .Bow } else { .Sword }
}

test("a newcomer joins the smaller side") {
    expect(pick_side(3, 2) == .Bow)
    expect(pick_side(2, 2) == .Sword)
}
```

`test fn` is a helper that only tests call.
It may do what a test may: `expect`, `join`, `press`, `crash` and the rest.
A failure names the `expect`'s own line and the test's.
The game is built without it, so calling one from the game is an error.

`test("...", empty: true)`, and a `bench` too, begins with an empty game: every `let`, `var`, function and type is there, and none of the game's other top lines has run, so nothing is made, no timer goes on and no `on` hears.
Only the server's side begins so, and nobody can `join` it.

```rivet
entity struct Walker {
    at: number
    goal: number
}

for i in 1..600 {
    Walker.add(at: i, goal: 0)
}

fn step_walkers() {
    for walker in Walker {
        walker.at += math.sign(walker.goal - walker.at)
    }
}

test fn all_there(steps: int) {
    for _ in 1..steps {
        step_walkers()
    }

    for walker in Walker {
        expect(walker.at == walker.goal)
    }
}

test("two walk to their places", empty: true) {
    Walker.add(at: 0, goal: 9)
    Walker.add(at: 5, goal: -3)
    all_there(9)
    expect(Walker.len() == 2)
}
```

A test can wait.
It runs on a clock of its own: `await task.wait(30)` moves the clock 30 seconds on at once, running each `spawn` block, `after` timer, `every` turn and `task` thread due before then, in order, so a minute of a round takes no time.
`os.clock()` and `os.time()` read that clock.
A stop in any of those threads fails the test, naming the thread.
The test ends when its own lines do.

```rivet
var round_left = 0

fn start_round(seconds: int) {
    round_left = seconds

    spawn {
        while round_left > 0 {
            await task.wait(1)
            round_left -= 1
        }
    }
}

test("a round counts down to 0") {
    start_round(60)
    await task.wait(30.5)
    expect(round_left == 30)
    await task.wait(30)
    expect(round_left == 0)
}
```

A test that reaches Roblox runs on a Roblox server, in the world as the place holds it, and the whole program runs there first, as the game does.
`rivet test` runs it off Roblox, on Rivet's stand-in server, in a moment: its clock jumps as a test's does, its events are deferred as Roblox's, and its random numbers start the same each run.
The stand-in gives Roblox's answer or none: a test that reaches what it can't give as Roblox would, such as a property read before the game sets it, is listed as `skip`, with the line.
A test's world holds what the game keeps of its place in `place/`, where a built place holds it.
`rivet test --roblox` runs these tests on real servers of the test place too, through Open Cloud, and fails one where the two disagree.
A test that needs physics runs with `--roblox` alone, and is `skip` without it: a touch, where a loose part is, a Humanoid's deaths and states, an Explosion's `Hit`, an animation track's `Ended`, `DidLoop` and `KeyframeReached`, and RunService's `Stepped`, `PreSimulation` and `PostSimulation`.
A test that ends without running one of the `expect`s it holds passes, and its line says `but it checked nothing`.
Only in a test, `await join("Ana")` plays a test player, who has a character standing `at:` a spot when given one; their saved structs load, and `on Players.PlayerAdded`, `.added` and `on Players.entered` handlers run.
`join("Bo", loading: 8)` is a player still loading for 8 seconds, or watching a pre-roll ad: `PlayerAdded` runs at once, and `entered` once the 8 seconds are up.
`join("Ana", locale: "es-es")` is a player whose Roblox is in Spanish; one not given a locale has `"en-us"`.
A server remote is called with the player first, and goes through the checks and `@limit` a client's call does.
`show_text.last(ana)` is the last value a client remote that sends one value sent that player, or `nil`.
`await leave(ana)` waits until their saves are written; the same name joins again as the same player, so the save loads back.
A test's saves are removed after it.
A stop anywhere on the server fails the test, and so does a developer product in it.
`crash()` stops the server's saves at once, as if Roblox lost the server, and `crash(after_writes: 2)` just after its next two writes to a data store: nothing more is written, its locks stay held, and its players' saves are gone from it, so a player who joins again waits for the lock and loads what the stores hold.
`outage(seconds: 90)` makes the data stores fail every request of a saved struct for that long.
`press(ana, .ButtonR2)` is Ana pressing and letting go of a key or button, and `press(ana, "Swing")` her touch button by its text;
a press of an `Aim` says where, `press(ana, .F, at: Vector3(0, 0, 20))` at a point and `at: crate` at a part, from its position;
`press(ana, "Buy")` is a click on the button her screen shows with those words, or the nearest `ProximityPrompt` with that `ActionText`, held as long as it asks;
`hold` presses without letting go, `release` lets go, and `tilt(ana, .Thumbstick1, Vector2(0, 1))` or `tilt(ana, .ButtonR2, 0.5)` moves a stick or trigger.
`pose(ana, .RightHand, CFrame(1, 4, -2))` moves her right hand there, as her headset would.
Each reaches every action of an `input struct` bound to it, as Roblox would set it, and sends what that player's client would, through the checks a client's send does.
A `client input struct`'s actions too: the player's own client runs in the test, and what it sends the server for the key has arrived by the test's next line.
`press` goes down and up at once, so what a client reads each frame with `GetState()` takes a `hold`.
A test that presses what the client alone reads runs on the stand-in server, with `--roblox` too, since a test server has no client.
What the server hears is the game's, its tests aside: a key bound to no action the game reads is a compile error, and so is a test that reads `Net.of(ana).swing` or hears `Net.swing.Released` where the game itself doesn't, since no client would send it.

```rivet
test("a wave reaches every player, and coins stay after leaving") {
    let ana = await join("Ana")
    let bo = await join("Bo", at: Vector3(10, 0, 0))
    wave(ana)
    expect(show_text.last(bo) == "Ana waves")
    pay(ana, 5)
    press(ana, .ButtonR2)
    await leave(ana)
    let back = await join("Ana")
    expect(Garden.of(back)!.coins == 45)
}
```

What a player's own side holds, a test asks for with a `client remote fn` that gives it back.
The call goes there as any does, and `await` waits for the answer:

```rivet
client var shown = 0

client {
    on RunService.PreRender {
        shown += 1
    }
}

client remote fn frames_shown() -> int {
    shown
}

test("Ana's screen goes on") {
    let ana = await join("Ana")
    let before = await frames_shown(ana)
    await task.wait(1)
    expect(await frames_shown(ana) > before + 50)
}
```

```text
$ rivet test examples/beacons
ok    a newcomer joins the smaller side
FAIL  an orb hits hardest up close
      rules.rivet:101: expect(orb_damage(1, 0) == 14)
        left:  13
        right: 14
2 tests: 1 passed, 1 failed
```

```text
$ rivet test examples/orchard
ok    a pie takes three apples, two pears and a plum
...
ok    a full basket takes no more
ok    a trade moves the fruit and the coins once, however often it is accepted
...
12 tests: 12 passed, 0 failed

$ rivet test examples/orchard --roblox
ok    a pie takes three apples, two pears and a plum
...
ok    a full basket takes no more, on Roblox
ok    a trade moves the fruit and the coins once, however often it is accepted, on Roblox
...
12 tests: 12 passed, 0 failed

$ rivet test examples/pads
skip  a pad counts each touch
      runs on Roblox, with --roblox: the stand-in server runs no physics, so it can't fire `Part.Touched`, at pads.rivet:3
1 test: 0 passed, 0 failed, 1 on Roblox not run
```

Each player who joins has the client's program run for them, in a world of their own that holds what the server shows them.
A stop there fails the test.
`--ping 150 --loss 2` puts every player 150 ms from the server, there and back, with 2% of what is sent lost; the run is the same every time:

```text
$ rivet test examples/shop --ping 150 --loss 2
FAIL  every crate bought opens
      stopped with an error: on Ana's side: main.rivet:10: `workspace.FindFirstChild(name)` is nil
1 test: 0 passed, 1 failed
```

`--coverage` adds the game's lines no test ran, and then those of the players' sides:

```text
$ rivet test examples/beacons --coverage
...
coverage: 322 of 726 lines ran
  rules.rivet:31-35      match self {
  rules.rivet:42-44      Scatter => 60
```

`--random` lets the game play itself: players join, act and leave at random, send every remote with good and bad values and press every key, for a minute or as long as it says (`10m`, `8h`).
It prints each fault with the shortest test that shows it, and `--play 12` plays number 12 again ([the guide](docs/guides/testing.md)):

```text
rivet test --random 10m examples/bazaar
```

### Benches

`bench("what it times") { ... }` at the top level of a file is a bench: the game never runs it, `rivet bench` times it off Roblox, and `rivet test` runs it once, as a test, so it never stops working unseen.
The lines before its `measure` block run once, to set up; the `measure` block runs as often as the timing takes; the lines after it run once.
A bench with no `measure` block times all of it.
It sees what a test sees, and `expect` works in it; use what the timed lines give, so the timing is of work the game does.

```rivet
struct Mote {
    at: Vector3
    speed: Vector3
}

let motes: [Mote] = []

fn drift(dt: number) {
    for m in motes {
        m.at += m.speed * dt
    }
}

fn highest() -> number {
    var top = 0.0

    for m in motes {
        top = math.max(top, m.at.Y)
    }

    top
}

bench("a step of 1,000 motes") {
    for i in 1..1000 {
        motes.push(Mote(at: Vector3(i, 0, 0), speed: Vector3(0, 1, 0)))
    }

    measure {
        drift(1 / 60)
    }

    expect(highest() > 0)
}

bench("ten motes made") {
    motes.clear()

    for i in 1..10 {
        motes.push(Mote(at: Vector3(i, 0, 0), speed: Vector3(0, 1, 0)))
    }

    expect(motes.len() == 10)
}
```

`rivet bench` runs each in a Luau of its own, twice: on Luau's interpreter, and with native code, as a Roblox server runs a function Rivet marks `@native`.
Each way takes a second, or `--seconds`: the timed lines run in batches long enough for the clock, and the time a run is the middle batch's, `±` half the spread of the middle half.
A bench that reaches Roblox runs once in `rivet test`, on the stand-in server, and is not timed.
Vector3 and its math are Luau's own and are timed; a CFrame is Roblox's.
The game may listen to what it likes: no time passes and nobody comes while a bench runs, so its `on` blocks and timers have no turn, unless the bench itself waits.

```text
$ rivet bench examples/hedge
carving a maze
      interpreted   49.6 µs a run   ±0.4%   20,223 runs
      native        29.6 µs a run   ±0.4%   33,919 runs
the gardener's way across a maze
      interpreted   51.5 µs a run   ±0.5%   19,391 runs
      native        38.3 µs a run   ±0.7%   26,111 runs
```

### Stories

`story("what it shows") { ... }` at the top level of a file is a story: one screen shown on its own, with values made up for it, as UI Labs' stories do.
The game never runs it.
It runs on the client, and its last line gives the screen: a ScreenGui, or a Frame or any GUI object, which `rivet story` puts in a ScreenGui named `Story`.
The lines before it set what the screen reads, a `synced var` and `.mine` included, so a screen written as a `client fn` shows in each state without playing to it.
The player who sees it, `Players.LocalPlayer`, is named You.

```rivet
struct Auction {
    number: int
    bid: int
    leader: string?
}

synced var auction = Auction(number: 0, bid: 0, leader: nil)

client fn auction_panel() -> Frame {
    Frame(Size: UDim2(0, 460, 0, 132)) {
        TextLabel(
            Text: "Lot {auction.number}",
            Size: UDim2(1, 0, 0, 34),
        )

        TextLabel(
            Text: if let leader = auction.leader { "{auction.bid} coins, {leader}" } else { "No bids yet" },
            Position: UDim2(0, 0, 0, 40),
            Size: UDim2(1, 0, 0, 50),
        )
    }
}

story("a lot with no bids") {
    auction = Auction(number: 3, bid: 0, leader: nil)
    auction_panel()
}

story("a lot Ana leads") {
    auction = Auction(number: 4, bid: 120, leader: "Ana")
    auction_panel()
}
```

`rivet story` shows each on Rivet's stand-in server, an Instance a line, with its name where it isn't its class, its text or image, its place where it isn't the corner, its size, and `hidden` when it isn't visible (of a long run of bare Frames, the first eight); `rivet story auction "a lot Ana leads"` shows one.
It lays each out as Roblox would on a phone held either way, a tablet, a computer and a TV, as it is and with Roblox's largest text and words 40% longer, and names what a player there can't read or press: words cut off, run out of their box, or lying on others or under a touch button, a button too small for a finger, or one a gamepad can't get to.
`--pictures <folder>` draws them all, with what is wrong framed in red.
`rivet test` shows each once, as a test, so a story that stops, or a screen that is wrong somewhere, fails.
Text that is only small is said by `rivet story` and fails nothing.

```text
$ rivet story auction
a lot with no bids
  ScreenGui  "Story"
    Frame  size {0, 460}, {0, 132}
      TextLabel  text "Lot 3"  size {1, 0}, {0, 34}
      TextLabel  text "No bids yet"  at {0, 0}, {0, 40}  size {1, 0}, {0, 50}
a lot Ana leads
  ScreenGui  "Story"
    Frame  size {0, 460}, {0, 132}
      TextLabel  text "Lot 4"  size {1, 0}, {0, 34}
      TextLabel  text "120 coins, Ana"  at {0, 0}, {0, 40}  size {1, 0}, {0, 50}
```

### Warnings

Code that checks but is likely a slip gives a warning:

- a name nothing reads
- a `var` nothing sets again
- a function nothing calls
- a `use` of a name the file never uses
- a line that never runs
- a `match` arm that never runs
- an `else if` that tests what a test above it did
- an `if` whose branches are the same
- `if true` and `while false`
- an empty block
- `x = x`
- a swap that loses a value
- `for i in 10..1`
- a call whose value only gives back a value and nothing keeps it
- `Color3.new(255, 0, 0)`
- a sort's function that is one `>=` or `<=`, which puts a tie both ways and so turns ties around (`>` or `<`)
- a rich text tag in a string, `"<b>{name}</b>"`, which shows as written (a `Rich`)
- a screen that reads a value worked out once because working it out changes something, which won't follow what that value read
- a line in a screen's block that sets a property from what changes, `text.TextColor3 = tint`, which sets it once (`TextLabel(TextColor3: tint)` follows)
- an Instance made each turn of a loop that follows a `var` the loop sets again before anything waits, `TextLabel(Position: UDim2.fromOffset(0, y))` then `y += 30`: each follows `y`, so all of them end at its last value (`let position = UDim2.fromOffset(0, y)` on the line before)

So do lines that run and do something else than they say:

- a `loop` that waits and never ends, straight in a file, after which no line runs and no test begins (`every(5) { ... }`)
- an `else if` whose numbers a test above takes already, `if n >= 1` then `else if n >= 5`
- an item taken out of a list by a loop that walks it and goes on, which passes over the next (`retain`, or a loop over `list.copy()`), or by the function of a `retain`, `sort`, `filter` or another that goes over it
- an amount read before a wait and set from after it, `let had = purse.coins`, a line that waits, then `purse.coins = had - price`, which loses what came in meanwhile (`purse.coins -= price`)
- a write through a struct's copy to a part both still hold (`spare.paint = spare.paint.copy()` first)
- a property set on two lines in a row, or a `Position` before the `CFrame` that moves the part
- a function's ScreenGui with a `Parent` of its own, made as a line of another Instance's block
- two players' saves changed one after the other, one up and one down (`Purse.trade`)
- `CharacterAutoLoads = false` where the server makes the world, most of which a player with no character isn't sent
- two actions of one `input struct` with the same key or button, which one press does both of (those never wanted at once go in an `input struct` each)
- a class or a property that only Studio has, with a beta feature on, such as `UIBlur()` or `camera.ProjectionType = .Orthographic`, which players don't have
- an `and` beside an `or` with no brackets round it
- a screen that calls a function value, `|| "{coins} coins"`, or is made in one, which is set once (a function of the file is followed through)

A warning never stops a build, a test or the editor; every command shows them, and the editor shows each beside its name, faded when it marks code that does nothing.
`rivet check` lists them, and fails on any, for CI.
Nothing turns one off: a name that starts with `_` is unused on purpose, and a handler may leave out the values its event gives.
A game gives no warnings.

Code written the way Luau would, where Rivet has a form for the job, warns too, and the warning names the form, as [docs/style.md](docs/style.md) does:

- `x = x + 1` and `list[i] = list[i] + 1` (`+=`)
- a count kept by hand, `m[k] = (m[k] ?? 0) + 1` (`m[k] += 1`)
- text joined with `+` (`"{a} and {b}"`)
- `math.floor(a / b)` of two ints (`a // b`)
- a lerp written out, `a + (b - a) * t` (`math.lerp(a, b, t)`, exact at both ends)
- a bool compared with `true` or `false`
- an `if` chain comparing one value with a written one three times or more (`match`)
- `x!` after a test that `x != nil` (`x` for a name, `if let`, `?.` or `??` for the rest)
- a `match` that asks for one case, `Down(_) => true` and `_ => false` (`is .Down`), or takes only what one holds (`if let Down(ends) = ...`)
- `find(...) != nil` (`any`)
- `filter(...).len()` (`count`)
- `find(|_| true)` (`first()`)
- a file's map keyed by `Player` (`player struct`)
- `Players.GetPlayers()` (`Players.playing()`)
- `Players.GetPlayerFromCharacter` given a part's `Parent`, which an accessory's handle doesn't have as its character (`on part.entered`, or `player_of(part)` from `rivet.hits`)
- `workspace.GetServerTimeNow()` (`Moment.now()`)
- `type PlayerId = int`, a second name any int passes for (`type PlayerId: int`)
- a `leaderstats` folder (`@leaderboard`)
- a `SoundId` or `AnimationId`, or an image's id written where it shows, such as an `ImageLabel`'s `Image` or a `Decal`'s `Texture` (`asset struct`)
- `UserInputService.InputBegan` or a mouse's `Button1Down` (`input struct`)
- a mouse's `Hit` or `Target` (an `Aim`)
- `WaitForChild` (`await x as? T`)
- CollectionService's `GetTagged` or `GetInstanceAddedSignal` (`tag struct`)
- `task.spawn` or `task.delay` (`spawn`, `after`)
- a `spawn` whose `loop` waits first (`every`)
- an Instance destroyed by hand in an `on life.ended` block of the block that made it (`until life` after it)
- a `table` call a list or map has a method for, `table.insert(list, x)` (`list.push(x)`)
- every case of an enum written out in order, `[.Sword, .Bow]` (`Tool.cases`)
- `for i in 1..list.len()` reading `list[i]` (`for x in list`, or with the place, `list.enumerate()`), where the loop writes no item and nothing changes the list on the way

An Instance made with no `Parent`, its children put in it one by one, then it put in its parent, warns too: one tree, `Model(..., Parent: workspace) { ... }`, says it, and the names made in it are seen after it.

`rivet fix` makes the fix of a warning whose fix is sure, as it rewrites an old form: a sort's `>=` becomes `>`, a lerp written out `math.lerp`, `a and b or c` `(a and b) or c`, every case written out `Tool.cases`, a `match` for one case `is` or `if let`, and `find(...) != nil` `any(...)`.

```rivet
struct Racer {
    name: string
    laps: int
}

let racers = [Racer(name: "Ana", laps: 3), Racer(name: "Bo", laps: 3)]
racers.sort(|a, b| a.laps > b.laps)
let shade = math.lerp(0.2, 0.9, racers[1].laps / 3)
```

```rivet
fn struck(target: Model, _power: int) {
    print(target.Name)
}

on workspace.ChildAdded |child| {
    if let target = child as? Model {
        struck(target, 5)
    }
}

on Players.PlayerAdded {
    print("someone joined")
}

for _ in 1..3 {
    print("tick")
}
```

```text
$ rivet check examples/arena
main.rivet:487:34: warning: `dt` is never read
  487 |     on RunService.RenderStepped |dt| {
      |                                  ^^
     help: leave out `|dt|`: a handler may take no values
1 warning

$ rivet check examples/arena
examples/arena: no errors, no warnings
```

```text
$ rivet check examples/arena
main.rivet:465:8: warning: controls read from `Button1Down` by hand, for a keyboard and mouse alone
  465 |     on mouse.Button1Down {
      |        ^^^^^^^^^^^^^^^^^
     help: name each control in an `input struct`, or a `client input struct` for screens, with its key, gamepad button and touch button
1 warning
```

## Planned

### Values

```rivet
let steps = 1..10
```

### Operators

`..` sits between the comparisons and `+ -`.
`as` between types that aren't a type of their own:

```rivet
let whole = 3.0 as int
```

### Functions

```rivet
fn first[T](items: [T]) -> T? {
    items[1]
}

let one = first[int]([1, 2])

server remote fn buy(player: Player, items: string...) {
    print(items)
}

event fn scored(points: int...)
```

### Control flow

`match` gives a value.
A block alone runs its lines in a scope of their own and gives no value.

```rivet
let size = match score {
    1..9 => "few"
    n is number => "other"
}

{
    let temp = 5
    print(temp)
}
```

### Structs, enums and traits

```rivet
impl Priced for Part {
    fn price(self) -> int {
        1
    }
}

value struct Span[T] {
    low: T
    high: T
}

saved struct Home {
    door: Tile = Tile(x: 0, y: 0)
}

match tile {
    Tile(x: 0) => print("left edge")
    _ => print("inside")
}

value struct Score {
    points: int

    fn <(self, other: Score) -> bool {
        self.points < other.points
    }
}

trait Summed {
    fn +(self, other: Self) -> Self
}
```

### Types

```rivet
let pick: fn() -> int? = first_free
```

### Modules

`use` alone, with the file's name before each name it uses:

```rivet
use shared.coins
let worth = coins.value_of(.Gold)
```

### Game forms

A step every frame, the prelude's as `every` is:

```rivet
every_frame |dt| {
    step(dt)
}
```

A saved field whose type changed, read through a function from its old value:

```rivet
saved struct Progress {
    @was(gold, |old: number| old // 1)
    coins: int = 0
}
```

Attributes:

```rivet
@native
fn step(dt: number) {
    move_all(dt)
}
```
