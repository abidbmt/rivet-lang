# Writing Rivet well

Rivet has one form for each job a game does.
This page lists, job by job, the form to write and the Luau habit it replaces.
Look up the job you have: its headings are the jobs, and each line is one sentence, so a search gives back what you asked for.
Every game, port, test and doc sample in this repository is written this way, and so is code shown to the owner.
[language.md](../language.md) says what each form does; this page says which one to reach for.

Two rules sit under all of it:

- **When Rivet has a form for a job, use it,** not the Luau way written in Rivet.
  A form is checked by the compiler, made fast by it, and read the same in every game.
- **Say what the code means.**
  A name that never changes is a `let`.
  A value that may be missing is `T?`, and the code says what happens when it is.
  A choice between a few things is an enum.

`rivet fmt` lays every file out; `rivet check` gives no warnings on code written this way, and warns where it sees the Luau habit, naming the form (language.md, Warnings).
Each block below compiles in `cargo test` as one program, and gives no warning.
A block marked `rivet,avoid` shows the habit to leave, and is only read, never built.
A `luau` block shows the library a game would reach for instead, and compiles with Luau's own compiler.

## Names and layout

`snake_case` for values, functions, fields and remotes.
`PascalCase` for types, structs, enums and their cases, and for an Instance's `Name`.
`UPPER_CASE` for a top-level `let` whose value is written out, a number or colour that tunes the game, with its unit in a comment when it has one.

```rivet
let SWING_REACH = 8         -- studs
let SWING_COOLDOWN = 0.5    -- seconds

struct Swing {
    reach: number = SWING_REACH
    ready_at: number = 0

    fn ready(self, now: number) -> bool {
        now >= self.ready_at
    }

    fn swung(self, now: number) {
        self.ready_at = now + SWING_COOLDOWN
    }
}
```

A name Luau code outside Rivet calls, such as a port's functions a Luau game requires, keeps the name that code uses.

A comment says why, or what a block is for, never what the next line says.
Notes about the game's design go in its README or decisions.md, not at the top of a file.

## Values

`let` unless the name is set again; then `var`.
A count, a score or an amount of money is an `int`; `//` divides ints and gives an int.
A string with values in it is written with `{ }`, not joined with `+`.
A name changed by itself is changed with `+=`.

```rivet
let coins = 125
let crates = coins // 40
var tally = 0
tally += crates
let summary = "{crates} crates for {coins} coins, {tally} so far"
```

```rivet,avoid
let crates = math.floor(coins / 40)
tally = tally + crates
let summary = tostring(crates) + " crates for " + tostring(coins) + " coins"
```

`math.round`, `math.floor` and `math.ceil` turn a `number` into an `int` where the game needs a whole one.

A lerp is `math.lerp(a, b, t)`: it gives `a` at 0 and `b` at 1 exactly, where `a + (b - a) * t` can miss `b` by its last digit, 0.8999999999999999 for 0.9, at the same cost.
The form written out warns, and `rivet fix` writes `math.lerp`.

```rivet
let SHUT_ANGLE = 0      -- degrees
let OPEN_ANGLE = 110

fn door_angle(opened: number) -> number {
    math.lerp(SHUT_ANGLE, OPEN_ANGLE, opened)
}

print(door_angle(0.5))
```

```rivet,avoid
fn door_angle(opened: number) -> number {
    SHUT_ANGLE + (OPEN_ANGLE - SHUT_ANGLE) * opened
}
```

A type written out more than once, or one whose meaning its name says better, gets a name with `type`.
Show a value with `print(value)` or `"{value}"`, whole, rather than field by field.

```rivet
type Standings = [string: int]

let standings: Standings = ["Ana": 3, "Bo": 1]
print(standings)
```

Two amounts, units or ids that a game keeps apart, coins and tickets, degrees and studs, are each a type of its own, `type Coins: int`, not two ints that a comment tells apart.
The kind goes on the field and the `let` that tunes it, and where one kind becomes another, `as` says so beside the rule.

```rivet
type Coins: int
type Tickets: int

let FARE: Coins = 5
let LOT: Tickets = 2

fn exchange(coins: Coins) -> Tickets {
    LOT * (coins // FARE)
}

print(exchange(17))
```

```rivet,avoid
let FARE = 5    -- coins
let LOT = 2     -- tickets

fn exchange(coins: int) -> int {
    coins // FARE * LOT
}
```

A value made of parts that add up together, a load of ores or a wallet of two coins, is a struct that names its operators, `fn +(self, other: Load) -> Load`, so it adds as a number does, never through a function that takes two.

```rivet
value struct Load {
    stone: int
    iron: int

    fn +(self, other: Load) -> Load {
        Load(stone: self.stone + other.stone, iron: self.iron + other.iron)
    }
}

var cart = Load(stone: 2, iron: 0)
cart += Load(stone: 1, iron: 4)
```

```rivet,avoid
fn add_loads(a: Load, b: Load) -> Load {
    Load(stone: a.stone + b.stone, iron: a.iron + b.iron)
}

cart = add_loads(cart, Load(stone: 1, iron: 4))
```

## Values that may be missing

Leave early with `?? return`, `?? continue` or `?? break` when nothing else happens there, and with `if x == nil { ... return }` when something does: past it, `x` is there.
Use `if let` for a `var`, a field or a call, and when both sides do something.
Read through a chain with `?.`.
Give a default with `??`, and put more than one value after it in brackets, `left ?? (size - 2)`.

```rivet
fn heal_all(amount: number) {
    for player in Players.playing() {
        let character = player.Character ?? continue
        let humanoid = character.Humanoid
        humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + amount)
    }
}

fn speed_of(player: Player) -> number {
    player.Character?.Humanoid.WalkSpeed ?? 16
}

fn greet(player: Player) {
    let character = player.Character

    if character == nil {
        print("{player.Name} has nobody yet")
        return
    }

    print("{player.Name} is at {character.GetPivot().Position}")
}
```

```rivet,avoid
fn speed_of(player: Player) -> number {
    if player.Character == nil {
        return 16
    }

    player.Character!.Humanoid.WalkSpeed
}
```

`!` says "this is never `nil`, and a stop names the line if it is": in a test, and for `Players.LocalPlayer` on a client.
A name a test already found there needs none.

One `??` a line: a line that may leave from two places is two lines, each with a name for what it found.

```rivet
player struct Seat {
    car: int = 0
}

let cars: [int: string] = [:]

fn car_of(player: Player) -> string? {
    let seat = Seat.of(player) ?? return nil
    cars[seat.car]
}

for player in Players.playing() {
    print(car_of(player) ?? "on foot")
}
```

```rivet,avoid
fn car_of(player: Player) -> string? {
    cars[(Seat.of(player) ?? return nil).car] ?? return nil
}
```

`while let` runs while a value is there:

```rivet
let waiting: [string] = ["Ana", "Bo"]

fn next_in_line() -> string? {
    if waiting.len() == 0 { nil } else { waiting.remove(1) }
}

while let name = next_in_line() {
    print("{name} goes in")
}
```

## Choices

A choice between a few things is an `enum`, never a string or a number with meanings.
One value tested against several is a `match`, never an `if` chain; `match` checks that every case is handled.
Both `if` and `match` give a value.
What each case is worth, says or looks like is a method inside the enum, called as `weapon.damage(close)`.
Every case, in order, is `Weapon.cases`, never a list written out, which skips a case added later.
A case shows as its own name, `"{weapon}"`, so a method that spells each name again is left out; one that says other words, `"Steam engine"` for `Engine`, stays.

```rivet
enum Weapon {
    Blaster
    Scatter
    Lance

    fn damage(self, close: bool) -> int {
        match self {
            Blaster => 12
            Scatter => if close { 30 } else { 8 }
            Lance => 40
        }
    }
}

for weapon in Weapon.cases {
    print("{weapon} hits for {weapon.damage(true)} up close")
}
```

```rivet,avoid
enum Weapon {
    Blaster
    Scatter
    Lance

    fn all() -> [Weapon] {
        [.Blaster, .Scatter, .Lance]
    }
}
```

```rivet,avoid
fn damage(weapon: string, close: bool) -> int {
    var hit = 0

    if weapon == "Blaster" {
        hit = 12
    } else if weapon == "Scatter" {
        if close {
            hit = 30
        } else {
            hit = 8
        }
    } else if weapon == "Lance" {
        hit = 40
    }

    hit
}
```

```rivet,avoid
fn weapon_name(weapon: Weapon) -> string {
    match weapon {
        Blaster => "Blaster"
        Scatter => "Scatter"
        Lance => "Lance"
    }
}
```

Where cases hold values, `is` asks which one it is, and `if let` takes what it holds.
A `match` is for two cases or more that do different things.

```rivet
enum Guest {
    Waiting(since: number)
    Seated(table: int)
    Gone
}

struct Visit {
    who: string
    guest: Guest = .Gone
}

fn seat(visit: Visit, table: int) {
    if visit.guest is not .Waiting {
        return
    }

    visit.guest = .Seated(table)
}

fn waited(visit: Visit, now: number) -> number {
    if let Waiting(since) = visit.guest { now - since } else { 0 }
}
```

```rivet,avoid
fn seat(visit: Visit, table: int) {
    let waits = match visit.guest {
        Waiting(_) => true
        _ => false
    }

    if not waits {
        return
    }

    visit.guest = .Seated(table)
}
```

