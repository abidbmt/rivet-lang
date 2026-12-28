# Rivet in one read

Nearly every form of Rivet in one program that compiles. Read it from top to bottom before you write your first Rivet. Each form alone, with a link to where it is taught, is in [What Rivet has today](today.md), and its exact rules are in [every form](../language.md).

```rivet,new
let coins = 40                      -- int; `2.5` is a number; `var` can change
var score = 0
score += coins * 2
let text = "{coins} coins, \{literally}"
type Gems: int                      -- its own kind; `x as Gems` makes one
type Tally = [string: int]
let parsed = int.parse("12") ?? 0
let (key, value) = string.match(" gold=40 ", "(%w+)=(%w*)") ?? ("none", "")
for (name, count) in string.gmatch("rope=3 map=1", "(%a+)=(%d+)") { print("{count} {name}") }  -- every match

fn spread(count: int, radius: number = 10, label: string = "ring") -> string {
    "{label}: {count} at {radius}"
}

let wide = spread(8, radius: 20)
let double = |x: int| x * 2
fn total(prices: int...) -> int { prices.len() }
fn first_of[T](items: [T]) -> T? { items.first() }  -- `any`, `all`, `count`, `first`, `last`, `least`
rows: for i in 1..10 { if i > 5 { break rows } }  -- a named loop
let size = if coins > 30 { "big" } else { "small" }

value struct Tile { x: int, y: int }  -- two with the same values are the same one
trait Priced { fn price(self) -> int }

struct Ware: Priced {
    cost: int = 1                   -- under `@private`, only this file reads and sets it
    fn price(self) -> int { self.cost }
    fn +(self, other: Ware) -> Ware { Ware(cost: self.cost + other.cost) }
}

enum Goal { Walking, Stunned(ends: number) }

var goal = Goal.Walking
goal = .Stunned(ends: 2)

match goal {
    Walking => print("walking")
    Stunned(ends) => print(ends)
}

if goal is .Stunned { print("on the ground") }  -- `is` asks for a case, `==` for a whole value
if let Stunned(ends) = goal { print(ends) }  -- one case and what it holds
fn cost_of(ware: Ware?) -> int { if ware != nil { ware.cost } else { 0 } }  -- a tested name needs no `!`

enum Watch { Patrol -> Chase, Chase -> Patrol }  -- a state machine: where each case may go
let primes = [2, 3, 5]
let odd = primes.filter(|p| p % 2 == 1)
for (place, p) in primes.enumerate() { print("{place}. {p}") }
let ages: [string: int] = [:]
ages["Bo"] += 1
let seen: Set[string] = Set(["spawn"])
fn age_of(name: string) -> int { ages[name] ?? return -1 }
let part = Part(Name: "Coin", Anchored: true, Material: .Neon, Parent: workspace)
let head = (part.Parent as? Model)?.FindFirstChild("Head") as? BasePart
type Chest = Model { Glow: BasePart? }  -- children by name: `x as? Chest`
on part.Touched |hit| { after(5) { print(hit.Name) } }
pub event fn scored(player: Player, points: int)

fn match_of(arena: Folder) {
    every(5) until arena { print("tick") }
    let glow = PointLight(Parent: arena) until arena
    let life = Lifetime(within: arena)
    spawn until life { defer { glow.Destroy() } }
    life.end()
}

let ends = Moment.now() + 180       -- one clock for server and clients

@limit(per_second: 4)
server remote fn buy(player: Player, id: int) -> bool { id > 0 }

struct Glider {
    @sent(nearest: 1 / 256)         -- to the nearest 256th; `0.1` works too
    at: Vector3

    @sent(never)                    -- the other side has the default
    pushed: Vector3 = Vector3(0, 0, 0)
}

@latest
client remote fn show(glider: Glider) { print(glider.at) }

synced var round = 1                -- the server's; every client reads it

enum Hold { Fit, Down(left: number) }

saved struct Soldier {
    @leaderboard
    kills: int = 0

    hold: Hold = .Fit               -- cases with values are saved
}

fn fall(player: Player) {
    let soldier = Soldier.of(player) ?? return
    soldier.hold = .Down(left: 60)
    if await Soldier.save(player) { print("kept") }  -- save now
}

on Soldier.not_loaded |player, why| { print(why) }

fn give_kills(a: Player, b: Player) {
    let _ = await Soldier.trade(a, b, |x, y| { x.kills += y.kills })
}

@product("250 seeds", robux: 25)
server remote fn seeds(player: Player, soldier: Soldier) { soldier.kills += 1 }

player struct Ready { combo: int = 0 until life }  -- back to 0 when their character dies

on Players.entered |player, stay| { print(Players.playing().len()) }  -- `playing()` is a call
on Players.spawned |player, character, life| { print(player.life() != nil) }  -- `life()`

tag struct Lava: Part { burn: number = 40 }  -- `burn` is an attribute of each tagged Part

on Lava.added |lava| { on lava.entered |player, stay| { print(lava.players().len()) } }  -- `players()`
struct Spark { age: number = 0 }  -- by the thousand too: an array in the Luau
let sparks: [Spark] = [Spark()]
sparks.retain(|spark| spark.age < 3)  -- `entity struct` is gone

client fn board() -> Frame {
    Frame() {
        UIListLayout()              -- children stay in the order written
        for p in [1, 2] { TextLabel(Text: "{p}: {round}") }  -- follows `round`
    }
}

use rivet.text.{count, grouped}

pub text Say in English {
    Full(holds: int) => "Your basket holds <b>{count(holds, "egg")}</b>"
}

fn line(n: int) -> Rich { "<b>{grouped(n)}</b> coins &amp; more" }

input struct Net {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    swing: bool
}

on Net.swing.Pressed |player| { print(player.Name) }

asset struct Axe {
    @id(522635514, priority: .Action)
    chop: Animation
}

enum BuyError { TooPoor }

fn pay(money: int) -> Result[int, BuyError] {
    if money < 5 { Err(.TooPoor) } else { Ok(money - 5) }
}

fn pay_twice(money: int) -> Result[int, BuyError] { pay(try pay(money)) }
fn shown(id: User) -> string { catch await Players.GetNameFromUserIdAsync(id) ?? "someone" }

impl BasePart {                     -- your own methods on Roblox's classes
    fn top(self) -> Vector3 { self.Position + Vector3(0, self.Size.Y / 2, 0) }
}

client {
    let camera = workspace.CurrentCamera!
    let (point, on_screen) = camera.WorldToViewportPoint(Vector3(0, 5, 0))  -- both values
    print("{point} {on_screen}")
}

if string.find("room #4", "#") != nil { print("a number") }  -- a pair compares with `nil`

test("a wave of coins") {
    let ana = await join("Ana")
    expect(await buy(ana, 1))
    await leave(ana)
}
```

What doesn't show in one program:

- **Files:** `use file.{name}` takes a name from another file of the game, `use moves.{Way as MoveWay}` gives it another name here, and `pub` lets a name be taken. `use "@game/..." as x` takes a Luau module. [Files and packages](tour/13-files.md)
- **Packages:** `rivet add` adds one, with its own files, ids, credits and materials. [Packages](guides/packages.md)
- **Beside tests:** `bench("...")` times a piece of code, `story("...")` shows a screen alone.
- **A model or a sound by its file:** `@file("art/carbine.glb") gun: Model` in an `asset struct`, then `Armory.gun.Clone()`. `rivet assets <game> <place>` sends it, and a build stops at a file without its line in `credits.toml`. [Assets](guides/assets.md)
- **What games share** is the framework: `rivet doc rivet` lists its parts, `rivet doc rivet.melee` shows one, `rivet doc throw a stone` finds one.
