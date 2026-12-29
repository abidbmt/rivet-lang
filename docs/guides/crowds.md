# A crowd that finds its way

<!-- guide 220
job: a hundred enemies who come through two doors, round walls, and don't stand in each other
luau: a `Path` of PathfindingService for each enemy, computed again as players move, and bodies that jam
-->

A hundred enemies, a wall with two doors, and players behind it. This guide makes it from an empty folder in about 15 minutes: they take the door that is nearer to where they go, spread over both, push each other apart, and turn round when a door closes.

Two files of Rivet's framework do the hard part. `rivet.ways` knows the ways through a ground: one search for each goal, however many go there. `rivet.crowd` knows who is near whom, and pushes them apart.

## 1. The ground

The ways need to know which squares of the ground one can walk on. Where that comes from is your game's: a list, the height of the terrain, or what a ray hits. Here it is a map in letters, and the walls are built from the same letters:

```rivet
use rivet.crowd.{Crowd}
use rivet.ways.{Ways}

let CELL = 4        -- studs across a letter

let map = [
    "########################",
    "#...........#..........#",
    "#...........#..........#",
    "#...........#..........#",
    "#......................#",
    "#......................#",
    "#...........#..........#",
    "#...........#....####..#",
    "#...........#....#.....#",
    "#...........#....#.....#",
    "#...........#..........#",
    "#......................#",
    "#...........#..........#",
    "#...........#..........#",
    "########################",
]

let WIDE = string.len(map[1])

fn is_wall(x: int, z: int) -> bool {
    string.sub(map[z + 1], x + 1, x + 1) == "#"
}

let ways = Ways.of(WIDE, map.len(), CELL, |x, z| not is_wall(x, z))

fn block(x: int, z: int) -> Part {
    Part(
        Parent: workspace,
        Anchored: true,
        Size: Vector3(CELL, 12, CELL),
        Position: Vector3((x + 0.5) * CELL, 6, (z + 0.5) * CELL),
    )
}

for z in 0..map.len() - 1 {
    for x in 0..WIDE - 1 {
        if is_wall(x, z) {
            block(x, z)
        }
    }
}
```

`Ways.of` asks once for each square, counted from 0, and remembers. A ground that doesn't begin at 0, 0, 0 says where: `corner: Vector3(-200, 0, -200)`.

## 2. The way there

`heading` says which way to walk now to get from one place to another, one stud long. It is `nil` when no way leads there, and no length at all once one is there:

```rivet
let from = Vector3(8, 0, 8)
let to = Vector3(80, 0, 20)

if let way = ways.heading(from, to) {
    let next = ways.slide(from, from + way * 0.2)
    print("from {from} to {next}")
}
```

An enemy that goes that way a little in each step gets there. There is no path to keep and nothing to work out again when a player moves: ask in every step.

| Ask | And get |
|---|---|
| `ways.heading(from, to)` | which way to walk now |
| `ways.far(from, to)` | how long the walk is, or `nil`: who hears a shot, and which chest is nearest on foot |
| `ways.leads(from, to)` | whether any way leads there, for next to nothing |
| `ways.straight(from, to)` | whether nothing lies between |
| `ways.nearest_open(at)` | the place itself, or the nearest one that isn't in a wall |
| `ways.slide(from, to)` | where a step ends: at `to`, or along the wall in the way |

## 3. A hundred of them

Alone, that puts a hundred enemies on one spot. A `Crowd` keeps them apart. In each step it is emptied, everybody is put in where they want to be, and `push_apart` says where they come to stand:

```rivet
let SPEED = 14      -- studs a second
let RADIUS = 1.5

struct Enemy {
    at: Vector3
    body: Part
}

let enemies: [Enemy] = []
let crowd: Crowd[Enemy] = Crowd()

for i in 0..99 {
    let body = Part(
        Parent: workspace,
        Anchored: true,
        CanCollide: false,
        Size: Vector3(2, 5, 2),
        Color: Color3.fromRGB(90, 140, 70),
    )

    enemies.push(Enemy(at: Vector3(8 + i % 10 * 3, 0, 8 + i // 10 * 4.5), body: body))
}

fn step(dt: number, goals: [Vector3]) {
    crowd.clear()

    for enemy in enemies {
        let goal = nearest_of(goals, enemy.at) ?? break
        let way = ways.heading(enemy.at, goal) ?? Vector3.zero
        crowd.put(enemy, enemy.at + way * SPEED * dt, radius: RADIUS, was: enemy.at)
    }

    crowd.push_apart(ways, |enemy, at| {
        enemy.at = at
        enemy.body.Position = at + Vector3(0, 2.5, 0)
    })
}

fn nearest_of(places: [Vector3], at: Vector3) -> Vector3? {
    var best: Vector3? = nil
    var least = math.huge

    for place in places {
        let far = (place - at).Magnitude

        if far < least {
            best = place
            least = far
        }
    }

    best
}
```

- `radius:` is how big each is. A big one and small ones may stand in one crowd.
- `was:` is where each stood before the step. Who didn't move is left alone, and who walks into somebody else keeps to the right.
- `weight: 4` makes one four times as hard to push as the others.

## 4. After the players

```rivet
on RunService.Heartbeat |dt| {
    let goals: [Vector3] = []

    for player in Players.playing() {
        let body = player.Character ?? continue
        goals.push(body.GetPivot().Position)
    }

    step(dt, goals)
}
```

