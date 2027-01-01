--!optimize 2
--!nolint
-- More of what a game calls on Roblox: tweens, parts in a box, BindableEvents,
-- collision groups, ordered data stores and BrickColors, each as real Roblox
-- answered (`tests/standin/calls.luau`, asked of 0.751 on 2026-12-24).
return function(S)
	local I = S.inside
	local rec, get, gap, fail = I.rec, I.get, I.gap, I.fail
	local class_methods, methods = I.class_methods, I.methods
	I.own_sources[debug.info(1, "s")] = true
	local Enum, CFrame, Color3 = S.Enum, S.CFrame, S.Color3

	local function f32(n: number): number
		return vector.create(n, 0, 0).x
	end
	local function nearest(n: number): number
		return math.round(n)
	end

	-----------------------------------------------------------------------
	-- Tweens
	-----------------------------------------------------------------------

	-- Each easing style on its way in, in the steps Roblox takes, 32 bits
	-- where it keeps 32 and 64 where it works in 64.
	local function power(k: number)
		return function(t: number): number
			return f32(t ^ k)
		end
	end
	local function bounced(t: number): number
		if t < 1 / 2.75 then
			return 7.5625 * t * t
		elseif t < 2 / 2.75 then
			t -= 1.5 / 2.75
			return 7.5625 * t * t + 0.75
		elseif t < 2.5 / 2.75 then
			t -= 2.25 / 2.75
			return 7.5625 * t * t + 0.9375
		end
		t -= 2.625 / 2.75
		return 7.5625 * t * t + 0.984375
	end
	local OVER = f32(1.70158)
	local ways_in = {
		Linear = function(t: number): number
			return t
		end,
		Sine = function(t: number): number
			return f32(1 - math.cos(t * math.pi / 2))
		end,
		Quad = function(t: number): number
			return f32(t * t)
		end,
		Cubic = power(3),
		Quart = power(4),
		Quint = power(5),
		Exponential = function(t: number): number
			return f32(2 ^ f32(10 * f32(t - 1)))
		end,
		Circular = function(t: number): number
			return f32(1 - f32(math.sqrt(f32(1 - f32(t * t)))))
		end,
		Back = function(t: number): number
			return f32(f32(t * t) * f32(f32(f32(OVER + 1) * t) - OVER))
		end,
		Bounce = function(t: number): number
			return f32(1 - bounced(f32(1 - t)))
		end,
		Elastic = function(t: number): number
			return f32(math.sin(13 * math.pi / 2 * t) * 2 ^ f32(10 * f32(t - 1)))
		end,
	}
	local function eased(t: number, style: any, direction: any): number
		t = math.clamp(f32(t), 0, 1)
		local ease = ways_in[style.Name]
		if ease == nil then
			fail("TweenService:GetValue does not support Enum.EasingStyle.Spring or Enum.EasingStyle.Bezier")
		end
		local function way(x: number): number
			return if x == 0 then 0 elseif x == 1 then 1 else ease(x)
		end
		local how = direction.Name
		if how == "In" then
			return way(t)
		elseif how == "Out" then
			return f32(1 - way(f32(1 - t)))
		elseif t < 0.5 then
			return f32(way(f32(2 * t)) * 0.5)
		end
		return f32(1 - f32(way(f32(2 - f32(2 * t))) * 0.5))
	end

	-- A value on its way, by what `typeof` calls it.
	local function on(a: number, b: number, t: number): number
		return f32(a + f32(f32(b - a) * t))
	end
	local between = {
		number = function(a, b, t, kind: string, double: boolean?)
			if kind == "i" then
				return nearest(a + (b - a) * t)
			end
			return if double then a + (b - a) * t else on(a, b, t)
		end,
		boolean = function(a, b, t)
			return if t == 1 then b else a or b
		end,
		Vector3 = function(a, b, t)
			return a + (b - a) * t
		end,
		Vector2 = function(a, b, t)
			return S.Vector2.new(on(a.X, b.X, t), on(a.Y, b.Y, t))
		end,
		Color3 = function(a, b, t)
			return Color3.new(on(a.R, b.R, t), on(a.G, b.G, t), on(a.B, b.B, t))
		end,
		CFrame = function(a, b, t)
			return if t == 1 then b else a:Lerp(b, t)
		end,
		UDim = function(a, b, t)
			return S.UDim.new(on(a.Scale, b.Scale, t), nearest(a.Offset + (b.Offset - a.Offset) * t))
		end,
	}
	function between.UDim2(a, b, t)
		return S.UDim2.new(between.UDim(a.X, b.X, t), between.UDim(a.Y, b.Y, t))
	end
	function between.Rect(a, b, t)
		return S.Rect.new(between.Vector2(a.Min, b.Min, t), between.Vector2(a.Max, b.Max, t))
	end

	local State = Enum.PlaybackState
	-- The tween that moves each property of an Instance: the last one played.
	local moves = S.by_instance()
	local tweens = S.by_instance() -- each Tween's own

	local function to_state(i, state)
		I.set(i, rec[i], "PlaybackState", state)
	end
	local function ended(i, state)
		tweens[i].running = false
		to_state(i, state)
		I.fire(i, "Completed", state)
	end

	class_methods.TweenService = {
		GetValue = function(_, t: number, style: any, direction: any): number
			return eased(t, I.types.cast("EasingStyle", style, 2), I.types.cast("EasingDirection", direction, 3))
		end,
		Create = function(_, of: any, info: any, goals: { [string]: any })
			if of == nil then
				if next(goals) ~= nil then
					fail("TweenService:Create failed because Instance is null")
				end
				gap("can't play a tween of nothing")
			end
			local c = rec[of].class
			for name, goal in goals do
				if c.kind[name] ~= "p" and name ~= "Name" then
					if name == "Scale" and c.is.Model then
						fail(`TweenService:Create property named 'Scale' on object '{rec[of].props.Name}' is not a data type that can be tweened`)
					end
					fail(`TweenService:Create no property named '{name}' for object '{rec[of].props.Name}'`)
				end
				if name == "ClassName" then
					fail(`TweenService:Create property named 'ClassName' on object '{rec[of].props.Name}' is read only`)
				end
				local now = of[name]
				local is, wants = S.typeof(goal), S.typeof(now)
				if is ~= wants or wants == "Instance" then
					-- Roblox first tries to make the goal into what the property is; only a number is made into a switch.
					local kind = if wants == "number" then (if c.ty[name] == "i" then "int" elseif I.doubles[`{c.name}.{name}`] then "double" else "float")
						elseif c.ty[name] == "o" or name == "Parent" then "DescribedBase"
						elseif wants == "BrickColor" then "int"
						else I.types.kind(now)
					if is == "number" and (wants == "boolean" or wants == "EnumItem") then
						gap(`can't tween {name}, a {wants}, to a number`)
					elseif now == nil and kind ~= "DescribedBase" then
						gap(`can't tween {name}, which is nil`)
					end
					fail(
						`TweenService:Create property named '{name}' cannot be tweened due to type mismatch (property is a '{kind}', but given type is '{I.types.kind(goal)}')`
					)
				elseif between[wants] == nil then
					if wants == "string" then
						fail(`TweenService:Create property named '{name}' on object '{rec[of].props.Name}' is not a data type that can be tweened`)
					end
					gap(`can't tween {name}, a {wants}`)
				end
			end
			if ways_in[info.EasingStyle.Name] == nil then
				gap(`can't play a tween of EasingStyle.{info.EasingStyle.Name}`)
			end
			local i = I.make("Tween", nil, true)
			local props = rec[i].props
			props.Instance, props.TweenInfo, props.PlaybackState = of, info, State.Begin
			goals = table.clone(goals)
			for name, goal in goals do
				if c.ty[name] == "i" and S.typeof(goal) == "number" then
					-- The goal of a whole number is cut, what lies between is rounded.
					goals[name] = if goal >= 0 then math.floor(goal) else math.ceil(goal)
				end
			end
			tweens[i] = { goals = goals, running = false, t = 0, from = nil, taken = {}, gone = {} }
			return i
		end,
	}
	-- Whether it plays, or did before it was paused.
	local function going(i): boolean
		local now = rec[i].props.PlaybackState
		return now == State.Playing or now == State.Delayed or now == State.Paused
	end
	-- Out of its place in the list, which the last one takes (`tests/standin/order.luau`).
	local function out_of(playing: { any }, at: number?)
		if at ~= nil then
			local last = table.remove(playing)
			if at <= #playing then
				playing[at] = last
			end
		end
	end
	local function bare(tween): boolean
		for name in tween.goals do
			if not tween.gone[name] and not tween.taken[name] then
				return false
			end
		end
		return true
	end
	class_methods.TweenBase = {
		-- Again from where its properties are now, over its whole time, unless
		-- it was paused.
		Play = function(i)
			local tween, props = tweens[i], rec[i].props
			if tween.running then
				return
			end
			tween.running = true
			if props.PlaybackState ~= State.Paused then
				tween.t, tween.rounds, tween.from, tween.gone = 0, 0, nil, {}
				tween.rests = props.TweenInfo.DelayTime > 0
			end
			-- A tween doesn't hold the thing that it moves. Without it, it plays and never ends (`tests/standin/forgotten.luau`).
			if props.Instance == nil then
				to_state(i, State.Playing)
				return
			end
			local side = rec[i].side
			local playing, lost = side.tweens or {}, side.lost_tweens or {}
			side.tweens, side.lost_tweens = playing, lost
			local mine = moves[props.Instance] or {}
			moves[props.Instance] = mine
			for name in tween.goals do
				-- Whoever moves it now, or did before it was paused, loses it at the next step, whatever becomes of either
				-- until then (`tests/standin/order.luau`). One that has nothing left goes out of the list at once.
				local other = mine[name]
				if other ~= nil and other ~= i then
					if going(other) then
						tweens[other].taken[name] = true
						if bare(tweens[other]) and table.find(lost, other) == nil then
							table.insert(lost, other)
						end
					end
					if not tweens[other].running or bare(tweens[other]) then
						out_of(playing, table.find(playing, other))
					end
				end
				mine[name] = i
			end
			out_of(playing, table.find(playing, i))
			table.insert(playing, i)
			-- Only the first time it says that it waits. Later it waits as long, and says that it plays
			-- (`tests/standin/tweened.luau`).
			to_state(i, if tween.rests and not tween.played then State.Delayed else State.Playing)
			tween.played = true
		end,
		Pause = function(i)
			-- One that still waits for its delay goes on.
			if tweens[i].running and rec[i].props.PlaybackState ~= State.Delayed then
				tweens[i].running = false
				to_state(i, State.Paused)
			end
		end,
		Cancel = function(i)
			local now = rec[i].props.PlaybackState
			if now ~= State.Begin and now ~= State.Cancelled then
				ended(i, State.Cancelled)
			end
		end,
	}

	-- A property a later tween took is that one's; with none left, this one is over.
	local function robbed(i): boolean
		local tween = tweens[i]
		for name in tween.taken do
			tween.gone[name] = true
		end
		tween.taken = {}
		if next(tween.gone) ~= nil and bare(tween) and going(i) then
			ended(i, State.Cancelled)
			return true
		end
		return false
	end

	local function step(i)
		local tween, props = tweens[i], rec[i].props
		local of, info = props.Instance, props.TweenInfo
		if of == nil or robbed(i) or not tween.running then
			return
		end
		local left = {}
		for name, goal in tween.goals do
			if not tween.gone[name] then
				left[name] = goal
			end
		end
		tween.t += (rec[i].side.since or 1) * I.FRAME
		if tween.rests then
			-- The frame in which a rest ends moves nothing, and the round begins with the next one, whatever was left of it.
			-- So does each round after one that ended (`tests/standin/rounds.luau`).
			if tween.t >= info.DelayTime then
				tween.rests, tween.t = false, 0
				to_state(i, State.Playing)
			end
			return
		end
		if tween.from == nil then
			local from = {}
			for name in tween.goals do
				from[name] = of[name]
			end
			tween.from = from
		end
		local ends = tween.t >= info.Time * (if info.Reverses then 2 else 1)
		local a = if ends or info.Time == 0 then 1 else tween.t / info.Time
		if info.Reverses then
			a = if ends then 0 elseif a > 1 then 2 - a else a
		end
		local over = false
		if ends then
			tween.rounds += 1
			over = info.RepeatCount >= 0 and tween.rounds > info.RepeatCount
			if not over then
				tween.t, tween.rests = 0, info.DelayTime > 0
			end
		end
		local t = eased(a, info.EasingStyle, info.EasingDirection)
		-- At its end too it is where it began and the whole way from there, which can miss the goal by a last digit. A part's
		-- color, cut to one of 256 steps, is then a step below it (`tests/standin/tweened.luau`).
		local c = rec[of].class
		for name, goal in left do
			local from = tween.from[name]
			of[name] = if a <= 0
				then from
				else between[S.typeof(goal)](from, goal, if a >= 1 then 1 else t, c.ty[name], I.doubles[`{c.name}.{name}`])
		end
		if over then
			ended(i, State.Completed)
		elseif ends then
			if info.Reverses then
				tween.from = nil -- each time from where it is by then
			end
			to_state(i, if tween.rests then State.Delayed else State.Playing)
		end
	end
	-- Each frame, after what waited for it and before its `Heartbeat`, the last one to play first
	-- (`tests/standin/order.luau`). One that began in this frame moves by the whole of it.
	function S.tween(side)
		local lost = side.lost_tweens
		if lost ~= nil then
			side.lost_tweens = nil
			for _, i in lost do
				robbed(i)
			end
		end
		local playing = side.tweens
		if playing == nil then
			return
		end
		for k = #playing, 1, -1 do
			local i = playing[k]
			-- One that is over goes out where the walk comes to it. One that is paused keeps its place.
			if i ~= nil then
				step(i)
				if not tweens[i].running and rec[i].props.PlaybackState ~= State.Paused then
					out_of(playing, table.find(playing, i))
				end
			end
		end
		if #playing == 0 then
			side.tweens = nil
		end
	end

	-----------------------------------------------------------------------
	-- Parts in a box
	-----------------------------------------------------------------------

	-- Whether two boxes touch: apart when some axis of either, or one square
	-- to an axis of each, has them on two sides.
	local function boxes_touch(a, half_a: vector, b, half_b: vector): boolean
		local function axes(c)
			return { c.RightVector, c.UpVector, c.ZVector }
		end
		local of_a, of_b = axes(a), axes(b)
		local between_them = b.Position - a.Position
		local function reach(of, half: vector, way: vector): number
			return half.x * math.abs(vector.dot(of[1], way))
				+ half.y * math.abs(vector.dot(of[2], way))
				+ half.z * math.abs(vector.dot(of[3], way))
		end
		local function apart(way: vector): boolean
			return math.abs(vector.dot(between_them, way)) > reach(of_a, half_a, way) + reach(of_b, half_b, way) + 1e-6
		end
		for k = 1, 3 do
			if apart(of_a[k]) or apart(of_b[k]) then
				return false
			end
		end
		for j = 1, 3 do
			for k = 1, 3 do
				if apart(vector.cross(of_a[j], of_b[k])) then
					return false
				end
			end
		end
		return true
	end

	-- Half its size. An uneven ball is as small as its shortest side, and an uneven cylinder as thin as its thinner one.
	local function bounds(i, r): (vector, vector?)
		local half = S.felt(get(i, r, "Size")) / 2
		local shape = if r.class.name == "Part" then get(i, r, "Shape") else nil
		if shape == Enum.PartType.Ball then
			local least = vector.one * math.min(half.x, half.y, half.z)
			-- A ball that asks is let in a little farther out, by a third of a stud and then some at the corners.
			return least, if half == least then nil else vector.min(half, least * 1.03 + vector.one * 0.35)
		elseif shape == Enum.PartType.Cylinder then
			local thin = math.min(half.y, half.z)
			return vector.create(half.x, thin, thin), if half.y ~= half.z then half else nil
		end
		return half
	end

	S.bounds = bounds

	-- The parts a query may count, in the order Roblox says them (`grid.luau`). `span` is how far it goes to each side.
	local function parts(world, params: any, about: vector, span: vector, reach: number, meets: (at: any, half: vector, whole: vector?) -> boolean): { any }
		local out = {}
		params = rawget(params or S.OverlapParams.new(), "\0kept")
		local listed = params.FilterDescendantsInstances
		local include = params.FilterType == Enum.RaycastFilterType.Include
		if params.BruteForceAllSlow then
			gap("can't look with `BruteForceAllSlow`, which finds parts that nothing else finds")
		elseif params.Tolerance ~= 0 then
			gap("can't look with a `Tolerance`, which leaves out what is only just touched")
		end
		local function visit(i)
			local r = rec[i]
			local collides = get(i, r, "CanCollide")
			local counts = collides or (get(i, r, "CanQuery") and not params.RespectCanCollide)
			if counts and S.groups_meet(params.CollisionGroup, get(i, r, "CollisionGroup")) then
				local function within(list): boolean
					for _, l in list do
						if l == i or methods.IsDescendantOf(i, l) then
							return true
						end
					end
					return false
				end
				-- Of these two lists, the one that names the nearest thing above counts.
				local without, only = params.ExcludeInstances, params.IncludeInstances
				local skipped = only ~= nil
				if without ~= nil or only ~= nil then
					local p = i
					while p ~= nil do
						if without ~= nil and table.find(without, p) ~= nil then
							skipped = true
							break
						elseif only ~= nil and table.find(only, p) ~= nil then
							skipped = false
							break
						end
						p = rec[p].parent
					end
				end
				if not skipped and within(listed) == include and meets(I.where_part(i, r, "CFrame"), bounds(i, r)) then
					table.insert(out, i)
				end
			end
		end
		if math.max(math.abs(about.x), math.abs(about.y), math.abs(about.z)) > 33554432 then
			gap("can't say what Roblox finds more than 33 million studs from the middle: its own list of what lies where ends there")
		end
		-- What has no width finds what it stands in, but nothing if it lies exactly at 0 (`tests/standin/nearest.luau`).
		local low, high = about - span, about + span
		if low.x == 0 and high.x == 0 or low.y == 0 and high.y == 0 or low.z == 0 and high.z == 0 then
			return out
		end
		for _, i in if I.in_game(world) then S.near.around(world, about, reach) else {} do
			visit(i)
		end
		out = S.grid.sorted(world, out, low, high)
		if params.MaxParts > 0 then
			for k = #out, params.MaxParts + 1, -1 do
				out[k] = nil
			end
		end
		return out
	end
	-- By each part's box, whatever its shape, as Roblox's "bounds" say.
	class_methods.WorldRoot.GetPartBoundsInBox = function(world, at: any, size: vector, params: any)
		local half = vector.max(size, vector.zero) / 2
		local x, y, z = at.RightVector, at.UpVector, at.ZVector
		local span = vector.abs(x) * half.x + vector.abs(y) * half.y + vector.abs(z) * half.z
		if span ~= span or at.Position ~= at.Position or math.max(span.x, span.y, span.z) == math.huge then
			gap("can't say what lies in a box without an end, or one whose place or size is no number")
		end
		return parts(world, params, at.Position, span, vector.magnitude(half), function(part, its)
			return boxes_touch(at, half, part, its)
		end)
	end
	class_methods.WorldRoot.GetPartBoundsInRadius = function(world, at: vector, radius: number, params: any)
		radius = math.clamp(radius, 0, 15000)
		return parts(world, params, at, vector.one * radius, radius, function(part, its, whole)
			local o: vector = part:PointToObjectSpace(at)
			local function near(half: vector): boolean
				return vector.magnitude(o - vector.max(vector.min(o, half), -half)) <= radius
			end
			if whole ~= nil and near(whole) and not near(its) then
				gap("can't say whether a ball meets an uneven ball or cylinder just beyond its thinner side")
			end
			return near(its)
		end)
	end

	-----------------------------------------------------------------------
	-- Collision groups
	-----------------------------------------------------------------------

	-- 32 of them, each at its own place. One that goes leaves its place to the next one that comes. The parts of the
	-- world and `PhysicsService` name the same ones; a WorldModel has its own.
	local groups: { [number]: string } = { "Default" }
	local apart: { [string]: boolean } = {}
	local function place_of(name: string): number?
		for n = 1, 32 do
			if groups[n] == name then
				return n
			end
		end
		return nil
	end
	local function checked(name: string)
		if name == "" then
			fail("Collision group requires a valid name.")
		elseif #name > 100 then
			fail("Collision group name length cannot exceed 100 chars")
		elseif name == "Default" then
			fail("Can not use/change the Default collision group.")
		end
	end
	-- A name nobody registered meets every group.
	function S.groups_meet(a: string, b: string): boolean
		return apart[`{a}\0{b}`] == nil
	end
	-- What `was` met, `now` meets; without one, everything.
	local function moved(was: string, now: string?)
		for n = 1, 32 do
			local other = groups[n]
			if other ~= nil and apart[`{was}\0{other}`] then
				apart[`{was}\0{other}`], apart[`{other}\0{was}`] = nil, nil
				if now ~= nil then
					other = if other == was then now else other
					apart[`{now}\0{other}`], apart[`{other}\0{now}`] = true, true
				end
			end
		end
	end
	local by_groups = {
		RegisterCollisionGroup = function(_, name: string)
			checked(name)
			local free
			for n = 32, 1, -1 do
				free = if groups[n] == nil then n else free
			end
			if free == nil then
				fail("Cannot register more than 32 collision groups in this world.")
			elseif place_of(name) == nil then
				groups[free] = name
			end
		end,
		UnregisterCollisionGroup = function(_, name: string)
			checked(name)
			local at = place_of(name)
			if at ~= nil then
				moved(name)
				groups[at] = nil
			end
		end,
		-- A part keeps the name that it was given.
		RenameCollisionGroup = function(_, name: string, new: string)
			checked(name)
			checked(new)
			local at = place_of(name)
			if at ~= nil and place_of(new) == nil then
				moved(name, new)
				groups[at] = new
			end
		end,
		-- `mask` has a bit for the place of each group that it meets.
		GetRegisteredCollisionGroups = function()
			local out = {}
			for n = 1, 32 do
				if groups[n] ~= nil then
					local mask = -1
					for m = 1, 32 do
						if groups[m] ~= nil and not S.groups_meet(groups[n], groups[m]) then
							mask -= 2 ^ (m - 1)
						end
					end
					table.insert(out, { mask = if mask < -2147483648 then mask + 4294967296 else mask, name = groups[n] })
				end
			end
			return out
		end,
		IsCollisionGroupRegistered = function(_, name: string)
			return place_of(name) ~= nil
		end,
		CollisionGroupSetCollidable = function(_, a: string, b: string, meet: boolean)
			if place_of(a) == nil or place_of(b) == nil then
				fail("Both collision groups must be registered.")
			end
			apart[`{a}\0{b}`] = if meet then nil else true
			apart[`{b}\0{a}`] = if meet then nil else true
		end,
		CollisionGroupsAreCollidable = function(_, a: string, b: string)
			return S.groups_meet(a, b)
		end,
		GetMaxCollisionGroups = function()
			return 32
		end,
	}
	class_methods.PhysicsService = by_groups
	class_methods.Workspace = class_methods.Workspace or {}
	for name, call in by_groups do
		class_methods.Workspace[name] = function(i, ...)
			if not rec[i].class.is.WorldRoot then
				fail(`Expected ':' not '.' calling member function {name}`)
			end
			return call(i, ...)
		end
	end

	-----------------------------------------------------------------------
	-- BindableEvents and BindableFunctions
	-----------------------------------------------------------------------

	-- A table goes as a copy, and to each who listens another one. A list keeps what stands within its length, holes too,
	-- and any other table's keys become text. What has no place in an event goes as nil (`S.NOWHERE`).
	local WORDS = {
		CFrame = "CoordinateFrame", EnumItem = "token", Enum = "null", Enums = "null", userdata = "null",
		buffer = "Buffer", BrickColor = "int", ["function"] = "Function", table = "Table", InstanceHandle = "InstanceRef",
	}
	local function key_of(k: any): string
		local t = S.typeof(k)
		if t == "string" then
			return k
		elseif t == "number" then
			if k ~= k or math.abs(k) > 2 ^ 53 then
				gap("can't say which key a number this large becomes in an event")
			end
			return string.format("%d", math.modf(k))
		elseif t == "boolean" or t == "thread" then
			fail("Invalid table key type used")
		elseif t == "Vector3" then
			return `<Vector3> ({k.x}, {k.y}, {k.z})`
		elseif t == "DateTime" then
			return `<DateTime> ({k.UnixTimestampMillis})`
		end
		local ok, text = pcall(tostring, k)
		if text == "'__tostring' must return a string" then
			fail(text)
		elseif not ok then
			error(text, 0) -- the game's own `__tostring` failed
		end
		return `<{WORDS[t] or t}> ({text})`
	end
	S.key_of = key_of
	local COPIED = { RaycastParams = true, OverlapParams = true }
	-- `room` is what Roblox's own Luau stack has left, which holds 300: a place for each value, one for each list on the way
	-- down and two for each table with names. The first table goes always.
	local function sent(v: any, within: any, room: number, further: boolean?): any
		local t = S.typeof(v)
		if S.NOWHERE[t] then
			return nil
		elseif t == "buffer" then
			local own = buffer.create(buffer.len(v))
			buffer.copy(own, 0, v)
			return own
		elseif COPIED[t] then
			return I.types.copy(v)
		elseif t == "Random" then
			return v:Clone()
		elseif t ~= "table" then
			return I.types.read(v)
		elseif within[v] then
			fail(if room < 0 then "Max lua stack size reached" else "tables cannot be cyclic")
		elseif room < 0 and further then
			fail("Max lua stack size reached")
		end
		within[v] = true
		local out = table.create(#v)
		if #v > 0 then
			for n = 1, #v do
				out[n] = sent(v[n], within, room - 1, true)
			end
		else
			for k, x in v do
				local named = key_of(k)
				if next(v) == nil then
					fail("invalid key to 'next'") -- its name emptied the table
				end
				out[named] = sent(x, within, room - 2, true)
			end
		end
		within[v] = nil
		return out
	end
	local function sent_with(room: number, ...: any): ...any
		local values = table.pack(...)
		for n = 1, values.n do
			values[n] = sent(values[n], {}, room - values.n)
		end
		return table.unpack(values, 1, values.n)
	end
	local function all_sent(...: any): ...any
		return sent_with(299, ...)
	end
	S.all_sent = all_sent
	class_methods.BindableEvent = {
		Fire = function(i, ...)
			local told = rec[i].signals.Event
			if select("#", ...) > 7996 then
				return -- nobody hears of it, and nobody is told so (`tests/standin/hid.luau`)
			elseif told ~= nil then
				told["\0own"] = all_sent
			end
			I.fire(i, "Event", all_sent(...))
		end,
	}
	-- What a script's own function answers. It runs on a thread of its own, and when it waited the caller goes on once
	-- nothing is deferred any more, but only if the game woke it: who resumes it with `coroutine.resume` gets the answer in
	-- the caller's place, who then waits for ever (`tests/standin/yields.luau`).
	function S.answer_of(f, values): any
		local me, got, waits = coroutine.running(), nil :: any, false
		S.task.spawn(function(...)
			got = table.pack(xpcall(f, function(e: any)
				-- Its caller gets the error, and from one that hasn't waited the log does too (0.753).
				if not waits and not (type(e) == "table" and e.rivet_gap ~= nil) then
					S.log_error(e, coroutine.running())
				end
				return e
			end, ...))
			if S.by_hand[coroutine.running()] then
				if not got[1] then
					error(got[2], 0)
				end
				return table.unpack(got, 2, got.n)
			elseif waits then
				S.is_answered(me)
			end
			return
		end, table.unpack(values, 1, values.n))
		if got == nil then
			if not coroutine.isyieldable() then
				fail("thread is not yieldable")
			end
			waits = true
			coroutine.yield()
		end
		return got
	end
	class_methods.BindableFunction = {
		-- Waits for a function when there is none, as Roblox does.
		Invoke = function(i, ...)
			local values = table.pack(all_sent(...))
			while rec[i].props.OnInvoke == nil do
				S.task.wait()
			end
			-- An error comes back as a text, and one that is none as an empty one.
			local got = S.answer_of(rec[i].props.OnInvoke, values)
			if not got[1] then
				local e = got[2]
				error(if type(e) == "table" and e.rivet_gap ~= nil then e elseif type(e) == "string" or type(e) == "number" then tostring(e) else "", 0)
			end
			return sent_with(300, table.unpack(got, 2, got.n))
		end,
	}

	-----------------------------------------------------------------------
	-- Ordered data stores
	-----------------------------------------------------------------------

	local ordered = {}
	local Pages
	-- The pages stand behind a method each, which looks what it was called on.
	local function paged(name: string, f)
		local function called(pages)
			if type(pages) ~= "table" or getmetatable(pages) ~= Pages then
				fail(`Expected ':' not '.' calling member function {name}`)
			end
			return f(pages)
		end
		return function()
			return called
		end
	end
	Pages = S.like_instance("DataStorePages", function()
		return "Instance"
	end, "", {
		IsFinished = function(pages)
			return #rawget(pages, "\0left") <= rawget(pages, "\0size")
		end,
		GetCurrentPage = paged("GetCurrentPage", function(pages)
			local left, page = rawget(pages, "\0left"), {}
			for n = 1, math.min(#left, rawget(pages, "\0size")) do
				page[n] = table.clone(left[n])
			end
			return page
		end),
		AdvanceToNextPageAsync = paged("AdvanceToNextPageAsync", function(pages)
			local left, size = rawget(pages, "\0left"), rawget(pages, "\0size")
			if #left <= size then
				fail("No pages to advance to")
			end
			S.limits.take(rawget(pages, "\0store"), "List", "")
			S.task.wait()
			rawset(pages, "\0left", table.move(left, size + 1, #left, 1, {}))
		end),
	})
	-- One end of a list: a whole number, or as good as none where it is too large for one of 64 bits.
	local function bound(v: any): number?
		if v == nil then
			return nil
		elseif type(v) ~= "number" or v % 1 ~= 0 then
			fail("106: MaxValue and MinValue must be integers.")
		end
		return v
	end
	local function near(v: number?): number?
		return if v ~= nil and math.abs(v) < 2 ^ 63 then v else nil
	end
	local Ordered = S.store_kind("OrderedDataStore", {
		GetSortedAsync = function(s, ascending: boolean, size: number, least: number?, most: number?)
			if size < 1 or size > 100 then
				fail("106: PageSize must be within a predefined range")
			end
			least, most = bound(least), bound(most)
			if least ~= nil and most ~= nil and most < least then
				fail("107: MaxValue must be greater than or equal to MinValue.")
			end
			least, most = near(least), near(most)
			S.limits.take(s, "List", "")
			S.task.wait()
			-- The same list, asked again within a second, is the older one: what changed since isn't in it
			-- (`tests/standin/stored.luau`).
			local what, asked = `{ascending} {size} {least} {most}`, s["\0asked"]
			local before = asked[what]
			if before ~= nil and S.clock() - before.at < 1 then
				return setmetatable({ ["\0left"] = before.all, ["\0size"] = size, ["\0store"] = s }, Pages)
			end
			local all = {}
			for key, e in s["\0keys"] do
				if (least == nil or e.value >= least) and (most == nil or e.value <= most) then
					table.insert(all, { key = key, value = e.value })
				end
			end
			table.sort(all, function(a, b)
				if a.value ~= b.value then
					return (a.value < b.value) == ascending
				end
				return (a.key < b.key) == ascending
			end)
			asked[what] = { at = S.clock(), all = all }
			return setmetatable({ ["\0left"] = all, ["\0size"] = size, ["\0store"] = s }, Pages)
		end,
	})
	function methods.GetOrderedDataStore(_, name: string, scope: string?)
		S.store_name(name, scope)
		local full = `{scope or "global"}/{name}`
		ordered[full] = ordered[full] or setmetatable({ ["\0keys"] = {}, ["\0gone"] = {}, ["\0ordered"] = true, ["\0asked"] = {}, ["\0called"] = tostring(name) }, Ordered)
		return ordered[full]
	end

	-----------------------------------------------------------------------
	-- The rest
	-----------------------------------------------------------------------

	class_methods.ContentProvider = {
		-- As Studio says of a picture Roblox's server has finished (2026-12-25).
		GetAssetFetchStatus = function()
			return S.Enum.AssetFetchStatus.None
		end,
		PreloadAsync = function(_, list: { any }, told: any)
			local is = I.types.kind(list)
			if list == nil then
				fail("Argument 1 missing or nil")
			elseif is ~= "Array" and (is ~= "Dictionary" or next(list) ~= nil) then
				fail(`Unable to cast {is} to Array`)
			end
			for _, one in list do
				if type(one) ~= "string" and S.typeof(one) ~= "Instance" and S.typeof(one) ~= "Content" then
					fail(`Unable to cast {I.types.kind(one)} to ContentId`)
				end
			end
			-- What has nothing to load in it is there at once (`tests/standin/yields.luau`), and a sound's file when it is there.
			local some, files = false, {}
			local side = I.running()
			for _, one in list do
				for _, d in if S.typeof(one) == "Instance" then { one, table.unpack(one:GetDescendants()) } else {} do
					local c = rec[d].class
					some = some or not (c.is.Folder or c.is.Model or c.is.ValueBase or c.is.BasePart and not c.is.MeshPart)
					if c.name == "Sound" or c.name == "AudioPlayer" then
						table.insert(files, S.loads(side, I.get(d, rec[d], if c.name == "Sound" then "SoundId" else "Asset")))
					end
				end
				some = some or S.typeof(one) ~= "Instance"
				if type(one) == "string" and string.find(one, "^rbxasset://sounds/.") ~= nil then
					table.insert(files, S.loads(side, one))
				end
			end
			if some then
				S.task.wait()
			end
			for _, file in files do
				while type(file) == "table" and side.files[file.id] ~= true do
					S.task.wait()
				end
			end
			for _, one in if told ~= nil then list else {} do
				local id = if S.typeof(one) == "Instance" and rec[one].class.name == "Sound" then I.get(one, rec[one], "SoundId") else one
				if type(id) ~= "string" or string.find(id, "^rbxasset://sounds/.") == nil then
					gap("can't say how each thing `PreloadAsync` loads went")
				end
				local there = S.sound_long({ props = { SoundId = id }, attrs = {} }) ~= nil
				S.task.spawn(told, id, S.Enum.AssetFetchStatus[if there then "Success" else "Failure"])
			end
		end,
	}
	class_methods.TextService = {
		-- A test's players are no accounts on the server, on Roblox either.
		FilterStringAsync = function()
			S.task.wait()
			fail("The sender must be connected to the current server")
		end,
	}
end