In a `match` on an enum, name every case and write no `_`: the day a case is added, the compiler names each `match` it belongs in.
`_` is for numbers and text, which have no list of cases.
An `if` that chooses between two cases is a `match` too, since its `else` takes the third without a word.
A question about one case, `order is .Dig`, stays one: any other is a no.
An arm that reads none of a case's values names it alone, `Haul`, not `Haul(_, _)`.
`rivet uses Chore` lists each `_` and `else` that would take a new case, and `rivet uses Chore.Dig` those that take `Dig`.

```rivet
enum Chore {
    Dig
    Haul(crates: int, to: string)
    Rest
}

fn chore_color(chore: Chore) -> Color3 {
    match chore {
        Dig => Color3.fromRGB(150, 100, 50)
        Haul => Color3.fromRGB(60, 120, 220)
        Rest => Color3.fromRGB(150, 150, 150)
    }
}

print(chore_color(.Haul(3, to: "the barn")) == chore_color(.Rest))
```

```rivet,avoid
fn chore_color(chore: Chore) -> Color3 {
    match chore {
        Haul(_, _) => Color3.fromRGB(60, 120, 220)
        _ => Color3.fromRGB(150, 100, 50)
    }
}
```

## Lines that are read once

Strangers changed our games and wrote down each line they had to read again.
Nearly always it was one of these six.

**Brackets where `and` meets `or`.**
`and` goes first, but nobody should have to remember it: a line without them warns, and `rivet fix` writes them.
More than two conditions in one line are better as names, one for each case, and the line that decides says which.

```rivet
struct Sentry {
    asleep: bool = false
    hurt: bool = false
    calls: int = 0
}

fn leaves_post(sentry: Sentry, night: bool) -> bool {
    let relieved = night and sentry.calls == 0
    let beaten = sentry.hurt and sentry.calls > 2
    relieved or beaten
}

fn hears(sentry: Sentry, far: number) -> bool {
    far < 5 or (far < 40 and not sentry.asleep)
}
```

```rivet,avoid
fn leaves_post(sentry: Sentry, night: bool) -> bool {
    night and sentry.calls == 0 or sentry.hurt and sentry.calls > 2
}
```

**One name, one thing.**
Not a field and a function beside it, not a function and its answer, and not a word that means something else two files on.
Name the field by what it says and the function by what it answers.

```rivet
struct Lantern {
    oil: number = 1
    kept_dark: bool = false
}

fn light_of(lantern: Lantern) -> number {
    if lantern.kept_dark { 0 } else { lantern.oil }
}

let shine = light_of(Lantern(oil: 0.5))
print("{shine * 100}% bright")
```

```rivet,avoid
struct Lantern {
    light: number = 1
    dark: bool = false
}

fn light(lantern: Lantern) -> number {
    if lantern.dark { 0 } else { lantern.light }
}

let light = light(Lantern(light: 0.5))
```

**A name says what it is in the game,** never how the code comes to it.
A distance isn't called after the dusk that shortens it, and a label with nothing on it isn't told to say `.Works`.

```rivet
let SEEN_BY_DAY = 300   -- studs

fn in_sight(far: number, daylight: number) -> bool {
    let sight = SEEN_BY_DAY * daylight
    far < sight
}
```

```rivet,avoid
fn in_sight(far: number, light: number) -> bool {
    let dusk = SEEN_BY_DAY * light
    far < dusk
}
```

**A list's question that does something is a function with a name.**
The name says what a yes means, and a `return` in it can only leave that function.

```rivet
struct Ember {
    heat: number = 1
    height: number = 10
}

-- Cools it by a step. Whether it still glows.
fn still_glows(ember: Ember) -> bool {
    if ember.height <= 0 {
        return false
    }

    ember.height -= 1
    ember.heat -= 0.1
    ember.heat > 0
}

let embers = [Ember(), Ember(height: 0)]
embers.retain(|ember| still_glows(ember))
```

```rivet,avoid
embers.retain(|ember| {
    if ember.height <= 0 {
        return false
    }

    ember.height -= 1
    ember.heat -= 0.1
    ember.heat > 0
})
```

**What is worked out on the way is given back,** never a field that says `false` until some call has filled it in.
Who reads it too early then has no name for it, where the field would answer wrong.

```rivet
struct Scout {
    at: number = 0
    wall: number = 3
}

fn take_shelter(scout: Scout) -> bool {
    math.abs(scout.at - scout.wall) < 1
}

fn aim_of(sheltered: bool) -> number {
    if sheltered { 0.9 } else { 0.5 }
}

let sheltered = take_shelter(Scout(at: 2.5))
print(aim_of(sheltered))
```

```rivet,avoid
struct Scout {
    at: number = 0
    wall: number = 3
    sheltered: bool = false
}

fn take_shelter(scout: Scout) {
    scout.sheltered = math.abs(scout.at - scout.wall) < 1
}
```

**A comment that explains stands at the line that needs it,** and is true of every case.
One at the top of the file, or at the field in another, isn't seen by who reads the line.

## Functions

Give a parameter a default instead of writing a second function.
A default can read another file's `pub let`, so the number isn't written again.
Name a value at the call when the call would not say what it is.
Give back two or three values as a tuple.
A function that works on one struct goes inside it, as a method.
A field that goes wrong when another file sets it, such as a clock's or a count that two fields share, says `@private`, not a comment that asks for care.

```rivet
fn burst(at: Vector3, color: Color3, size: number = 4, seconds: number = 0.15) {
    let part = Part(
        Shape: .Ball,
        Size: Vector3(size, size, size),
        CFrame: CFrame(at),
        Color: color,
        Material: .Neon,
        Anchored: true,
        CanCollide: false,
        CanQuery: false,
        Parent: workspace,
    )

    after(seconds) {
        part.Destroy()
    }
}

burst(Vector3(0, 5, 0), Color3.fromRGB(255, 160, 40))
burst(Vector3(0, 5, 0), Color3.fromRGB(80, 230, 120), size: 6)

fn split_coins(coins: int, players: int) -> (int, int) {
    (coins // players, coins % players)
}

let (apiece, kept) = split_coins(125, 3)

struct Plot {
    owner: string
    crops: int = 0
    size: int = 4

    fn full(self) -> bool {
        self.crops >= self.size * self.size
    }
}

let plot = Plot(owner: "Ana")
print("{plot.owner}: {apiece} each, {kept} kept, full: {plot.full()}")
```

When several structs answer the same question, name it in a trait, say so on each struct, and bind a generic function's type parameter by it.
Pass a function instead, `|lap| lap.seconds`, when what is read changes from call to call.
Things of several kinds in one list are an enum's cases, never a trait.

```rivet
trait Scored {
    fn score(self) -> int
}

struct Lap: Scored {
    seconds: number

    fn score(self) -> int {
        math.round(1000 / self.seconds)
    }
}

struct Dive: Scored {
    depth: int

    fn score(self) -> int {
        self.depth * 10
    }
}

fn top[T: Scored](runs: [T]) -> int {
    var best = 0

    for run in runs {
        best = math.max(best, run.score())
    }

    best
}

print(top([Lap(seconds: 40), Lap(seconds: 32)]) + top([Dive(depth: 12)]))
```

```rivet,avoid
fn top[T](runs: [T], score: fn(T) -> int) -> int {
    var best = 0

    for run in runs {
        best = math.max(best, score(run))
    }

    best
}

print(top(laps, |lap| lap.score()) + top(dives, |dive| dive.score()))
```

When a call names a few values of one kind, take them as `T...`, so the call writes them with no list around them.
Give a list you already have with `...` after it.
Take `[T]` when callers always have a list.

```rivet
fn announce(round: int, winners: string...) {
    print("Round {round}: {winners.join(", ")}")
}

announce(3, "Ana", "Bo")
announce(4)

let finalists = ["Cy", "Di"]
announce(5, finalists...)
```

```rivet,avoid
fn announce(round: int, winners: [string]) {
    print("Round {round}: {winners.join(", ")}")
}

announce(3, ["Ana", "Bo"])
announce(4, [])
```

When a few lines read several fields of one struct, take it apart into names first.
In a `match`, name the case values the arm reads and leave out the rest.

```rivet
struct Shot {
    from: Vector3
    to: Vector3
    damage: int
}

fn tracer(shot: Shot) -> number {
    let Shot(from, to) = shot
    (to - from).Magnitude
}

print(tracer(Shot(from: Vector3(0, 0, 0), to: Vector3(3, 4, 0), damage: 5)))
```

```rivet,avoid
fn tracer(shot: Shot) -> number {
    let from = shot.from
    let to = shot.to
    (to - from).Magnitude
}
```

## Lists, maps and sets

A list for things in order, a map to look up by key, a `Set` for "is it in there", in a saved struct as anywhere.
A list keeps what its function says yes to with `retain`, is put in order with `sort`, and is made into one string with `join`.
A sort's function compares with `>` or `<`, so tied items keep the order they had; `>=` or `<=` puts a tie both ways, turns ties around, and warns.

```rivet
struct Score {
    name: string
    points: int
}

let scores = [Score(name: "Ana", points: 3), Score(name: "Bo", points: 9)]
scores.retain(|s| s.points > 0)
scores.sort(|a, b| a.points > b.points)
let names: [string] = []

for score in scores {
    names.push("{score.name} {score.points}")
}

print(names.join(", "))
let found: Set[string] = Set(["cave"])
found.add("spring")
print(found.has("cave"))
```

```rivet,avoid
let found: [string: bool] = [:]
found["spring"] = true
print(found["cave"] ?? false)
```

A key of several parts, such as a square of a board, is a `value struct`: two made with the same values are one, so it is a map's key and a set's value by its values, never a string joined from its parts, nor one number that packs them, `row * 1000 + column`, which every reader has to take apart again without a slip.
One exception for now: a grid that every ray of a shot looks up may keep its packed number, since a look by a value struct takes about 1.4 times as long.

