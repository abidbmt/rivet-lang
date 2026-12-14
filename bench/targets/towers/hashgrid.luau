-- HashGrid 0.1.0 (unityjaeger/HashGrid, MIT): every mob is set in a grid of cells as wide as the
-- range each step, and each tower asks for the mobs within range of it; the nearest of those, the
-- lowest id among equals, is the tower's.
--!mount HashGrid=unityjaeger_HashGrid/main.luau
local HashGrid = require(Packages.HashGrid)
local grid = HashGrid.createGrid(RANGE)

local function step(dt: number, best: { number })
	move(dt)
	for k = 1, COUNT do
		grid:set(k, position[k])
	end
	for t = 1, TOWERS do
		best[t] = nearest_of(towers[t], HashGrid.query(towers[t], RANGE, grid))
	end
end

run("hashgrid", step)
