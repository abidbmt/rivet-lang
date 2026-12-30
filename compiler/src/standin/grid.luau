--!optimize 2
-- In which order Roblox says the parts it finds in a box or a ball. It never promised one, and yet it always is the same,
-- so that a game can lean on it without knowing: the first part of the list, or all that `MaxParts` lets through. Asked of
-- its real server (`tests/standin/nearest.luau`, 0.751 on 2026-12-29), where 120 places of 14 parts each told the rule.
--
-- The world lies in cubes of 8 studs, those in cubes of 16, and so on. A part is in all the cubes of one level that it
-- touches, the bigger the part the higher the level, and stands there behind those that came before it. Who leaves gives
-- the place to the last one. A search begins at the level where the box is no longer than a cube, says what is in one,
-- then goes down into the eight cubes in it, and at the end up to those round it.
--
-- `server.luau` tells it of each part that comes, goes (`parent`) or changes (`changed`), and `flush` puts them in place.

local CUBE = 8
local ROOM = 0.3 -- each part is that much bigger to every side, turned with it
local TOP = 7 -- the highest level a part can be on: its cubes are 1024 studs, for one of 2048 that is turned
local OF_GROUND = 5 -- the level of `workspace.Terrain`
local MOST = 60 -- cubes a search tells apart along each side, on the level it begins
local LOOSE = 32768 -- those that hang on nothing come first, the others from here on
-- Where something begins exactly between two cubes, it lies in the one before it too, but only above 0: there a cube is
-- counted from 0 outwards, and Roblox's numbers are that much too small (`tests/standin/README.md`, "grid_levels").
local HAIR = 2 ^ -24