```rivet
value struct Square {
    row: int
    column: int
}

let stones: [Square: string] = [:]
stones[Square(row: 3, column: 4)] = "black"
print(stones[Square(row: 3, column: 4)] ?? "empty")
```

```rivet,avoid
let stones: [string: string] = [:]
stones["{3},{4}"] = "black"
```

Count per key with `+=`: a missing entry starts at 0.
A place of a list changes in place the same way, never read and set again by hand.

```rivet
enum Ore {
    Iron
    Gold
}

let bag: [Ore: int] = [:]
bag[.Iron] += 1
let laps_each = [0, 0, 0]
laps_each[2] += 1
print("{bag[.Iron] ?? 0} iron, {laps_each[2]} laps")
```

```rivet,avoid
bag[.Iron] = (bag[.Iron] ?? 0) + 1
laps_each[2] = laps_each[2] + 1
```

An entry that must be there, where a missing one is a mistake, says so with `!`: `in_degree[child] = in_degree[child]! + 1` stops, naming the line, where `+=` would start it at 0.

Look an item up with `find`, ask with `contains`, `any` or `all`, count with `count`, and make a new list with `filter` or `map`, rather than a loop that returns from inside or pushes into an empty list.
`first` and `last` give the ends, and `pop` takes the last item off.
The nearest, the cheapest or the weakest is `least`, and the most of anything `least` with a `-` before the number, rather than two names set in a loop.
All of them cost what the loop would.

```rivet
struct Catch {
    who: string
    fish: int
}

let hauls = [Catch(who: "Ana", fish: 2), Catch(who: "Bo", fish: 5)]

fn top_catch(rows: [Catch]) -> Catch? {
    rows.least(|c| -c.fish)
}

fn fish_caught_by(who: string) -> int {
    hauls.find(|c| c.who == who)?.fish ?? 0
}

let fishers = hauls.map(|c| c.who)
let landed = hauls.filter(|c| c.fish > 0)
let big = hauls.count(|c| c.fish > 4)
print("{fishers.contains("Bo")}, {hauls.any(|c| c.fish == 0)}, {big} of {landed.len()}")
print("{top_catch(hauls)?.who ?? "nobody"} caught the most")
```

```rivet,avoid
fn fish_caught_by(who: string) -> int {
    for c in hauls {
        if c.who == who {
            return c.fish
        }
    }

    0
}

let fishers: [string] = []

for c in hauls {
    fishers.push(c.who)
}

fn top_catch(rows: [Catch]) -> Catch? {
    var top: Catch? = nil

    for row in rows {
        if row.fish > (top?.fish ?? 0) {
            top = row
        }
    }

    top
}
```

To leave two loops at once, name the outer one, `rows: for ...`, and write `break rows` or `continue rows` in the inner, never a flag the outer loop tests after it.

```rivet
let crates = [[3, 1], [0, 2]]

crates: for row in crates {
    for apples in row {
        if apples == 0 {
            print("a crate is empty")
            break crates
        }
    }
}
```

```rivet,avoid
var empty = false

for row in crates {
    for apples in row {
        if apples == 0 {
            empty = true
            break
        }
    }

    if empty {
        break
    }
}
```

Take part of a list with `list[a..b]`, the items at `a` to `b` in a new list, never a loop that pushes each one into an empty list.

```rivet
var feed = ["Ana fell", "Bo fell", "Cy fell", "Di fell"]

if feed.len() > 3 {
    feed = feed[feed.len() - 2..feed.len()]
}
```

```rivet,avoid
if feed.len() > 3 {
    let last: [string] = []

    for i in (feed.len() - 2)..feed.len() {
        last.push(feed[i])
    }

    feed = last
}
```

Change a list with its own methods, `push`, `pop`, `remove`, `join` and `sort`, not Luau's `table` functions, which warn where a method does the job.
`table.find`, `table.create` and `table.insert(list, at, x)` have no method and are written as in Luau, typed as Luau types them.

```rivet
let in_line = ["Ana", "Bo"]
in_line.push("Cy")
let served = in_line.pop() ?? "nobody"
let bo_at = table.find(in_line, "Bo") ?? 0
print("{served}; next {in_line.join(", ")}; Bo is {bo_at}")
```

```rivet,avoid
table.insert(in_line, "Cy")
let served = table.remove(in_line) ?? "nobody"
print(table.concat(in_line, ", "))
```

Count with `1..n`, walk a map with `for (key, value) in map`, and walk a list by its items, `for item in list`.
When the place matters too, as a row's number on a board or the nearest one found, walk both with `for (i, item) in list.enumerate()`, never `for i in 1..list.len()` and `list[i]`; the warning names the walk.
Keep `list[i]` for a place the loop writes, `list[i] = ...`, or a neighbour it reads, `list[i + 1]`.
A struct that hands out values one at a time, a query or a path, says `struct Query: Iterator` and is walked with `for`, not called in a `while let` by hand.

```rivet
let finishers = ["Ana", "Bo", "Cy"]

for (place, name) in finishers.enumerate() {
    print("{place}. {name}")
}
```

```rivet,avoid
for i in 1..finishers.len() {
    print("{i}. {finishers[i]}")
}
```

Every piece of a text that fits a pattern is `for word in string.gmatch(text, "%a+")`, with a name for each capture.
Not a `string.find` that starts again after the last piece.

```rivet
let wave = "goblin x12, ogre x2"

for (kind, count) in string.gmatch(wave, "(%a+) x(%d+)") {
    print("{count} of {kind}")
}
```

```rivet,avoid
var from = 1

loop {
    let (_, last, kind, count) = string.find(wave, "(%a+) x(%d+)", from) ?? break
    print("{count} of {kind}")
    from = last + 1
}
```

One of a list, each as likely as its weight, is `pick` from `rivet.random`, with a roll between 0 and 1: `math.random()` in a game, a number in a test, so the test says which it gets.
Not a roll of 1 to 100 counted down by hand.
A shuffle is Roblox's own, `dice.Shuffle(list)`, which shuffles the list in place; not a swap loop by hand.

```rivet
use rivet.random.{pick}

enum Find {
    BottleCap
    OldCoin
    Crown

    fn weight(self) -> int {
        match self {
            BottleCap => 70
            OldCoin => 25
            Crown => 5
        }
    }
}

let found = pick(Find.cases, |find| find.weight(), math.random()) ?? .BottleCap
let deck = [1, 2, 3, 4, 5]
let dice = Random.new()
dice.Shuffle(deck)
print("{found} {deck.len()}")
```

```rivet,avoid
fn pick(roll: int) -> Find {
    var left = roll

    for find in Find.cases {
        left -= find.weight()

        if left <= 0 {
            return find
        }
    }

    Find.BottleCap
}

let found = pick(math.random(1, 100))

for i in 1..deck.len() {
    let j = math.random(i, deck.len())
    let card = deck[i]
    deck[i] = deck[j]
    deck[j] = card
}
```

## Building the world

An Instance is made with its properties, `Parent` last, and its children in a block after it: the whole tree goes into its parent at once.
A function that makes a model gives it back.

```rivet
fn give_tool(name: string, color: Color3) {
    Tool(Name: name, CanBeDropped: false, Parent: StarterPack) {
        Part(
            Name: "Handle",
            Size: Vector3(0.6, 0.6, 2),
            Color: color,
            Material: .Neon,
            CanCollide: false,
            Massless: true,
        )
    }
}

give_tool("Sword", Color3.fromRGB(220, 220, 240))
```

```rivet,avoid
fn give_tool(name: string, color: Color3) {
    let tool = Tool(Name: name, CanBeDropped: false)
    let handle = Part(Name: "Handle", Size: Vector3(0.6, 0.6, 2))
    handle.Color = color
    handle.Parent = tool
    tool.Parent = StarterPack
}
```

Keep what you make: a struct field or a `let` holds the Instance, so code never finds it again by name.

A model whose parts the game keeps is one tree too.
Each part it keeps is a `let` in the block, seen after the block, and `PrimaryPart` is set there, so the model goes in whole and once.

```rivet
struct Dummy {
    model: Model
    humanoid: Humanoid
    root: Part
}

let dummies: [Dummy] = []

fn spawn_dummy(home: Vector3) {
    let model = Model(Name: "Dummy", Parent: workspace) {
        let root = Part(
            Name: "HumanoidRootPart",
            Size: Vector3(2, 4, 1),
            CFrame: CFrame(home + Vector3(0, 2, 0)),
            Anchored: true,
        )

        let humanoid = Humanoid(MaxHealth: 60, Health: 60)
        model.PrimaryPart = root
    }

    dummies.push(Dummy(model: model, humanoid: humanoid, root: root))
}

spawn_dummy(Vector3(0, 0, 0))
```

```rivet,avoid
fn spawn_dummy(home: Vector3) {
    let model = Model(Name: "Dummy")
    let root = Part(Name: "HumanoidRootPart", Anchored: true, Parent: model)
    let humanoid = Humanoid(MaxHealth: 60, Health: 60, Parent: model)
    model.PrimaryPart = root
    model.Parent = workspace
    dummies.push(Dummy(model: model, humanoid: humanoid, root: root))
}
```

What a client builds at the start goes into `load`, with `breathe` in its loops: it is dark until all of it stands, however fast the device is.
A wait after so many parts, or a loading screen of so many seconds, is right for one device and wrong for the next.

```rivet
use rivet.loading.{breathe, load}

client {
    load() {
        for i in 1..5000 {
            await breathe()
            Part(Anchored: true, Position: Vector3(i % 100 * 4, 0, i // 100 * 4), Parent: workspace)
        }
    }
}
```

