# Rivet's forms

Every form of Rivet, as short code. Any change to how Rivet code looks changes this file in the same pull request, and the games and tests are rewritten with it. Nothing is stable until the owner says Rivet goes public.

Each form is either **built**, shown as working code, or **planned**, shown as a sample line. The planned sample lines are parser tests, so a new form that clashes with a planned one fails a test. The grammar, [compiler/grammar/rivet.y](compiler/grammar/rivet.y), is the formal statement of how all of it is read. A thread that meets a new likely form adds its sample line here. The list of forms, and the families B was picked over, are in [syntax-map/](syntax-map/README.md).

## Built

Everything in this section compiles today, as one program: a test reads these blocks and compiles them together. Game 1 is written in these forms.

### Lines

A line is a statement. A line continues when it ends in an operator, a comma or an open bracket, when it starts with `.`, `?.`, `and`, `or`, `??` or `else`, and anywhere inside `( )` and `[ ]`. `--` starts a comment.

```rivet
let total = 1 +
    2
let ok = total > 2
    and not false     -- a comment runs to the end of the line
```

### Values and names

`let` names a value that never changes; `var` names one that can. A number written whole is an `int`; one with a `.` or an exponent is a `number`. An `int` goes wherever a `number` does.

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

### Operators

From loosest to tightest: `??`, `or`, `and`, `not`, comparisons (`== != < <= > >=`), `+ -`, `* / // %`, `as?`, unary `-`, `^`, then calls, indexes and fields. `+` adds numbers and joins strings. On two ints, `+ - * // %` give an int; `/` and `^` always give a number. `and`, `or`, `not` and `if` take a `bool`, never a number or a value that may be `nil`.

```rivet
let share = -(coins + 2) * 3 / 4
let floor = 7 // 2
let left = 7 % 2
let cube = 2 ^ 3
let full = "Ana" + " " + "Bo"
let near = coins <= 50 and score != 0 or not yes
```

`print` shows one number, string or bool. `error` stops with a message.

```rivet
print(share)
print(full)
if coins < 0 {
    error("out of coins")
}
```

### Types

A name's type comes from its value, or is written after a `:`.

```rivet
let a: int = 1
let b: number = 1
let c: string = "c"
let d: bool = true
let e: Part? = nil
let g: [Player: int] = [:]
```

### Functions

The last line of a block is its value; `return` leaves early. A line at the top level runs in order, so it can only call functions declared above it. Functions call each other in any order.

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

### Control flow

`if` gives a value. `1..10` counts from 1 to 10, both ends included.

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
```

### Structs

A struct is made with its fields named, in any order. A field with a default can be left out.

```rivet
struct Kind {
    value: int
    size: number = 2.5
    color: Color3
}
let common = Kind(value: 1, color: Color3.fromRGB(255, 200, 40))
let rare = Kind(value: 5, size: 4, color: Color3.fromRGB(230, 40, 40))
print(common.size + rare.value)
```

### Optional values and maps

`T?` is a `T` or `nil`. Reading a map gives an optional value. `??` gives a value for a `nil`, or leaves with `return`. A map named with `let` can still change its entries: the name always holds the same map.

```rivet
let ages: [string: int] = [:]
ages["Ana"] = 9
print(ages["Ana"] ?? 0)
ages.remove("Ana")
var best: Part? = nil
fn age_next_year(name: string) -> int {
    let age = ages[name] ?? return -1
    age + 1
}
```

### Roblox

Services and `workspace` are names. An Instance is made with its properties, which are set in the order written, `Parent` last. `.Neon` names an enum item where the type is known. Methods are called with `.`, their values in order. Types come from Roblox's API: a property or method that gives an Instance gives it optional, since it can be `nil`. `as?` checks the class of an Instance.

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
for player in Players.GetPlayers() {
    print(player.Name)
}
let found = workspace.FindFirstChild("Coin")
let model = found as? Model
best = coin
```

### Game forms

`on` runs its block each time an event fires, with the event's values named between bars. `after(n)` runs its block once, `n` seconds later.

```rivet
on coin.Touched |hit| {
    let character = hit.Parent as? Model ?? return
    let player = Players.GetPlayerFromCharacter(character) ?? return
    print(player.Name)
    coin.Parent = nil
    after(5) {
        coin.Parent = workspace
    }
}
on Players.PlayerAdded |player| {
    print(player.Name)
}
```

## Planned

### Lines

```rivet
let names = players
    .filter(|p| p.Team == red)
    .map(|p| p.Name)
```

### Values

```rivet
let greeting = "hi {player.Name}, you have {coins * 2} coins, \{literally\}"
let poem = """
    first line
    second line, {coins}
    """
let names = ["Ana", "Bo"]
let ages = ["Ana": 9, "Bo": 12]
let empty_list: [int] = []
let pair = (1, "one")
let steps = 1..10
```