Play it: they come through both doors at you, and round the walls. `crowd.within(at, 6)` is everybody within 6 studs of a place, for a blast, and `crowd.nearest(at, 40, |enemy| true)` the nearest one, for a tower to shoot at.

## 5. A door closes

When the ground changes, change it where `Ways.of` asks, here in the letters, and say where. Only the squares round there are read again:

```rivet
fn close_upper_door() {
    for row in [5, 6] {
        map[row] = "#...........#..........#"
        block(12, row - 1)
    }

    ways.changed(Vector3(12, 0, 4) * CELL, Vector3(13, 0, 6) * CELL)
}
```

Whoever was on the way to that door turns round in the next step. Where no other door is left, `heading` is `nil`, and they stand.

## 6. A test

Whether all of them arrive is one test, off Roblox, in a second:

```rivet
test("a hundred come through the two doors") {
    let goal = Vector3(80, 0, 20)
    var seconds = 0.0

    while seconds < 30 and crowd.within(goal, 24).len() < 100 {
        step(1 / 60, [goal])
        seconds += 1 / 60
    }

    print("all there after {math.round(seconds)} seconds")
    expect(crowd.within(goal, 24).len() == 100)
}

test("a closed door is walked round") {
    let before = ways.far(from, to)!
    close_upper_door()
    let after = ways.far(from, to)!
    print("{math.round(before)} studs before, {math.round(after)} after")
    expect(after > before)
}
```

```text
$ rivet test my-game
ok    a hundred come through the two doors
ok    a closed door is walked round
2 tests: 2 passed, 0 failed
2 tests printed something: --verbose shows it
```

## Floors, ladders and wide ones

- **A ladder, or a wall to climb:** also a join. `long: 24` is what it is worth in studs, so that they climb only where walking round is longer. `ways.join_at(at, to)` gives its other end to who stands at it and has to go over it, and `nil` to anybody else: `enemy.at = ways.join_at(enemy.at, goal) ?? enemy.at`, before `heading`.
- **Wide ones,** a car or a giant: give them `Ways` of their own, whose `open` says no a square away from every wall.
- **A floor above:** `add_floor` is one more, and says how high it is in the world. What leads up is a join, from the last step of the stair to the first square upstairs. A house of 16 squares by 9, with a stair that climbs to the right:

```rivet,new
use rivet.ways.{Ways}

let CELL = 4

-- The stair is in the middle, five squares long, with a wall on both sides and one behind its last step.
let below = [
    "................",
    ".##############.",
    ".#............#.",
    ".#.######.....#.",
    ".#......#.....#.",
    ".#.######.....#.",
    ".#..............",
    ".##############.",
    "................",
]

-- Nothing where there is no floor: over the whole stair, and outside.
let above = [
    "                ",
    " ############## ",
    " #............# ",
    " #............# ",
    " #.     ......# ",
    " #............# ",
    " #............# ",
    " ############## ",
    "                ",
]

fn letter(map: [string], x: int, z: int) -> string {
    string.sub(map[z + 1], x + 1, x + 1)
}

fn open_above(x: int, z: int) -> bool? {
    let what = letter(above, x, z)
    if what == " " { nil } else { what == "." }
}

fn ways_in() -> Ways {
    let ways = Ways.of(16, 9, CELL, |x, z| letter(below, x, z) == ".")
    ways.add_floor(14, open_above)
    ways.join(Vector3(7.5, 0, 4.5) * CELL, Vector3(8.5 * CELL, 14, 4.5 * CELL))
    ways
}

let house = ways_in()

fn walked(from: Vector3, to: Vector3) -> number? {
    var at = from

    for step in 1..60 * 60 {
        if (at - to).Magnitude < 1 {
            return step / 60
        }

        at = house.join_at(at, to) ?? at
        at = house.slide(at, at + (house.heading(at, to) ?? return nil) * 14 / 60)
    }

    nil
}

test("from the garden up to the bed, and down again") {
    let garden = Vector3(62, 0, 2)
    let bed = Vector3(50, 14, 10)
    let up = walked(garden, bed)!
    let down = walked(bed, garden)!
    print("{math.round(up)} seconds up, {math.round(down)} down")
    expect(math.abs(up - down) < 1)
}
```

```text
$ rivet test house
ok    from the garden up to the bed, and down again
1 test: 1 passed, 0 failed
1 test printed something: --verbose shows it
```

  - `open` may say `nil` upstairs, where that floor isn't. False is a wall there or a closed door, and holds whoever is upstairs also where the ground floor under it is open.
  - Down a stair one goes by `join_at`, as over a ladder, or by falling: `slide` and `push_apart` take nobody off a floor. How high somebody is on a stair, your game says.
  - Give the places of feet. A player's `GetPivot().Position` is 3 studs over them, and at the top of a jump that counts as upstairs.
  - The floors come before the first join. A cellar is the ground of `Ways.of`, and its height is `corner.Y`.

## What it costs

1,200 soldiers who each walk by themselves took 3.3 ms of a step on Roblox's test servers, with ten steps a second, in [an earlier depot](https://github.com/abidbmt/rivet-lang/tree/a83eed0f/examples/depot). [Today's depot](../../examples/depot) has the server walk 64 squads, and each screen works out where the men stand: 0.4 ms.

The same question gets the same answer on the server and on a player's screen, so `heading` may stand in the `step` of [`rivet.act`](at-once.md).