```rivet,avoid
client {
    for i in 1..5000 {
        if i % 100 == 0 {
            await task.wait()
        }

        Part(Anchored: true, Position: Vector3(i % 100 * 4, 0, i // 100 * 4), Parent: workspace)
    }

    await task.wait(5)
    dark = false
}
```

A shape worked out in code is filled in by `mesh_part`, each in a `load` of its own.
`AssetService.CreateEditableMesh` in a loop gives `nil` for the ninth, and a piece is missing without a word.

```rivet
use rivet.loading.{load}
use rivet.mesh.{mesh_part}

client fn slope(wide: number) {
    let made = await mesh_part(|mesh| {
        let corners = [Vector3.zero, Vector3(0, 0, wide), Vector3(wide, 0, 0)].map(|at| mesh.AddVertex(at))
        mesh.AddTriangle(corners[1], corners[2], corners[3])
    })

    match made {
        Ok(part) => part.Parent = workspace
        Err(why) => warn("A slope is missing: {why}")
    }
}

client {
    for wide in 1..40 {
        load() {
            await slope(wide)
        }
    }
}
```

## What an Instance holds

A `type` with children names what a model holds; `as?` checks it once, and then `chest.Lid` reads the child.
A player's character is a `Character`: `player.Character?.Humanoid`.
Wait for what is still streaming in with `await`: `await x as? Chest`, `await chest.Glow`.

```rivet
type Crate = Model {
    Lid: BasePart

    Lamp: BasePart? {
        Light: PointLight
    }
}

fn open(crate: Crate) {
    crate.Lid.Transparency = 1

    if let lamp = crate.Lamp {
        lamp.Light.Enabled = true
    }
}

on workspace.ChildAdded |child| {
    let crate = await child as? Crate ?? return
    open(crate)
}
```

```rivet,avoid
on workspace.ChildAdded |child| {
    let lid = child.WaitForChild("Lid") as? BasePart ?? return
    lid.Transparency = 1
    let lamp = child.FindFirstChild("Lamp")
    let light = lamp?.FindFirstChild("Light") as? PointLight
    light?.Enabled = true
}
```

`FindFirstChild` with a name is for something the game neither made nor typed, such as the template's `Baseplate`.

What the game asks of any part, wherever it is, is a method of its class, `impl BasePart`, called as Roblox's are, `pad.top()`: never a module of functions that take the part first, as `PartUtil.top(pad)` is in Luau.

```rivet
impl BasePart {
    fn top(self) -> Vector3 {
        self.Position + Vector3(0, self.Size.Y / 2, 0)
    }
}

let pad = Part(Parent: workspace, Anchored: true)
print(pad.top())
```

```rivet,avoid
fn part_top(part: BasePart) -> Vector3 {
    part.Position + Vector3(0, part.Size.Y / 2, 0)
}

let pad = Part(Parent: workspace, Anchored: true)
print(part_top(pad))
```

## Events and time

`on` runs a block each time an event fires, `after(n)` once later, `every(n)` every `n` seconds, and `spawn` on a thread of its own.
A wait is written with `await`.
`os.clock()` measures time in a server or client; `os.time()` is the wall clock a save keeps.
What moves in a world that slow motion or another gravity may change takes its time from `passes(dt)` and `world_clock()` of `rivet.laws` instead ([slow motion](guides/laws.md)).

```rivet
on Players.entered |player| {
    print("{player.Name} can play")

    after(30) {
        print("{player.Name} has been here 30 seconds")
    }
}

every(60) {
    print("a minute passed")
}
```

```rivet,avoid
Players.PlayerAdded.Connect(|player| {
    task.delay(30, || print("..."))
})

spawn {
    loop {
        await task.wait(60)
        print("a minute passed")
    }
}
```

A repeat is `every(n)`, never a `spawn` whose `loop` waits first: that loop waits `n` seconds after each turn, so it falls behind by up to a frame a turn, and its first stop ends it for good.
`every` keeps its schedule from its start, and a stop ends that turn alone.

Change an amount in one go, with `+=` or `-=`: `purse.coins -= await price_of(item)` waits first and loses nothing.
Not `let had = purse.coins` before the wait and `purse.coins = had - price` after it, which loses what came in meanwhile and warns.

A function that runs lines its caller gives takes them last, as a `block`, and the call writes them after it, as `every` does; one that starts something that outlasts its call says `until life` after its values, and the caller says what it lasts until.
Not a function value and a `Lifetime` passed in: a function value can't wait, and nothing checks that the caller ends what the function started.

```rivet
fn patrol(stops: [string], at: block(string)) until life {
    spawn until life {
        loop {
            for stop in stops {
                await at(stop)
                await task.wait(5)
            }
        }
    }
}

let arena = Folder(Name: "Arena", Parent: workspace)

patrol(["gate", "tower"]) until arena |stop| {
    print("at the {stop}")
}
```

```rivet,avoid
fn patrol(stops: [string], at: fn(string), life: Lifetime) {
    spawn until life {
        loop {
            for stop in stops {
                at(stop)
                await task.wait(5)
            }
        }
    }
}

patrol(["gate", "tower"], |stop| print("at the {stop}"), Lifetime(within: arena))
```

A time the server and clients both read, or a save keeps, is a `Moment`: when a round ends, when a gift is ready.
A screen shows it with `clock_to` or `clock_since` from `rivet.time`, and follows the clock by itself.
Not `os.time()` sent every second, a remote that tells each client how long is left, or a loop that sets `.Text`; and the shared clock is `Moment.now()`, not `workspace.GetServerTimeNow()`, a bare number a moment's checks miss.

```rivet
use rivet.time.{clock_to}

synced var vote_ends = Moment.now()

fn open_vote() {
    vote_ends = Moment.now() + 30
}

client {
    TextLabel(Text: "Vote: {clock_to(vote_ends)}", Visible: Moment.now() < vote_ends)
}
```

```rivet,avoid
synced var vote_left = 0

spawn {
    vote_left = 30

    while vote_left > 0 {
        await task.wait(1)
        vote_left -= 1
    }
}

client {
    TextLabel(Text: "Vote: {vote_left // 60}:{string.format("%02d", vote_left % 60)}")
}
```

Parts of a game tell each other what happened through the game's own events: `event fn`, with its values and no body, in one file the others `use`.
Fire it by calling it, hear it with `on`, for a while with `until`, and wait for the next with `await`.
Not a signal library, a `BindableEvent`, or a struct holding a list of functions.

```rivet
pub event fn delivered(player: Player, crates: int)

on delivered |player, crates| {
    print("{player.Name} delivered {crates}")
}

on Players.entered |player| {
    delivered(player, 2)
}
```

```rivet,avoid
let delivered = BindableEvent()

on delivered.Event |who, crates| {
    print("{who} delivered {crates}")
}

delivered.Fire(player, 2)
```

A round is a loop that waits, one stage after another, written in the order it is played.
Each frame's step is for what moves.

```rivet
use rivet.round.{count_down, wait_for_players}

enum Phase {
    Waiting
    Starting(seconds: int)
    Playing
}

var phase = Phase.Waiting

spawn {
    loop {
        phase = .Waiting
        await wait_for_players(2)
        await count_down(10, |seconds| { phase = .Starting(seconds) })
        phase = .Playing
        await task.wait(90)
    }
}
```

```rivet,avoid
var starts = os.clock() + 10

on RunService.Heartbeat {
    let now = os.clock()

    match phase {
        Starting(_) => {
            if now >= starts {
                phase = .Playing
            }
        }
        _ => {}
    }
}
```

Something that moves among states each frame, a guard or a door, is an enum whose cases say where they go, `Patrol -> Listen | Chase`, and each frame is a `match` on it, its moves in the arms.
What belongs to one state, a timer to give up or a gem's way home, is tied `until` the place, so it ends when the state does.
Flags beside the state, and a table of allowed moves checked by hand, are what this replaces.

```rivet
enum Watch {
    Patrol -> Listen
    Listen -> Search | Patrol
    Search -> Patrol
}

struct Guard {
    watch: Watch = .Patrol
}

fn step(guard: Guard, heard: bool) {
    match guard.watch {
        Patrol => {
            if heard {
                guard.watch = .Listen

                after(2) until guard.watch {
                    guard.watch = .Search
                }
            }
        }
        Listen | Search => {}
    }
}
```

```rivet,avoid
struct Guard {
    watch: string = "Patrol"
    listening_since: number = 0
}

let moves = [
    "Patrol": ["Listen"],
    "Listen": ["Search", "Patrol"],
    "Search": ["Patrol"],
]

fn go(guard: Guard, to: string) {
    if not moves[guard.watch]!.contains(to) {
        return
    }

    guard.watch = to

    if to == "Listen" {
        guard.listening_since = os.clock()
    }
}
```

## Cleaning up

What belongs to something ends with it.
`until owner` ends a handler, timer or `spawn` block when that Instance is destroyed, and destroys an Instance made with it, `PointLight(Parent: part) until lit`, rather than an `on lit.ended` block that destroys it by hand.
A `Lifetime` is one that code ends.
`defer` runs when its block ends, however it ends, so cleanup is written once, beside what it cleans up.

```rivet
fn run_match(seconds: int) {
    let arena = Folder(Name: "Arena", Parent: workspace)

    defer {
        arena.Destroy()
    }

    on RunService.Heartbeat until arena |dt| {
        print(dt)
    }

    if Players.playing().len() < 2 {
        return
    }

    await task.wait(seconds)
}

fn glow_while(part: BasePart, lit: Lifetime) {
    let light = PointLight(Parent: part) until lit

    on RunService.Heartbeat until lit {
        light.Brightness = 1 + math.sin(os.clock() * 4)
    }
}
```

