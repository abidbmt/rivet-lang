--!optimize 2
-- Which parts of a Workspace a cast or a query can meet, without a look at each. What finds them is Rust
-- (`compiler/stand/src/near.rs`) and knows them by numbers; here is which world a part is in. It says too many at
-- times, never too few: who asks still looks at each.
--
-- `server.luau` tells it of each part that comes, goes (`parent`) or is moved (`moved`).

local native = rivet_native.near

return function(rec)
	local near = {}
	-- A Workspace that was cast in has its parts as `world` in its record, and goes with it: a player who left would
	-- leave their whole world behind in a list of them kept here.
	local any = false

	local function world_over(i)
		while i ~= nil do
			if rec[i].class.is.WorldRoot then
				return rec[i].world
			end
			i = rec[i].parent
		end
		return nil
	end

	-- What is in a `WorldModel` is in no world but that one.
	local function each_part(i, f)
		local r = rec[i]
		if r.class.is.BasePart and r.class.name ~= "Terrain" then
			f(i, r)
		end
		for _, k in r.kids do
			if not rec[k].class.is.WorldRoot then
				each_part(k, f)
			end
		end
	end

	local function add(world, i, r, still: boolean)
		local n = native.put(world.balls, r.props, still)
		world.parts[n] = i
		r.near, r.near_at = world, n
	end

	-- An Instance has another parent now, with all that is in it.
	function near.parent(i, parent)
		if not any or rec[i].class.is.WorldRoot then
			return
		end
		local world = world_over(parent)
		each_part(i, function(part, r)
			local old = r.near
			if old == world then
				return
			end
			if old ~= nil then
				native.leave(old.balls, r.near_at)
				old.parts[r.near_at] = false
				r.near = nil
			end
			if world ~= nil then
				add(world, part, r, false)
			end
		end)
	end

	-- A part was moved, sized, anchored or let go.
	function near.moved(r)
		native.moved(r.near.balls, r.near_at, r.props)
	end

	local function world_of(i)
		local world = rec[i].world
		if world == nil then
			world = { balls = native.new(), parts = {} }
			rec[i].world = world
			any = true
			each_part(i, function(part, r)
				if part ~= i then
					add(world, part, r, true)
				end
			end)
			native.settle(world.balls)
		end
		return world
	end

	local function all(i): { any }
		local out = {}
		each_part(i, function(part)
			table.insert(out, part)
		end)
		return out
	end

	-- The parts of a Workspace that something let from `from` along `way` may meet, when it reaches `reach` from its line.
	function near.along(i, from: vector, way: vector, reach: number): { any }
		if rec[i].class.name ~= "Workspace" then
			return all(i)
		end
		local world = world_of(i)
		return native.along(world.balls, world.parts, from, way, reach)
	end

	-- Those that may be within `reach` of a place.
	function near.around(i, at: vector, reach: number): { any }
		if rec[i].class.name ~= "Workspace" then
			return all(i)
		end
		local world = world_of(i)
		return native.around(world.balls, world.parts, at, reach)
	end

	-- Whether an Instance stands before another in the tree of Instances, each before what is in it.
	function near.before(a, b): boolean
		local function over(i)
			local out = {}
			while i ~= nil do
				table.insert(out, 1, i)
				i = rec[i].parent
			end
			return out
		end
		local x, y = over(a), over(b)
		for k = 1, math.min(#x, #y) do
			if x[k] ~= y[k] then
				local kids = rec[rec[x[k]].parent].kids
				return table.find(kids, x[k]) < table.find(kids, y[k])
			end
		end
		return #x < #y
	end

	return near
end
