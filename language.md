# Rivet's forms

Every form of Rivet, as short code. Any change to how Rivet code looks changes this file in the same pull request, and the games and tests are rewritten with it. Nothing is stable until the owner says Rivet goes public.

Each form is either **built**, shown as working code, or **planned**, shown as a sample line. The planned sample lines are parser tests, so a new form that clashes with a planned one fails a test. The grammar, [compiler/grammar/rivet.y](compiler/grammar/rivet.y), is the formal statement of how all of it is read. A thread that meets a new likely form adds its sample line here. The list of forms, and the families B was picked over, are in [syntax-map/](syntax-map/README.md).

## Built

A name for a value, which never changes:

```rivet
let coins = 40
```

Numbers with `+ - * /`, parentheses and minus; strings with `\n \t \\ \"`:

```rivet
let share = -(coins + 2) * 3 / 4
let label = "coins:\t\"gold\""
```

Print one number or string; stop with an error:

```rivet
print(coins + 2)
error("out of coins")
```

## Planned

### Lines

A line is a statement. A line continues when it ends in an operator, a comma or an open bracket, when it starts with `.`, `?.`, `and`, `or`, `??` or `else`, and anywhere inside `( )` and `[ ]`. `--` starts a comment.

```rivet
let total = base +
    bonus
let names = players
    .filter(|p| p.Team == red)
    .map(|p| p.Name)
let ok = ready
    and not paused
```

### Values

```rivet
let n = 1_000_000
let mask = 0xff + 0b1010
let tiny = 2.5e-3
let yes = true and not false
let none = nil
let greeting = "hi {player.Name}, you have {coins * 2} coins, \{literally\}"
let poem = """
    first line
    second line, {coins}
    """
let names = ["Ana", "Bo"]
let ages = ["Ana": 9, "Bo": 12]
let empty_list: [int] = []
let empty_map: [string: int] = [:]
let pair = (1, "one")
let steps = 1..10
```

### Names

```rivet
let speed = 16
var coins = 0
coins = 5
coins += 1
coins -= 1
coins *= 2
coins /= 2
coins //= 2
coins %= 3
coins ^= 2
let (x, y) = pair
let (_, label) = pair
```

### Operators

From loosest to tightest: `??`, `or`, `and`, `not`, comparisons (`== != < <= > >= is`), `..`, `+ -`, `* / // %`, `as` and `as?`, unary `-`, `^`, then calls, indexes, fields, `?.` and `!`. A closure, `|x| …`, reaches as far right as it can. `+` adds numbers and joins strings.

```rivet
let full = first + " " + last
let floor = 7 // 2
let left = 7 % 2
let cube = side ^ 3
let near = distance <= RANGE and target != nil
let part = hit as? BasePart
let whole = 3.0 as int
let is_part = hit is BasePart
```

### Optional values

`T?` is a `T` or `nil`. `?.` reads through a `nil`, `??` gives a value for one, `!` stops with an error naming the expression.

```rivet
let head = character?.FindFirstChild("Head")
let name = player?.Name ?? "nobody"
let root = character!.PrimaryPart
let player = Players.GetPlayerFromCharacter(model) ?? return
let next = queue.pop() ?? break
```

### Functions

The last line of a block is its value. A function value's parameters have no defaults; a named `fn`'s can.

```rivet
fn add(a: int, b: int) -> int {
    a + b
}
fn spread(count: int, radius: number = 10) -> [Vector3] {
    (1..count).map(|i| Vector3(i * radius, 0, 0))
}
let doubled = add(2, 3) * 2
let ring = spread(8, radius: 20)
let double = |x: int| x * 2
let shout = |text: string| -> string { text.upper() + "!" }
fn first[T](items: [T]) -> T? {
    items[1]
}
let one = first[int]([1, 2])
```

### Control flow

`if` and `match` give values. A block alone runs its lines in a scope of their own and gives no value.

```rivet
if coins > 10 {
    print("rich")
} else if coins > 0 {
    print("some")
} else {
    print("none")
}
let label = if rare { "RareCoin" } else { "Coin" }
if let coin = nearest_coin(player) {
    collect(coin)
}
while coins < 100 {
    coins += 1
}
while let job = jobs.pop() {
    job.run()
}
loop {
    if done() { break }
}
for coin in coins {
    coin.Destroy()
}
for i in 1..10 {
    print(i)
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
struct Kind {
    value: int
    size: number = 2.5
    color: Color3

    fn worth(self, bonus: int) -> int {
        self.value + bonus
    }
}
let common = Kind(value: 1, color: Color3.fromRGB(255, 200, 40))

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
let a: int = 1
let b: number = 1.5
let c: string = "c"
let d: bool = true
let e: Part? = nil
let f: [Vector3] = []
let g: [Player: int] = [:]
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

### Roblox

Services are names; Instances are made with their properties; methods are called with `.`.

```rivet
let coin = Part(Name: "Coin", Shape: .Cylinder, Anchored: true, Parent: workspace)
let up = Vector3(0, 1, 0)
coin.Position += up * 2
coin.Destroy()
let players = Players.GetPlayers()
```

### Game forms

Events, timers and passed blocks:

```rivet
on Players.PlayerAdded |player| {
    greet(player)
}
after(5) {
    respawn(coin)
}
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
