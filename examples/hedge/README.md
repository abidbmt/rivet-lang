# Game 13: Hedge

A hedge maze at dusk, new for every server. Fireflies glow in its dead ends: walk into one to put it in
your jar, which holds five. Bring the jar to the fountain in the middle to set them free; that counts,
and is saved, and names your title, from Wanderer to Lamplighter. A firefly comes back 15 seconds after
it is caught. The gardener walks the maze with a red lantern. While nobody carries light, he waits by
the fountain; once someone does, he goes after the nearest carrier, a cell every 0.55 seconds, by the
shortest way he can find. If he reaches you, your fireflies fly off and you are back at the gate. You
are a little faster than he is, but he knows the maze. About 530 lines of Rivet, in seven files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | Carving a maze from a seed, its dead ends, cells and spots, the gardener's way through the `astar` package, titles, and the five tests |
| [look.rivet](look.rivet) | Colors |
| [keeper.rivet](keeper.rivet) | The saved `Keeper` with its leaderboard column, the jar, and setting fireflies free |
| [garden.rivet](garden.rivet) | The lawn, the hedges, the fountain and the fireflies |
| [gardener.rivet](gardener.rivet) | The gardener: whom he hunts, his walk, and catching |
| [screen.rivet](screen.rivet) | Each player's screen |
| [main.rivet](main.rivet) | The start |

The way through the maze comes from a community Luau package,
[daemon6109/astar-pathfinding](https://github.com/Daemon6109/AStarPathfinding) 1.1.8 (MIT), added with
one command. `rivet.toml` names it, `rivet.lock` holds its exact version and hash, and `packages/` holds
its files, so the game builds and tests without the network:

```sh
cd compiler
cargo run -- add ../examples/hedge daemon6109/astar-pathfinding as astar
cargo run -- test ../examples/hedge     # the five tests, off Roblox, with the package
cargo run -- place ../examples/hedge    # build/place.rbxl, with the package in it
python3 ../tests/roblox/run.py hedge    # a test player in the maze on real Roblox
```

```text
fetching daemon6109/astar-pathfinding@1.1.8
added astar = "daemon6109/astar-pathfinding@1.1.8" to rivet.toml
daemon6109/astar-pathfinding@1.1.8: `use astar`, then astar.AStar(), astar.Grid(), astar.Node(), astar.containsNode(), astar.getHeuristic()
  types: astar.NodeProps, astar.Node, astar.GridProps, astar.Grid, astar.AStarProps, astar.AStar
  left out: astar.version: a table of its own
```

Saving needs a published place with Studio access to API services on.

The pain it removes ([pains.md](../../pains.md)):

34. **No official package manager.** One command adds a package from Wally's registry, or a Rivet one
    from a folder or a git address. Its types come from the package's own Luau type annotations, so a
    wrong call is a compile error, and its functions, fields and methods read like Rivet's own:

```rivet
use astar

pub fn grid_of(open: Set[Cell]) -> astar.Grid {
    let grid = astar.Grid(width: SIZE, height: SIZE, blockProbability: 0)

    for y in 1..SIZE {
        for x in 1..SIZE {
            let node = grid.getNode(x, y) ?? continue
            node.walkable = open.has(Cell(x: x, y: y))
        }
    }

    grid
}

let path = astar.AStar(grid: grid).findPath(from.x, from.y, to.x, to.y) ?? return cells
```

The Luau it replaces:

```toml
# wally.toml, then `wally install`, then a Rojo project that maps Packages into the place
[dependencies]
AStar = "daemon6109/astar-pathfinding@1.1.8"
```

```lua
local AStar = require(ReplicatedStorage.Packages.AStar)
local grid = AStar.Grid({ width = SIZE, height = SIZE, blockProbability = 0 })
local path = AStar.AStar({ grid = grid }):findPath(from.x, from.y, to.x, to.y)
```

It also uses: 21 (the fireflies set free are saved), 40 (the screen follows), 28, 31 and 35 (the
rules' tests run off Roblox, and call the package there too).

Checked on real Roblox, 2026-12-14, through `tests/roblox/run.py hedge`, with the package sent beside
the task in the game's model: the maze is built with its hedges, the fountain, the gardener and a
firefly in each dead end; dusk falls; a test player loads with an empty jar and a leaderboard; the
gardener waits by the fountain while nobody carries light; a firefly goes in the jar and is gone until
it comes back; the gardener walks after the light, 43 studs in 3 seconds; the fountain sets the jar free
and a title is earned; a full jar takes no more; the gardener catches the player, the jar's fireflies
fly off and the player is back at the gate; he walks home; the client's screen follows the keeper; and
leaving saves: 27 checks, all passed.
