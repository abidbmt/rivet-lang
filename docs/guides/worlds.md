# What players build is there tomorrow

<!-- guide 105
job: walls, wrecks and crates that stay from one evening to the next, and sandbags that are never there twice
luau: a table a square in a data store, session locks and `UpdateAsync` by hand
-->

Forty players dig in for two hours. The next evening their walls stand where they left them, the crates hold what was put in, and the wreck by the bridge has one evening left.

`rivet.worlds` keeps such things in Roblox's data stores. The ground is cut into squares, and each square is saved by itself, so a wall that changes doesn't write the whole map.

## 1. Say what stays

A thing that stays is a plain struct. Name the world, then each kind of thing in it:

```rivet
use rivet.worlds.{Goods, World, things}

let EVENING = 86400

struct Wall {
    at: Vector3
    health: int = 100
}

struct Wreck {
    at: Vector3
    kind: string
}

struct Crate {
    at: Vector3
    shells: int = 0
}

let valley = World(name: "Valley", square: 128)
let walls = things(valley, "wall", Wall(at: Vector3.zero), |wall| wall.at, ends: .Most(300))
let wrecks = things(valley, "wreck", Wreck(at: Vector3.zero, kind: "tank"), |wreck| wreck.at, ends: .After(3 * EVENING))
let crates = things(valley, "crate", Crate(at: Vector3.zero), |crate| crate.at, ends: .Most(20))
```

Each kind has a name in the store, an example whose fields fill in what older ones lack, and a function that says where one stands.

`ends` isn't optional. What nobody takes away would grow for ever, so a kind either goes by itself, `.After(seconds)`, or a square holds only so many of it, `.Most(count)`. Without it the game doesn't compile.

Every field is kept. You never list them, so none can be forgotten.

## 2. Have the ground

A server asks for the ground between two corners. What stands there comes a moment later:

```rivet
let evening = Lifetime()

walls.added() until evening |wall, life| {
    Part(Name: "Wall", Position: wall.now.at, Size: Vector3(8, 4, 2), Anchored: true, Parent: workspace) until life
}

valley.hold(Vector3(-256, 0, -256), Vector3(255, 0, 255)) until evening
```

`added` runs for each wall that was there before and each that is built later. Its `life` ends when the wall goes, and takes the part with it.

One square belongs to one server at a time. A second server that asks for it waits until the first closes, or until it has been silent for 34 seconds. `await valley.loaded()` waits until all the ground is there.

## 3. Put, change, remove

```rivet
fn hit(wall_at: Vector3) {
    let wall = walls.all().find(|wall| (wall.now.at - wall_at).Magnitude < 4) ?? return
    wall.change(|wall| { wall.health -= 25 })

    if wall.now.health <= 0 {
        wall.remove()
    }
}

fn wrecked(at: Vector3) {
    if let Err(why) = wrecks.put(Wreck(at: at, kind: "tank")) {
        print(why.text())
    }
}
```

These count at once, and the store has them about six seconds later. `wall.now` can only be read: `change` is the way to write it. `put` says no when the square is full, or when this server doesn't have it.

If the server crashes, what changed in the last seconds is lost. For what may not be lost, `await wall.saved()` waits for the store and says `true` when it has it.

## 4. Out of a bag, into a wall

Here a crash hurts. The sandbags leave the bag, the server dies, and the wall was never saved. Or the other way round, and they are there twice.

What a player carries is a `Goods` in their save. Tell the world once where it is and how the save is written:

```rivet
saved struct Soldier {
    bag: Goods = Goods(things: ["sandbag": 10])
}

valley.bags(|player| Soldier.of(player)?.bag) |saving| {
    saving.kept = await Soldier.save(saving.player)
}
```

Then a change on both sides is one call, and it is done on both or on neither, whichever server dies when:

```rivet
fn build_wall(player: Player, at: Vector3) -> string {
    match await walls.build(player, Wall(at: at), |bag| { bag["sandbag"] -= 3 }) {
        Ok(_) => ""
        Err(why) => why.text()
    }
}

fn take_shells(player: Player, count: int) -> string {
    let crate = crates.all().find(|crate| crate.now.shells >= count) ?? return "No crate has that many"

    let done = await crate.trade(player, |crate, bag| {
        if crate.shells < count {
            return
        }

        crate.shells -= count
        bag["shell"] += count
    })

    match done {
        Ok(_) => ""
        Err(why) => why.text()
    }
}
```