```rivet,avoid
fn run_match(seconds: int) {
    let arena = Folder(Name: "Arena", Parent: workspace)
    var running = true

    on RunService.Heartbeat |dt| {
        if not running {
            return
        }
    }

    if Players.playing().len() < 2 {
        running = false
        arena.Destroy()
        return
    }

    await task.wait(seconds)
    running = false
    arena.Destroy()
}
```

A coin that pays once destroys itself, which ends its handler, with no flag to test.

```rivet
fn coin_at(spot: Vector3) {
    let coin = Part(
        Name: "Coin",
        Size: Vector3(0.4, 3, 3),
        Position: spot,
        Anchored: true,
        CanCollide: false,
        Parent: workspace,
    )

    on coin.entered |player| {
        coin.Destroy()
        print("{player.Name} took a coin")
    }
}
```

```rivet,avoid
var taken = false

on coin.Touched |hit| {
    if taken {
        return
    }

    taken = true
    coin.Destroy()
}
```

## Sounds

A sound a player should be able to point at is a `Recording`, in a table of its own file, and one line where it happens: `play(STEP, at)`, `play(STEP, follow: || body.Position)`, `play_shot(RIFLE, muzzle, way)`.
How far it carries and how much it says belong to the recording, never to the call.
A click of a menu is an asset struct's `Sound`, played by name.

```rivet
use rivet.sound.{Recording, play}

asset struct Doors {
    @id(9120811299)
    slam: Sound
}

client let SLAM = Recording(file: Doors.slam, loud: 0.8, carries: 40)

client fn slammed(door: BasePart) {
    play(SLAM, door.Position)
}
```

```rivet,avoid
client fn slammed(door: BasePart) {
    let sound = Doors.slam.Clone()
    sound.RollOffMaxDistance = 140
    sound.Parent = door
    sound.Play()
}
```

## Hour and weather

The hour, fog and rain are `rivet.sky`'s, set once on the server, and `show_sky` draws them on every screen.
Who can make out whom is `shows(eye, at)`, never a distance of the game's own beside a fog of Roblox's: the two would soon say different things.
A loop never sets `ClockTime`.

```rivet
use rivet.daylight.{show_sky}
use rivet.sky.{MIST, shows, sky}

sky.go(hour: 6, pace: 12)
sky.turn(MIST, over: 600)

fn spots(guard: Vector3, thief: Vector3) -> bool {
    shows(guard, thief)
}

client {
    show_sky(soaks: [workspace])
}
```

```rivet,avoid
every(1) {
    Lighting.ClockTime += 0.02
    Lighting.FogEnd = 1800
}

fn spots(guard: Vector3, thief: Vector3) -> bool {
    (thief - guard).Magnitude < 1500
}
```

## Areas and hits

A player coming into a part is `on part.entered |player, stay|`, and what lasts while they are in it is tied to `stay`; `part.players()` is who is in it now.
A part that only marks an area is `CanCollide: false` and `CanQuery: false`, so rays pass it.
A shot that lands at once, a laser or a gun, is `rivet.hits`' `ray`, skipping the shooter's body; who is around a point is `players_near`; and the player whose character holds a part is `player_of(part)`, never `Players.GetPlayerFromCharacter` of the part's `Parent`, which an accessory's handle doesn't have as its character.

```rivet
use rivet.hits.{ray, players_near}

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

fn zap(player: Player) {
    let body = player.Character ?? return
    let from = body.HumanoidRootPart.Position
    let hit = ray(from, from + body.HumanoidRootPart.CFrame.LookVector * 90, except: [body]) ?? return

    if let other = hit.player {
        print("{player.Name} hit {other.Name}")
    }
}

fn shove(player: Player) {
    let root = player.Character?.HumanoidRootPart ?? return

    for other in players_near(root.Position + root.CFrame.LookVector * 3, 3.5, except: [player]) {
        print("{player.Name} shoved {other.Name}")
    }
}
```

```rivet,avoid
on lava.Touched |hit| {
    let character = hit.Parent as? Model ?? return
    let player = Players.GetPlayerFromCharacter(character) ?? return
    let body = player.Character ?? return
    body.Humanoid.TakeDamage(10)
}

fn zap(player: Player) {
    let body = player.Character ?? return
    let params = RaycastParams.new()
    params.FilterDescendantsInstances = [body]
    let from = body.HumanoidRootPart.Position
    let found = workspace.Raycast(from, body.HumanoidRootPart.CFrame.LookVector * 90, params) ?? return
    let model = found.Instance.FindFirstAncestorOfClass("Model") as? Model ?? return
    let other = Players.GetPlayerFromCharacter(model) ?? return
}
```

A shot that flies, a pebble, an arrow or a rocket, is a struct in a list, stepped each frame with `ray` from where it was to where it is, falling under `workspace.Gravity`.
It meets what a ray meets, and it ends when it lands or has flown its reach.

```rivet
struct Pebble {
    at: Vector3
    speed: Vector3
    left: number = 300
    thrower: Player
    body: Model
}

let pebbles: [Pebble] = []

fn sling(player: Player) {
    let body = player.Character ?? return
    let root = body.HumanoidRootPart

    pebbles.push(Pebble(
        at: root.Position,
        speed: root.CFrame.LookVector * 100,
        thrower: player,
        body: body,
    ))
}

on RunService.Heartbeat |dt| {
    let fall = Vector3(0, -workspace.Gravity, 0)

    pebbles.retain(|pebble| {
        let step = pebble.speed * dt + fall * (dt * dt / 2)

        if let hit = ray(pebble.at, pebble.at + step, except: [pebble.body]) {
            if let other = hit.player {
                print("{pebble.thrower.Name} hit {other.Name}")
            }

            return false
        }

        pebble.at += step
        pebble.speed += fall * dt
        pebble.left -= step.Magnitude
        pebble.left > 0
    })
}
```

The library a game reaches for instead is FastCast.
It lands in the same place, and costs 3.3 times as much: 2,129 µs a frame for 600 shots flying, against Rivet's 643, on a Roblox server on 2026-12-15 ([research/hits.md](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/hits.md), Shots).

```luau
local FastCast = require(ReplicatedStorage.Packages.FastCast)
local caster = FastCast.new()

local function sling(player: Player)
	local body = player.Character
	if not body then
		return
	end
	local root = body.HumanoidRootPart

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { body }

	local behavior = FastCast.newBehavior()
	behavior.RaycastParams = params
	behavior.Acceleration = Vector3.new(0, -workspace.Gravity, 0)
	behavior.MaxDistance = 300

	local cast = caster:Fire(root.Position, root.CFrame.LookVector, 100, behavior)
	cast.UserData.thrower = player
end

caster.RayHit:Connect(function(cast, result)
	local model = result.Instance:FindFirstAncestorOfClass("Model")
	local other = model and Players:GetPlayerFromCharacter(model)
	if other then
		print(`{cast.UserData.thrower.Name} hit {other.Name}`)
	end
end)
```

## Players

What a player has while they are here is a `player struct`; what they keep between visits is a `saved struct`.
Both are read with `X.of(player)`, and what runs as each player's is there is `on X.added`, not a `PlayerAdded` handler that looks it up.
A field the leaderboard shows says `@leaderboard`.
What lasts one life ends `until life`, not a `Died` handler that sets it back by hand.
A developer product is a `@product` remote, and a client opens its purchase prompt with `coin_pack.buy()`, not `MarketplaceService.PromptProductPurchase`.
A saved struct renamed says `@was(Racer)` above it and keeps its saves where they are, not a new data store and a copy of every save into it.
What can't be taken back, such as a prize or a death for good, is told once `await Racer.save(player)` says it is kept, not before.
A body that stays after its player left holds their save, `await Racer.hold(player, until: body)`, not a copy of it in a table.
What changes the save of somebody who may be on another server, or on none, is a `saved remote fn`, not a message through `MessagingService` or a data store of its own.

```rivet
player struct Runner {
    laps: int = 0
    boost_ready: Moment = Moment.now()
}

saved struct Racer {
    @leaderboard
    wins: int = 0

    coins: int = 0
    tracks: Set[string] = Set(["harbor"])
}

fn finish(player: Player) {
    let runner = Runner.of(player) ?? return
    let racer = Racer.of(player) ?? return
    runner.laps += 1
    racer.coins += 10
}

fn win(player: Player) {
    let racer = Racer.of(player) ?? return
    racer.tracks.add("crown")

    if await Racer.save(player) {
        print("{player.Name} has the crown")
    }
}

on Racer.added |player, racer| {
    racer.coins += 5
    racer.tracks.add("summit")
}

@product("500 coins", robux: 40)
server remote fn coin_pack(player: Player, racer: Racer) {
    racer.coins += 500
}

saved remote fn open_track(racer: Racer, track: string) {
    racer.tracks.add(track)
}

let JUDGES: Set[int] = Set([1001, 1002])

server remote fn award(judge: Player, user: int, track: string) -> bool {
    if JUDGES.has(judge.UserId) {
        await open_track(user, track)
    } else {
        false
    }
}

client fn shop_button() -> TextButton {
    let buy = TextButton(Text: "500 coins")

    on buy.Activated {
        coin_pack.buy()
    }

    buy
}
```

```rivet,avoid
let laps: [Player: int] = [:]

on Players.PlayerRemoving |player| {
    laps.remove(player)
}

on Players.PlayerAdded |player| {
    Folder(Name: "leaderstats", Parent: player) {
        IntValue(Name: "Wins", Value: 0)
    }
}
```

