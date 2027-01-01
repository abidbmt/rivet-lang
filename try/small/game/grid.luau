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

	-- All that hang together are one here (`together.luau`): they come, go and move as one, and are said together. `parts`
	-- are its parts, and `root` the one that leads them.
	--
	-- A part that nothing can touch, bump into or find is in no cube.
	local function counts(i, r): boolean
		return r.class.is.BasePart and r.class.name ~= "Terrain" and (get(i, r, "CanCollide") or get(i, r, "CanQuery") or get(i, r, "CanTouch"))
	end
	local function solid(e): boolean
		for _, p in e.parts do
			if get(p, rec[p], "CanCollide") or get(p, rec[p], "CanTouch") then
				return true
			end
		end
		return false
	end
	local function new_one(world, parts: { any }, root)
		local e = {
			world = world, parts = parts, root = root, level = -1, low = vector.zero, n = vector.zero, held = {}, spots = {}, list = nil :: any, at = 0,
			moved = false, loose = rec[root].props.Anchored ~= true, solid = false,
		}
		for _, p in parts do
			rec[p].cubes = e
		end
		e.solid = solid(e)
		add(world.fresh, e)
		return e
	end
	local function comes(world, i, r)
		if r.cubes == nil and counts(i, r) then
			new_one(world, { i }, i)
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
	local function leave_all(e)
		if e.level >= 0 then
			e.world.many[e.level] -= 1
			for s = 1, #e.held do
				leave(e, s)
			end
			e.level, e.held, e.spots, e.n = -1, {}, {}, vector.zero
		end
	end
	-- Gone, with all its parts.
	local function ends(e)
		for _, p in e.parts do
			rec[p].cubes = nil
		end
		unlist(e)
		leave_all(e)
	end
	local function goes(r)
		if r.cubes ~= nil then
			ends(r.cubes)
		end
	end
	-- One that is in the cubes leaves them and waits behind those that came last. One that still waits stays where it is.
	local function anew(e)
		if e.level >= 0 then
			leave_all(e)
			e.moved = false
			add(e.world.fresh, e)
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
	-- One part that is in the game now, or isn't any more.
	function grid.comes(i)
		local world = world_over(rec[i].parent)
		if rec[i].cubes ~= nil and rec[i].cubes.world ~= world then
			goes(rec[i])
		end
		if world ~= nil then
			comes(world, i, rec[i])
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
		e.moved = false
		local from, to = nil :: any, nil :: any
		for _, p in e.parts do
			local r = rec[p]
			if not counts(p, r) then
				continue
			end
			local c, half = r.props.CFrame, half_of(p, r) + vector.one * ROOM
			local at, reach = vector.zero, half
			if type(c) == "userdata" then
				at, reach = c.Position, S.reach(c, half)
			end
			from = if from then vector.min(from, at - reach) else at - reach
			to = if to then vector.max(to, at + reach) else at + reach
		end
		if from == nil then
			if #e.parts == 1 then
				ends(e)
			else
				leave_all(e)
			end
			return
		end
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
		for z = low.z, high.z do
			for y = low.y, high.y do
				for x = low.x, high.x do
					local s = #held + 1
					local a, b, d = x - e.low.x, y - e.low.y, z - e.low.z
					if level == e.level and a >= 0 and b >= 0 and d >= 0 and a < e.n.x and b < e.n.y and d < e.n.z then
						local was = a + e.n.x * (b + e.n.y * d) + 1
						held[s], spots[s], stays[was] = e.held[was], e.spots[was], s
					else
						held[s] = cube_at(e.world, level, x, y, z, e.loose)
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

	local MOVES = { CFrame = true, Size = true, Shape = true }
	-- One that was let go or held fast leaves and comes anew, and so does one that begins or ends to bump into others or to
	-- be touched. One that moves leaves the cubes it was in at once, however soon it is back. Of several parts that waits
	-- until all of them are where they go (`check`).
	grid.told = { CFrame = true, Size = true, Shape = true, Anchored = true, CanCollide = true, CanQuery = true, CanTouch = true }
	function grid.changed(i, r, prop: string)
		local e = r.cubes
		if e ~= nil and e.list ~= nil and prop ~= "Anchored" then
			return -- it still waits
		elseif e == nil or #e.parts == 1 and (prop == "Anchored" or not counts(i, r)) then
			goes(r)
			local world = world_over(r.parent)
			if world ~= nil then
				comes(world, i, r)
			end
		elseif MOVES[prop] then
			if #e.parts == 1 then
				place(e)
			elseif not e.moved then
				e.moved = true
				table.insert(e.world.moved, e)
			end
		elseif prop ~= "Anchored" and solid(e) ~= e.solid then
			e.solid = not e.solid
			anew(e)
		elseif e.level < 0 then
			add(e.world.fresh, e) -- none of its parts was in a cube
		end
	end
	-- All that hang together with a part are where they go.
	function grid.check(i)
		local e = rec[i].cubes
		if e ~= nil and e.moved then
			place(e)
		end
	end
	-- Two that are one now, led by the first.
	function grid.join(i, other)
		local e, its = rec[i].cubes, rec[other].cubes
		if e == nil or its == nil or e == its or e.world ~= its.world then
			return
		end
		local parts = its.parts
		ends(its)
		for _, p in parts do
			rec[p].cubes = e
			table.insert(e.parts, p)
		end
		e.solid = e.solid or its.solid
		anew(e)
	end
	-- These don't hang together with the others any more.
	function grid.split(parts: { any })
		local e = rec[parts[1]].cubes
		if e == nil then
			return
		end
		local gone, stay = {}, {}
		for _, p in parts do
			gone[p] = true
		end
		for _, p in e.parts do
			if not gone[p] then
				table.insert(stay, p)
			end
		end
		if #stay == 0 or #stay == #e.parts then
			return
		end
		e.parts, e.solid = stay, solid(e)
		anew(e)
		new_one(e.world, parts, parts[1])
	end
	-- Which of its parts leads. Those that hang on something fast are kept apart from the others.
	function grid.rooted(root)
		local e = rec[root].cubes
		if e ~= nil then
			e.root = root
			local loose = rec[root].props.Anchored ~= true
			if e.loose ~= loose then
				anew(e)
				e.loose = loose
			end
		end
	end
	-- One of several changed in what it counts for among them.
	function grid.weighs(i)
		local e = rec[i].cubes
		if e ~= nil and #e.parts > 1 then
			anew(e)
		end
	end

	-- What came or moved since goes into its cubes, as before each frame and each cast.
	function grid.flush(i)
		local world = rec[i].grid
		if world == nil then
			return
		end
		if #world.moved > 0 then
			local list = world.moved
			world.moved = {}
			for _, e in list do
				if e.moved then
					place(e)
				end
			end
		end
		if #world.fresh > 0 then
			local list = world.fresh
			world.fresh = {}
			for _, e in list do
				e.list = nil
			end
			for _, e in list do
				place(e)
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
			local parts = {}
			for _, k in rec[i].kids do
				each_part(k, function(part, r)
					comes(world, part, r)
					if r.named ~= nil then
						table.insert(parts, part)
					end
				end)
			end
			if #parts > 0 then
				S.together.watched(parts)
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
		local inner, by, after, of = {}, {}, {}, {}
		for _, part in found do
			local e = rec[part].cubes
			if e == nil then
				table.insert(after, part)
				continue
			elseif of[e] ~= nil then
				table.insert(of[e], part)
				continue
			end
			of[e] = { part }
			-- The first cube of its that the search comes to.
			local a, b, d = from(e.level)
			local x, y, z = math.max(a, e.low.x), math.max(b, e.low.y), math.max(d, e.low.z)
			local s = x - e.low.x + e.n.x * (y - e.low.y + e.n.y * (z - e.low.z)) + 1
			local own = math.min((e.spots[s] or 0) + (if e.loose then 0 else LOOSE), 65535)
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
			by[key] = of[e]
			table.insert(inner, key)
		end
		table.sort(inner)
		local out = {}
		for _, key in inner do
			-- Of two that hang together the one that leads is first, and more of them come as they were made.
			local parts = by[key]
			if #parts > 1 then
				local e = rec[parts[1]].cubes
				table.sort(parts, function(a, b)
					if #e.parts == 2 then
						return a == e.root
					end
					return rec[a].made < rec[b].made
				end)
			end
			table.move(parts, 1, #parts, #out + 1, out)
		end
		table.move(after, 1, #after, #out + 1, out)
		return out
	end

	return grid
end
