-- By hand: the towers are fixed, so each cell of a grid as wide as the range keeps the towers
-- whose range reaches it, once. The grid is one list, a row of cells per x, with a cell to spare on
-- each side for a mob just past an edge, and every cell has a list, so a mob's cell is one index.
-- Each step is one pass over the mobs in id order: move the mob, then try it against the towers of
-- its cell, so the first of equals is the lowest id.
local tower_x, tower_z = table.create(TOWERS), table.create(TOWERS)
local SIDE = (2 * EDGE) // RANGE + 3
local reach: { { number } } = table.create(SIDE * SIDE)
for i = 1, SIDE * SIDE do
	reach[i] = {}
end
local function cell(x: number): number
	return (x + EDGE) // RANGE + 1
end
for t = 1, TOWERS do
	local at = towers[t]
	tower_x[t], tower_z[t] = at.X, at.Z
	for x = cell(at.X - RANGE), cell(at.X + RANGE) do
		for z = cell(at.Z - RANGE), cell(at.Z + RANGE) do
			table.insert(reach[x * SIDE + z + 1], t)
		end
	end
end
local nearest = table.create(TOWERS, 0)

local function step(dt: number, best: { number })
	for t = 1, TOWERS do
		best[t] = 0
		nearest[t] = RANGE2
	end
	for k = 1, COUNT do
		local v = velocity[k]
		local p = position[k] + v * dt
		position[k] = p
		local x, z = p.X, p.Z
		if math.abs(x) > EDGE then
			v = Vector3.new(-v.X, 0, v.Z)
			velocity[k] = v
		end
		if math.abs(z) > EDGE then
			velocity[k] = Vector3.new(v.X, 0, -v.Z)
		end
		local list = reach[((x + EDGE) // RANGE + 1) * SIDE + (z + EDGE) // RANGE + 2]
		for i = 1, #list do
			local t = list[i]
			local dx, dz = x - tower_x[t], z - tower_z[t]
			local d = dx * dx + dz * dz
			local n = nearest[t]
			if d < n or d == n and best[t] == 0 then
				nearest[t] = d
				best[t] = k
			end
		end
	end
end

run("target", step)
