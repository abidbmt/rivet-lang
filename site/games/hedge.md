# Game 13: Hedge

A hedge maze at dusk. Catch fireflies in its corners and bring them to the fountain, while a gardener walks the paths to send you back to the gate. The gardener's way is found by a Luau package from Wally, added with `rivet add`.

## beside: A Luau package, typed from its own source
rivet: rules.rivet "pub fn grid_of"

`rivet add ../examples/hedge daemon6109/astar-pathfinding as astar` fetches the package, locks its version and hash, and `use astar` reads its Luau types: `astar.Grid(width: ...)` is checked against the package's own `GridProps`. By hand, the package comes through wally.toml, `wally install`, a Rojo project that maps `Packages`, and a `require` path.

```luau
-- wally.toml: [dependencies] astar = "daemon6109/astar-pathfinding@1.1.8"; then `wally install`,
-- and Packages mapped into ReplicatedStorage by the Rojo project.
local AStar = require(ReplicatedStorage.Packages.astar)

local function gridOf(open: { [string]: boolean }): AStar.Grid
	local grid = AStar.Grid({ width = SIZE, height = SIZE, blockProbability = 0 })

	for y = 1, SIZE do
		for x = 1, SIZE do
			local node = grid:getNode(x, y)

			if node == nil then
				continue
			end

			node.walkable = open[`{x},{y}`] == true
		end
	end

	return grid
end
```

## slip: A typo in a package's field
rules.rivet: `blockProbability: 0` → `blockProbabilty: 0`

In Luau, the package reads `props.blockProbability` as `nil`; what that does is up to the package's code.

## slip: A node the package may not have
rules.rivet: `let node = grid.getNode(x, y) ?? continue` → `let node = grid.getNode(x, y)`

In Luau, the package's `getNode` gives `Node | nil`, and only luau-lsp in strict mode says so, in the editor.

## slip: The wrong type for a package's field
rules.rivet: `node.walkable = open.has(Cell(x: x, y: y))` → `node.walkable = 1`

In Luau, `1` is truthy, and the gardener walks through hedges.