Play starts when a player can play: `on Players.entered`, not `on Players.PlayerAdded`, which fires while their device may still be loading, or showing a pre-roll ad, with their character in the world.
Who is in a round is `Players.playing()`, not `Players.GetPlayers()`, which counts them too.
What a player needs before they can play, a tool or a row on a board, may still come on `PlayerAdded`.

```rivet
player struct Climb {
    started: number = 0
}

on Players.entered |player| {
    let climb = Climb.of(player) ?? return
    climb.started = os.clock()
}

fn to_start(spot: CFrame) {
    for player in Players.playing() {
        player.Character?.PivotTo(spot)
    }
}
```

```rivet,avoid
on Players.PlayerAdded |player| {
    let climb = Climb.of(player) ?? return
    climb.started = os.clock()
}

fn to_start(spot: CFrame) {
    for player in Players.GetPlayers() {
        player.Character?.PivotTo(spot)
    }
}
```

What a character does while alive, a regen, a carried load, a timer from a press, ends with its life: `until life`, from `on Players.spawned |player, character, life|` or `player.life()`, not `until` the body from `CharacterAdded`, which goes on in a dead body until the next spawn.

```rivet
on Players.spawned |player, character, life| {
    on RunService.Heartbeat until life |dt| {
        character.Humanoid.Health += dt
    }
}

fn slow(player: Player) {
    let life = player.life() ?? return
    let humanoid = player.Character?.Humanoid ?? return
    humanoid.WalkSpeed = 8

    after(2) until life {
        humanoid.WalkSpeed = 16
    }
}
```

```rivet,avoid
on Players.PlayerAdded |player| {
    on player.CharacterAdded until player |body| {
        let character = body as? Character ?? return

        on RunService.Heartbeat until body |dt| {
            character.Humanoid.Health += dt
        }
    }
}
```

Anything that changes two players' saves, a trade, a gift or a stake, is one `trade`, with its checks inside it, and the players are told after it.

```rivet
fn gift(from: Player, to: Player, coins: int) -> bool {
    await Racer.trade(from, to, |giver, taker| {
        if giver.coins < coins {
            return
        }

        giver.coins -= coins
        taker.coins += coins
    })
}
```

```rivet,avoid
fn gift_by_hand(from: Player, to: Player, coins: int) {
    let giver = Racer.of(from) ?? return
    let taker = Racer.of(to) ?? return
    giver.coins -= coins
    taker.coins += coins
}
```

## Server and client

A client asks the server through a `server remote fn`, whose values the server checks before it runs; `@limit` caps how often.
What every client shows of the server's state is a `synced var`, and what one player's client shows of their own is a field of their `player struct`, which it reads as `Runner.mine`: the server changes it, and the screens follow.
A player in it, such as a party's members, is the `Player` itself, not their name and user id kept beside it to find them again.
A `client remote fn` is for something that happens to one player, or a moment everyone sees, never to copy state.
A client that needs the server's answer waits on a server remote that gives it back, several values as a tuple, `-> (bool, string)`: not a RemoteFunction set up by hand with `OnServerInvoke`.

```rivet
enum Stage {
    Waiting
    Racing(ends: Moment)
    Over(winner: string?)
}

synced var stage = Stage.Waiting

@limit(per_second: 4)
server remote fn boost(player: Player) {
    let runner = Runner.of(player) ?? return
    let now = Moment.now()

    if now < runner.boost_ready {
        return
    }

    runner.boost_ready = now + 5
}

client fn boost_text() -> string {
    if Moment.now() < Runner.mine.boost_ready { "Boost charging" } else { "Boost ready" }
}

fn start_race() {
    stage = .Racing(ends: Moment.now() + 90)
}
```

```rivet,avoid
client var stage = Stage.Waiting
client var boost_ready = true

client remote fn show_stage(now: Stage) {
    stage = now
}

client remote fn boosted(seconds: number) {
    boost_ready = false

    after(seconds) {
        boost_ready = true
    }
}

fn start_race() {
    show_stage.all(.Racing(ends: Moment.now() + 90))
}
```

A field sent many times a second says how fine it goes, `@sent(nearest: 1 / 256)`, and one the other side can do without says `@sent(never)`.
No second struct of whole numbers, and no pair of functions that turn one into the other.
What `rivet.act` moves needs no remote at all: the words stand at the fields of its `near` and `own`.

What both sides work out the same, such as the map a step walks on, is one top-level `let`, read by its name on both.
No second one for the client, and none handed through each function to say whose it is.

```rivet
struct Fence {
    at: Vector3
    high: number
}

fn built() -> [Fence] {
    [1, 2, 3].map(|i| Fence(at: Vector3(i * 20, 0, 0), high: 4))
}

let fences = built()

fn stops(from: Vector3, to: Vector3) -> bool {
    fences.any(|fence| from.X < fence.at.X and to.X >= fence.at.X and to.Y < fence.high)
}

client {
    for fence in fences {
        Part(Position: fence.at, Size: Vector3(1, fence.high * 2, 40), Anchored: true, Parent: workspace)
    }
}
```

```rivet,avoid
let fences = built()
client let my_fences = built()

fn stops(fences: [Fence], from: Vector3, to: Vector3) -> bool {
    fences.any(|fence| from.X < fence.at.X and to.X >= fence.at.X and to.Y < fence.high)
}
```

What only the server does in a step of `rivet.act`, such as launching a shell, stands in the step under `if at.server`, where it is called by its name.
No function handed in from outside, and no note left for another loop to find.
[Moving at once](guides/at-once.md) has a whole step.

How long something goes on, such as how long a bot keeps its head down, is an `Until` of `rivet.act`: `ducks.lasts(2)`, then `ducks.runs()`.
No step worked out with `RATE` and `math.floor`, and none compared with `<` here and `<=` there.

```rivet
use rivet.act.{Until}

struct Nerve {
    ducks: Until = Until()
}

fn feel(nerve: Nerve, shot_at: bool) -> bool {
    if shot_at {
        nerve.ducks.lasts(2)
    }

    nerve.ducks.runs()
}
```

```rivet,avoid
use rivet.act.{RATE}

struct Nerve {
    ducks: int = 0
}

fn feel(nerve: Nerve, tick: int, shot_at: bool) -> bool {
    if shot_at {
        nerve.ducks = tick + math.floor(2 * RATE)
    }

    tick < nerve.ducks
}
```

