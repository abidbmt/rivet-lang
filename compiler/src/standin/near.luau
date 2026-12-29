--!optimize 2
-- Which parts of a Workspace a cast or a query can meet, without a look at each. Parts that stand still are in a tree
-- of boxes; those that move, are loose or came lately are in a list, and each is looked at. A part that was still for a
-- while goes into the tree when it is made anew. It says too many at times, never too few: who asks still looks at each.
--
-- `server.luau` tells it of each part that comes, goes (`parent`) or is moved (`moved`).

local LEAF = 6 -- parts in a box that isn't split further
local STILL = 128 -- casts a part stands still for, before it goes into the tree
local FEW = 24 -- parts in the list that nothing is made anew for
-- Added to each box, in studs: numbers here are 32-bit, and a part is looked at from a little farther than it reaches.
local ROOM = 0.25
local FAR = 1e5 -- and that is enough no farther out than this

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

	local function add(world, i, r)
		local entry = {
			i = i, r = r, world = world, still = false, moved = world.casts, at = #world.list + 1,
			-- Its middle and how far it reaches from there, once `known`; without a middle it may be anywhere.
			known = false, mid = nil :: any, far = 0,
		}
		world.list[entry.at] = entry
		r.near = entry
		return entry
	end

	local function unlist(entry)
		local list = entry.world.list
		local last = list[#list]
		list[entry.at] = last
		last.at = entry.at
		list[#list] = nil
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

	-- A part's place in the tree is empty from now on, and holds on to nothing until the tree is made anew.
	local function leave(entry)
		entry.gone, entry.i, entry.r, entry.world = true, nil, nil, nil
	end

	-- An Instance has another parent now, with all that is in it.
	function near.parent(i, parent)
		if not any or rec[i].class.is.WorldRoot then
			return
		end
		local world = world_over(parent)
		each_part(i, function(part, r)
			local entry = r.near
			if entry ~= nil and entry.world == world then
				return
			end
			if entry ~= nil then
				if entry.still then
					leave(entry)
				else
					unlist(entry)
				end
				r.near = nil
			end
			if world ~= nil then
				add(world, part, r)
			end
		end)
	end

	-- A part was moved, sized, anchored or let go.
	function near.moved(entry)
		if entry.still then
			local world, i, r = entry.world, entry.i, entry.r
			leave(entry)
			add(world, i, r)
		else
			entry.moved = entry.world.casts
			entry.known = false
		end
	end

	-- The middle of a part that can stand in the tree, and how far it reaches from there.
	local function find_ball(props): (vector?, number)
		local c, s = props.CFrame, props.Size
		if c == nil or s == nil or props.Anchored ~= true then
			return nil, 0
		end
		local far = vector.magnitude(s) * 0.5001 + ROOM
		local at = vector.create(c[1], c[2], c[3])
		if not (far < FAR and vector.magnitude(at) < FAR) then
			return nil, 0
		end
		return at, far
	end
	local function ball(e): vector?
		if not e.known then
			e.known = true
			e.mid, e.far = find_ball(e.r.props)
		end
		return e.mid
	end

	-- A box round these entries, split in two at its middle, the longest way, down to a few.
	local function boxed(entries: { any })
		local low, high = vector.one * math.huge, vector.one * -math.huge
		local first, last = low, high
		for _, e in entries do
			local far = vector.one * e.far
			low, high = vector.min(low, e.mid - far), vector.max(high, e.mid + far)
			first, last = vector.min(first, e.mid), vector.max(last, e.mid)
		end
		local box = { low = low, high = high, entries = entries, a = nil :: any, b = nil :: any }
		local wide, middle = last - first, (first + last) / 2
		local most = math.max(wide.x, wide.y, wide.z)
		if #entries <= LEAF or most <= 0 then
			return box
		end
		local way = if wide.x == most then vector.create(1, 0, 0) elseif wide.y == most then vector.create(0, 1, 0) else vector.create(0, 0, 1)
		local split = vector.dot(middle, way)
		local a, b = {}, {}
		for _, e in entries do
			table.insert(if vector.dot(e.mid, way) < split then a else b, e)
		end
		if #a > 0 and #b > 0 then
			box.a, box.b = boxed(a), boxed(b)
		end
		return box
	end

	local function make_tree(world)
		local entries, list = {}, {}
		local function gather(box)
			if box.a ~= nil then
				gather(box.a)
				gather(box.b)
				return
			end
			for _, e in box.entries do
				if not e.gone then
					table.insert(entries, e)
				end
			end
		end
		if world.tree ~= nil then
			gather(world.tree)
		end
		for _, e in world.list do
			if world.casts - e.moved >= STILL and ball(e) ~= nil then
				e.still, e.at = true, 0
				table.insert(entries, e)
			else
				table.insert(list, e)
				e.at = #list
			end
		end
		world.list = list
		world.tree = if #entries > 0 then boxed(entries) else nil
		world.count = #entries
	end

	local function world_of(i)
		local world = rec[i].world
		if world == nil then
			world = { casts = 0, list = {}, tree = nil :: any, count = 0 }
			rec[i].world = world
			any = true
			each_part(i, function(part, r)
				if part ~= i then
					add(world, part, r).moved = -STILL
				end
			end)
			make_tree(world)
		end
		world.casts += 1
		if world.casts % STILL == 0 and #world.list > FEW then
			local ready = 0
			for _, e in world.list do
				if world.casts - e.moved >= STILL and ball(e) ~= nil then
					ready += 1
				end
			end
			-- To make it anew costs a look at every part in it.
			if ready > FEW and ready * 16 > world.count then
				make_tree(world)
			end
		end
		return world
	end

	-- Those whose ball (`mid`, `far`) may be met, looked for in the boxes that may be.
	local function say(
		i, meets: ((low: vector, high: vector) -> boolean)?, close: ((mid: vector, far: number) -> boolean)?
	): { any }
		local out = {}
		if meets == nil or close == nil or rec[i].class.name ~= "Workspace" then
			each_part(i, function(part)
				table.insert(out, part)
			end)
			return out
		end
		local world = world_of(i)
		for _, e in world.list do
			local mid = if e.known then e.mid else ball(e)
			if mid == nil or close(mid, e.far) then
				table.insert(out, e.i)
			end
		end
		local function look(box)
			if not meets(box.low, box.high) then
				return
			elseif box.a ~= nil then
				look(box.a)
				look(box.b)
				return
			end
			for _, e in box.entries do
				if not e.gone and close(e.mid, e.far) then
					table.insert(out, e.i)
				end
			end
		end
		if world.tree ~= nil then
			look(world.tree)
		end
		return out
	end

	-- The parts of a Workspace that something let from `from` along `way` may meet, when it reaches `reach` from its line.
	function near.along(i, from: vector, way: vector, reach: number): { any }
		if not (vector.magnitude(from) < FAR and vector.magnitude(way) < 1e9 and reach < FAR) then
			return say(i)
		end
		-- Never quite 0, which would divide by it.
		local function some(x: number): number
			return if math.abs(x) < 1e-12 then 1e-12 else x
		end
		local over = vector.one / vector.create(some(way.x), some(way.y), some(way.z))
		local more = vector.one * reach
		local long = vector.dot(way, way)
		return say(i, function(low, high)
			local one, two = (low - more - from) * over, (high + more - from) * over
			local first, last = vector.min(one, two), vector.max(one, two)
			return not (math.max(first.x, first.y, first.z, 0) > math.min(last.x, last.y, last.z, 1))
		end, function(mid, far)
			local to = mid - from
			local gone = if long > 0 then math.clamp(vector.dot(to, way) / long, 0, 1) else 0
			return not (vector.magnitude(to - way * gone) > far + reach)
		end)
	end

	-- Those that may be within `reach` of a place.
	function near.around(i, at: vector, reach: number): { any }
		if not (vector.magnitude(at) < FAR and reach < FAR) then
			return say(i)
		end
		local more = vector.one * reach
		local from, to = at - more, at + more
		return say(i, function(low, high)
			return not (low.x > to.x or low.y > to.y or low.z > to.z or high.x < from.x or high.y < from.y or high.z < from.z)
		end, function(mid, far)
			return not (vector.magnitude(mid - at) > far + reach)
		end)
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
