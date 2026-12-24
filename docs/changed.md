# What changed

Every change to how Rivet code looks, newest first: what was written before, what is written now, and why. "Before" is older Rivet, or Luau where Rivet had no form yet. When a form goes, writing it is an error, and `rivet fix my-game` writes the new one through the whole game.


## 24 December 2026

### A screen follows what any name holds

A screen followed what a `var` holds, and read what a `let`, a loop's name or a parameter holds once, without a word: a window kept in `let bag = Window(...)` opened and was never shown, and a tag over a foe showed its first health for good. Now it follows all of them. [Properties that follow](guides/screens.md#properties-that-follow)

```rivet,before
struct Foe {
    name: string
    health: int = 100
}

var foes: [Foe] = []
var shown: [string: TextLabel] = [:]

fn tag(foe: Foe) {
    shown[foe.name] = TextLabel(Text: "{foe.health}", Parent: workspace)
}

fn hit(foe: Foe, damage: int) {
    foe.health -= damage

    if let label = shown[foe.name] {
        label.Text = "{foe.health}"
    }
}

let rat = Foe(name: "Rat")
foes.push(rat)
tag(rat)
hit(foes[1], 5)
```

```rivet
struct Foe {
    name: string
    health: int = 100
}

let foes: [Foe] = []

fn tag(foe: Foe) {
    TextLabel(Text: "{foe.health}", Parent: workspace)
}

fn hit(foe: Foe, damage: int) {
    foe.health -= damage
}

let rat = Foe(name: "Rat")
foes.push(rat)
tag(rat)
hit(foes[1], 5)
```

What the game's code of each frame changes is read once a frame, and set only where it differs, so a foe hit a hundred times in a frame has its label set once. A row of a `for` stays when a number in it changes: only its text is set.

### An `if` in a screen may read the clock

It was an error, as the block would have been made again every frame. Now the `if` asks every frame, and its block is made again only when the answer changes. So does a `match`, and one that reads a Part's `Position`. [A countdown everyone sees](guides/screens.md#a-countdown-everyone-sees)

```rivet,before
let ends = Moment.now() + 60

ScreenGui() {
    Frame(Visible: Moment.now() < ends) {
        TextLabel(Text: "Get ready")
    }
}
```

```rivet
let ends = Moment.now() + 60

ScreenGui() {
    if Moment.now() < ends {
        Frame() {
            TextLabel(Text: "Get ready")
        }
    }
}
```

### A name you tested is there

A `let`, a parameter or a loop's name never changes. Still, after `if mate == nil { return }`, each use of `mate` asked for a `!`, or a second name was made for it. Now it is what the test said it is, with nothing more to write. A `var`, a field and a call can change, so there the error says why and writes the `if let`. [A name you tested](tour/07-nil.md#a-name-you-tested)

```rivet,before
struct Man {
    name: string
    health: int = 100
}

fn heal(mate: Man?) {
    if mate == nil {
        print("nobody is near")
        return
    }

    mate!.health += 40
    print("{mate!.name} has {mate!.health}")
}
```

```rivet,new
struct Man {
    name: string
    health: int = 100
}

fn heal(mate: Man?) {
    if mate == nil {
        print("nobody is near")
        return
    }

    mate.health += 40
    print("{mate.name} has {mate.health}")
}
```

### `is` asks which case, and `if let` takes what it holds

