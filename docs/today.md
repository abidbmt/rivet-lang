# What Rivet has today

Every form of Rivet, each as a few lines of code that run today. Under each is where it is taught. Find one by its name with the page's search, or read down the list to see what the language consists of.

What people look for and don't find, with what to write instead, is in [What Rivet can't do yet](not-yet.md). Forms that are planned and don't run yet are in [Every form, under Planned](../language.md#planned). What was changed, and when, is in [What changed](changed/README.md).

## Values

Every rule: [Lines](../language.md#lines), [Values and names](../language.md#values-and-names), [Operators](../language.md#operators), [Types](../language.md#types).

### Names: `let` and `var`

`let` never changes, `var` can. [Names](tour/01-first-script.md#names)

```rivet,new
let price = 25
var coins = 100
coins -= price
```

### Strings with values in them

A string shows what is between `{ }`. [Strings](tour/01-first-script.md#strings)

```rivet,new
let coins = 40
let line = "You have {coins} coins"

let sign = """
    Welcome!
    A lamp costs {coins // 2}
    """
```

### `int` and `number`

A whole number stays whole; `//` divides without a rest. [Whole numbers and numbers](tour/02-values.md#whole-numbers-and-numbers)

```rivet,new
let each: int = 7 // 2
let half: number = 7 / 2
let near: int = math.round(3.6)
```

### A type of its own

`Coins` and `Gems` are both ints, and never pass for each other. [Types](../language.md#types)

```rivet,new
type Coins: int
type Gems: int

let purse: Coins = 100
let gems = (purse // 10) as Gems
```

### A short name for a long type

[Writing a type down](tour/02-values.md#writing-a-type-down)

```rivet,new
type Scores = [string: int]

let best: Scores = ["Ana": 9]
```

### Text to a number

`nil` when the text holds none. [Strings to numbers](tour/02-values.md#strings-to-numbers)

```rivet,new
let amount = int.parse("250") ?? 0
let speed = number.parse("2.5") ?? 1.0
```

### Comments

`--` above a declaration is what the editor shows for it. [Comments and lines](tour/01-first-script.md#comments-and-lines)

```rivet,new
-- What a lamp costs, in coins.
let LAMP = 25
```

## Functions

Every rule: [Functions](../language.md#functions).

### `fn`

The last line is what it gives back. [Functions](tour/03-functions.md)

```rivet,new
fn damage(base: int, bonus: int) -> int {
    if bonus < 0 {
        return base
    }

    base + bonus
}
```

### Defaults and named values

[Defaults and named values](tour/03-functions.md#defaults-and-named-values)

```rivet,new
fn ring(count: int, radius: number = 10) -> string {
    "{count} at {radius}"
}

let near = ring(8)
let far = ring(8, radius: 40)
```

### Any number of values

[Any number of values](tour/03-functions.md#any-number-of-values)

```rivet,new
fn total(prices: int...) -> int {
    var sum = 0

    for price in prices {
        sum += price
    }

    sum
}

let basket = total(5, 10, 25)
```

### Function values

`|x| ...` is a function with no name. [Function values](tour/03-functions.md#function-values)

```rivet,new
let double = |n: int| n * 2
let prices = [5, 10].map(|price| price * 2)
```

### Several values back

A tuple holds a few values, and `let (a, b)` takes them apart. [Tuples](tour/08-collections.md#tuples)

```rivet,new
fn split(coins: int) -> (int, int) {
    (coins // 100, coins % 100)
}

let (gold, silver) = split(250)
```

### Functions for any type

[Generic functions](tour/03-functions.md#generic-functions)

```rivet,new
fn last[T](items: [T]) -> T? {
    if items.len() == 0 { nil } else { items[items.len()] }
}

let newest = last(["Ana", "Bo"]) ?? "nobody"
```

### A function given a block

The lines after the call are its last parameter, `at`. [A function that lasts](guides/lifetimes.md#a-function-that-lasts)

```rivet,new
fn each_wave(count: int, at: block(int)) {
    for wave in 1..count {
        await at(wave)
        await task.wait(5)
    }
}

spawn {
    await each_wave(3) |wave| {
        print("wave {wave}")
    }
}
```

## Choices and loops

Every rule: [Control flow](../language.md#control-flow).

### `if`

It gives a value too. [if](tour/04-control-flow.md#if)

```rivet,new
let coins = 40

if coins > 30 {
    print("rich")
} else {
    print("saving up")
}

let title = if coins > 30 { "Baron" } else { "Digger" }
```

### `match`

Every case has an arm, or Rivet says which is missing. [match](tour/04-control-flow.md#match)

```rivet,new
let streak = 3

let line = match streak {
    0 => "Start a streak!"
    1 | 2 => "Warming up"
    _ => "On fire"
}
```

### Loops

`1..3` counts both ends. [Loops](tour/04-control-flow.md#loops)

```rivet,new
for i in 1..3 {
    print(i)
}

var fuel = 3

while fuel > 0 {
    fuel -= 1
}

loop {
    fuel += 1
    if fuel == 5 { break }
}
```

### Leaving an outer loop

[Loops](tour/04-control-flow.md#loops)

```rivet,new
rows: for row in [[1, 2], [0, 4]] {
    for cell in row {
        if cell == 0 { break rows }
        print(cell)
    }
}
```

## Values that may be missing

Every rule: [Optional values and maps](../language.md#optional-values-and-maps).

### `T?` and `??`

`??` says what to use instead of `nil`, or leaves. [?? gives a value instead](tour/07-nil.md#gives-a-value-instead)

```rivet,new
let ages: [string: int] = ["Ana": 9]
let age = ages["Bo"] ?? 0

fn next_age(name: string) -> int {
    let now = ages[name] ?? return 0
    now + 1
}
```

### `if let`

Runs with the value when it is there. [if let](tour/07-nil.md#if-let)

```rivet,new
if let map = workspace.FindFirstChild("Map") {
    print("playing on {map.Name}")
}
```

### `?.` and `!`

`?.` goes on only when it is there; `!` says it surely is, or stops with the line. [! when you know better](tour/07-nil.md#when-you-know-better)

```rivet,new
let camera = workspace.CurrentCamera
let at = camera?.CFrame.Position
let sure = camera!
```

## Lists, maps and sets

Every rule: [Lists](../language.md#lists), [Sets](../language.md#sets).

### Lists

Counted from 1, and never holding `nil`. [Lists](tour/08-collections.md#lists)

```rivet,new
let names = ["Ana", "Bo"]
names.push("Cy")
let first = names[1]
let some = names[2..3]
names.sort(|a, b| a > b)
print(names.join(", "))
```

### Looking through a list

[Lists](tour/08-collections.md#lists)

```rivet,new
let prices = [5, 40, 25]
let cheap = prices.filter(|p| p < 30)
let dear = prices.find(|p| p > 30) ?? 0
let has = prices.contains(25)

for (place, price) in prices.enumerate() {
    print("{place}. {price}")
}
```

### Maps

A missing count starts at 0. [Maps](tour/08-collections.md#maps)

```rivet,new
let kills: [string: int] = [:]
kills["Ana"] += 1

for (name, count) in kills {
    print("{name}: {count}")
}

kills.remove("Ana")
```

### Sets

Each value once. [Sets](tour/08-collections.md#sets)

```rivet,new
let visited: Set[string] = Set([])
visited.add("cave")
print(visited.has("cave"))
```

### The pieces of a text

Every match of a pattern, and each capture by its name. [The pieces of a text](tour/08-collections.md#the-pieces-of-a-text)

```rivet,new
for (kind, count) in string.gmatch("goblin x12, ogre x2", "(%a+) x(%d+)") {
    print("{count} of {kind}")
}
```

## Structs

Every rule: [Structs](../language.md#structs).

### `struct`

Fields with types, some with a default. [Structs](tour/05-structs.md)

```rivet,new
struct Enemy {
    name: string
    health: int = 100

    fn hurt(self, amount: int) {
        self.health = math.max(self.health - amount, 0)
    }
}

let slime = Enemy(name: "Slime")
slime.hurt(30)
```

### A field of its own file

`@private` before a field: only the struct's own file reads it or sets it. [Methods](tour/05-structs.md#methods)

```rivet,new
struct Fuel {
    @private
    litres: number = 0

    fn fill(self, litres: number) {
        self.litres = math.min(self.litres + litres, 50)
    }
}

let tank = Fuel()
tank.fill(80)
```

### `value struct`

The same when its values are the same, so it can be a map's key. [Value structs](tour/05-structs.md#value-structs)

```rivet,new
value struct Tile {
    x: int
    y: int
}

let owners: [Tile: string] = [Tile(x: 1, y: 2): "Ana"]
print(owners[Tile(x: 1, y: 2)] ?? "nobody")
```

### Taking a struct apart

[Taking a struct apart](tour/05-structs.md#taking-a-struct-apart)

```rivet,new
value struct Tile {
    x: int
    y: int
}

let Tile(x, y: row) = Tile(x: 4, y: 7)
print("{x}, {row}")
```

### `trait`

What several structs can all do. [Traits](tour/05-structs.md#traits)

```rivet,new
trait Priced {
    fn price(self) -> int
}

struct Ware: Priced {
    cost: int

    fn price(self) -> int {
        self.cost
    }
}

fn total[T: Priced](items: [T]) -> int {
    var sum = 0

    for item in items {
        sum += item.price()
    }

    sum
}
```

### Structs for any type

[Generic structs](tour/05-structs.md#generic-structs)

```rivet,new
struct Queue[T] {
    items: [T] = []

    fn add(self, item: T) {
        self.items.push(item)
    }
}

let waiting: Queue[string] = Queue()
waiting.add("Ana")
```

### Operators of your own

[Operators](tour/05-structs.md#operators)

```rivet,new
value struct Money {
    coins: int

    fn +(self, other: Money) -> Money {
        Money(coins: self.coins + other.coins)
    }
}

let purse = Money(coins: 5) + Money(coins: 10)
```

### Your own thing in a `for`

[Walking a struct with for](tour/05-structs.md#walking-a-struct-with-for)

```rivet,new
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

## Enums

Every rule: [Enums and match](../language.md#enums-and-match).

### `enum`

One of a few cases, each with what only it needs. [Cases that carry values](tour/06-enums.md#cases-that-carry-values)

```rivet,new
enum Goal {
    Walking
    Hitting(wall: string, swings: int)
}

let goal = Goal.Hitting(wall: "gate", swings: 3)

match goal {
    Walking => print("on the way")
    Hitting(wall, swings) => print("{swings} at the {wall}")
}
```

### Every case

[Every case](tour/06-enums.md#every-case)

```rivet,new
enum Ore {
    Coal
    Gold

    fn worth(self) -> int {
        match self {
            Coal => 1
            Gold => 25
        }
    }
}

for ore in Ore.cases {
    print("{ore}: {ore.worth()}")
}
```

### States that go somewhere

A case says what may come after it, and a wrong move is an error. [States that go somewhere](tour/06-enums.md#states-that-go-somewhere)

```rivet,new
enum Door {
    Shut -> Open
    Open(since: Moment) -> Shut
}

var door = Door.Shut

fn push() {
    match door {
        Shut => door = .Open(since: Moment.now())
        Open(_) => door = .Shut
    }
}
```

## Errors

Every rule: [Errors](../language.md#errors).

### `Result` and `try`

A function that can fail says how, and `try` passes the failure up. [try passes it on](tour/09-results.md#try-passes-it-on)

```rivet,new
enum BuyError {
    TooPoor
    SoldOut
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
```

### Roblox calls that fail

`catch` gives the error as a value. [Roblox calls that fail](tour/09-results.md#roblox-calls-that-fail)

```rivet,new
fn name_of(id: User) -> string {
    match catch await Players.GetNameFromUserIdAsync(id) {
        Ok(name) => name
        Err(message) => {
            warn(message)
            "someone"
        }
    }
}
```

### Stopping on purpose

[Stopping on purpose](tour/09-results.md#stopping-on-purpose)

```rivet,new
fn share(coins: int, players: int) -> int {
    assert(players > 0, "nobody to share with")
    if coins < 0 { error("a debt can't be shared") }
    coins // players
}
```

## The world

Every rule: [Roblox](../language.md#roblox), [Built in Studio](../language.md#built-in-studio).

### Making an Instance

Its properties in one place, and `.Neon` for an enum item. [Making an Instance](tour/10-instances.md#making-an-instance)

```rivet,new
let coin = Part(
    Name: "Coin",
    Shape: .Cylinder,
    Material: .Neon,
    Position: Vector3(0, 3, 0),
    Anchored: true,
    Parent: workspace,
)
```

### Children in a block

[Children in a block](tour/10-instances.md#children-in-a-block)

```rivet,new
let crate = Model(Name: "Crate", Parent: workspace) {
    let lid = Part(Name: "Lid", Size: Vector3(4, 1, 4), Anchored: true)
    Part(Name: "Box", Size: Vector3(4, 3, 4), Anchored: true)
    crate.PrimaryPart = lid
}
```

### What a model holds

Written once as a type, then every child is known. [Types for your own models](tour/10-instances.md#types-for-your-own-models)

```rivet,new
type Chest = Model {
    Lid: BasePart
    Glow: PointLight?
}

if let chest = workspace.FindFirstChild("Chest") as? Chest {
    chest.Lid.Transparency = 0.5
    chest.Glow?.Destroy()
}
```

### Asking what something is

[What may be nil](tour/10-instances.md#what-may-be-nil)

```rivet,new
for thing in workspace.GetChildren() {
    if thing is BasePart {
        print("{thing.Name} is a part")
    }

    let light = thing as? PointLight ?? continue
    light.Enabled = false
}
```

### Your own methods on Roblox's classes

In every file of the game, for the class and each class that is one. [Roblox](../language.md#roblox)

```rivet,new
impl BasePart {
    fn drop(self, studs: number) {
        self.Position -= Vector3(0, studs, 0)
    }
}

let crate = Part(Position: Vector3(0, 20, 0), Anchored: true, Parent: workspace)
crate.drop(5)
```

## Events and time

Every rule: [Game forms](../language.md#game-forms), [Waiting and lifetimes](../language.md#waiting-and-lifetimes), [The clock](../language.md#the-clock).

### `on`

Runs each time an event fires. [on](tour/11-events.md#on)

```rivet,new
on workspace.ChildAdded |child| {
    print("{child.Name} arrived")
}
```

### Timers: `after` and `every`

[Timers](tour/11-events.md#timers)

```rivet,new
after(5) {
    print("five seconds in")
}

every(60) {
    print("another minute")
}
```

### `await` and `spawn`

What waits says `await`, and `spawn` lets the lines below go on. [Waiting](tour/11-events.md#waiting)

```rivet,new
spawn {
    await task.wait(3)
    print("three seconds later")
}

print("this comes first")
```

### Waiting for what isn't there yet

[Waiting for what isn't there yet](tour/11-events.md#waiting-for-what-isnt-there-yet)

```rivet,new
type Lamp = Model {
    Bulb: BasePart
}

on workspace.ChildAdded |child| {
    let lamp = await child as? Lamp ?? return
    lamp.Bulb.Material = .Neon
}
```

### Events of your own

[Events of your own](tour/11-events.md#events-of-your-own)

```rivet,new
event fn scored(player: Player, points: int)

on scored |player, points| {
    print("{player.Name} +{points}")
}

on Players.entered |player| {
    scored(player, 3)
}
```

### `Moment`

A time the server and every client agree on. [A countdown everyone sees](guides/screens.md#a-countdown-everyone-sees)

```rivet,new
synced var ends = Moment.now()

fn start() {
    ends = Moment.now() + 180
}

fn over() -> bool {
    Moment.now() >= ends
}
```

## Cleaning up

Every rule: [Waiting and lifetimes](../language.md#waiting-and-lifetimes).

### `until`

Ends with the Instance it names, with nothing to disconnect. [until an Instance](guides/lifetimes.md#until-an-instance)

```rivet,new
fn glow(lamp: Part) {
    let light = PointLight(Parent: lamp) until lamp

    on RunService.Heartbeat until lamp {
        light.Brightness = 1 + math.sin(time() * 4)
    }
}
```

### `Lifetime`

One that your code ends. [A Lifetime](guides/lifetimes.md#a-lifetime)

```rivet,new
let round = Lifetime()

every(1) until round {
    print("tick")
}

after(60) {
    round.end()
}
```

### `until` a state

Ends when the state moves on. [until a state](guides/lifetimes.md#until-a-state)

```rivet,new
enum Door {
    Shut -> Open
    Open -> Shut
}

var door = Door.Shut

fn open() {
    if door == .Shut {
        door = .Open

        after(5) until door {
            door = .Shut
        }
    }
}
```

### `defer`

Runs when the block it is in ends, however it ends. [defer](guides/lifetimes.md#defer)

```rivet,new
fn shield(body: Model) {
    let bubble = ForceField(Parent: body)

    defer {
        bubble.Destroy()
    }

    await task.wait(10)
}
```

## Server and client

Every rule: [Server and client](../language.md#server-and-client).

### Which side code runs on

The server, unless it says `client`. [Which side](tour/12-server-client.md#which-side)

```rivet,new
print("on the server")

client {
    print("on each player's own device")
}

client fn hum() {
    print("only a client can call this")
}
```

### A client asks the server

Called as any function; its values are checked before it runs. [A client asks the server](guides/remotes.md#a-client-asks-the-server)

```rivet,new
@limit(per_second: 4)
server remote fn wave(player: Player, at: Vector3) {
    print("{player.Name} waves at {at.X}")
}

client {
    wave(Vector3(0, 0, 10))
}
```

### The server tells clients

[The server tells clients](guides/remotes.md#the-server-tells-clients)

```rivet,new
client remote fn show(text: string) {
    print(text)
}

on Players.entered |player| {
    show(player, "Welcome!")
    show.all("{player.Name} is here")
}
```

### An ask that gets an answer

[An ask that gets an answer](guides/remotes.md#an-ask-that-gets-an-answer)

```rivet,new
server remote fn open_chest(player: Player) -> int {
    print("{player.Name} opens it")
    math.random(1, 100)
}

client {
    let coins = await open_chest()
    print("{coins} coins")
}
```

### `synced var`

The server sets it, and every client reads it. [Synced state](guides/synced.md)

```rivet,new
synced var round = 1

every(60) {
    round += 1
}

client {
    TextLabel(Text: "Round {round}")
}
```

### `@latest`

For a value that changes every frame, where only the newest matters. [State that only needs its newest value](guides/remotes.md#state-that-only-needs-its-newest-value)

```rivet,new
@latest
client remote fn show_wind(wind: Vector3) {
    workspace.GlobalWind = wind
}
```

### `@sent`

How fine a field is sent, or that it never is. The sender's own value stays whole. [How fine a number goes](guides/remotes.md#how-fine-a-number-goes)

```rivet,new
struct Kite {
    @sent(nearest: 1 / 256)
    at: Vector3

    @sent(never)
    pulled: Vector3 = Vector3(0, 0, 0)
}

client remote fn show_kite(kite: Kite) {
    print(kite.at)
}
```

## Players

Every rule: [Players](../language.md#players), [Saved data](../language.md#saved-data).

### Joining and leaving

`entered` runs once they can play, and `stay` ends as they leave. [Waiting for players](guides/players.md#waiting-for-players)

```rivet,new
on Players.entered |player, stay| {
    print("{player.Name}, one of {Players.playing().len()}")

    on stay.ended {
        print("{player.Name} left")
    }
}
```

### One life

`life` ends when the character dies. [A character's life](guides/lifetimes.md#a-characters-life)

```rivet,new
on Players.spawned |player, character, life| {
    every(1) until life {
        character.Humanoid.Health += 1
    }

    on life.ended {
        print("{player.Name} is down")
    }
}
```

### `player struct`

What each player has while they are here. [player struct](guides/players.md#what-a-player-has-while-here-player-struct)

```rivet,new
player struct Fighter {
    takedowns: int = 0
    combo: int = 0 until life
}

fn took_down(player: Player) {
    let fighter = Fighter.of(player) ?? return
    fighter.takedowns += 1
    fighter.combo += 1
}
```

### `saved struct`

What a player keeps between visits, loaded and saved for you. [Saving](guides/saving.md)

```rivet,new
saved struct Garden {
    coins: int = 40
    plants: [string] = []
}

on Garden.added |player, garden| {
    print("{player.Name} has {garden.coins} coins")
}
```

### A save held with nobody there

A body that stays keeps its player's save, and a user id finds the save of somebody who isn't here. [A body that stays](guides/saving.md#a-body-that-stays-when-its-player-leaves)

```rivet,new
saved struct Soldier {
    wounds: int = 0
}

fn lie_down(player: Player, body: Model) {
    let soldier = await Soldier.hold(player, until: body) ?? return
    soldier.wounds += 1
}

fn heal(user: int) {
    let soldier = Soldier.of(user) ?? return
    soldier.wounds = 0
}
```

### A save changed wherever its player is

Runs on the server that has the save, this one, another or none, and answers once the save is written. [Somebody on another server](guides/saving.md#somebody-on-another-server-or-on-none)

```rivet,new
saved struct Soldier {
    lives: int = 3
}

saved remote fn strike(soldier: Soldier, why: string) -> int {
    soldier.lives -= 1
    soldier.lives
}

fn rule(user: int) {
    let left = await strike(user, "he left his post") ?? return
    print("{left} lives left")
}
```

### What a player reads when they are sent away

The game's own words for a player whose save can't be kept on this server. Rivet has its own in 18 languages. [What a player reads](guides/saving.md#what-a-player-reads-when-they-are-sent-away)

```rivet,new
saved struct Garden {
    coins: int = 0
}

text SentAway in English {
    Elsewhere => "Your garden is still open on another server. Come back in a few minutes!"
    OldServer => "We've just updated, and this server hasn't. Join again!"
    Unreachable => "Your garden is safe, but Roblox can't open it now. Come back in a few minutes!"
}
```

### `@leaderboard`

A column that follows the field. [The leaderboard](guides/players.md#the-leaderboard)

```rivet,new
saved struct Angler {
    @leaderboard
    coins: int = 0

    @leaderboard("Fish")
    landed: int = 0
}
```

### `@was`

A field you rename keeps what players saved. [Changing a save's shape](guides/saving.md#changing-a-saves-shape)

```rivet,new
saved struct Garden {
    @was(gold)
    coins: int = 40
}
```

### Robux purchases

Given exactly once for each purchase. [Robux purchases](guides/saving.md#robux-purchases)

```rivet,new
saved struct Garden {
    coins: int = 40
}

@product("250 coins", robux: 25)
server remote fn coin_pack(player: Player, garden: Garden) {
    garden.coins += 250
}

client {
    coin_pack.buy()
}
```

### Trades

Both saves change, or neither does. [Trades between players](guides/saving.md#trades-between-players)

```rivet,new
saved struct Bag {
    coins: int = 100
    swords: int = 1
}

fn sell_sword(seller: Player, buyer: Player) -> bool {
    await Bag.trade(seller, buyer, |from, to| {
        if to.coins < 50 or from.swords == 0 {
            return
        }

        from.swords -= 1
        to.swords += 1
        to.coins -= 50
        from.coins += 50
    })
}
```

## Things in the world

Every rule: [Tags and attributes](../language.md#tags-and-attributes), [Areas and hits](../language.md#areas-and-hits).

### `tag struct`

Every part with the tag, placed in Studio or made by code. [Tags](guides/tags.md)

```rivet,new
tag struct Spinner: BasePart {
    speed: number = 90
}

on RunService.Heartbeat |dt| {
    for spinner in Spinner {
        spinner.CFrame *= CFrame.Angles(0, math.rad(spinner.speed) * dt, 0)
    }
}
```

### Who is in an area

`entered` runs once for each time a player comes in. [Who is in a part](guides/areas.md#who-is-in-a-part)

```rivet,new
let pad = Part(Size: Vector3(12, 1, 12), Anchored: true, Parent: workspace)

on pad.entered |player, stay| {
    every(1) until stay {
        print("{player.Name} is still on it")
    }
}

fn crowd() -> int {
    pad.players().len()
}
```

### Rays and swings

[Rays and swings](guides/areas.md#rays-and-swings)

```rivet,new
use rivet.hits.{ray, players_near}

fn shoot(player: Player, from: Vector3, to: Vector3) {
    let body = player.Character ?? return
    let hit = ray(from, to, except: [body]) ?? return
    print("met {hit.part.Name}")

    for other in players_near(hit.at, 8, except: [player]) {
        other.Character?.Humanoid.TakeDamage(20)
    }
}
```

### Things by the thousand

Bullets, sparks and enemies: plain structs in a list, and one `retain` steps them all. [Many things at once](guides/entities.md)

```rivet,new
struct Spark {
    at: Vector3
    age: number = 0
}

let sparks: [Spark] = []
sparks.push(Spark(at: Vector3(0, 5, 0)))

on RunService.Heartbeat |dt| {
    sparks.retain(|spark| {
        spark.age += dt
        spark.at += Vector3(0, 10, 0) * dt
        spark.age < 3
    })
}
```

## Screens and text

Every rule: [Screens](../language.md#screens), [Text for players](../language.md#text-for-players).

### A screen

A label follows what its text reads. [Properties that follow](guides/screens.md#properties-that-follow)

```rivet,new
saved struct Garden {
    coins: int = 40
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Purse", Parent: gui) {
        TextLabel(Text: "{Garden.mine.coins} coins")
    }
}
```

### Buttons

[Buttons](guides/screens.md#buttons)

```rivet,new
client var open = false

client fn shop() -> Frame {
    Frame(Size: UDim2(0, 200, 0, 100)) {
        let toggle = TextButton(Text: if open { "Close" } else { "Shop" })

        on toggle.Activated {
            open = not open
        }

        TextLabel(Text: "Lamps, 25 coins", Visible: open)
    }
}
```

### Lists and choices in a screen

Rows come and go with the list. [Lists and choices](guides/screens.md#lists-and-choices-for-if-and-match-in-the-tree)

```rivet,new
synced var names: [string] = []

client fn board() -> Frame {
    Frame(Size: UDim2(0, 200, 0, 300)) {
        UIListLayout()

        if names.len() == 0 {
            TextLabel(Text: "Nobody yet")
        }

        for name in names {
            TextLabel(Text: name)
        }
    }
}
```

### Rich text

Tags are checked, and a player's name can't break them. [Rich text](guides/text.md#rich-text)

```rivet,new
let GOLD = Color3.fromRGB(255, 206, 84)

fn found(player: Player) -> Rich {
    "<b>{player.DisplayName}</b> found <font color={GOLD}>a Phoenix</font>"
}
```

### Numbers and counts

[Numbers and counts](guides/text.md#numbers-and-counts)

```rivet,new
use rivet.text.{grouped, short, count, listed}

print(grouped(12_345))
print(short(45_600_000))
print(count(3, "egg"))
print(listed(["Ana", "Bo", "Cy"]))
```

### Translations

Every language has every line, or it is an error. [Translations](guides/text.md#translations)

```rivet,new
text Say in English {
    Full(eggs: int) => "Your basket holds <b>{eggs}</b> eggs"
    Empty => "Your basket is empty"
}

text Say in Spanish {
    Full(eggs) => "Tu cesta lleva <b>{eggs}</b> huevos"
    Empty => "Tu cesta está vacía"
}

client {
    TextLabel(Text: Say.Full(eggs: 3))
}
```

## Controls, sounds and animations

Every rule: [Input](../language.md#input), [Assets](../language.md#assets).

### `input struct`

A control written once for keyboard, gamepad and touch. [Input](guides/input.md)

```rivet,new
input struct Net {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    @limit(per_second: 3)
    swing: bool
}

on Net.swing.Pressed |player| {
    print("{player.Name} swings")
}
```

### Aiming

A press that says where. [Aiming](guides/input.md#aiming)

```rivet,new
input struct Throwing {
    @keys(.F, .ButtonL1)
    @limit(per_second: 4)
    throw: Aim
}

on Throwing.throw.Pressed |player, aim| {
    print("{player.Name} throws at {aim.at.X}, {aim.at.Z}")
}
```

### Heads and hands, for VR

[Heads and hands, for VR](guides/input.md#heads-and-hands-for-vr)

```rivet,new
input struct Body {
    @track(.RightHand)
    @reach(4)
    right: CFrame

    @keys(.MouseLeftButton, .ButtonR2, touch: "Grab")
    grab: bool
}

on Body.grab.Pressed |player| {
    print("{player.Name} grabs at {Body.of(player).right.Position.X}")
}
```

### `asset struct`

Each animation and sound named once, then played on anything. [Playing them](guides/assets.md#playing-them)

```rivet,new
asset struct Axe {
    @id(522635514, priority: .Action)
    chop: Animation

    @id(9120972444, volume: 0.6)
    swish: Sound
}

fn swing(body: Character) {
    Axe.of(body).chop.Play()
    Axe.of(body).swish.Play()
}
```

### A character's walk and run

[A character's walk, run and idle](guides/assets.md#a-characters-walk-run-and-idle)

```rivet,new
asset struct Heavy: Moves {
    @id(616168032)
    walk: Animation

    @id(616163682)
    run: Animation
}

fn lift(body: Character, log: Part) {
    Heavy.animate(body) until log
}
```

## Files, packages and Luau

Every rule: [Files](../language.md#files), [Packages](../language.md#packages), [Rivet's framework](../language.md#rivets-framework), [The Rivet a game needs](../language.md#the-rivet-a-game-needs), [Studio plugins](../language.md#studio-plugins).

### Many files

`pub` lets other files use a name. [A game in many files](tour/13-files.md#a-game-in-many-files)

```rivet,new
-- gems.rivet
pub fn gem_price(rare: bool) -> int {
    if rare { 40 } else { 10 }
}
```

```rivet
use gems.{gem_price}

print(gem_price(true))
```

### What comes with Rivet

Rounds, notes, hits, text and time, each read with `use`. [Rivet's framework](tour/13-files.md#rivets-framework)

```rivet,new
use rivet.note.{tell}
use rivet.round.{count_down, wait_for_players}

synced var countdown = 0

spawn {
    await wait_for_players(2)
    await count_down(10, |left| { countdown = left })
    tell.all("Go!")
}
```

### Acting at once

A player's own dash or blow shows at once on their screen, and the server decides. The same `step` runs on both. [Acting at once](guides/at-once.md)

```rivet,new
use rivet.act.{Nothing, Press, Step, Thing}

struct Near {
    dashes: int = 3
}

struct Hands {
    dash: Press = Press()
}

fn step(
    runner: Thing[Near, Nothing, Nothing, Hands],
    at: Step[Near, Nothing, Nothing, Hands, string],
) {
    if runner.near.dashes > 0 and runner.hands.dash.take() {
        runner.near.dashes -= 1
        at.tell("swish")
    }
}
```

### A function a library runs again

For who writes such a library: `@again` before the field that holds a game's function, and `@once` before the bool that is true on the server alone, where it never runs again. The compiler then refuses a function that changes what isn't put back, and leaves what stands under that bool out of a client's code. [Functions that run again](../language.md#functions-that-run-again)

```rivet,new
struct Turn {
    @once
    server: bool

    tick: int
}

struct Replay[T] {
    @again
    step: fn(T, Turn)
}
```

### Values a library sends

For who writes such a library: `Sending[T]` writes a value into a buffer as what changed in it, by its fields and their `@sent`, and reads it back. [Functions that run again](../language.md#functions-that-run-again)

```rivet,new
use rivet.sending.{Sending}

struct Balloon {
    @sent(nearest: 1 / 64)
    at: Vector3
}

let balloons: Sending[Balloon] = Sending()

fn packed(balloon: Balloon, held: Balloon?) -> buffer {
    balloons.taken(balloons.write(0, balloon, held))
}
```

### Luau already in the place

Its own types are read, so a wrong call is an error. [Luau already in the place](guides/packages.md#luau-already-in-the-place)

```rivet,new
use "@game/ServerScriptService/ShopManager" as shop {
    fn open(player: Player)
    let VERSION: string
}

on Players.entered |player| {
    shop.open(player)
}
```

### Packages

Wally's, pesde's and Rivet's own. [Adding a package](guides/packages.md#adding-a-package)

```sh
rivet add my-game sleitnick/signal
```

### Studio plugins

A folder with `[plugin]` in its `rivet.toml` builds a plugin. [Studio plugins](../language.md#studio-plugins)

```toml
# rivet.toml
[plugin]
```

## Tests and tools

Every rule: [Tests](../language.md#tests), [Benches](../language.md#benches), [Stories](../language.md#stories), [Warnings](../language.md#warnings).

### `test`

`rivet test` runs it in a moment, and a minute of waiting takes none. [A test](guides/testing.md#a-test)

```rivet,new
fn share(coins: int, players: int) -> int {
    coins // players
}

test("a chest is shared evenly") {
    expect(share(100, 4) == 25)
}
```

### Tests with players

[Players](guides/testing.md#players)

```rivet,new
player struct Fighter {
    waves: int = 0
}

server remote fn wave(player: Player) {
    let fighter = Fighter.of(player) ?? return
    fighter.waves += 1
}

test("a wave is counted") {
    let ana = await join("Ana")
    wave(ana)
    expect(Fighter.of(ana)!.waves == 1)
}
```

### `bench`

`rivet bench` times it. [Every command](reference/commands.md)

```rivet,new
fn sum_to(n: int) -> int {
    var sum = 0

    for i in 1..n {
        sum += i
    }

    sum
}

bench("a sum of 1,000") {
    measure {
        assert(sum_to(1000) == 500_500)
    }
}
```

### `story`

A screen seen alone, without playing up to it. [Seeing a screen without playing](guides/screens.md#seeing-a-screen-without-playing)

```rivet,new
client fn price_tag(price: int) -> Frame {
    Frame(Size: UDim2(0, 200, 0, 50)) {
        TextLabel(Text: "{price} coins", Size: UDim2(1, 0, 1, 0))
    }
}

story("a dear one") {
    price_tag(9_000)
}
```

### The `rivet` command

One program does the rest. [Every command](reference/commands.md)

```sh
rivet new my-game        # a game to start from
rivet dev my-game        # builds into Studio at each save
rivet test my-game       # its tests, in a moment
rivet fix my-game        # writes the fixes Rivet knows
rivet publish my-game    # to Roblox
```