-- `half_of` says half of how big a part is, as the queries take it.
return function(S, rec, get: (i: any, r: any, prop: string) -> any, half_of: (i: any, r: any) -> vector)
	local grid = { on = false }

	local function world_over(i)
		while i ~= nil do
			local r = rec[i]
			if r.class.is.WorldRoot then
				return r.grid
			end
			i = r.parent
		end
		return nil
	end

	local function add(list, e)
		table.insert(list, e)
		e.list, e.at = list, #list
	end
	local function unlist(e)
		local list = e.list
		if list ~= nil then
			local last = list[#list]
			list[e.at], last.at = last, e.at
			list[#list] = nil
			e.list = nil
		end
	end

	-- A part that nothing can touch, bump into or find is in no cube.
	local function counts(i, r): boolean
		return r.class.is.BasePart and r.class.name ~= "Terrain" and (get(i, r, "CanCollide") or get(i, r, "CanQuery") or get(i, r, "CanTouch"))
	end
	local function comes(world, i, r)
		if r.cubes == nil and counts(i, r) then
			local e = { i = i, r = r, world = world, level = -1, low = vector.zero, n = vector.zero, held = {}, spots = {}, list = nil :: any, at = 0 }
			r.cubes = e
			add(world.fresh, e)
		end
	end
	-- Out of the cube it holds on to as its `s`th.
	local function leave(e, s: number)
		local cube, k = e.held[s], e.spots[s]
		local entries, slots = cube.entries, cube.slots
		local n = #entries
		local last, slot = entries[n], slots[n]
		entries[k], slots[k] = last, slot
		last.spots[slot] = k
		entries[n], slots[n] = nil, nil
	end
	local function goes(r)
		local e = r.cubes
		if e ~= nil then
			r.cubes = nil
			unlist(e)
			if e.level >= 0 then
				e.world.many[e.level] -= 1
			end
			for s = 1, #e.held do
				leave(e, s)
			end
		end
	end

	-- Each after what is in it.
	local function each_part(i, f)
		local r = rec[i]
		for _, k in r.kids do
			if not rec[k].class.is.WorldRoot then
				each_part(k, f)
			end
		end
		if r.class.is.BasePart then
			f(i, r)
		end
	end

	-- An Instance has another parent now, with all that is in it.
	function grid.parent(i, parent)
		if rec[i].class.is.WorldRoot then
			return
		end
		local world = world_over(parent)
		local function moves(part, r)
			if r.cubes ~= nil and r.cubes.world ~= world then
				goes(r)
			end
			if world ~= nil then
				comes(world, part, r)
			end
		end
		-- A part that was moved itself comes first, and then what is in it (r-engine's `grid_subtree`, which asked a server).
		if rec[i].class.is.BasePart then
			moves(i, rec[i])
		end
		each_part(i, moves)
	end

	local MOVES = { CFrame = true, Size = true, Shape = true }
	-- One that was let go or held fast leaves and comes anew. Whatever else changes waits for the next look at them all.
	grid.told = { CFrame = true, Size = true, Shape = true, Anchored = true, CanCollide = true, CanQuery = true, CanTouch = true }
	function grid.changed(i, r, prop: string)
		if prop == "Anchored" then
			goes(r)
		end
		local e = r.cubes
		if e == nil then
			local world = world_over(r.parent)
			if world ~= nil then
				comes(world, i, r)
			end
		elseif e.list == nil and (MOVES[prop] or not counts(i, r)) then
			add(e.world.moved, e)
		end
	end

	local function cube_at(world, level: number, x: number, y: number, z: number, loose: boolean): any
		local cubes = world[if loose then "loose" else "still"][level]
		-- No game is wider than a million studs, and what lies farther out is kept apart less well.
		local key = ((x + 65536) % 131072 * 131072 + (y + 65536) % 131072) * 131072 + (z + 65536) % 131072
		local cube = cubes[key]
		if cube == nil then
			cube = { entries = {}, slots = {} }
			cubes[key] = cube
		end
		return cube
	end

	-- Into the cubes that it is in now. Where it was before it keeps its place.
	local function place(e)
		local r = e.r
		if not counts(e.i, r) then
			goes(r)
			return
		end
		local c, half = r.props.CFrame, half_of(e.i, r) + vector.one * ROOM
		local at, reach = vector.zero, half
		if type(c) == "userdata" then
			at, reach = c.Position, S.reach(c, half)
		end
		local from, to = at - reach, at + reach
		local long = (to - from) / CUBE + vector.one * 2
		local level, much = 0, long.x * long.y * long.z
		while much > 100 * 8 ^ level and level < TOP do
			level += 1
		end
		local wide = CUBE * 2 ^ level
		local each = (1 - HAIR) / wide
		local low, high = vector.floor(from * each), vector.floor(to * each)
		local n = high - low + vector.one
		if level == e.level and low == e.low and n == e.n then
			return
		end
		local many = e.world.many
		if e.level ~= level then
			if e.level >= 0 then
				many[e.level] -= 1
			end
			many[level] += 1
		end
		local held, spots, stays = {}, {}, {}
		local loose = r.props.Anchored ~= true
		for z = low.z, high.z do
			for y = low.y, high.y do
				for x = low.x, high.x do
					local s = #held + 1
					local a, b, d = x - e.low.x, y - e.low.y, z - e.low.z
					if level == e.level and a >= 0 and b >= 0 and d >= 0 and a < e.n.x and b < e.n.y and d < e.n.z then
						local was = a + e.n.x * (b + e.n.y * d) + 1
						held[s], spots[s], stays[was] = e.held[was], e.spots[was], s
					else
						held[s] = cube_at(e.world, level, x, y, z, loose)
					end
				end
			end
		end
		for s = 1, #e.held do
			if stays[s] == nil then
				leave(e, s)
			end
		end
		for _, s in stays do
			held[s].slots[spots[s]] = s
		end
		e.held, e.spots, e.level, e.low, e.n = held, spots, level, low, n
		for s, cube in held do
			if spots[s] == nil then
				table.insert(cube.entries, e)
				table.insert(cube.slots, s)
				spots[s] = #cube.entries
			end
		end
	end

	-- What came or moved since goes into its cubes, as before each frame and each cast.
	function grid.flush(i)
		local world = rec[i].grid
		if world == nil then
			return
		end
		for _, name in { "moved", "fresh" } do
			local list = world[name]
			if #list > 0 then
				world[name] = {}
				for _, e in list do
					e.list = nil
				end
				for _, e in list do
					place(e)
				end
			end
		end
		-- No search begins above the highest level that anything is on, and the ground is always on one. That grows at once,
		-- and shrinks a moment after the last one up there has left.
		local top = OF_GROUND
		for level = TOP, OF_GROUND + 1, -1 do
			if world.many[level] > 0 then
				top = level
				break
			end
		end
		if top >= world.top then
			world.top, world.left = top, nil
		elseif world.left == nil then
			world.left = S.clock()
		elseif S.clock() - world.left > 0.025 then
			world.top, world.left = top, nil
		end
	end

	-- From now on a world is watched.
	function grid.watch(i)
		if rec[i].grid == nil then
			local world = { fresh = {}, moved = {}, still = {}, loose = {}, many = {}, top = OF_GROUND, left = nil }
			for level = 0, TOP do
				world.many[level] = 0
				world.still[level], world.loose[level] = {}, {}
			end
			rec[i].grid = world
			grid.on = true
			for _, k in rec[i].kids do
				each_part(k, function(part, r)
					comes(world, part, r)
				end)
			end
		end
	end

	-- What was found between two corners, as Roblox says it.
	function grid.sorted(i, found: { any }, low: vector, high: vector): { any }
		grid.watch(i)
		grid.flush(i)
		if #found < 2 then
			return found
		end
		local wide = high - low
		local most, first = math.max(wide.x, wide.y, wide.z), 0
		while most > CUBE * 2 ^ first and first < rec[i].grid.top do
			first += 1
		end
		-- On the levels below the one where it begins, a search looks into the cube before also below 0.
		local function over(level: number): (number, number, number)
			local each = (1 - HAIR) / (CUBE * 2 ^ level)
			return math.floor(low.x * each), math.floor(low.y * each), math.floor(low.z * each)
		end
		local x0, y0, z0 = over(first)
		local function from(level: number): (number, number, number)
			if level > first then
				return over(level)
			end
			local long, up = CUBE * 2 ^ level, 2 ^ (first - level)
			local function under(at: number, most: number): number
				return math.max(math.ceil((at - math.abs(at) * HAIR) / long) - 1, most * up)
			end
			return under(low.x, x0), under(low.y, y0), under(low.z, z0)
		end
		local inner, by, after = {}, {}, {}
		for _, part in found do
			local e = rec[part].cubes
			if e == nil then
				table.insert(after, part)
				continue
			end
			-- The first cube of its that the search comes to.
			local a, b, d = from(e.level)
			local x, y, z = math.max(a, e.low.x), math.max(b, e.low.y), math.max(d, e.low.z)
			local s = x - e.low.x + e.n.x * (y - e.low.y + e.n.y * (z - e.low.z)) + 1
			local own = math.min((e.spots[s] or 0) + (if e.r.props.Anchored == true then LOOSE else 0), 65535)
			local key
			if e.level > first then
				key = (((e.level * 4 + math.clamp(x - a, 0, 3)) * 4 + math.clamp(y - b, 0, 3)) * 4 + math.clamp(z - d, 0, 3)) * 65536 + own
				key += 2 ^ 52
			else
				-- On the level where it begins the cubes go by x, then y, then z. In each, the eight in it go by z, then y,
				-- then x, and it stands before them.
				local up = 2 ^ (first - e.level)
				key = (math.clamp(x // up - x0, 0, MOST - 1) * MOST + math.clamp(y // up - y0, 0, MOST - 1)) * MOST + math.clamp(z // up - z0, 0, MOST - 1)
				for level = first - 1, 0, -1 do
					local step = 2 ^ (level - e.level)
					key = key * 9 + (if level < e.level then 0 else 1 + x // step % 2 + 2 * (y // step % 2) + 4 * (z // step % 2))
				end
				key = key * 65536 + own
			end
			while by[key] ~= nil do
				key += 1
			end
			by[key] = part
			table.insert(inner, key)
		end
		table.sort(inner)
		local out = {}
		for _, key in inner do
			table.insert(out, by[key])
		end
		table.move(after, 1, #after, #out + 1, out)
		return out
	end

	return grid
end