### Names

```rivet
let (x, y) = pair
let (_, label) = pair
```

### Operators

`..` sits between the comparisons and `+ -`; `as` beside `as?`; `?.` and `!` with fields.

```rivet
let whole = 3.0 as int
let is_part = hit is BasePart
```

### Optional values

`?.` reads through a `nil`, `!` stops with an error naming the expression.

```rivet
let head = character?.FindFirstChild("Head")
let name = player?.Name ?? "nobody"
let root = character!.PrimaryPart
let next = queue.pop() ?? break
```

### Functions

A function value's parameters have no defaults; a named `fn`'s can.

```rivet
fn spread(count: int, radius: number = 10) -> [Vector3] {
    (1..count).map(|i| Vector3(i * radius, 0, 0))
}
let ring = spread(8, radius: 20)
let double = |x: int| x * 2
let shout = |text: string| -> string { text.upper() + "!" }
fn first[T](items: [T]) -> T? {
    items[1]
}
let one = first[int]([1, 2])
```

### Control flow

`match` gives a value. A block alone runs its lines in a scope of their own and gives no value.

```rivet
if let coin = nearest_coin(player) {
    collect(coin)
}
while let job = jobs.pop() {
    job.run()
}
for (name, age) in ages {
    print("{name}: {age}")
}
match goal {
    Walking => walk(enemy)
    Hitting(building, next_swing) if now >= next_swing => hit(building)
    Stunned(until) => {
        wait_until(until)
    }
    _ => {}
}
let size = match score {
    0 => "none"
    1..9 => "few"
    10 | 20 | 30 => "round"
    n is number => "other"
    _ => "odd"
}
{
    let temp = 5
    print(temp)
}
```

### Structs, enums and traits

```rivet
struct Coin {
    kind: Kind

    fn worth(self, bonus: int) -> int {
        self.kind.value + bonus
    }
}
coin.kind = rare

enum Goal {
    Walking
    Hitting(building: Building, next_swing: number)
    Stunned(until: number)
}
let goal = Goal.Hitting(wall, next_swing: 3)
enemy.goal = .Walking

trait Priced {
    fn price(self) -> int
}
impl Priced for Item {
    fn price(self) -> int {
        10
    }
}
fn cheapest[T: Priced](items: [T]) -> T? {
    nil
}
type PlayerId = int
```

### Types

```rivet
let f: [Vector3] = []
let h: Set[string] = Set(["x"])
let i: (int, string) = (1, "i")
let j: fn(int) -> bool = |n| n > 0
let pick: fn() -> int? = first_free
let on_hit: (fn(Part) -> ())? = nil
let k: Result[int, string] = Ok(1)
```

### Errors

`Result[T, E]` holds a value or an error. `try` gives back the error at once.

```rivet
fn load(player: Player) -> Result[Progress, LoadError] {
    let raw = try store.GetAsync("player_{player.UserId}")
    Ok(Progress(coins: raw as int))
}
```

### Modules

```rivet
use shared.shop.{Item, price_of}
use shared.coins
use "@game/ReplicatedStorage/Packages/Trove" as Trove
pub fn spawn_coin() {
    place_coin()
}
```

### Game forms

Timers, passed blocks and waiting:

```rivet
every(60) {
    autosave()
}
every_frame |dt| {
    step(dt)
}
spawn {
    load(player)
}
defer {
    bubble.Destroy()
}
let data = await store.GetAsync(key)
await sleep(10)
```

Server and client, remotes:

```rivet
server fn on_join(player: Player) {
    greet(player)
}
@limit(per_second: 4)
server remote fn buy(player: Player, item: Item, count: int) -> bool {
    true
}
client remote fn coin_taken(at: Vector3, value: int) {
    sparkle(at)
}
client let coins_shown = State(0)
```

Saved data, entities and tags:

```rivet
@version(2)
saved struct Progress {
    coins: int = 0
}
entity struct Enemy {
    position: Vector3
    health: number = 20
}
for enemy in Enemy {
    enemy.remove()
}
tag struct Spinner: BasePart {
    speed: number = 90
}
```

Screens, whose children are a passed block:

```rivet
ScreenGui(Name: "Coins", Parent: Players.LocalPlayer.PlayerGui) {
    TextLabel(Text: "Coins: {coins_shown}", Size: UDim2(0, 200, 0, 50))
}
```

Tests and attributes:

```rivet
test("one coin in five is rare") {
    expect(kind_for(20) == RARE)
}
@native
fn step(dt: number) {
    move_all(dt)
}
```