What belongs to one thing stands in the thing: a value the server alone needs is a field of its `kept`.
What one file or one screen keeps of each thing is a [`beside`](../framework/act.md#what-a-file-keeps-of-each-thing), which goes with the thing.
No map by its id, which nobody empties when it leaves.

`rivet.note`'s `tell(player, text)` and `tell.all(text)` put a line on a player's screen; `rivet.round`'s `wait_for_players` and `count_down` run a round's start.

## Tagged things

A thing placed in Studio, or made by the game, that has fields of its own and is found again is a `tag struct`.
Its fields are attributes every client can read.
One renamed says `@was(Pad)` above it and keeps its tag, rather than every part in Studio tagged again.

```rivet
tag struct Pad: BasePart {
    boost: number = 40
    uses: int = 0
}

on Pad.added |pad| {
    on pad.entered |player| {
        let root = player.Character?.HumanoidRootPart ?? return
        root.AssemblyLinearVelocity += pad.CFrame.LookVector * pad.boost
        pad.uses += 1
    }
}
```

```rivet,avoid
for pad in CollectionService.GetTagged("Pad") {
    let boost = pad.GetAttribute("Boost") as? number ?? 40
}
```

## Thousands of things

Bullets, sparks, enemies and cars are a plain `struct` in a list, by the thousand too: Rivet writes the fast Luau for it.
One `retain` steps them all: its function changes each on the way, and gives `false` for one that is done.

```rivet
struct Mote {
    at: Vector3
    drift: Vector3 = Vector3(0, 2, 0)
    age: number = 0
}

let motes: [Mote] = []

on RunService.Heartbeat |dt| {
    motes.retain(|mote| {
        mote.age += dt
        mote.at += mote.drift * dt
        mote.age < 4
    })
}
```

Where a squad, a target or a driver keeps one by name, it gets a field that says it is out, `fallen: bool = false`, set before its `return false`.

## Controls

What a player does is an `input struct`, written once for a keyboard and mouse, a gamepad and touch.
A control only a client's own screens hear is a `client input struct`.
Neither `UserInputService.InputBegan` nor a mouse's `Button1Down` is read for controls.

```rivet
input struct Moves {
    @keys(.Space, .ButtonA, touch: "Jump")
    leap: bool
}

on Moves.leap.Pressed |player| {
    let character = player.Character ?? return
    character.HumanoidRootPart.AssemblyLinearVelocity += Vector3(0, 60, 0)
}

client input struct Menu {
    @keys(.Tab, .ButtonSelect, touch: "Scores")
    scores: bool
}

client var scores_open = false

client {
    on Menu.scores.Pressed {
        scores_open = not scores_open
    }
}
```

```rivet,avoid
client {
    on UserInputService.InputBegan |input, typing| {
        if typing {
            return
        }

        if input.KeyCode == .Tab {
            scores_open = not scores_open
        }
    }
}
```

A control that aims, such as a click that throws at the point under the mouse, is an `Aim`.
Its press says where: the mouse on a computer, the middle of the screen on a gamepad, the tap on touch.
A mouse's `Hit` is where a mouse last was, which on a gamepad is nowhere the player looks.

```rivet
input struct Throwing {
    @keys(.MouseLeftButton, .ButtonR2)
    @limit(per_second: 4)
    throw: Aim
}

on Throwing.throw.Pressed |player, aim| {
    print("{player.Name} throws at {aim.at.X}, {aim.at.Z}")
}
```

```rivet,avoid
client input struct Throwing {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Throw")
    throw: bool
}

@limit(per_second: 4)
server remote fn throw_at(player: Player, at: Vector3) {
    print("{player.Name} throws at {at.X}, {at.Z}")
}

client {
    let mouse = Players.LocalPlayer!.GetMouse() ?? return

    on Throwing.throw.Pressed {
        throw_at(mouse.Hit.Position)
    }
}
```

The server hears the press itself, so there is no remote to write: `@limit` goes on the action, and a stop in its handler names the player and the press, with where they aimed.
Only a press the client decides on first, such as one that does nothing while the client's own shop is open, is an `Aim` in a `client input struct` whose handler sends `aim.at` to a remote:

```rivet
client input struct Building {
    @keys(.MouseLeftButton, .ButtonR2)
    tower: Aim
}

client var shop_open = false

@limit(per_second: 4)
server remote fn build_tower(player: Player, at: Vector3) {
    print("{player.Name} builds at {at.X}, {at.Z}")
}

client {
    on Building.tower.Pressed |aim| {
        if not shop_open {
            build_tower(aim.at)
        }
    }
}
```

A head or hand in VR is a `CFrame` in an `input struct`, with `@track` and `@reach`, and the server reads `Hands.of(player).right`.
Don't read `VRService:GetUserCFrame` and send it through a remote of your own: the server then checks nothing, a press races the hand, and a player without a headset has no hands.
`vr:` gives an action its headset button.

```rivet
input struct Hands {
    @track(.RightHand)
    @reach(4)
    right: CFrame

    @keys(.MouseLeftButton, .ButtonR2, vr: .ButtonR1, touch: "Grab")
    grab: bool
}

on Hands.grab.Pressed |player| {
    print("{player.Name} grabs at {Hands.of(player).right.Position.Y}")
}
```

```rivet,avoid
client {
    on RunService.RenderStepped {
        let hand = VRService.GetUserCFrame(.RightHand)
        send_hand(workspace.CurrentCamera!.CFrame * hand)
    }
}
```

## Music

Music that plays during the game is a `Tune`, and the game only says how tense it is or names the moment: `set_tense(speed / 200)`, `play_music(WON, comes: .OnBeat)`.
When it changes and how long it fades is the library's.
No `Sound` with `Looped` and no volume tweened by hand.

```rivet
use rivet.music.{Layer, Tune, play_music, set_tense}

asset struct Songs {
    @id(1837879082)
    pads: Sound

    @id(1837879083)
    with_drums: Sound
}

client let RACE = Tune(
    layers: [Layer(file: Songs.pads), Layer(file: Songs.with_drums, from: 0.4)],
    bpm: 120,
    bars: 16,
    starts: 0.15,
)

client {
    play_music(RACE)
}

client fn drives(speed: number) {
    set_tense(speed / 200)
}
```

```luau,beside
local pads = SoundService.Pads
local withDrums = SoundService.WithDrums
pads:Play()
withDrums:Play()

local function drives(speed: number)
	local fast = speed / 200 >= 0.4
	TweenService:Create(pads, TweenInfo.new(0.5), { Volume = if fast then 0 else 1 }):Play()
	TweenService:Create(withDrums, TweenInfo.new(0.5), { Volume = if fast then 1 else 0 }):Play()
end
```

[Music while you play](guides/music.md) says how the files are cut.

## Animations and sounds

Every animation and sound is named once, by its id, in an `asset struct`, and played by name.

```rivet
asset struct Chimes {
    @id(9120972444, volume: 0.4, range: 40)
    ding: Sound
}

fn chime(at: BasePart) {
    Chimes.of(at).ding.Play()
}
```

```rivet,avoid
let ding = Sound(SoundId: "rbxassetid://9120972444", Volume: 0.4, Parent: part)
ding.Play()
```

A sound played again before it ends is heard twice, so a quick swing, step or shot is played as it is, not cloned by hand into a new `Sound` each time.

An image is named the same way, an `Image` field, and shown by name.

```rivet
asset struct Look {
    @id(86471768414552)
    coin: Image
}

client fn coin_icon(hud: ScreenGui) -> ImageLabel {
    ImageLabel(Image: Look.coin, Parent: hud)
}
```

```rivet,avoid
let coin = ImageLabel(Image: "rbxassetid://86471768414552", Parent: hud)
```

A sound or an image the game has as a file is named by that file, `@file("sounds/ding.ogg")`, and `rivet assets` uploads it; nobody uploads it by hand and copies its number.

A model is a field too, and its parts and points are read by the names its file gives them.
The muzzle is an empty in Blender, not a `Vector3` typed into the code, and when the magazine clicks is a moment of the animation, not a number copied from it.

```rivet,piece
asset struct Armory {
    @file("art/carbine.glb")
    gun: Model

    @file("art/carbine.glb")
    reload: Animation
}

fn muzzle_of(gun: Armory.gun) -> Vector3 {
    gun.Body.Muzzle.WorldPosition
}

fn is_mag_out(since: number) -> bool {
    since >= Armory.reload.moments.mag_out
}
```

```rivet,avoid
let MUZZLE = Vector3(0, 0.5, -3.5)
let MAG_OUT = 0.33

fn muzzle_of(gun: Carbine) -> Vector3 {
    gun.Body.CFrame * MUZZLE
}

fn is_mag_out(since: number) -> bool {
    since >= MAG_OUT
}
```

A character's own walk, run and idle are an `asset struct` that says it is `Moves`, given with `Heavy.animate(body) until log`, not a fork of Roblox's `Animate` script or its values changed by hand.

```rivet
asset struct Heavy: Moves {
    @id(616168032)
    walk: Animation

    @id(616163682)
    run: Animation
}

fn carry(body: Character, log: Part) {
    Heavy.animate(body) until log
}
```

## What a hit shows

A hit is said once, as an `Effect`, and `show` lets its particles, its light, its sound and its shake happen in one frame.
Nothing is made, timed and destroyed by hand where it happens.

```rivet
use rivet.effect.{Effect, Flare, show, sparks}

client let PARRIED = Effect(matters: .Much, bursts: [sparks(40)], flare: Flare(lasts: 0.12), shake: 0.8)

client fn parried(at: Vector3) {
    show(PARRIED, at)
}
```

```rivet,avoid
client fn parried(at: Vector3) {
    let flash = Part(Position: at, Transparency: 1, Anchored: true, CanCollide: false, Parent: workspace)
    PointLight(Brightness: 4, Parent: flash)
    ParticleEmitter(Rate: 0, Parent: flash).Emit(40)

    after(0.6) {
        flash.Destroy()
    }
}
```

## The camera

A camera of the game's own is `rivet.camera`: each view a function that says the `View` it wants now or `nil`, and one list that ranks them.
Never set `camera.CFrame` in several places, and never by `if`s in one long function: that cuts, and ends in walls.

```rivet
use rivet.camera.{View, Views}

client fn above_the_field(_: number) -> View? {
    View(from: Vector3(0, 60, 40), way: CFrame.Angles(-1, 0, 0), through: true)
}

client let views = Views(rules: [("field", above_the_field)])

client {
    on RunService.PreRender |dt| {
        views.draw(dt)
    }
}
```

## A number with several causes

A number that two causes or more meet in, and that one of them leaves again, is worked out from what holds now, with `rivet.causes`.
Never change the field and change it back: that leaves a rest behind, and the tooltip needs a sum of its own.
A number with one cause stays a plain field.
[The guide](guides/causes.md) has the rest.

```rivet
use rivet.causes.{Cause, Causes, Change}

enum Trait {
    Pace
}

let TRAITS: Causes[Trait] = Causes(all: || [
    Cause(name: "Boots", changes: [Change(of: .Pace, share: 0.1)]),
    Cause(name: "Mud", changes: [Change(of: .Pace, times: 0.7)]),
])

fn walking_pace(holds: [int]) -> number {
    TRAITS.total(holds, .Pace, 16)
}
```

```rivet,avoid
on mud.entered |player, stay| {
    pace *= 0.7
    on stay.ended { pace /= 0.7 }
}
```

## Screens

A screen is written once, as a tree of Instances whose properties read the game's state; when what they read changes, they are set again, whatever name holds it: `tag(foe)` shows its foe's health.
An `if` in the tree is made again when its answer changes, and a `for` makes the rows that are new, so what they read may be set as often as you like.
Write the tree, never a handler that sets `.Text`.

```rivet
client var picked = Weapon.Blaster

client fn stage_text() -> string {
    match stage {
        Waiting => "Waiting for players"
        Racing(ends) => "{clock_to(ends)} left"
        Over(winner) => "{winner ?? "Nobody"} wins"
    }
}

client fn weapon_button(weapon: Weapon) -> TextButton {
    let button = TextButton(
        Text: "{weapon}",
        Size: UDim2(0, 120, 0, 40),
        BackgroundColor3: if picked == weapon { Color3.fromRGB(250, 200, 60) } else { Color3.fromRGB(40, 40, 48) },
    )

    on button.Activated {
        picked = weapon
    }

    button
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Race", ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: stage_text(), Size: UDim2(0, 300, 0, 36), Visible: not scores_open)
        TextLabel(Text: boost_text())

        Frame(Size: UDim2(0, 400, 0, 40), Position: UDim2(0, 0, 1, -40)) {
            UIListLayout(FillDirection: .Horizontal)

            for weapon in Weapon.cases {
                weapon_button(weapon)
            }
        }
    }
}
```

```rivet,avoid
client {
    let label = TextLabel(Text: "Waiting for players", Parent: gui)

    on RunService.RenderStepped {
        label.Text = stage_text()
    }
}
```

A screen for each device reads `UserInputService.PreferredInput`, which it follows too, and takes `fit()`, `room()` and `finger()` from `rivet.window`.
What opens over the game is its `Window`, not an `Enabled` with the mouse and the keys set by hand ([a bag](guides/screens.md#a-bag-with-a-mouse-a-finger-or-a-gamepad)).

A label, button or panel written many times is a function that gives it, called with what it shows: `label("{coins} coins")` follows `coins` as the label written in place would, and a `let` in the function follows what it read.

## Text for players

Text with tags is a `Rich`: Rivet checks its tags and escapes what goes in it, and a label given one turns `RichText` on.
A count, a price or a place is written by `rivet.text`, never by hand.
What a player typed goes through `filtered(player, text)` of `rivet.typed` before others see it.

```rivet
-- shown.rivet
use rivet.text.{short, count, ordinal}

pub let SHOWN_GOLD = Color3.fromRGB(255, 206, 84)

pub fn hatch_line(player: Player, odds: int) -> Rich {
    "<b>{player.DisplayName}</b> hatched <font color={SHOWN_GOLD}>a Phoenix</font>, 1 in {odds}"
}

pub fn basket_line(eggs: int, price: int) -> Rich {
    "{count(eggs, "egg")}, a bigger basket <b>{short(price)}</b>"
}

pub fn place_line(place: int, name: string) -> string {
    "{ordinal(place)} {name}"
}
```

```rivet,avoid
fn hatch_line(player: Player, odds: int) -> string {
    let (name, _) = string.gsub(player.DisplayName, "<", "&lt;")
    "<b>" + name + "</b> hatched a Phoenix, 1 in {odds}"
}

fn basket_line(eggs: int) -> string {
    if eggs == 1 { "1 egg" } else { "{eggs} eggs" }
}
```

A game in more than one language writes its lines in a `text` block, each language in a block of the same lines, and passes the line, not its text: a client shows it in its own player's language, and a client remote in the language of the player it goes to.
A table of strings per language, looked up by `LocaleId`, is the Luau way.

```rivet
-- lines.rivet
use rivet.text.{count}

pub text Lines in English {
    Basket(eggs: int) => "Your basket holds <b>{count(eggs, "egg")}</b>"
}

text Lines in Spanish {
    Basket(eggs) => "Tu cesta lleva <b>{count(eggs, "huevo", "huevos")}</b>"
}
```

```rivet,avoid
fn basket_line(player: Player, eggs: int) -> string {
    if string.sub(player.LocaleId, 1, 2) == "es" {
        "Tu cesta lleva {eggs} huevos"
    } else {
        "Your basket holds {eggs} eggs"
    }
}
```

## Errors

A step that can fail in a way the caller should handle gives a `Result`, with an enum for why.
`try` passes the error up; `match` handles each case; `??` gives a value instead.
A Roblox call that can fail is caught with `catch`, or `try` in a function that gives a `Result[T, string]`.

```rivet
enum BuyError {
    TooPoor
    SoldOut

    fn why(self) -> string {
        match self {
            TooPoor => "not enough coins"
            SoldOut => "none left"
        }
    }
}

fn buy(coins: int, price: int, left: int) -> Result[int, BuyError] {
    if left == 0 {
        return Err(.SoldOut)
    }

    if coins < price {
        return Err(.TooPoor)
    }

    Ok(coins - price)
}

match buy(30, 40, 2) {
    Ok(change) => print("bought, {change} left")
    Err(e) => print("not bought: {e.why()}")
}

fn shown_name(id: User) -> string {
    catch await Players.GetNameFromUserIdAsync(id) ?? "someone"
}
```

```rivet,avoid
fn buy(coins: int, price: int, left: int) -> int {
    if left == 0 or coins < price {
        return -1
    }

    coins - price
}
```

What must always hold, and stops the game when it doesn't because the code itself is wrong, is an `assert`, not an `if` with an `error` inside.

```rivet
fn share_of(pot: int, players: int) -> int {
    assert(players > 0, "a pot is shared by someone")
    pot // players
}
```

```rivet,avoid
fn share_of(pot: int, players: int) -> int {
    if players <= 0 {
        error("a pot is shared by someone")
    }

    pot // players
}
```

Whoever thinks, moves or is drawn once a step or a frame goes through `each`, not a `for`: an error in one ends that one's turn, and the next has theirs.
In a `for`, everybody after the one that failed stands still.

```rivet
use rivet.each.{each}

struct Patroller {
    post: Vector3
    at: Vector3 = Vector3.zero
}

let patrollers = [Patroller(post: Vector3(8, 0, 0)), Patroller(post: Vector3(0, 0, 8))]

on RunService.Heartbeat |dt| {
    each(patrollers, |one| {
        one.at = one.at.Lerp(one.post, math.min(dt, 1))
    })
}
```

```rivet,avoid
struct Patroller {
    post: Vector3
    at: Vector3 = Vector3.zero
}

let patrollers = [Patroller(post: Vector3(8, 0, 0)), Patroller(post: Vector3(0, 0, 8))]

on RunService.Heartbeat |dt| {
    for one in patrollers {
        one.at = one.at.Lerp(one.post, math.min(dt, 1))
    }
}
```

## Speed

Write the plain form first.
Don't copy a field into a local to read it faster, keep one list per field, or write a loop out by hand: the compiler reads a field once while nothing could change it, removes the checks it proves never fire, writes a struct as an array, and a list whose items nobody else holds as one list per field.
`rivet profile` names the lines that are slow, in Rivet's names.

## Studio plugins

A tool for Studio is a Rivet folder with `[plugin]` in its `rivet.toml`, built and tested as a game is, not a Luau plugin kept beside the game.
Its logic sits in functions its tests call off Roblox; its button handlers only read the selection, call them and record one undo step.
`examples/tidy` is one.

## What is built in Studio

A map, a model to clone or a screen laid out by hand is built in Studio and kept in `place/` with Rivet's Keep button, not made by code that sets each part's properties, and not left only in the owner's place.
Code that makes many of a thing clones the kept one.

## Files

A game of more than a few hundred lines is split by part: the rules, the world, the round, the screens.
`pub` only what another file uses.
`main.rivet` runs last and starts the game.
Shared numbers and colours sit in one file the others `use`.

A type has the name its own file reads best with, `Way` or `Hit`, and gives way to no other file's, Rivet's framework included.
The file that uses both calls the other's another way, `use rivet.moves.{Way as BladeWay}`; the rest never hear of it.
Without two of a name, keep the name its file gave: `as` for a shorter word hides what a reader would search for.

Luau a game still keeps is started from `main.rivet`, `use "@game/ServerScriptService/RoundHandler"`, not by a Script of its own in `place/` that requires it: the game then starts from Rivet's module, as every check on Roblox starts it.

A kept Luau module the game calls is used by its path alone, `use "@game/ServerScriptService/RoundHandler" as rounds`, so its calls are checked against the Luau's own types, which stay in the Luau: a value Rivet can't read gets its type there, `:: Part`, not a block of its types written again in Rivet.
The block, `use "@game/..." as shop { fn open(player: Player) }`, is for a module the game's folder doesn't hold.

## Tests

A test sits in the file of what it checks, and reads as the game does: `join` plays a player, a remote is called with the player first, `await task.wait` moves the clock, and a `client remote fn` that gives back a value reads what a player's screen has.
In a test, `!` is right: a `nil` is a failure.

```rivet
test("a finish pays ten coins") {
    let ana = await join("Ana")
    finish(ana)
    expect(Racer.of(ana)!.coins == 10)
    expect(Runner.of(ana)!.laps == 1)
}

test("the top catch is the biggest") {
    let top = top_catch([Catch(who: "Ana", fish: 2), Catch(who: "Bo", fish: 5)])
    expect(top!.who == "Bo")
}
```

A check that several tests share is a `test fn` with its `expect`s in it, never a function that gives back a string or a bool for each test to compare: a failure then names the line and both values.
A test of the rules alone begins with `empty: true`, never with lines that clear away what the game made.

```rivet
test fn all_weigh(catches: [Catch], at_least: int) {
    for one in catches {
        expect(one.fish >= at_least)
    }
}

test("the top catches weigh most", empty: true) {
    all_weigh([Catch(who: "Bo", fish: 5), Catch(who: "Cy", fish: 4)], 4)
}
```

A screen with states, a lot with no bids and one with a leader, is a `client fn` with a `story` for each state, never a state reached by playing to it, nor a test place with the values set by hand.
A story sets what the screen reads, then calls it.

```rivet
synced var catches: [Catch] = []

client fn catch_card() -> Frame {
    Frame(Size: UDim2(0, 200, 0, 60)) {
        TextLabel(Text: "{catches.len()} fish")
    }
}

story("a card with two fish") {
    catches = [Catch(who: "Ana", fish: 2), Catch(who: "Bo", fish: 5)]
    catch_card()
}
```

A bench sits beside the test of what it times, never a script that reads `os.clock()` before and after a loop.
Set up before `measure`, and use what the timed lines give in an `expect`, so the time is of work the game keeps.

```rivet
bench("the top catch of 1,000") {
    let catches: [Catch] = []

    for i in 1..1000 {
        catches.push(Catch(who: "Ana", fish: i % 7))
    }

    measure {
        expect(top_catch(catches)!.fish == 6)
    }
}
```