Asking whether a man is down took a `match` of three lines when `Down` holds a time, and a `let` above the `if` it was for. Now `is` asks for the case, whatever it holds, `is not` the opposite, and `==` asks for the whole value. `if let` takes what one case holds, with `else if let` for the next. An enum whose cases hold nothing is compared with `==` as before. [Asking for one case](tour/06-enums.md#asking-for-one-case)

```rivet,before
enum Doing {
    Up
    Down(ends: number)
}

struct Man {
    doing: Doing = .Up
}

fn step(man: Man, now: number) {
    let is_down = match man.doing {
        Down(_) => true
        _ => false
    }

    if not is_down {
        print("walks on")
    }

    match man.doing {
        Down(ends) => {
            if now > ends {
                man.doing = .Up
            }
        }
        _ => {}
    }
}
```

```rivet,new
enum Doing {
    Up
    Down(ends: number)
}

struct Man {
    doing: Doing = .Up
}

fn step(man: Man, now: number) {
    if man.doing is not .Down {
        print("walks on")
    }

    if let Down(ends) = man.doing {
        if now > ends {
            man.doing = .Up
        }
    }
}
```

### `any`, `all`, `count`, `first`, `last` and `least` on a list

A list had `find`, `filter` and `contains`. So "is anybody down" was `find(...) != nil`, "how many" was a list made to be counted, and the nearest man was two names set in a loop. Each now has its word, and the Luau is the loop you would write. `least` with a `-` before the number finds the greatest. [Lists](tour/08-collections.md#lists)

```rivet,before
struct Man {
    name: string
    away: number
    down: bool = false
}

fn who_to_help(men: [Man]) -> Man? {
    if men.find(|man| man.down) == nil {
        return nil
    }

    print("{men.filter(|man| man.down).len()} are down")
    var best: Man? = nil
    var nearest = 60.0

    for man in men {
        if man.down and man.away < nearest {
            best = man
            nearest = man.away
        }
    }

    best
}
```

```rivet,new
struct Man {
    name: string
    away: number
    down: bool = false
}

fn who_to_help(men: [Man]) -> Man? {
    if not men.any(|man| man.down) {
        return nil
    }

    print("{men.count(|man| man.down)} are down")
    men.least(|man| if man.down and man.away < 60 { man.away } else { nil })
}
```

### A save is changed wherever its player is

A game master rules on a player who may be on another server. Before, `Soldier.hold` could take his save only when no server had it, so the ruling failed while he played elsewhere. A `saved remote fn` runs on the server that has the save, and its answer comes back. `nil` means that no server did it, and that nothing was changed or will be. [Somebody on another server](guides/saving.md#somebody-on-another-server-or-on-none)

```rivet,before
saved struct Soldier {
    lives: int = 3
    rulings: [string] = []
}

fn strike(user: int, why: string) -> int? {
    let ruling = Lifetime()

    defer {
        ruling.end()
    }

    let soldier = await Soldier.hold(user, until: ruling) ?? return nil
    soldier.lives -= 1
    soldier.rulings.push(why)

    if not await Soldier.save(user) {
        return nil
    }

    soldier.lives
}
```

```rivet,new
saved struct Soldier {
    lives: int = 3
    rulings: [string] = []
}

saved remote fn strike(soldier: Soldier, why: string) -> int {
    soldier.lives -= 1
    soldier.rulings.push(why)
    soldier.lives
}

server remote fn rule(judge: Player, user: int, why: string) -> int? {
    await strike(user, why)
}
```

### Who takes a new case without a word

Two helpers added a case to a game's enum, and code that asked for one case took the new one as "the other". No form changes. `rivet uses Verb` now lists each such place, the editor shows them on a case, and `rivet check` says how many there are when a new case breaks a `match`. In a `match` on an enum, name the cases and leave `_` out. [Writing Rivet well](style.md#choices)

```rivet,before
enum Verb {
    Go
    Hold
}

fn color_of(verb: Verb) -> Color3 {
    if verb == .Go {
        Color3.fromRGB(80, 140, 255)
    } else {
        Color3.fromRGB(230, 80, 80)
    }
}

print(color_of(.Hold))
```

```rivet
enum Verb {
    Go
    Hold
}

fn color_of(verb: Verb) -> Color3 {
    match verb {
        Go => Color3.fromRGB(80, 140, 255)
        Hold => Color3.fromRGB(230, 80, 80)
    }
}

print(color_of(.Hold))
```

Two actions of one `input struct` with the same key or button warn too, since one press does both. Two that are never wanted at once, a driver's and a gunner's, each go in an `input struct` of their own.

### A pair as a map's key warns

A tuple is a new one each time it is made, so a map never found one again: this counted 1 twice, in two entries, and said nothing. A `value struct` is found by its values. The warning names it, for a set's values and for a Vector2, a Color3 and a CFrame too. [Maps](tour/08-collections.md#maps)

```rivet,before
let steps: [(int, int): int] = [:]
steps[(1, 2)] += 1
steps[(1, 2)] += 1
```

```rivet,new
value struct Cell {
    x: int
    y: int
}

let steps: [Cell: int] = [:]
steps[Cell(x: 1, y: 2)] += 1
steps[Cell(x: 1, y: 2)] += 1
```

### A screen follows what Roblox changes

`Text: "{humanoid.Health}"` showed the health of the first moment for good, and nothing said so: a screen followed your own names, and Roblox changes this one. Now a property follows any Instance's property it reads, through functions, and through the next character when the player comes back. A Part's `Position`, a sound's `TimePosition` and the few others that Roblox changes without a signal are read again every frame. [A health bar](guides/screens.md#a-health-bar)

```rivet,before
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return
    client var health = 100.0

    ScreenGui(ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: "{health}")
    }

    on Players.spawned |player, character, life| {
        if player != me {
            return
        }

        health = character.Humanoid.Health

        on character.Humanoid.HealthChanged until life |now| {
            health = now
        }
    }
}
```

```rivet,new
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: "{me.Character?.Humanoid.Health ?? 0}")
    }
}
```

### The game's own words for a player sent away over their save

A player whose save couldn't be kept on a server was let go with Rivet's words, in English, whatever language they read. Now they read Rivet's words in 18 languages, and a game says it in its own with a `text` block of three lines. [What a player reads](guides/saving.md#what-a-player-reads-when-they-are-sent-away)

```luau,before
local AWAY = {
	en = "Your garden is still open on another server. Come back in a few minutes!",
	es = "Tu jardín sigue abierto en otro servidor. ¡Vuelve en unos minutos!",
}

player:Kick(AWAY[string.sub(player.LocaleId, 1, 2)] or AWAY.en)
```

```rivet,new
saved struct Garden {
    coins: int = 0
}

text SentAway in English {
    Elsewhere => "Your garden is still open on another server. Come back in a few minutes!"
    OldServer => "We've just updated, and this server hasn't. Join again!"
    Unreachable => "Your garden is safe, but Roblox can't open it now. Come back in a few minutes!"
}

text SentAway in Spanish {
    Elsewhere => "Tu jardín sigue abierto en otro servidor. ¡Vuelve en unos minutos!"
    OldServer => "Acabamos de actualizar, y este servidor no. ¡Vuelve a entrar!"
    Unreachable => "Tu jardín está a salvo, pero Roblox no puede abrirlo ahora. ¡Vuelve en unos minutos!"
}
```

### `test fn`: a check that several tests share

`expect`, `join` and `press` went only straight in a `test`. So a check that nine tests of the depot share gave back a string, and each test compared it with an empty one. A `test fn` holds them itself, and a failure names its line, both values and the test's line. The game is built without it. [A check that several tests share](guides/testing.md#a-check-that-several-tests-share)

```rivet,before
struct Run {
    left: int
    slowest: number

    fn wrong(self, at_most: number) -> string {
        if self.left > 0 {
            return "{self.left} were left behind"
        }

        if self.slowest > at_most {
            return "took {self.slowest} times the ideal"
        }

        ""
    }
}

test("200 men walk over open ground") {
    expect(Run(left: 0, slowest: 1.2).wrong(1.5) == "")
}
```

```rivet,new
struct Run {
    left: int
    slowest: number
}

test fn check(run: Run, at_most: number) {
    expect(run.left == 0)
    expect(run.slowest <= at_most)
}

test("200 men walk over open ground") {
    check(Run(left: 0, slowest: 1.2), 1.5)
}
```

### `empty: true`: a test that begins with an empty game

A test begins once the game's top lines have run, so a test of twenty men found the game's 1,200 there, and each began by clearing them away. Now it says so in its first line, and none of those lines has run: nothing is made, and no timer goes on. A test without it begins as before. [An empty game](guides/testing.md#an-empty-game)

```rivet,before
entity struct Man {
    at: number
}

for i in 1..600 {
    Man.add(at: i)
}

test("one man") {
    for man in Man {
        Man.remove(man)
    }

    Man.add(at: 0)
    expect(Man.len() == 1)
}
```

```rivet,new
entity struct Man {
    at: number
}

for i in 1..600 {
    Man.add(at: i)
}

test("one man", empty: true) {
    Man.add(at: 0)
    expect(Man.len() == 1)
}
```

### A save held with its player gone

A save went the moment its player left. So a body that stays after a lost connection had none, and nobody could change the save of a player who wasn't there. The permadeath trial put every body away at once, and kept a game master's rulings in a store made by hand until the player joined. Now a server holds the save for as long as the body stands, or a ruling takes, and every other server waits. `Person.of` and `Person.save` take a user id too. [A body that stays](guides/saving.md#a-body-that-stays-when-its-player-leaves)

```rivet,before
struct Ruling {
    life: string
    why: string
}

saved struct Person {
    lives: [string] = []
}

-- For a player who isn't here: kept until they join, on whatever server.
fn rule(user: int, ruling: Ruling) -> bool {
    let store = DataStoreService.GetDataStore("Rulings")

    if let text = await HttpService.JSONEncode(["life": ruling.life, "why": ruling.why]) else error {
        warn(error)
        return false
    } else {
        await store.SetAsync("player_{user}", text)
        true
    }
}
```

```rivet,new
saved struct Person {
    lives: [string] = []
}

fn rule(user: int, life: string) -> bool {
    let ruling = Lifetime()

    defer {
        ruling.end()
    }

    let person = await Person.hold(user, until: ruling) ?? return false
    person.lives.push(life)
    await Person.save(user)
}

-- A body keeps its player's save here after they left.
fn stay(player: Player, body: Model) {
    let person = await Person.hold(player, until: body) ?? return
    print("{player.Name} has {person.lives.len()} lives, and one lies here")
}
```

### A struct that isn't `pub` is its file's own

Two files of a game could not both have a `struct Body`, though neither showed it to anybody, so one of them became `RoadBody`. Now a struct, an enum, a trait or a `type` that isn't `pub` belongs to its file, as a function always did. `pub` types, `saved` and `player` structs, and remotes still have one name in the whole game: Roblox and saved data know them by it. [Files](tour/13-files.md)

```rivet,before
-- road.rivet, in a game whose vehicle.rivet has a `Body` too
struct RoadBody {
    weight: int
}
```

```rivet,new
-- road.rivet, in a game whose vehicle.rivet has a `Body` too
struct Body {
    weight: int
}
```

### A CFrame's methods give a Vector3

`PointToObjectSpace` and the five like it take one place or several, and gave `any`, so each call was followed by its type. Now one place gives a Vector3, and two give two. [Rivet's words and Roblox's](reference/builtins.md)

```rivet,before
fn beside(car: Part, place: Vector3) -> number {
    let there: Vector3 = car.CFrame.PointToObjectSpace(place)
    there.X
}
```

```rivet,new
fn beside(car: Part, place: Vector3) -> number {
    car.CFrame.PointToObjectSpace(place).X
}

fn ends(car: Part) -> number {
    let (front, back) = car.CFrame.PointToWorldSpace(Vector3(0, 0, -6), Vector3(0, 0, 6))
    front.Y - back.Y
}
```

### `rivet.act` sends by itself

Each game wrote the remotes between its `host` and its `screen`, and most of them packed what went through. Now `host(rules)` is all: each player is told only what changed since what their machine holds, as fine as `@sent` says at the field. The farm's players get 7.3 KB a second instead of 26.4. `close` and `close_own` go too: a guess was near enough within four steps of `nearest`. And one `rules` serves both sides. [What is sent](../framework/act.md#what-is-sent)

```rivet,before
client let screen = screen_of(rules, Players.LocalPlayer!, |_| {})

client remote fn show(packet: Packet[NearSent, Nothing, Nothing]) {
    screen.hear(repacked(packet, near_heard, |own| own))
}

@latest
client remote fn show_newest(packet: Packet[NearSent, Nothing, Nothing]) {
    screen.hear_newest(repacked(packet, near_heard, |own| own))
}

let sleds = host(
    rules,
    |player, packet| show(player, repacked(packet, near_sent, |own| own)),
    |player, packet| show_newest(player, repacked(packet, near_sent, |own| own)),
)
```

```rivet,new
use rivet.act.{host, screen_of, Nothing, Rules, Step, Thing}

struct Near {
    @sent(nearest: 1 / 256)
    at: Vector3 = Vector3(0, 0, 0)
}

type Sled = Thing[Near, Nothing, Nothing, Nothing]

fn step(sled: Sled, _: Step[Near, Nothing, Nothing, Nothing, Nothing]) {
    sled.near.at += Vector3(0, 0, -1)
}

let rules = Rules(near: Near(), own: Nothing(), kept: Nothing(), hands: Nothing(), step: step)

client let screen = screen_of(rules, Players.LocalPlayer!, |_| {})
let sleds = host(rules)
```

### A field says how fine it is sent

Four games packed what they send by hand: a second struct of whole numbers beside the real one, and two functions that turn one into the other. Now the field says it, and the second struct and both functions go. The server keeps its own value whole; only the copy that is sent is rounded. `@sent(never)` leaves a field out. [How fine a number goes](guides/remotes.md#how-fine-a-number-goes)

```rivet,before
struct Sled {
    at: Vector3
    heat: number
    pushed: Vector3
}

struct SledSent {
    x: int
    y: int
    z: int
    heat: int
}

fn sled_sent(sled: Sled) -> SledSent {
    SledSent(
        x: math.round(sled.at.X * 256),
        y: math.round(sled.at.Y * 256),
        z: math.round(sled.at.Z * 256),
        heat: math.round(sled.heat * 100),
    )
}

fn sled_heard(sent: SledSent) -> Sled {
    Sled(at: Vector3(sent.x, sent.y, sent.z) / 256, heat: sent.heat / 100, pushed: Vector3(0, 0, 0))
}

client remote fn show_sled(sent: SledSent) {
    let sled = sled_heard(sent)
    print("at {sled.at}")
}
```

```rivet,new
struct Sled {
    @sent(nearest: 1 / 256)
    at: Vector3

    @sent(nearest: 0.01)
    heat: number

    @sent(never)
    pushed: Vector3 = Vector3(0, 0, 0)
}

client remote fn show_sled(sled: Sled) {
    print("at {sled.at}")
}
```

### A screen shows a change made through another name

A property or a block follows a `var` it reads. It was told of `rows[1].coins += 1`, which says the name `rows`, and never of the same change made through a loop's name, a `let`'s, or a function given the row: the screen went on showing the old coins, and nothing warned. Now it shows the change, whatever name makes it. A counter kept only so that a screen would follow can go: Frontier had one. [Properties that follow](guides/screens.md#properties-that-follow)

```rivet,before
struct Row {
    name: string
    coins: int = 0
}

var rows = [Row(name: "Ana"), Row(name: "Bo")]
var changes = 0

fn first_text() -> string {
    let _ = changes  -- read only so that the label follows
    "{rows[1].name}: {rows[1].coins} coins"
}

fn first_label() -> TextLabel {
    TextLabel(Text: first_text())
}

fn pay_all() {
    for row in rows {
        row.coins += 5
    }

    changes += 1
}
```

```rivet,new
struct Row {
    name: string
    coins: int = 0
}

var rows = [Row(name: "Ana"), Row(name: "Bo")]

fn first_label() -> TextLabel {
    TextLabel(Text: "{rows[1].name}: {rows[1].coins} coins")
}

fn pay_all() {
    for row in rows {
        row.coins += 5
    }
}
```

### More slips warn

Each of these ran and did something else than it says, and somebody met it in a game that passed its tests. No form changes. [All warnings](errors.md#warnings)

```rivet,before
struct Coin {
    left: int = 3
}

let coins: [Coin] = []

-- Moves the rest down as it goes, so the coin after one it removes waits a turn.
fn tick() {
    for (i, coin) in coins.enumerate() {
        coin.left -= 1

        if coin.left == 0 {
            coins.remove(i)
        }
    }
}

-- Everybody with 10 or more is bronze.
fn rank(points: int) -> string {
    if points >= 10 {
        "bronze"
    } else if points >= 50 {
        "silver"
    } else {
        "none"
    }
}

-- Never ends, so no line after it runs, and no test begins.
loop {
    await task.wait(1)
    tick()
    print(rank(coins.len()))
}
```

```rivet,new
struct Coin {
    left: int = 3
}

let coins: [Coin] = []

fn tick() {
    for coin in coins {
        coin.left -= 1
    }

    coins.retain(|coin| coin.left > 0)
}

fn rank(points: int) -> string {
    if points >= 50 {
        "silver"
    } else if points >= 10 {
        "bronze"
    } else {
        "none"
    }
}

every(1) {
    tick()
    print(rank(coins.len()))
}
```

Five more: two players' saves changed one after the other, which `Purse.trade` saves both or neither of; a property set on two lines in a row; a function's ScreenGui with a `Parent` of its own, made inside another Instance's block; `CharacterAutoLoads = false` where the server makes the world, which a player with no character is hardly sent; and a screen that calls a function value, or is made in one, which is set once.

### A screen can show who can play

`Players.playing()` in a screen was an error about a name of Rivet's own framework, and on a client `player.life()` was `nil` for ever unless an `on Players.spawned` had started there. Now both sides hear joins and lives from the start, and both only read, so a screen follows them. [Properties that follow](guides/screens.md#properties-that-follow)

```rivet,before
client var here = 0

client {
    on Players.entered |_, stay| {
        here += 1

        on stay.ended {
            here -= 1
        }
    }
}

client fn count_label() -> TextLabel {
    TextLabel(Text: "{here} here")
}
```

```rivet,new
client fn count_label() -> TextLabel {
    TextLabel(Text: "{Players.playing().len()} here")
}
```

### What is built in the world stays as it was built

Salient's supply crate walked after the engineer who dropped it: its `CFrame` read `soldier.at`, and a property follows what it reads. That is right on a screen and was never meant in the world, in any of 1,042 programs. Now a Part, a light or a sound follows only what is there to change it later: a `var` at the top of a file or one a handler sets, a tag's field, a service's property and the clock. A loop's `var`, a `let` and what a function was given stay as they were, with nothing to write. [What is built in the world stays](guides/screens.md#what-is-built-in-the-world-stays)

```rivet,before
fn block(at: Vector3) {
    Part(Position: at, Size: Vector3(4, 8, 4), Anchored: true, Parent: workspace)
}

fn walls() {
    var from = 0

    while from < 5 {
        let at = Vector3(from * 4, 4, 0)
        block(at)
        from += 1
    }
}
```

```rivet,new
fn block(at: Vector3) {
    Part(Position: at, Size: Vector3(4, 8, 4), Anchored: true, Parent: workspace)
}

fn walls() {
    var from = 0

    while from < 5 {
        block(Vector3(from * 4, 4, 0))
        from += 1
    }
}
```

### Studio's own services are a plugin's

`StudioService`, `DraggerService` and eleven more that only Studio has were let through in a game, where `GetService` gives `nil` or stops the script. Now each is the error `Selection` was. [plugin](errors.md#plugin-a-studio-plugins-names-used-in-a-game-or-a-games-in-a-plugin)

```text
main.rivet:1:7: error[plugin]: `StudioService` is there only in a Studio plugin
```

### A model is a file with names

A model came in by hand, through Studio's importer or a script of the game's own, and where its muzzle is was typed into the code. An `asset struct` now names the file, its parts and points have the file's names, and a wrong one is an error. An animation's moments come from its file too. A build for players stops when a file has no line in `credits.toml`, changed since its upload, or passes the game's own limits. [Models](guides/assets.md#models-by-the-names-in-their-file)

```rivet,before
type Carbine = Model {
    Body: BasePart
}

let MUZZLE = Vector3(0, 0.5, -3.5)
let MAG_OUT = 0.33

fn fire(gun: Carbine) {
    flash(gun.Body.CFrame * MUZZLE)
}
```

```rivet,piece
asset struct Armory {
    @file("art/carbine.glb")
    gun: Model

    @file("art/carbine.glb")
    reload: Animation
}

fn fire(gun: Armory.gun) {
    flash(gun.Body.Muzzle.WorldPosition)
}

let mag_out = Armory.reload.moments.mag_out
```

### A dropped call says so

A server remote drops a call whose values don't fit, such as a text of more than 200 characters, and nothing told you: the button did nothing. In Studio and in a test the server's output now says it, the first time for each remote. A live server stays quiet. A `CFrame` or `Color3` sent alone with a number that isn't a real one in it, as a cheater can, is dropped too; it was let through. [Remotes](guides/remotes.md)

```text
the server dropped Ana's call of the remote "say": it holds a text of more than 200 characters
```

### Rows stay in their list's order

A list that went from Ana, Bo, Cy to Cy, Ana, Bo kept its three rows, and kept them where they were: a leaderboard could show 4, 1, 2, 3. A line an `if` made again came back last. Now every child of a `UIListLayout` or `UIGridLayout` stays in the order written, with no change to your code. Rivet gives them their `LayoutOrder`; where you give one yourself, the order is yours. [Lists and choices](guides/screens.md#lists-and-choices-for-if-and-match-in-the-tree)

```rivet,before
struct Score {
    name: string
    coins: int
}

fn board(scores: [Score]) -> Frame {
    Frame() {
        UIListLayout()

        for (i, score) in scores.enumerate() {
            TextLabel(Text: "{i}. {score.name}", LayoutOrder: i)
        }

        TextLabel(Text: "Play a round to get on the board", LayoutOrder: 1_000)
    }
}
```

```rivet,new
struct Score {
    name: string
    coins: int
}

fn board(scores: [Score]) -> Frame {
    Frame() {
        UIListLayout()

        for (i, score) in scores.enumerate() {
            TextLabel(Text: "{i}. {score.name}")
        }

        TextLabel(Text: "Play a round to get on the board")
    }
}
```

### A list shows its children in the order written

Roblox sorts what a `UIListLayout` or `UIGridLayout` lays out by name unless it is told otherwise, so every Frame came above every TextLabel, and ten of our games showed a title below its rows. `SortOrder` is `.LayoutOrder` now where the code says none; `SortOrder: .Name` sorts by name. [Lists and choices](guides/screens.md#lists-and-choices-for-if-and-match-in-the-tree)

```rivet,before
fn board() -> Frame {
    Frame() {
        UIListLayout(SortOrder: .LayoutOrder)  -- without it, the bar shows above the title
        TextLabel(Text: "Best times")
        Frame(Name: "Bar")
    }
}
```

```rivet,new
fn board() -> Frame {
    Frame() {
        UIListLayout()
        TextLabel(Text: "Best times")
        Frame(Name: "Bar")
    }
}
```

### A loop's Instances that all follow one `var` warn

A property follows a `var`, so when a loop sets it again before anything waits, every Instance the loop made moves to the last value. A map's walls, a sea and a river's water were each drawn in one place, and nothing said so. The warning shows the line that keeps the value. [Screens](guides/screens.md#properties-that-follow)

```rivet,before
fn sea() {
    var x = 0

    while x < 1024 {
        Part(Name: "Sea", Position: Vector3(x, 0, 0), Anchored: true, Parent: workspace)
        x += 64
    }
}
```

```rivet,new
fn sea() {
    var x = 0

    while x < 1024 {
        let position = Vector3(x, 0, 0)
        Part(Name: "Sea", Position: position, Anchored: true, Parent: workspace)
        x += 64
    }
}

sea()
```

### A Roblox call that gives two values gives both

`camera.WorldToViewportPoint` gives a place and whether it is on the screen, and it was `any`, so the second was lost, and taking both apart stopped in the game. It and nineteen more, such as `Players.GetUserThumbnailAsync` and `part.CanSetNetworkOwnership`, give a tuple now. [Types](../language.md#types)

```rivet,before
client {
    let camera = workspace.CurrentCamera!
    let point: Vector3 = camera.WorldToViewportPoint(Vector3(0, 5, 0))
    print("{point.X}")
}
```

```rivet,new
client {
    let camera = workspace.CurrentCamera!
    let (point, on_screen) = camera.WorldToViewportPoint(Vector3(0, 5, 0))
    print("{point.X} {on_screen}")
}
```

### Save at once, and know it worked

A save is written once a minute, and a game couldn't ask for one or hear that it was written. So a death that is for good, or a prize, was told up to a minute before it was kept, and a server that stopped in that minute took it back. `await Soldier.save(player)` gives `true` once the store has it. [Saving at once](guides/saving.md#saving-at-once)

```rivet,before
saved struct Soldier {
    dead: bool = false
}

fn fall(player: Player) {
    let soldier = Soldier.of(player) ?? return
    soldier.dead = true
    print("{player.Name} is dead, for good")
}
```

```rivet,new
saved struct Soldier {
    dead: bool = false
}

fn fall(player: Player) {
    let soldier = Soldier.of(player) ?? return
    soldier.dead = true

    if await Soldier.save(player) {
        print("{player.Name} is dead, for good")
    }
}
```

### What a trade gives comes once it is done

A trade changed both saves at once, and one that couldn't be written put each field back as it was before. In the half second between, a player could spend the coins they were given, and coins they earned were lost with the trade. Now a trade takes at once and gives once it is done, and one that couldn't be written gives back only what it took. No game's code changes. [Trades between players](guides/saving.md#trades-between-players)

```rivet,before
saved struct Chest {
    coins: int = 0
    gems: int = 0
}

fn sell(seller: Player, buyer: Player) {
    spawn {
        -- `false` after ten seconds of a failing data store
        let _ = await Chest.trade(seller, buyer, |from, to| {
            from.gems -= 1
            to.gems += 1
            from.coins += 10
            to.coins -= 10
        })
    }

    -- The seller had these 10 coins at once, to spend. And this one was gone when the trade was.
    Chest.of(seller)!.coins += 1
}
```

```rivet,new
saved struct Chest {
    coins: int = 0
    gems: int = 0
}

fn sell(seller: Player, buyer: Player) {
    spawn {
        let _ = await Chest.trade(seller, buyer, |from, to| {
            from.gems -= 1
            to.gems += 1
            from.coins += 10
            to.coins -= 10
        })
    }

    -- The gem is gone, the 10 coins are still to come, and this one stays whatever becomes of the trade.
    Chest.of(seller)!.coins += 1
}
```

### No version of a game saves over what it can't read

A value a server couldn't read became the field's default, and the next save wrote that default over it. It happened to players who went from a new server to an old one while an update went round, and to everyone when an update changed a field's type by mistake. Now the value stays saved until the game sets the field, and an older server lets a player go whose save it can't read. [While an update goes round](guides/saving.md#while-an-update-goes-round)

```rivet,before
-- On a server from before `Legend` was added
print(Hero.of(player)!.rank)  -- Rookie, and saved as that
```

```rivet,new
enum Rank {
    Rookie
    Veteran
}

saved struct Hero {
    rank: Rank = .Rookie
}

-- On the same server: there is no save to change, and the game may hear why
on Hero.not_loaded |player, why| {
    print("{player.Name} needs a newer server: {why}")
}
```

### A save holds an enum's cases with their values

A saved field could hold an enum only when its cases held nothing, so what a man is doing was kept as a name and every case's values beside it, by hand. Now it is one field. [What a field can hold](guides/saving.md#what-a-field-can-hold)

```rivet,before
enum Hold {
    Fit
    Down
    Carried
}

saved struct Soldier {
    hold: Hold = .Fit
    left: number? = nil
    by: string? = nil
}

fn hit(soldier: Soldier) {
    soldier.hold = .Down
    soldier.left = 60
    soldier.by = nil
}
```

```rivet,new
enum Hold {
    Fit
    Down(left: number)
    Carried(by: string)
}

saved struct Soldier {
    hold: Hold = .Fit
}

fn hit(soldier: Soldier) {
    soldier.hold = .Down(left: 60)
}
```

### A save that doesn't load is never a new player's

When the data store failed as a player joined, `Soldier.of(player)` gave them a fresh soldier that was never saved, and the game couldn't tell. Now it stays `nil` while Rivet keeps asking, and after a minute the player is asked to join again. A game that wants to tell them itself hears `not_loaded`, and keeps them. In a test, `outage` makes the store fail. [When a save doesn't load](guides/saving.md#when-a-save-doesnt-load)

```rivet,new
saved struct Soldier {
    kills: int = 0
}

on Soldier.not_loaded |player, why| {
    print("{player.Name} waits for their soldier: {why}")
}

test("a soldier is there after an outage") {
    let ana = await join("Ana")
    Soldier.of(ana)!.kills = 3
    await leave(ana)
    outage(seconds: 30)
    let back = await join("Ana")
    expect(Soldier.of(back) == nil)
    await task.wait(45)
    expect(Soldier.of(back)!.kills == 3)
}
```

### A `let` that holds a function is on both sides

As one of plain values is. A name with a function in it was the server's alone, so a client had to make its own. What the function uses is checked on each side that reads the name. [Server and client](../language.md#server-and-client)

```rivet,before
struct Rule {
    reach: number
    fits: fn(number) -> bool
}

fn rule() -> Rule {
    Rule(reach: 12, fits: |far| far < 12)
}

client {
    print("{rule().fits(4)}")
}
```

```rivet,new
struct Rule {
    reach: number
    fits: fn(number) -> bool
}

let rule = Rule(reach: 12, fits: |far| far < 12)

client {
    print("{rule.fits(4)}")
}
```

### A client remote waits for the Instance it is sent

A part sent the moment it was made arrived as `nil`, though its type said `Part`. Now the function runs once it is there, for 10 seconds, and nothing in a game changes. `Model?` runs at once. A list of Instances can't be given back by a remote or held by a `synced var`, since nothing would wait for them. [Remotes](guides/remotes.md#an-instance-the-player-may-not-have-yet)

```rivet,before
struct Lot {
    model: Model
    price: int
}

synced var lots: [Lot] = []
```

```rivet,new
struct Lot {
    model: Model?
    price: int
}

synced var lots: [Lot] = []
```

### A remote sends a generic struct

A generic struct or enum goes through a remote when what it holds there does. Before, a library's struct with the game's own type inside had to be sent in pieces, or written once for each type. [Remotes](guides/remotes.md#what-a-remote-can-carry)

```rivet,before
struct SwordOffer {
    item: Sword
    price: int
}

struct PetOffer {
    item: Pet
    price: int
}

client remote fn show_offers(swords: [SwordOffer], pets: [PetOffer]) {
    print("{swords.len()} swords and {pets.len()} pets")
}
```

```rivet,new
struct Sword {
    damage: int
}

struct Pet {
    speed: number
}

struct Offer[T] {
    item: T
    price: int
}

client remote fn show_offers(swords: [Offer[Sword]], pets: [Offer[Pet]]) {
    print("{swords.len()} swords and {pets.len()} pets")
}
```

### What `task.delay` gives is a `thread`

It was `any`, which fits every type, so `let n: int = task.delay(1, spin)` compiled and stopped inside Luau. `after(1) { ... }` stays the form to write. [Types](../language.md#types)

```rivet,before
let spinning: any = coroutine.running()
```

```rivet,new
let spinning: thread = coroutine.running()
```

### A step that keeps something outside its thing is an error

A `step` of `rivet.act` can go back and run again. What it changes outside its thing isn't put back, so the count below grew by itself, and `math.random()` and `os.clock()` gave each side another number. Studio's check found some of these while the game ran. Now the compiler finds them, and says what to write instead. [Acting at once](guides/at-once.md#the-usual-slip)

```rivet,before
var dashes = 0

fn step(runner: Runner, at: Now) {
    if runner.near.left > 0 and runner.hands.dash.take() {
        dashes += 1
        runner.near.speed = 60 + math.random() * 5
    }
}
```

```rivet,new
use rivet.act.{Nothing, Press, Step, Thing}

struct Pace {
    left: int = 3
    dashes: int = 0
    speed: number = 16
}

struct Pads {
    dash: Press = Press()
}

fn step(
    runner: Thing[Pace, Nothing, Nothing, Pads],
    at: Step[Pace, Nothing, Nothing, Pads, string],
) {
    if runner.near.left > 0 and runner.hands.dash.take() {
        runner.near.dashes += 1
        runner.near.speed = 60 + Random(at.tick).NextNumber() * 5
    }
}
```

A step that goes through a map or a set is an error too where the order matters, as when the first one it comes to takes the most: the same keys come in another order on each side. [What to write](errors.md#again-a-function-that-runs-again-which-keeps-or-reads-what-doesnt-go-back)

A library of your own says the same with two marks: [`@again` and `@once`](../language.md#functions-that-run-again).

### Who is playing, who is in a part, a player's life: calls now

Each works its answer out when asked, and a call says so. They are Rivet code in the framework now, not the compiler's, so their source can be read. `on pad.entered`, `on Players.entered` and `on Players.spawned` read as they did. [Players](guides/players.md) and [Areas](guides/areas.md)

```rivet,before
let here = Players.playing
let inside = crown.players
let life = player.life ?? return
```

```rivet,new
let crown = Part(Parent: workspace, Anchored: true, CanCollide: false)

fn brace(player: Player) {
    let life = player.life() ?? return
    let inside = crown.players()
    print("{inside.len()} of {Players.playing().len()} are on the crown")

    on life.ended {
        print("{player.Name} is down")
    }
}

on Players.spawned |player, character, life| {
    brace(player)
}
```

### Your own methods on Roblox's classes

Only the compiler could add to a Roblox class. Now `impl` does, for the class and every class that is one, in every file of the game.

```rivet,before
fn top_of(part: BasePart) -> Vector3 {
    part.Position + Vector3(0, part.Size.Y / 2, 0)
}
```

```rivet,new
impl BasePart {
    fn top(self) -> Vector3 {
        self.Position + Vector3(0, self.Size.Y / 2, 0)
    }
}

let stand = Part(Parent: workspace, Anchored: true)
print(stand.top())
```

### A pair compares with `nil`

To ask only whether a call that may give a pair gave one, compare it.

```rivet,before
if let (_, _) = string.find("room #4", "#") {
    print("it has a number")
}
```

```rivet,new
if string.find("room #4", "#") != nil {
    print("it has a number")
}
```

## 15 December 2026

### A Luau module is used with the types it has

What a module of yours gives was written a second time in Rivet, and the copy drifted. Its own `export type`s say it. [Packages and Luau](guides/packages.md#luau-already-in-the-place)

```rivet,before
use "@game/ServerScriptService/Shop" as shop {
    fn price(item: string) -> int
}
```

```rivet,piece
use "@game/ServerScriptService/Shop" as shop

print(shop.price("Sword"))
```

### A Luau module that only starts needs no name

A Luau game starts its server with a script that requires each module. In Rivet each is one line.

```luau,before
require(ServerScriptService.RoundHandler)
```

```rivet,piece
use "@game/ServerScriptService/RoundHandler"
```

### A screen's helper function follows what it is given

A label a helper made was set once, so it stayed at "Round 1". Nothing you write changes; the helper now does what it looked like it did.

```rivet,before
client var round = 1

client fn title() -> TextLabel {
    TextLabel(Text: "Round {round}")
}

client {
    title()
}
```

```rivet,new
client var round = 1

client fn label(text: string) -> TextLabel {
    TextLabel(Text: text, TextScaled: true)
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        label("Round {round}")
    }

    every(60) {
        round += 1
    }
}
```

### Roblox's chat takes rich text

The chat shows tags, so its text is a `Rich`: tags are checked, and a player's name can't break them.

```luau,before
channel:DisplaySystemMessage(`<b>{escape(name)}</b> has levelled up`)
```

```rivet,new
client fn leveled(chat: TextChannel, name: string) {
    chat.DisplaySystemMessage("<b>{name}</b> has levelled up")
}
```

### A function can take a block, and say what it lasts until

`every` could wait and end `until` something only because the compiler knew it. Now a function of yours can too. [A function that lasts](guides/lifetimes.md#a-function-that-lasts)

```rivet,before
fn patrol(stops: [string], at: fn(string), life: Lifetime) {
    spawn until life {
        for stop in stops {
            at(stop)
            await task.wait(5)
        }
    }
}

let round = Lifetime()
patrol(["gate", "tower"], |stop| print(stop), round)
```

```rivet,new
fn patrol(stops: [string], at: block(string)) until life {
    spawn until life {
        for stop in stops {
            await at(stop)
            await task.wait(5)
        }
    }
}

let round = Lifetime()

patrol(["gate", "tower"]) until round |stop| {
    print(stop)
}
```

### A list or struct written out is on both sides

A table of plain numbers that no code changes was the server's alone. Each side now makes its own.

```rivet,before
struct Move {
    damage: int
}

let SLASH = Move(damage: 20)
client let SLASH_SHOWN = Move(damage: 20)
```

```rivet,new
struct Move {
    damage: int
}

let SLASH = Move(damage: 20)

client {
    print(SLASH.damage)
}
```

### Heads and hands are input

A headset's head and hands were read and sent by hand, and the server trusted them. Now they are a control like any other, checked to be within reach. [Heads and hands, for VR](guides/input.md#heads-and-hands-for-vr)

```luau,before
RunService.RenderStepped:Connect(function()
	handMoved:FireServer(VRService:GetUserCFrame(Enum.UserCFrame.RightHand))
end)
```

```rivet,new
input struct Body {
    @track(.RightHand)
    @reach(4)
    right: CFrame

    @keys(.MouseLeftButton, .ButtonR2, vr: .ButtonR1, touch: "Grab")
    grab: bool
}

on Body.grab.Pressed |player| {
    print(Body.of(player).right.Position)
}
```

### An Instance can be made `until` something ends

A highlight for one round was destroyed three lines away from where it was made, or forgotten. [An Instance made until](guides/lifetimes.md#an-instance-made-until)

```rivet,before
let glow = Highlight(Parent: body, FillColor: RED)

on round.ended {
    glow.Destroy()
}
```

```rivet,new
fn mark(body: Model, round: Lifetime) {
    let glow = Highlight(Parent: body) until round
    glow.FillColor = Color3.fromRGB(255, 60, 60)
}
```

### A player's field can last `until life`

What belongs to one life stayed after a death. The field says it, and goes back to its default when each life ends. [What lasts one life](guides/players.md#what-lasts-one-life-until-life)

```rivet,before
player struct Soldier {
    kills: int = 0
    shield: number = 0
}

on Players.spawned |player| {
    let soldier = Soldier.of(player) ?? return
    soldier.shield = 0
}
```

```rivet,new
player struct Soldier {
    kills: int = 0
    shield: number = 0 until life
}

on Players.entered |player| {
    let soldier = Soldier.of(player) ?? return
    soldier.shield = 100
}
```

### A character's life ends at death

A character stays in the world for seconds after it dies, so work tied to its body ran on in the dead. `Players.spawned` gives the life, which ends at death. [A character's life](guides/lifetimes.md#a-characters-life)

```luau,before
local function onCharacter(character)
	local heartbeat = RunService.Heartbeat:Connect(function()
		regen(character)
	end)

	character:WaitForChild("Humanoid").Died:Once(function()
		heartbeat:Disconnect()
	end)
end
```

```rivet,new
on Players.spawned |_, character, life| {
    on RunService.Heartbeat until life |dt| {
        character.Humanoid.Health += dt
    }
}
```

### A game's lines are `text` blocks, one for each language

A missing key or value in a translation was found by a player. Now a line left out, or a value it doesn't show, stops the build. [Translations](guides/text.md#translations)

```luau,before
local ok, text = pcall(translator.FormatByKey, translator, "Full", { holds = 3 })
label.Text = if ok then text else "Your basket holds 3 eggs"
```

```rivet,new
text Say in English {
    Full(holds: int) => "Your basket holds <b>{holds}</b> eggs"
}

text Say in Spanish {
    Full(holds) => "Tu cesta lleva <b>{holds}</b> huevos"
}

print(Say.Full(holds: 3).text(.Spanish))
```

### An amount can have a type of its own

Tickets went where coins go, since both were an `int`. `type Coins: int` goes where an `int` goes, and no other `int` passes for it. [Values and types](tour/02-values.md)

```rivet,before
type Coins = int
type Tickets = int
```

```rivet,new
type Coins: int
type Tickets: int

var purse: Coins = 40
let fare: Coins = 5
purse -= fare
print(purse)
```

### A saved struct renamed keeps its saves

Its name is its data store, so a new name left every player's save behind. `@was` keeps it, and a rename without it is an error. [Changing a save's shape](guides/saving.md#changing-a-saves-shape)

```rivet,before
saved struct Yard {
    coins: int = 40
}
```

```rivet,new
@was(Garden)
saved struct Yard {
    coins: int = 40
}
```

### Every case of an enum is `.cases`

A list of the cases written by hand misses the next one added. Rivet has the list. `rivet fix` takes the old `fn all()` out. [Every case](tour/06-enums.md#every-case)

```rivet,before
enum Ore {
    Stone
    Iron

    fn all() -> [Ore] {
        [.Stone, .Iron]
    }
}

for ore in Ore.all() {
    print(ore)
}
```

```rivet,new
enum Ore {
    Stone
    Iron
}

for ore in Ore.cases {
    print(ore)
}
```

### `==` with a list just made is an error

It asks whether two are the same list, so it was always false. The error says what to write. [The same one](tour/08-collections.md#the-same-one)

```rivet,before
if carried == [] {
    print("nothing carried")
}
```

```rivet,new
let carried: [string] = []

if carried.len() == 0 {
    print("nothing carried")
}
```

### Rich text is a type, `Rich`

Roblox says nothing of a tag left open, and a player's name could break the text. Rivet reads the tags as it compiles, and escapes what goes in. [Rich text](guides/text.md#rich-text)

```luau,before
label.RichText = true
label.Text = `<b>{escape(player.DisplayName)}</b> won <font color="#{GOLD:ToHex()}">gold</font>`
```

```rivet,new
let GOLD = Color3.fromRGB(255, 206, 84)

fn won(player: Player) -> Rich {
    "<b>{player.DisplayName}</b> won <font color={GOLD}>gold</font>"
}

on Players.entered |player| {
    TextLabel(Text: won(player), Parent: workspace)
}
```

### Numbers and counts for players: `rivet.text`

Every game wrote its commas and its "1 coin, 2 coins" again, often wrong for negative numbers. [Numbers and counts](guides/text.md#numbers-and-counts)

```luau,before
local function addCommas(n: number): string
	return tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse()
end
```

```rivet,new
use rivet.text.{count, grouped, ordinal, short}

print("{grouped(-123456)} {short(45_600_000)} {ordinal(22)} {count(3, "goose", "geese")}")
```

### The shared clock, read by hand, warns

`workspace.GetServerTimeNow()` gives a bare number that mixes with any other. `Moment.now()` is the same clock, and doesn't.

```rivet,before
let started = workspace.GetServerTimeNow()
```

```rivet,new
let started = Moment.now()
print(Moment.now() - started < 1)
```

### Values in a pattern stand in their order

`Move(to, from)` swapped the two with no word. A value's own name at another's place is now an error.

```rivet,before
match step {
    Move(to, from) => (to - from).Magnitude
    Rest => 0
}
```

```rivet,new
enum Step {
    Move(from: Vector3, to: Vector3)
    Rest
}

fn length(step: Step) -> number {
    match step {
        Move(from, to) => (to - from).Magnitude
        Rest => 0
    }
}

print(length(.Rest))
```

### A case says where it goes

A guard went from chasing to listening, which the game never meant. The cases say each move, and a wrong one is an error. [States that go somewhere](tour/06-enums.md#states-that-go-somewhere)

```rivet,before
enum Watch {
    Patrol
    Listen
    Chase
}
```

```rivet,new
enum Watch {
    Patrol -> Listen | Chase
    Listen -> Chase | Patrol
    Chase -> Patrol
}

var watch = Watch.Patrol
watch = .Listen
```

### `until` a state ends with its case

A timer checked whether its state was still there when it rang, with a count to tell one time from the next. [Until a state](guides/lifetimes.md#until-a-state)

```rivet,before
gem.drops += 1
let drop = gem.drops

after(12) {
    if gem.drops == drop and gem.hold == .Dropped {
        gem.hold = .Stand
    }
}
```

```rivet,new
enum Hold {
    Stand -> Dropped
    Dropped -> Stand
}

struct Gem {
    hold: Hold = .Stand
}

fn drop(gem: Gem) {
    gem.hold = .Dropped

    after(12) until gem.hold {
        gem.hold = .Stand
    }
}

drop(Gem())
```

### A sort's `>=`, and a lerp written out, warn

`>=` turns tied items around, and a lerp by hand can miss its end by the last digit. `rivet fix` writes both.

```rivet,before
board.sort(|a, b| a.score >= b.score)
let size = low + (high - low) * t
```

```rivet,new
struct Row {
    score: int
}

let board = [Row(score: 3), Row(score: 9)]
board.sort(|a, b| a.score > b.score)

let size = math.lerp(0.2, 0.9, 1)
print("{board[1].score} {size}")
```

### A weighted pick is `rivet.random`'s `pick`

Three games wrote the same loop over weights. A test gives the roll.

```rivet,before
var left = math.random(1, 100)

for find in Find.cases {
    left -= find.weight()

    if left <= 0 {
        return find
    }
}
```

```rivet,new
use rivet.random.{pick}

let finds = ["bottle cap", "old coin"]
let found = pick(finds, |find| if find == "old coin" { 1 } else { 9 }, math.random())
print(found ?? "nothing")
```

### The server hears a press by name, and limits it

A press went to the server through a remote written beside it. Now the server hears the press itself, with its limit. [How often](guides/input.md#how-often)

```rivet,before
@limit(per_second: 4)
server remote fn cast(player: Player, at: Vector3) {
    print("{player.Name} casts at {at}")
}

client {
    on Fishing.cast.Pressed |aim| {
        cast(aim.at)
    }
}
```

```rivet,new
input struct Fishing {
    @keys(.MouseLeftButton, .ButtonR2)
    @limit(per_second: 4)
    cast: Aim
}

on Fishing.cast.Pressed |player, aim| {
    print("{player.Name} casts at {aim.at}")
}
```

### `Players.entered`: play starts when a player can play

Roblox names a player before their save has loaded, so a round began with someone who couldn't play yet. `Players.entered` comes once they can, and `Players.playing()` lists them. [Waiting for players](guides/players.md#waiting-for-players)

```rivet,before
on Players.PlayerAdded |player| {
    print("{player.Name} joins {Players.GetPlayers().len() - 1} others")
}
```

```rivet,new
on Players.entered |player| {
    print("{player.Name} joins {Players.playing().len() - 1} others")
}
```

### `every(n)` keeps its schedule

A loop that waits loses up to a frame each turn, and one stop ended it for good. `every` waits to the next turn's time, and a stop ends that turn alone. [Timers](tour/11-events.md#timers)

```rivet,before
spawn {
    loop {
        await task.wait(0.25)
        drop_coin()
    }
}
```

```rivet,new
every(0.25) {
    print("a coin drops")
}
```

### An `Aim` says where a press aims

A gamepad has no mouse, so a shot went where the mouse last was. An `Aim` is the mouse, the middle of the screen, or the tap. [Aiming](guides/input.md#aiming)

```rivet,before
let mouse = me.GetMouse() ?? return

on Placing.turret.Pressed {
    build(.Turret, mouse.Hit.Position)
}
```

```rivet,new
client input struct Placing {
    @keys(.MouseLeftButton, .ButtonR2)
    turret: Aim
}

client {
    on Placing.turret.Pressed |aim| {
        print("a turret at {aim.at}")
    }
}
```

### A saved struct holds a set

"Does the player have it" was a map to `true`. Old saves still load. [What a field can hold](guides/saving.md#what-a-field-can-hold)

```rivet,before
saved struct Fighter {
    powers: [string: bool] = ["Dash": true]
}
```

```rivet,new
saved struct Fighter {
    powers: Set[string] = Set(["Dash"])
}

fn learn(player: Player, power: string) {
    let fighter = Fighter.of(player) ?? return
    fighter.powers.add(power)
}

on Players.entered |player| {
    learn(player, "Shield")
}
```

### A `fn` inside a block can wait

A helper written inside a block couldn't wait, though it was only ever called by its name.

```rivet,before
client {
    fn greet() {
        await task.wait(1)   -- error: a function value can't wait
        print("hello")
    }
}
```

```rivet,new
client {
    fn greet() {
        await task.wait(1)
        print("hello")
    }

    await greet()
}
```

### `WaitForChild` with a name alone is never `nil`

It waits until the child is there, so there is nothing to check. With a time to give up, it may be `nil`.

```rivet,before
let coins = await stats.WaitForChild("Coins") ?? return
```

```rivet,piece
let coins = await stats.WaitForChild("Coins")
let gems = await stats.WaitForChild("Gems", 10) ?? return
```

### A Roblox callback is an error that names Rivet's form

`OnServerInvoke`, `ProcessReceipt` and the like each have a form in Rivet that checks more. The error writes it.

```rivet,before
remote.OnServerInvoke = buy
```

```rivet,new
server remote fn buy(player: Player, item: string) -> bool {
    print("{player.Name} wants {item}")
    item == "Sword"
}
```

### A server remote gives back several values

An answer of two values needed a struct made only for it. [An ask that gets an answer](guides/remotes.md#an-ask-that-gets-an-answer)

```rivet,before
struct Bought {
    ok: bool
    message: string
}
```

```rivet,new
server remote fn buy(player: Player, item: string) -> (bool, string) {
    (false, "{player.Name}, there is no {item}")
}

client {
    let (ok, message) = await buy("Speed")
    print("{ok} {message}")
}
```

### A name made in an Instance's block is seen after it

A model whose parts the game keeps had to be built flat, each part with its `Parent`. [Children in a block](tour/10-instances.md#children-in-a-block)

```rivet,before
let model = Model(Name: "Dummy")
let root = Part(Name: "HumanoidRootPart", Anchored: true, Parent: model)
model.PrimaryPart = root
model.Parent = workspace
```

```rivet,new
let model = Model(Name: "Dummy", Parent: workspace) {
    let root = Part(Name: "HumanoidRootPart", Anchored: true)
}

model.PrimaryPart = root
```

### A list walked with each item's place

`for` gave the items or the places, never both. [Lists](tour/08-collections.md#lists)

```rivet,before
for i in 1..fish.len() {
    print("{i}. {fish[i]}")
}
```

```rivet,new
let fish = ["perch", "carp"]

for (i, name) in fish.enumerate() {
    print("{i}. {name}")
}
```

### A count for each key is `counts[k] += 1`

A missing key counts from 0. A list's place takes `+=` too. [Maps](tour/08-collections.md#maps)

```rivet,before
bag[ore] = (bag[ore] ?? 0) + 1
```

```rivet,new
let bag: [string: int] = [:]
bag["iron"] += 1
print(bag["iron"] ?? 0)
```

### `Fighter.mine`: a client reads its own player struct

A cooldown was sent to its player by a remote after each change. The server's change now reaches them by itself. [What their screen shows of it](guides/players.md#what-their-screen-shows-of-it-mine)

```rivet,before
client let ready_at: [string: number] = [:]

client remote fn cooled(ability: string, seconds: number) {
    ready_at[ability] = os.clock() + seconds
}
```

```rivet,new
player struct Fighter {
    ready: Moment = Moment.now()
}

on Players.entered |player| {
    let fighter = Fighter.of(player) ?? return
    fighter.ready = Moment.now() + 5
}

client fn waiting() -> bool {
    Fighter.mine.ready > Moment.now()
}

client {
    print(waiting())
}
```

### Operators on your own structs

Adding two costs was a function with a name of its own. The method is named by its operator. [Operators](tour/05-structs.md#operators)

```rivet,before
let total = add_loads(cart, load)
```

```rivet,new
value struct Load {
    stone: int
    iron: int

    fn +(self, other: Load) -> Load {
        Load(stone: self.stone + other.stone, iron: self.iron + other.iron)
    }
}

var cart = Load(stone: 0, iron: 0)
cart += Load(stone: 1, iron: 4)
print(cart)
```

### Luau's own library, as Luau types it

`table.find` gave `any` or refused its values. Each now has Luau's own type, and a call Rivet has a method for says so.

```rivet,before
let at = table.find(wares, "lamp", 1)
```

```rivet,new
let wares = string.split("rope,lamp", ",")
print("{wares.contains("lamp")} {string.upper(wares[1])}")
```

### A struct taken apart into names

Each field was read on a line of its own. A field goes by its name, never its place. [Taking a struct apart](tour/05-structs.md#taking-a-struct-apart)

```rivet,before
let from = shot.from
let to = shot.to
```

```rivet,new
struct Shot {
    from: Vector3
    to: Vector3
}

fn length(shot: Shot) -> number {
    let Shot(from, to) = shot
    (to - from).Magnitude
}

print(length(Shot(from: Vector3(0, 0, 0), to: Vector3(0, 3, 4))))
```

### `rivet fix` rewrites an old form

From here on, when a form changes, the old one is an error whose fix writes the new one: `rivet fix my-game` changes the whole game.

```rivet,before
on Garden.loaded |player, garden| {
    print("{player.Name} has {garden.coins}")
}
```

```rivet,new
saved struct Garden {
    coins: int = 40
}

on Garden.added |player, garden| {
    print("{player.Name} has {garden.coins}")
}
```

### Any number of values: `string...`

Luau's `...` has no types. Inside, it is a list. [Any number of values](tour/03-functions.md#any-number-of-values)

```luau,before
local function announce(round: number, ...: string)
	print(`Round {round}: {table.concat({ ... }, ", ")}`)
end
```

```rivet,new
fn announce(round: int, winners: string...) {
    print("Round {round}: {winners.join(", ")}")
}

announce(3, "Ana", "Bo")

let finalists = ["Cy", "Di"]
announce(4, finalists...)
```

### `Hoard.trade` changes two players' saves together

Two saves written one after the other lose or copy an item when a server stops between them. A trade changes both, or neither. [Trades between players](guides/saving.md#trades-between-players)

```rivet,before
giver.gems -= 1
taker.gems += 1
```

```rivet,new
saved struct Hoard {
    gems: int = 3
}

fn give(from: Player, to: Player) {
    let given = await Hoard.trade(from, to, |giver, taker| {
        if giver.gems < 1 {
            return
        }

        giver.gems -= 1
        taker.gems += 1
    })

    print(given)
}

on Players.entered |player| {
    let other = Players.playing().find(|p| p != player) ?? return
    await give(player, other)
}
```

### `value struct`: equal by what it holds

Two structs with the same fields were not equal, so a grid's key was a string made of its numbers. [Value structs](tour/05-structs.md#value-structs)

```rivet,before
let owners: [string: string] = [:]
owners["{x},{y}"] = "Ana"
```

```rivet,new
value struct Tile {
    x: int
    y: int
}

let owners: [Tile: string] = [:]
owners[Tile(x: 1, y: 2)] = "Ana"
print(owners[Tile(x: 1, y: 2)] ?? "nobody")
```

### Part of a list: `list[a..b]`

The last five lines of a feed were copied by a loop. [Lists](tour/08-collections.md#lists)

```rivet,before
let last: [string] = []

for i in feed.len() - 4..feed.len() {
    last.push(feed[i])
}
```

```rivet,new
let feed = ["a", "b", "c", "d", "e", "f"]
let last = feed[feed.len() - 4..feed.len()]
print(last.join(" "))
```

### A character's own moves say so: `: Moves`

A field named `walk` replaced a character's walk only if some line far away said so. Now the struct says it. `rivet fix` adds it. [A character's walk, run and idle](guides/assets.md#a-characters-walk-run-and-idle)

```rivet,before
asset struct Heavy {
    @id(616168032)
    walk: Animation
}
```

```rivet,new
asset struct Heavy: Moves {
    @id(616168032)
    walk: Animation
}

on Players.spawned |_, character, life| {
    Heavy.animate(character) until life
}
```

### A struct that `for` walks says it is an `Iterator`

Any struct with a method called `next` could be walked, meant or not. `rivet fix` adds it.

```rivet,before
struct Countdown {
    left: int

    fn next(self) -> int? {
        self.left -= 1
        if self.left < 0 { nil } else { self.left }
    }
}
```

```rivet,new
struct Countdown: Iterator {
    left: int

    fn next(self) -> int? {
        self.left -= 1
        if self.left < 0 { nil } else { self.left }
    }
}

for n in Countdown(left: 3) {
    print(n)
}
```

### A client buys a product with `.buy()`

`coin_pack()` read as if it ran the function, and opened Roblox's purchase prompt. `rivet fix` writes the new call. [Robux purchases](guides/saving.md#robux-purchases)

```rivet,before
on pack.Activated {
    coin_pack()
}
```

```rivet,new
saved struct Fighter {
    coins: int = 0
}

@product("250 coins", robux: 25)
server remote fn coin_pack(player: Player, fighter: Fighter) {
    fighter.coins += 250
    print("{player.Name} has {fighter.coins}")
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        let pack = TextButton(Text: "250 coins")

        on pack.Activated {
            coin_pack.buy()
        }
    }
}
```

### A save's handler is `on Garden.added`

A player struct and a tag struct already said `added`; a saved struct said `loaded`. One word for one thing. `rivet fix` writes it. [Using it](guides/saving.md#using-it)

```rivet,before
on Garden.loaded |player, garden| {
    print("{player.Name} has {garden.coins}")
}
```

```rivet,new
saved struct Garden {
    coins: int = 40
}

on Garden.added |player, garden| {
    print("{player.Name} has {garden.coins}")
}
```

### A loop with a name

Leaving two loops at once took a flag the outer one tested. [Loops](tour/04-control-flow.md#loops)

```rivet,before
var missed = false

for wall in walls {
    if missed {
        break
    }
}
```

```rivet,new
let rows = [[1, 2], [3, 0], [5, 6]]

search: for row in rows {
    for n in row {
        if n == 0 {
            print("found it")
            break search
        }
    }
}
```

### Methods on enums

A price for each ore was a function beside the enum, named for it by hand. [Methods](tour/06-enums.md#methods)

```rivet,before
fn ore_worth(ore: Ore) -> int {
    match ore {
        Stone => 1
        Iron => 5
    }
}
```

```rivet,new
enum Ore {
    Stone
    Iron

    fn worth(self) -> int {
        match self {
            Stone => 1
            Iron => 5
        }
    }
}

print(Ore.Iron.worth())
```

### `on part.entered`: who walks into a part

`Touched` fires for each foot, and `TouchEnded` as a leg lifts. `entered` gives the player, once, and `stay` ends as they leave. [Areas and hits](guides/areas.md)

```luau,before
pad.Touched:Connect(function(hit)
	local player = Players:GetPlayerFromCharacter(hit.Parent)

	if player and not inside[player] then
		inside[player] = true
		print(player.Name)
	end
end)
```

```rivet,new
let pad = Part(Size: Vector3(8, 1, 8), Anchored: true, Parent: workspace)

on pad.entered |player, stay| {
    print("{player.Name} is on the pad")

    every(1) until stay {
        print("still there")
    }
}
```

### `rivet.hits`: a ray that names the player it hit

Every game built the same params, then climbed from the part to the player. [Rays and swings](guides/areas.md#rays-and-swings)

```luau,before
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { character }
local result = workspace:Raycast(from, to - from, params)
```

```rivet,new
use rivet.hits.{ray}

fn shoot(body: Character, from: Vector3, to: Vector3) {
    let hit = ray(from, to, except: [body]) ?? return

    if let victim = hit.player {
        print("{victim.Name} is hit")
    }
}

on Players.spawned |_, character| {
    shoot(character, Vector3(0, 5, 0), Vector3(0, 5, 50))
}
```

### Sounds and images from the game's own files

An id was copied by hand from the site that gave it. `rivet assets` uploads the file and keeps its id. [Sounds and images from the game's files](guides/assets.md#sounds-and-images-from-the-games-files)

```rivet,before
asset struct Bell {
    @id(75946704103621, volume: 0.8)
    chime: Sound
}
```

```rivet,piece
asset struct Bell {
    @file("sounds/chime.wav", volume: 0.8)
    chime: Sound
}
```

### `story`: one screen, shown without playing to it

A screen in some state was seen only by playing until it came. [Seeing a screen without playing](guides/screens.md#seeing-a-screen-without-playing)

```luau,before
-- Play the game, wait for a lot, and bid from a second client.
```

```rivet,new
client fn panel(leader: string) -> Frame {
    Frame(Size: UDim2(0, 300, 0, 80)) {
        TextLabel(Text: "{leader} leads")
    }
}

story("Ana leads") {
    panel("Ana")
}
```

### A Robux product is named and priced in code

It was made by hand on Roblox's site, and its number copied in. `rivet products` makes it, and keeps the number. [Robux purchases](guides/saving.md#robux-purchases)

```rivet,before
@product(3485522871)
server remote fn coin_pack(player: Player, fighter: Fighter) {
    fighter.coins += 250
}
```

```rivet,new
saved struct Fighter {
    coins: int = 0
}

@product("250 coins", robux: 25)
server remote fn coin_pack(player: Player, fighter: Fighter) {
    fighter.coins += 250
    print("{player.Name} has {fighter.coins}")
}
```

### Traits: what several types can do

A function for anything with a price took a second function that gives the price. [Traits](tour/05-structs.md#traits)

```rivet,before
fn cheapest[T](items: [T], price: fn(T) -> int) -> T?
```

```rivet,new
trait Priced {
    fn price(self) -> int
}

struct Rope: Priced {
    length: int

    fn price(self) -> int {
        self.length * 2
    }
}

fn total[T: Priced](items: [T]) -> int {
    var sum = 0

    for item in items {
        sum += item.price()
    }

    sum
}

print(total([Rope(length: 3), Rope(length: 5)]))
```

### A game's lists: `find`, `contains`, `filter`, `map`, `pop`

Nineteen loops in our games looked for one item by hand. [Lists](tour/08-collections.md#lists)

```rivet,before
var found: Row? = nil

for row in board {
    if row.name == name {
        found = row
        break
    }
}
```

```rivet,new
struct Row {
    name: string
    score: int
}

let board = [Row(name: "Ana", score: 3), Row(name: "Bo", score: 9)]
let bo = board.find(|row| row.name == "Bo")
let names = board.map(|row| row.name)

print("{bo?.score ?? 0} {names}")
```

### `Moment`: a point on the clock every side shares

A round's end was sent as seconds left, again and again, or read against the wrong clock. A `Moment` is sent once, and mixing it with a plain number is an error. [A countdown everyone sees](guides/screens.md#a-countdown-everyone-sees)

```luau,before
local ends = workspace:GetServerTimeNow() + 180
local left = ends - os.clock() -- wrong, and no error
```

```rivet,new
use rivet.time.{clock_to}

synced var ends = Moment.now()
ends = Moment.now() + 180

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        TextLabel(Text: clock_to(ends))
    }
}
```

### A case named among a case's values matches that case

`Err(TooPoor)` made a new name that took every error, so each one printed "too poor".

```rivet,before
match buy(25) {
    Ok(left) => print("left: {left}")
    Err(TooPoor) => print("too poor")   -- ran for every error
    Err(SoldOut) => print("sold out")
}
```

```rivet,new
enum No {
    TooPoor
    SoldOut
}

fn buy(coins: int) -> Result[int, No] {
    if coins < 10 { Err(.TooPoor) } else { Err(.SoldOut) }
}

match buy(25) {
    Ok(left) => print("left: {left}")
    Err(TooPoor) => print("too poor")
    Err(SoldOut) => print("sold out")
}
```

### `assert`

```rivet,before
if players <= 0 {
    error("a pot is shared by someone")
}
```

```rivet,new
let players = 2
assert(players > 0, "a pot is shared by someone")
```

### `print` shows any value

Luau prints a table as `table: 0x...`. Rivet writes the value as you would. [Strings](tour/01-first-script.md#strings)

```rivet,before
print("{spot.X}, {spot.Y}")
```

```rivet,new
struct Row {
    name: string
    points: int
}

print([Row(name: "Ana", points: 3)])
print(["Ana": 9, "Cy": 4])
```

### Type aliases: `type Shots = [Player: int]`

A long type was written again wherever it was used.

```rivet,before
let arrows: [Player: [Vector3]] = [:]
let spells: [Player: [Vector3]] = [:]
```

```rivet,new
type Shots = [Player: [Vector3]]

let arrows: Shots = [:]
let spells: Shots = [:]
print(arrows.len() + spells.len())
```

### `bench`: a game's own timings

A timing was a script around `os.clock()`, thrown away after. `rivet bench` runs these, and `rivet test` keeps them working.

```luau,before
local started = os.clock()

for i = 1, 1000 do
	carve(i)
end

print((os.clock() - started) / 1000)
```

```rivet,new
fn carve(seed: int) -> int {
    seed * 31 % 7
}

bench("carving") {
    var seed = 1

    measure {
        seed = carve(seed) + 1
    }

    expect(seed > 0)
}
```

### `event fn`: a game's own event

A signal library passes any values, and its handlers are let go of by hand. An event says what it carries, and is fired by calling it. [Events of your own](tour/11-events.md#events-of-your-own)

```luau,before
local honeyMade = Signal.new() -- (jars: number, by: string)

honeyMade:Connect(function(jars, by)
	print(`{by} made {jars}`)
end)

honeyMade:Fire(2, "Ana")
```

```rivet,new
event fn honey_made(jars: int, by: string)

on honey_made |jars, by| {
    print("{by} made {jars}")
}

honey_made(2, "Ana")
```

### Rivet's own framework

Seventeen games had the same 13 lines for a note on the screen. What every game writes again now comes with Rivet, written in Rivet. [Rivet's framework](tour/13-files.md#rivets-framework)

```rivet,before
client var note = ""

client remote fn tell(text: string) {
    note = text

    after(4) {
        note = ""
    }
}
```

```rivet,new
use rivet.note.{tell}
use rivet.round.{count_down, wait_for_players}

synced var left = 0

spawn {
    await wait_for_players(2)

    await count_down(20, |seconds| {
        left = seconds
    })

    tell.all("Go!")
}
```

### `list.sort`

Three games sorted a board by hand. Ties keep the order they had. [Lists](tour/08-collections.md#lists)

```luau,before
table.sort(rows, function(a, b)
	return a.worth > b.worth
end)
```

```rivet,new
struct Row {
    worth: int
}

let rows = [Row(worth: 3), Row(worth: 9)]
rows.sort(|a, b| a.worth > b.worth)
print(rows[1].worth)
```

### `@leaderboard`

A folder that must be called `leaderstats`, a value for each column, and a line at each change. Now a word above the field. [The leaderboard](guides/players.md#the-leaderboard)

```rivet,before
on Fighter.loaded |player, fighter| {
    Folder(Name: "leaderstats", Parent: player) {
        IntValue(Name: "Wins", Value: fighter.wins)
    }
}
```

```rivet,new
saved struct Fighter {
    @leaderboard
    wins: int = 0
}
```

### `player struct`: what a player has while they are here

A map from player to a table, a function that makes one, and a handler that forgets it. [What a player has while here](guides/players.md#what-a-player-has-while-here-player-struct)

```rivet,before
let ready: [Player: Ready] = [:]

on Players.PlayerRemoving |player| {
    ready.remove(player)
}
```

```rivet,new
player struct Soldier {
    kills: int = 0
}

on Players.entered |player| {
    let soldier = Soldier.of(player) ?? return
    soldier.kills += 1
}
```

### A key written twice in a map is an error

The first value was lost with no word.

```rivet,before
let prices = ["sword": 10, "shield": 8, "sword": 12]
```

```rivet,new
let prices = ["sword": 12, "shield": 8]
print(prices.len())
```

### Rivet warns of a likely slip

Code that checks but is probably wrong, or takes a Luau way where Rivet has a form, now gives a warning that names the fix, and `rivet check` fails on it. [Errors explained](errors.md)

```rivet,before
let text = "ready"

if text == "ready" {
    print("go")
}

let unused = 5
```

```rivet,new
let text = "ready"

if text == "ready" {
    print("go")
}
```

### `asset struct`: animations and sounds by name

An id copied wherever it plays, loaded onto each character by hand. [Animations and sounds](guides/assets.md)

```luau,before
local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://522635514"
local track = body.Humanoid.Animator:LoadAnimation(animation)
track:Play()
```

```rivet,new
asset struct Axe {
    @id(522635514, priority: .Action)
    chop: Animation
}

on Players.spawned |_, character| {
    Axe.of(character).chop.Play()
}
```

### A screen follows a Roblox service's properties

What device a player holds can change while they play. A property that reads it now follows it.

```rivet,before
client var display = GuiService.ViewportDisplaySize

client {
    GuiService.GetPropertyChangedSignal("ViewportDisplaySize").Connect(|| {
        display = GuiService.ViewportDisplaySize
    })
}
```

```rivet,new
client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        UIScale(Scale: if GuiService.ViewportDisplaySize == .Large { 1.6 } else { 1 })
    }
}
```

### `input struct`: a player's controls, once for every device

A key, a gamepad button and a touch button were three pieces of code and a remote. [Input](guides/input.md)

```luau,before
UserInputService.InputBegan:Connect(function(input, typing)
	if not typing and (input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonY) then
		nextJar:FireServer()
	end
end)
```

```rivet,new
input struct Net {
    @keys(.Q, .ButtonY, touch: "Jar")
    jar: bool
}

on Net.jar.Pressed |player| {
    print("{player.Name} takes the next jar")
}
```

## 14 December 2026

### `Lifetime`: what code ends

`until` ended things only with an Instance, so a round made a Folder just to destroy it. [A Lifetime](guides/lifetimes.md#a-lifetime)

```rivet,before
let round = Folder(Name: "Round")

on RunService.Heartbeat until round |dt| {
    print(dt)
}

round.Destroy()
```

```rivet,new
let round = Lifetime()

on RunService.Heartbeat until round |dt| {
    print(dt)
}

round.end()
```

### `?.` skips the rest of its chain

Each step after the first needed its own `?.`, though only the first can be `nil`. [Nil and optional values](tour/07-nil.md)

```rivet,before
let position = player.Character?.HumanoidRootPart?.Position
```

```rivet,new
on Players.entered |player| {
    let position = player.Character?.HumanoidRootPart.Position
    print(position ?? Vector3.zero)
}
```

### `int.parse` and `number.parse`

Luau's `tonumber` also reads "inf" and "nan", which a player can send to break a sum. [Strings to numbers](tour/02-values.md#strings-to-numbers)

```luau,before
local amount = tonumber(text)
```

```rivet,new
let amount = int.parse("25") ?? 0
print(amount)
```

### A default can be a named constant

```rivet,before
struct World {
    max_id: int = 256
}
```

```rivet,new
let MAX_ID = 256

struct World {
    max_id: int = MAX_ID
}

print(World().max_id)
```

### `copy()`

A struct was copied by a function that named every field, and forgot the next one added.

```rivet,before
fn copy(state: State) -> State {
    State(pos: state.pos, vel: state.vel)
}
```

```rivet,new
struct State {
    pos: Vector3
    vel: Vector3
}

let state = State(pos: Vector3.zero, vel: Vector3.one)
let saved = state.copy()
print(saved.vel)
```

### `var (a, b) = f()`

A part of an answer that changes had to be named twice.

```rivet,before
let (moved, _) = split(9)
var left = moved
```

```rivet,new
fn split(n: int) -> (int, int) {
    (n // 2, n % 2)
}

var (left, right) = split(9)
left += 1
print("{left} {right}")
```

### A blank line around every block

The owner found the code "bunched together with no empty lines in between, making it harder to read". `rivet fmt` now sets parts apart, and gives a long Instance a line for each property.

```rivet,before
fn finish(won: bool) {
    let label = TextLabel(Text: "The end", Size: UDim2(1, -24, 0, 26), Position: UDim2(0, 12, 0, 8), TextScaled: true)
    if won {
        label.Text = "You won"
    }
    print(label.Text)
}
```

```rivet,new
client fn finish(won: bool) -> TextLabel {
    let label = TextLabel(
        Text: "The end",
        Size: UDim2(1, -24, 0, 26),
        Position: UDim2(0, 12, 0, 8),
        TextScaled: true,
    )

    if won {
        label.Text = "You won"
    }

    label
}
```

### `as?` asks an `any` what it holds

A save from an older game may be a number or a table. Asking gives the type, or `nil`.

```rivet,before
let coins: int = saved ?? 0   -- a table saved by a newer game reads as a number
```

```rivet,new
fn coins_in(saved: any) -> int {
    if let old = saved as? int {
        return old
    }

    let fields = saved as? [string: any] ?? return 0
    fields["coins"] as? int ?? 0
}

print("{coins_in(40)} {coins_in(nil)}")
```

### `if let` with several values, and `while let`

```rivet,before
loop {
    let (name, points) = next_row() ?? break
    print(name, points)
}
```

```rivet,new
var rows = [("Ana", 3), ("Bo", 9)]

while let (name, points) = rows.pop() {
    print("{name} {points}")
}
```

### `synced var`: state every client sees

A remote for each change, another for whoever joins, and a copy on each client. Now the server changes a `var`. [State every client sees](guides/synced.md)

```rivet,before
client var bid = 0

client remote fn show_bid(newest: int) {
    bid = newest
}

on Players.PlayerAdded |player| {
    show_bid(player, 120)
}
```

```rivet,new
synced var bid = 0

on Players.entered |player| {
    print("{player.Name} bids")
    bid += 10
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        TextLabel(Text: "{bid} coins")
    }
}
```

### `await` waits for what an Instance holds

On a client, a model's parts may not be there yet. `await` waits for every child its type names, and gives up when the model goes. [Waiting for what isn't there yet](tour/11-events.md#waiting-for-what-isnt-there-yet)

```rivet,before
let humanoid = await body.WaitForChild("Humanoid", 10) as? Humanoid ?? return
```

```rivet,new
type Chest = Model {
    Lid: BasePart
}

fn open(model: Instance) {
    let chest = await model as? Chest ?? return
    chest.Lid.Transparency = 1
}

on workspace.ChildAdded |child| {
    await open(child)
}
```

### Roblox's own children are typed

A character's parts were found by name and checked in every game. [Roblox's own children are typed](tour/10-instances.md#robloxs-own-children-are-typed)

```rivet,before
let root = player.Character?.FindFirstChild("HumanoidRootPart") as? BasePart ?? return
```

```rivet,new
on Players.entered |player| {
    let root = player.Character?.HumanoidRootPart ?? return
    print(root.Position)
}
```

### `Set[T]`

"Is it in there" was a map to `true`. [Sets](tour/08-collections.md#sets)

```rivet,before
let seen: [string: bool] = [:]
seen["Ana"] = true
```

```rivet,new
let seen: Set[string] = Set([])
seen.add("Ana")
print(seen.has("Ana"))
```

### `catch` gives a Roblox call's error as a value

[Roblox calls that fail](tour/09-results.md#roblox-calls-that-fail)

```luau,before
local ok, box = pcall(workspace.FindFirstChild, workspace, "Box")
```

```rivet,new
match catch workspace.FindFirstChild("Box") {
    Ok(box) => print(box?.Name ?? "no box")
    Err(problem) => warn("Roblox said: {problem}")
}
```

### A server remote can answer

A question to the server took two remotes and a table of waiting threads. [An ask that gets an answer](guides/remotes.md#an-ask-that-gets-an-answer)

```luau,before
local opened = openChest:InvokeServer(chest)
```

```rivet,new
server remote fn open_chest(player: Player, name: string) -> bool {
    print("{player.Name} opens {name}")
    true
}

client {
    if await open_chest("gold") {
        print("open")
    }
}
```

### `x is T`

```rivet,before
if (thing as? Part) != nil {
    print("a part")
}
```

```rivet,new
let thing = workspace.FindFirstChild("Thing")

if thing is Part {
    print("a part")
}
```

### A function inside a function

```rivet,before
let step = |n: int| print(n)   -- couldn't call itself
```

```rivet,new
fn count_down(from: int) {
    fn step(n: int) {
        if n > 0 {
            print(n)
            step(n - 1)
        }
    }

    step(from)
}

count_down(3)
```

### Defaults, and values named in a call

`teleport(player, spot, true)`: which value is `true`? [Defaults and named values](tour/03-functions.md#defaults-and-named-values)

```rivet,before
fn heal(health: number, amount: number?) -> number {
    health + (amount ?? 10)
}
```

```rivet,new
fn heal(health: number, amount: number = 10) -> number {
    health + amount
}

print("{heal(50)} {heal(50, amount: 25)}")
```

### Tuples: a function gives back several values

[Tuples](tour/08-collections.md#tuples)

```luau,before
local function lowHigh(items: { number }): (number, number)
	return math.min(table.unpack(items)), math.max(table.unpack(items))
end
```

```rivet,new
fn split(coins: int, people: int) -> (int, int) {
    (coins // people, coins % people)
}

let (each, left) = split(100, 3)
print("{each} {left}")
```

### `@latest` before a client remote

State sent many times a second needs only its newest value, so it may go the fast way that drops some. [State that only needs its newest value](guides/remotes.md#state-that-only-needs-its-newest-value)

```luau,before
local showRound = Instance.new("UnreliableRemoteEvent")
```

```rivet,new
client var seconds = 0

@latest
client remote fn show_time(left: int) {
    seconds = left
}

show_time.all(30)

client {
    print(seconds)
}
```

### `for` over a map

[Maps](tour/08-collections.md#maps)

```luau,before
for name, age in ages do
	print(name, age)
end
```

```rivet,new
let ages = ["Ana": 9, "Bo": 12]

for (name, age) in ages {
    print("{name}: {age}")
}
```

### Generic structs and enums

A box for each type it holds, written once. [Generic structs](tour/05-structs.md#generic-structs)

```rivet,before
struct IntBox {
    value: int
}

struct TextBox {
    value: string
}
```

```rivet,new
struct Box[T] {
    value: T
}

let coins = Box(value: 5)
let name = Box(value: "Ana")
print("{coins.value} {name.value}")
```

### Methods

A struct's functions stood beside it, named for it by hand. [Methods](tour/05-structs.md#methods)

```rivet,before
fn coin_worth(coin: Coin, bonus: int) -> int {
    coin.value + bonus
}
```

```rivet,new
struct Coin {
    value: int

    fn worth(self, bonus: int) -> int {
        self.value + bonus
    }
}

print(Coin(value: 5).worth(2))
```

### A client sends structs and lists, and the server checks them

A client can send anything. The check of every field, by its type, was the longest part of a remote. [What a remote can carry](guides/remotes.md#what-a-remote-can-carry)

```luau,before
if type(design) ~= "table" or type(design.name) ~= "string" or type(design.sails) ~= "number" then
	return
end
```

```rivet,new
struct Design {
    name: string
    sails: int
}

@limit(per_second: 1)
server remote fn launch(player: Player, design: Design) {
    print("{player.Name} launches {design.name}, with {design.sails} sails")
}
```

### `list.remove`, `list.join`, `map.len` and `map.clear`

```luau,before
table.remove(names, 1)
print(table.concat(names, ", "))
```

```rivet,new
let names = ["Ana", "Bo", "Cy"]
names.remove(1)
print(names.join(", "))

let picks = ["Ana": "red"]
print(picks.len())
picks.clear()
```

### `defer` cleans up, however a block ends

What a thread made stayed when the thread was ended from outside. [defer](guides/lifetimes.md#defer)

```rivet,before
spawn until round {
    let shield = ForceField(Parent: body)
    await task.wait(10)
    shield.Destroy()   -- never runs when the round ends first
}
```

```rivet,new
fn protect(body: Model, round: Lifetime) {
    spawn until round {
        let shield = ForceField(Parent: body)

        defer {
            shield.Destroy()
        }

        await task.wait(10)
    }
}
```

### A test plays players

Stand-in players and remotes were built by hand for each check. [Tests that play players](tour/14-tests.md#tests-that-play-players)

```luau,before
local player = { Name = "Ana", UserId = 1 } -- a made-up player
```

```rivet,new
player struct Visitor {
    greeted: bool = false
}

on Visitor.added |_, visitor| {
    visitor.greeted = true
}

test("a visitor is greeted") {
    let ana = await join("Ana")
    expect(Visitor.of(ana)!.greeted)
}
```

### A Luau package is used whole, with its types

`rivet add` puts it in the game, and a wrong call is an error. [Using a Luau package](guides/packages.md#using-a-luau-package)

```luau,before
local Signal = require(ReplicatedStorage.Packages.Signal)
local hits = Signal.new()
```

```rivet,piece
use signal

let hits: signal.Signal[int] = signal.new()
```

### A model's children have types

Each child was found by its name, its class checked, its `nil` handled. The model's type now says what it holds. [Types for your own models](tour/10-instances.md#types-for-your-own-models)

```rivet,before
let lid = model.FindFirstChild("Lid") as? BasePart ?? return
let glow = lid.FindFirstChild("Glow") as? PointLight ?? return
```

```rivet,new
type Chest = Model {
    Lid: BasePart { Glow: PointLight }
}

on workspace.ChildAdded |child| {
    let chest = child as? Chest ?? return
    chest.Lid.Glow.Brightness = 3
}
```

### `entity struct`: many things at once

A thousand stars as a thousand tables is slow. An entity's fields are kept together, and a loop over them is fast. [Many things at once](guides/entities.md)

```rivet,before
struct Star {
    height: number
}

let stars: [Star] = []
stars.push(Star(height: 100))
```

```rivet,new
entity struct Star {
    height: number
}

Star.add(height: 100)

on RunService.Heartbeat |dt| {
    for star in Star {
        star.height -= dt * 40

        if star.height < 0 {
            Star.remove(star)
        }
    }
}
```

### A string a client sends is at most 200 characters

A very long one could stop the server. A remote that takes more says so. [What a remote can carry](guides/remotes.md#what-a-remote-can-carry)

```luau,before
if type(text) ~= "string" or #text > 800 or (utf8.len(text) or 501) > 500 then
	return
end
```

```rivet,new
@limit(per_second: 1, text: 500)
server remote fn shout(player: Player, text: string) {
    print("{player.Name}: {text}")
}
```

### A tag struct's field can hold an Instance

Two tagged parts were matched by a number kept equal by hand.

```rivet,before
tag struct Lever: BasePart {
    door: int = 1
}
```

```rivet,new
tag struct Lever: BasePart {
    door: BasePart?
}

for lever in Lever {
    let door = lever.door ?? continue
    door.CanCollide = false
}
```

### A test can wait

Its waits move a clock of its own, so a minute of game time takes no time. [Time that jumps](tour/14-tests.md#time-that-jumps)

```luau,before
-- Play for a minute, and watch.
```

```rivet,new
var over = false

fn start_round() {
    after(60) {
        over = true
    }
}

test("a round ends after a minute") {
    start_round()
    await task.wait(61)
    expect(over)
}
```

### `@product`: a Robux purchase, given exactly once

The receipt handler every game writes by hand, and where a mistake loses a player's money. [Robux purchases](guides/saving.md#robux-purchases)

```luau,before
MarketplaceService.ProcessReceipt = function(receipt)
	local profile = profiles[Players:GetPlayerByUserId(receipt.PlayerId)]

	if profile == nil then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	-- given already? give it, save it, and only then:
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
```

```rivet,new
saved struct Fighter {
    coins: int = 0
}

@product("250 coins", robux: 25)
server remote fn coin_pack(player: Player, fighter: Fighter) {
    fighter.coins += 250
    print("{player.Name} has {fighter.coins}")
}
```

### `tag struct`: a tag and its attributes, typed

A misspelt attribute or a wrong type was found by playing. [Tags and attributes](guides/tags.md)

```luau,before
CollectionService:AddTag(part, "Rock")
part:SetAttribute("hits", 3)
local hits = part:GetAttribute("hits") :: number
```

```rivet,new
tag struct Rock: BasePart {
    hits: int = 3
}

let rock = Rock.add(Part(Parent: workspace), hits: 5)
rock.hits -= 1

for each in Rock {
    print(each.hits)
}
```

### Generic functions

One function for a list of any type. [Generic functions](tour/03-functions.md#generic-functions)

```luau,before
local function best<T>(items: { T }, score: (T) -> number): T?
	local top: T? = nil
	local most = -math.huge

	for _, item in items do
		if score(item) > most then
			top = item
			most = score(item)
		end
	end

	return top
end
```

```rivet,new
fn best[T](items: [T], score: fn(T) -> number) -> T? {
    var top: T? = nil
    var most = -math.huge

    for item in items {
        if score(item) > most {
            top = item
            most = score(item)
        }
    }

    top
}

print(best(["a", "long", "word"], |w| string.len(w)) ?? "none")
```

### An `int` stays whole

A division by zero gives `inf` in Luau, and a price with a fraction got into a sum. [Whole numbers and numbers](tour/02-values.md#whole-numbers-and-numbers)

```luau,before
local each = chest // people -- inf when nobody is here
```

```rivet,new
let chest = 100
let people = 3
let each = chest // people
let price: int = math.round(2.5 * 5)
print("{each} {price}")
```

### `?.` and `!`

`?.` reads through a `nil`. `!` says the value is there, and stops at that line when it isn't. [Nil and optional values](tour/07-nil.md)

```luau,before
local character = player.Character
local head = character and character:FindFirstChild("Head")
```

```rivet,new
on Players.entered |player| {
    let head = player.Character?.FindFirstChild("Head")
    print(head?.Name ?? "no head")
}
```

### Results: a failure with a reason, and `try`

A `pcall` gives an error that is text or anything, and a failure nobody looks at goes unseen. A `Result` nobody looks at is an error. [Results and errors](tour/09-results.md)

```luau,before
local ok, result = pcall(buy, coins, price)

if not ok then
	warn(result)
end
```

```rivet,new
enum No {
    TooPoor
}

fn buy(coins: int, price: int) -> Result[int, No] {
    if price > coins {
        return Err(.TooPoor)
    }

    Ok(coins - price)
}

fn buy_two(coins: int, price: int) -> Result[int, No] {
    let left = try buy(coins, price)
    buy(left, price)
}

print(buy_two(25, 10) ?? 0)
```

### `test` and `expect`

A check beside the code it checks, run by `rivet test`. [Tests](tour/14-tests.md)

```luau,before
return function()
	describe("pickSide", function()
		it("puts a newcomer on the smaller side", function()
			expect(pickSide(3, 2)).to.equal("Blue")
		end)
	end)
end
```

```rivet,new
fn pick_side(red: int, blue: int) -> string {
    if red < blue { "Red" } else { "Blue" }
}

test("a newcomer joins the smaller side") {
    expect(pick_side(3, 2) == "Blue")
}
```

### A game is a folder of files

`require` needs a path and an order. `use` names the file, and `pub` says what others may use. [Files and packages](tour/13-files.md)

```luau,before
local Hero = require(script.Parent.Hero)
print(Hero.price(3))
```

```rivet,piece
-- hero.rivet
pub fn price(level: int) -> int {
    level * 10
}

-- main.rivet
use hero.{price}

print(price(3))
```

### A client remote sends lists and structs

```rivet,before
client remote fn show_row(name: string, made: int)   -- one call for each row
```

```rivet,new
struct Row {
    name: string
    made: int
}

client var board: [Row] = []

client remote fn show_board(rows: [Row]) {
    board = rows
}

show_board.all([Row(name: "Ana", made: 3)])

client {
    print(board.len())
}
```

### `Workshop.mine`: a client's copy of its own player's save

Every change was sent by a remote, in every place that made one. [What their screen shows of it](guides/players.md#what-their-screen-shows-of-it-mine)

```rivet,before
client remote fn show_gears(gears: int) {
    label.Text = "{gears} gears"
}
```

```rivet,new
saved struct Workshop {
    gears: int = 0
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        TextLabel(Text: "{Workshop.mine.gears} gears")
    }
}
```

### A screen follows what it shows

A label was set again by hand after every change. A property follows the values it reads, and so do `for`, `if` and `match` in the tree. [Screens](guides/screens.md)

```luau,before
for _, row in list:GetChildren() do
	row:Destroy()
end

for i, name in names do
	addRow(list, i, name)
end
```

```rivet,new
client var names: [string] = []

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        for i in 1..names.len() {
            TextLabel(Text: "{i}. {names[i]}", LayoutOrder: i)
        }

        if names.len() == 0 {
            TextLabel(Text: "Nobody is here yet")
        }
    }

    names.push("Ana")
}
```

### An Instance's children go in a block after it

[Children in a block](tour/10-instances.md#children-in-a-block)

```rivet,before
let screen = ScreenGui(Name: "Shop", Parent: gui)
let buy = TextButton(Text: "Buy")
buy.Parent = screen
```

```rivet,new
client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Shop", Parent: gui) {
        let buy = TextButton(Text: "Buy") {
            UICorner(CornerRadius: UDim(0, 6))
        }

        on buy.Activated {
            print("bought")
        }
    }
}
```

### A saved field renamed with `@was`

A renamed field lost every player's value, with no word. [Changing a save's shape](guides/saving.md#changing-a-saves-shape)

```rivet,before
saved struct Progress {
    gold: int = 0
}
```

```rivet,new
saved struct Progress {
    @was(gold)
    coins: int = 0
}
```

### A save holds lists, maps, enums, Vector3s and structs

A data store keeps only plain tables, so each was turned into one by hand, and back. [What a field can hold](guides/saving.md#what-a-field-can-hold)

```luau,before
table.insert(data.plants, { seed = "Carrot", spot = { at.X, at.Y, at.Z } })
```

```rivet,new
enum Seed {
    Carrot
}

struct Plant {
    seed: Seed
    spot: Vector3
}

saved struct Garden {
    plants: [Plant] = []
}
```

### `until`: a handler, a timer or a thread ends with its owner

A handler added in a function was never removed, which is a leak. Now leaving out when it ends is an error. [Lifetimes and cleanup](guides/lifetimes.md)

```luau,before
local trove = Trove.new()
trove:AttachToInstance(arena)

trove:Connect(RunService.Heartbeat, function(dt)
	print(dt)
end)
```

```rivet,new
fn sweep(arena: Folder) {
    on RunService.Heartbeat until arena |dt| {
        print(dt)
    }

    after(5) until arena {
        print("five seconds in")
    }
}

sweep(Folder(Parent: workspace))
```

### `spawn` runs a block on its own

[spawn](tour/11-events.md#spawn)

```luau,before
task.spawn(function()
	while true do
		task.wait(5)
		print("a new round")
	end
end)
```

```rivet,new
spawn {
    await task.wait(5)
    print("a new round")
}

print("the game goes on")
```

### `await` before every call that can wait

While a call waits, other code runs, and the player may have left. Now you see where. [Waiting](tour/11-events.md#waiting)

```luau,before
task.wait(3)
play(Players:GetPlayers())
```

```rivet,new
fn rest() {
    await task.wait(3)
    print("rested")
}

await rest()
```

### `@limit` before a server remote

A client can call a remote a thousand times a second. [A client asks the server](guides/remotes.md#a-client-asks-the-server)

```luau,before
if not castLimit:check(player) then
	return
end
```

```rivet,new
@limit(per_second: 6)
server remote fn cast(player: Player, at: Vector3) {
    print("{player.Name} casts at {at}")
}
```

### `saved struct`: what a player keeps

Loading, saving, retries and two servers with one save, which every game gets wrong once. [Saving](guides/saving.md)

```luau,before
local ok, data = pcall(store.GetAsync, store, player.UserId)
-- retries, a lock against a second server, defaults, saving on leave and on shutdown
```

```rivet,new
saved struct Progress {
    coins: int = 40
}

fn pay(player: Player, amount: int) {
    let progress = Progress.of(player) ?? return
    progress.coins += amount
}

on Players.entered |player| {
    pay(player, 5)
}
```

### Remotes are functions

A `RemoteEvent` is found by name, and takes anything. A remote is called as a function, its values checked on arrival. [Remotes](guides/remotes.md)

```luau,before
ReplicatedStorage.Build.OnServerEvent:Connect(function(player, kind)
	if type(kind) ~= "string" then
		return
	end

	print(player.Name, kind)
end)
```

```rivet,new
server remote fn build(player: Player, kind: string) {
    print("{player.Name} {kind}")
}

client remote fn say(text: string) {
    print(text)
}

say.all("The base held!")

client {
    build("Tower")
}
```

### `client { }`: both sides in one file

What runs on a player's computer sits beside what runs on the server, and using one side's names on the other is an error. [Server and client](tour/12-server-client.md)

```luau,before
-- StarterPlayerScripts/Welcome.client.luau
print(`Welcome, {game:GetService("Players").LocalPlayer.Name}`)
```

```rivet,new
client {
    print("Welcome, {Players.LocalPlayer!.Name}")
}
```

### A function written in place: `|x| x > 0`

[Function values](tour/03-functions.md#function-values)

```luau,before
local alive = filter(healths, function(health)
	return health > 0
end)
```

```rivet,new
let healths = [30, 0, 12]
let alive = healths.filter(|health| health > 0)
print(alive.len())
```

### `if let`

A read and its check in one line, with no name left over after. [if let](tour/07-nil.md#if-let)

```luau,before
local age = ages["Ana"]

if age ~= nil then
	print(age)
end
```

```rivet,new
let ages = ["Ana": 9]

if let age = ages["Ana"] {
    print(age)
}
```

### Enums whose cases hold values, and `match`

An enemy that is stunned has a time it wakes; one that walks has none. Leaving out a case is an error. [Enums and match](tour/06-enums.md)

```luau,before
if enemy.state == "Walking" then
	print("walks")
elseif enemy.state == "Stuned" then -- never true
	print(enemy.wakes)
end
```

```rivet,new
enum Goal {
    Walking
    Stunned(wakes: number)
}

fn say(goal: Goal) -> string {
    match goal {
        Walking => "walks"
        Stunned(wakes) => "wakes at {wakes}"
    }
}

print("{say(.Walking)} {say(.Stunned(5))}")
```

### Lists and maps with things in them

A list can't hold `nil`, and reading past its end stops at that line. [Lists, maps, sets and tuples](tour/08-collections.md)

```luau,before
local primes = { 2, 3, 5 }
print(primes[9]) -- nil, found much later
```

```rivet,new
let primes = [2, 3, 5]
primes.push(7)
let prices = ["wall": 5, "turret": 20]
print("{primes[4]} {prices["wall"] ?? 0}")
```

### `as?` asks an Instance its class

[Properties, methods and services](tour/10-instances.md#properties-methods-and-services)

```luau,before
if character and character:IsA("Model") then
	print(character.Name)
end
```

```rivet,new
on workspace.ChildAdded |child| {
    let model = child as? Model ?? return
    print(model.Name)
}
```

### A condition is a `bool`

`if count then` is true at 0 in Luau, so the slip runs.

```luau,before
if count then
	print("some")
end
```

```rivet,new
let count = 0

if count > 0 {
    print("some")
}
```

### A whole number is an `int`

Counts and indexes stay whole; a fraction can't get in. An `int` goes wherever a `number` does. [Whole numbers and numbers](tour/02-values.md#whole-numbers-and-numbers)

```luau,before
local coins = 40 -- a number, like 2.5
```

```rivet,new
var coins = 40
coins += 5
let half = coins / 2
print("{coins // 2} {half}")
```

### An Instance that may be missing says so

`Parent`, `FindFirstChild` and `GetPlayerFromCharacter` give `nil` in real games. [What may be nil](tour/10-instances.md#what-may-be-nil)

```luau,before
local player = Players:GetPlayerFromCharacter(hit.Parent)
print(player.Name) -- stops when a rolling ball touches it
```

```rivet,new
on workspace.ChildAdded |child| {
    let model = child as? Model ?? return
    let player = Players.GetPlayerFromCharacter(model) ?? return
    print(player.Name)
}
```

## 13 December 2026

The first day: the look everything since builds on. Three ways to write Rivet were laid side by side over the same game code, and braces won.

### Blocks are braces, and a block's last line is its value

```luau,before
local function rarity(roll: number): string
	if roll <= 20 then
		return "rare"
	else
		return "common"
	end
end
```

```rivet,new
fn rarity(roll: int) -> string {
    if roll <= 20 { "rare" } else { "common" }
}

print(rarity(5))
```

### `let` never changes, `var` can

```luau,before
local speed = 16
local coins = 0
coins += 1
```

```rivet,new
let speed = 16
var coins = 0
coins += 1
print("{speed} {coins}")
```

### Structs and Instances are made like calls

One form for your own types and Roblox's, with each value named.

```luau,before
local coin = Instance.new("Part")
coin.Name = "Coin"
coin.Anchored = true
coin.Parent = workspace
```

```rivet,new
let coin = Part(Name: "Coin", Anchored: true, Parent: workspace)
print(coin.Name)
```

### Square brackets for lists, maps and generics

A list and a map look different, and `{` is always a block.

```luau,before
local list: { number } = { 1, 2 }
local map: { [string]: number } = { Ana = 9 }
local empty = {}
```

```rivet,new
let list = [1, 2]
let map = ["Ana": 9]
let empty: [string: int] = [:]
print("{list.len()} {map.len()} {empty.len()}")
```

### Methods are called with a dot

The compiler knows which is a method, so `:` against `.` is no longer a bug.

```luau,before
part:Destroy()
```

```rivet,new
let part = Part(Parent: workspace)
part.Destroy()
```

### `T?`, `??` and `?? return`

Every `nil` is in a type, and handled where it appears.

```luau,before
local player = Players:GetPlayerFromCharacter(model)

if player == nil then
	return
end
```

```rivet,new
fn greet(name: string?) {
    let known = name ?? return
    print("hello, {known}")
}

greet("Ana")
greet(nil)
```

### One kind of string

Any string takes `{values}`, with no other quotes to remember.

```luau,before
print(`coins: {coins}`)
```

```rivet,new
let coins = 5
print("coins: {coins}")
```

### `!=`, and ranges `1..10`

Both ends of a range count, as Roblox counts from 1. `and`, `or`, `not`, `^`, `//` and `--` comments stay Luau's.

```luau,before
for i = 1, 3 do
	if i ~= 2 then
		print(i)
	end
end
```

```rivet,new
for i in 1..3 {
    if i != 2 {
        print(i)
    }
}
```

### A case is `.Neon` where its type is known

```luau,before
part.Material = Enum.Material.Neon
```

```rivet,new
let part = Part(Material: .Neon, Parent: workspace)
part.Shape = .Ball
```

### Events and timers take a block

The commonest nesting in game code reads as a block.

```luau,before
part.Destroying:Connect(function()
	print("gone")
end)

task.delay(5, function()
	print("five seconds later")
end)
```

```rivet,new
let part = Part(Parent: workspace)

on part.Destroying {
    print("gone")
}

after(5) {
    print("five seconds later")
}
```

### A word before a declaration makes it a game's

`saved struct`, `server remote fn`, `tag struct`: each new kind reuses `struct` and `fn`, with its options as `@words` above it, so no name is taken from you.

```luau,before
-- Each of these is a library, or a module of your own.
```

```rivet,new
saved struct Progress {
    @leaderboard
    coins: int = 0
}

@limit(per_second: 4)
server remote fn wave(player: Player) {
    print("{player.Name} waves")
}
```