- **`walls.build`** puts a thing for something out of the bag. It stands at once, and goes again if it couldn't be done.
- **`crate.trade`** changes a thing and the bag together. The lines may run more than once, so they only change the two values they get. If they change nothing, nothing happens.
- **`wall.take`** removes a thing and gives something back to the bag.
- A bag never goes below zero: the call answers "You need more: sandbag" instead.

What the lines take is gone at once. What they give is there when the store has it. On a real server that took half a second in the middle and 2.7 at most, with a trade every 15 seconds for each player. Whoever trades every four seconds without a rest waits 2.9 in the middle and 8.6 at most, because Rivet writes one player's save five times in a row and then once in six seconds. So show that it is on its way before the `await`: a trade that says nothing for three seconds looks broken. A trade moves counted goods, not a thing with fields of its own. Between two players, use `Soldier.trade` ([Saving](saving.md)); between a player and the world, this.

## 5. Try the next evening

`reopen` writes everything, lets go of the ground and reads it again, as tomorrow's server does. `later` moves the clock on:

```rivet
test("a wall stands the next evening, and its sandbags are gone from the bag") {
    let ana = await join("Ana")
    await valley.loaded()
    expect(await build_wall(ana, Vector3(10, 0, 10)) == "")
    hit(Vector3(10, 0, 10))

    await valley.reopen()
    expect(walls.len() == 1)
    expect(walls.all()[1].now.health == 75)
    expect(Soldier.of(ana)!.bag.things["sandbag"] == 7)
}

test("shells go from a crate into a bag") {
    let ana = await join("Ana")
    await valley.loaded()
    let _ = crates.put(Crate(at: Vector3(20, 0, 20), shells: 5))
    expect(await take_shells(ana, 4) == "")
    expect(Soldier.of(ana)!.bag.things["shell"] == 4)
    expect(await take_shells(ana, 4) == "No crate has that many")
}

test("a wreck is gone after three evenings") {
    await valley.loaded()
    wrecked(Vector3(-40, 0, 0))
    await valley.reopen(later: 2 * EVENING)
    expect(wrecks.len() == 1)
    await valley.reopen(later: EVENING)
    expect(wrecks.len() == 0)
}
```

```text
$ rivet test my-game
ok    a wall stands the next evening, and its sandbags are gone from the bag
ok    shells go from a crate into a bag
ok    a wreck is gone after three evenings
3 tests: 3 passed, 0 failed
```

## 6. When the game changes

- **A new field** gets its value from the example, in every wall that is already there.
- **A kind this version doesn't know** stays in the store untouched. So does a field that it doesn't know. An old server that is still running loses nothing of the new one.
- **Don't rename a kind or a field.** To the store it is another one.

## What it costs

A square kilometre in 64 squares, on a real server with Roblox's own store. For a minute, 40 pieces changed each second in ten of the squares, as forty people at work would do. Each number is the slowest of three runs on 2026-12-24.

| Pieces | 1,000 | 10,000 | 100,000 |
|---|---|---|---|
| Characters in the store | 101,739 | 1,017,085 | 10,170,099 |
| The largest square, of the 4,194,304 one key takes | 2,328 | 19,170 | 167,377 |
| Until everything stands again | 2.2 s | 2.2 s | 8.3 s |
| The library's part of a frame, at most, during the work | 1.2 ms | 1.4 ms | 2.5 ms |
| The same while it loads | 1.5 ms | 2.1 ms | 7.4 ms |

With 100,000 pieces, two or three frames of the first eight seconds go over 4 ms. To `put` a piece takes 0.015 ms.

A square that changes is written once in six seconds: ten writes a minute, however much changes in it. All squares together take at most 50 writes a minute and 12 for each player, and none while Roblox has fewer than ten requests left for the server.

| Requests a minute | The world, at most | Roblox gives the server | and the whole game |
|---|---|---|---|
| 1 player | 62 | 100 | 320 |
| 40 players | 530 | 1,660 | 1,100 |

So with one player and sixty squares changing at once, a change can wait a minute for its write.

## Where it ends

- **A square is full.** From 500,000 characters on, about 5,000 walls, nothing new is taken, and `put` and `build` say so. What stands can still change. A smaller `square:` spreads things over more keys.
- **Roblox's store is down.** The game goes on, changes wait in the server, and trades say no until it works again. `valley.behind()` gives the seconds that the oldest change has waited: show it to yourself.
- **A thing doesn't move from square to square.** It stays filed where it was put. For what walks or drives, remove it and put it again where it stops.
- **`.After` counts real time**, not hours played. Three evenings are three days.
- **Places are rounded.** They are kept to a thousandth of a stud, so tomorrow's `at` may differ from today's in the last digits. Don't compare with `==`.
