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
		number = function(a, b, t, kind: string)
			if kind == "i" then
				return nearest(a + (b - a) * t)
			end
			return a + (b - a) * t
		end,
		boolean = function(a, b)
			return a or b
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
			return a:Lerp(b, t)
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
	local moves = setmetatable({}, { __mode = "k" })
	local tweens = setmetatable({}, { __mode = "k" }) -- each Tween's own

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
				tween.t, tween.from, tween.gone = 0, nil, {}
			end
			local playing = rec[i].side.tweens or {}
			rec[i].side.tweens = playing
			local mine = moves[props.Instance] or {}
			moves[props.Instance] = mine
			for name in tween.goals do
				-- Whoever moves it now, or did before it was paused, loses it at the next step, whatever becomes of either
				-- until then (`tests/standin/order.luau`).
				local other = mine[name]
				if other ~= nil and other ~= i and going(other) then
					tweens[other].taken[name] = true
					if table.find(playing, other) == nil then
						table.insert(playing, other)
					end
				end
				mine[name] = i
			end
			local at = table.find(playing, i)
			if at ~= nil then
				table.remove(playing, at)
			end
			table.insert(playing, i)
			to_state(i, if tween.t < props.TweenInfo.DelayTime then State.Delayed else State.Playing)
		end,
		Pause = function(i)
			if tweens[i].running then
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

	local function step(i)
		local tween, props = tweens[i], rec[i].props
		local of, info = props.Instance, props.TweenInfo
		-- A property a later tween took is that one's; with none left, this
		-- one is over.
		local left, had = {}, false
		for name in tween.taken do
			tween.gone[name] = true
		end
		tween.taken = {}
		for name, goal in tween.goals do
			had = true
			if not tween.gone[name] then
				left[name] = goal
			end
		end
		if had and next(left) == nil and going(i) then
			ended(i, State.Cancelled)
			return
		elseif not tween.running then
			return
		end
		tween.t += I.FRAME
		local long = info.Time * (if info.Reverses then 2 else 1)
		local round = info.DelayTime + long
		local rounds = info.RepeatCount + 1
		-- The last frame of a round of no length is still one round.
		local n = if round > 0 then tween.t // round else rounds
		local over = rounds > 0 and n >= rounds
		local at = if over then long else tween.t - n * round - info.DelayTime
		if at < 0 then
			to_state(i, State.Delayed)
			return
		end
		if tween.from == nil then
			local from = {}
			for name in tween.goals do
				from[name] = of[name]
			end
			tween.from = from
		end
		if not over then
			to_state(i, State.Playing)
		end
		local a = if info.Time > 0 then at / info.Time else at // 1
		if info.Reverses and (over or a > 1) then
			a = if over then 0 else 2 - a
		elseif over then
			a = 1
		end
		local t = eased(a, info.EasingStyle, info.EasingDirection)
		local ty = rec[of].class.ty
		for name, goal in left do
			local from = tween.from[name]
			of[name] = if a >= 1
				then goal
				elseif a <= 0 then from
				else between[S.typeof(goal)](from, goal, t, ty[name])
		end
		if over then
			ended(i, State.Completed)
		end
	end
	-- Each frame, after what waited for it and before its `Heartbeat`, the last one to play first
	-- (`tests/standin/order.luau`). One that began in this frame moves by the whole of it.
	function S.tween(side)
		local playing = side.tweens
		if playing == nil then
			return
		end
		side.tweens = nil
		local still = {}
		for k = #playing, 1, -1 do
			local i = playing[k]
			step(i)
			if tweens[i].running then
				table.insert(still, 1, i)
			end
		end
		-- Those that began meanwhile come after.
		for _, i in side.tweens or {} do
			if table.find(still, i) == nil then
				table.insert(still, i)
			end
		end
		side.tweens = if #still > 0 then still else nil
	end

	-----------------------------------------------------------------------
	-- Parts in a box
	-----------------------------------------------------------------------

	-- Whether two boxes touch: apart when some axis of either, or one square
	-- to an axis of each, has them on two sides.
	local function boxes_touch(a, half_a: vector, b, half_b: vector): boolean
		local function axes(c)
			return { vector.create(c[4], c[7], c[10]), vector.create(c[5], c[8], c[11]), vector.create(c[6], c[9], c[12]) }
		end
		local of_a, of_b = axes(a), axes(b)
		local between_them = vector.create(b[1] - a[1], b[2] - a[2], b[3] - a[3])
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
		local half = get(i, r, "Size") / 2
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
		params = rawget(params or S.OverlapParams.new(), "kept")
		local listed = params.FilterDescendantsInstances
		local include = params.FilterType == Enum.RaycastFilterType.Include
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
				local skipped = params.ExcludeInstances ~= nil and within(params.ExcludeInstances)
					or params.IncludeInstances ~= nil and not within(params.IncludeInstances)
				if not skipped and within(listed) == include and meets(I.where_part(i, r, "CFrame"), bounds(i, r)) then
					table.insert(out, i)
				end
			end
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
		local x, y, z = vector.create(at[4], at[7], at[10]), vector.create(at[5], at[8], at[11]), vector.create(at[6], at[9], at[12])
		local span = vector.abs(x) * half.x + vector.abs(y) * half.y + vector.abs(z) * half.z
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

	local groups = { "Default" }
	local apart: { [string]: boolean } = {}
	local function registered(name: string): boolean
		return table.find(groups, name) ~= nil
	end
	-- A name nobody registered meets every group.
	function S.groups_meet(a: string, b: string): boolean
		return apart[`{a}\0{b}`] == nil
	end
	class_methods.PhysicsService = {
		RegisterCollisionGroup = function(_, name: string)
			if name == "" then
				fail("Collision group requires a valid name.")
			elseif #name > 100 then
				fail("Collision group name length cannot exceed 100 chars")
			elseif not registered(name) then
				table.insert(groups, name)
			end
		end,
		IsCollisionGroupRegistered = function(_, name: string)
			return registered(name)
		end,
		CollisionGroupSetCollidable = function(_, a: string, b: string, meet: boolean)
			if not registered(a) or not registered(b) then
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

	-----------------------------------------------------------------------
	-- BindableEvents and BindableFunctions
	-----------------------------------------------------------------------

	-- A table goes as a copy, and to each who listens another one. A list keeps what stands within its length, holes too,
	-- and any other table's keys become text. What has no place in an event goes as nil (`S.NOWHERE`).
	local WORDS = {
		CFrame = "CoordinateFrame", EnumItem = "token", Enum = "null", Enums = "null", userdata = "null",
		buffer = "Buffer", BrickColor = "int", ["function"] = "Function", table = "Table",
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
		return `<{WORDS[t] or t}> ({tostring(k)})`
	end
	S.key_of = key_of
	local COPIED = { RaycastParams = true, OverlapParams = true }
	local function sent(v: any, within: any): any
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
			fail("tables cannot be cyclic")
		end
		within[v] = true
		local out = table.create(#v)
		if #v > 0 then
			for n = 1, #v do
				out[n] = sent(v[n], within)
			end
		else
			for k, x in v do
				out[key_of(k)] = sent(x, within)
			end
		end
		within[v] = nil
		return out
	end
	local function all_sent(...: any): ...any
		local values = table.pack(...)
		for n = 1, values.n do
			values[n] = sent(values[n], {})
		end
		return table.unpack(values, 1, values.n)
	end
	class_methods.BindableEvent = {
		Fire = function(i, ...)
			local told = rec[i].signals.Event
			if told ~= nil then
				told.own = all_sent
			end
			I.fire(i, "Event", all_sent(...))
		end,
	}
	class_methods.BindableFunction = {
		-- Waits for a function when there is none, as Roblox does.
		Invoke = function(i, ...)
			local values = table.pack(all_sent(...))
			if not coroutine.isyieldable() then
				fail("thread is not yieldable")
			end
			while rec[i].props.OnInvoke == nil do
				S.task.wait()
			end
			-- An error comes back as a text, and one that is none as an empty one.
			local got = table.pack(pcall(rec[i].props.OnInvoke, table.unpack(values, 1, values.n)))
			if not got[1] then
				local e = got[2]
				error(if type(e) == "table" and e.rivet_gap ~= nil then e elseif type(e) == "string" or type(e) == "number" then tostring(e) else "", 0)
			end
			return all_sent(table.unpack(got, 2, got.n))
		end,
	}

	-----------------------------------------------------------------------
	-- Ordered data stores
	-----------------------------------------------------------------------

	local ordered = {}
	local Pages = I.typed("DataStorePages")
	Pages.__index = function(pages, k)
		if k == "IsFinished" then
			return #pages.left <= pages.size
		elseif k == "GetCurrentPage" then
			return function(self)
				return table.move(self.left, 1, math.min(#self.left, self.size), 1, {})
			end
		elseif k == "AdvanceToNextPageAsync" then
			return function(self)
				if #self.left <= self.size then
					fail("No pages to advance to")
				end
				S.limits.take(self.store, "List", "")
				S.task.wait()
				self.left = table.move(self.left, self.size + 1, #self.left, 1, {})
			end
		end
		gap(`has no \`DataStorePages.{k}\``)
	end
	local Ordered = S.store_kind("OrderedDataStore", {
		GetSortedAsync = function(s, ascending: boolean, size: number, least: number?, most: number?)
			if size < 1 or size > 100 then
				fail("106: PageSize must be within a predefined range")
			end
			S.limits.take(s, "List", "")
			S.task.wait()
			local all = {}
			for key, e in s.keys do
				if (least == nil or e.value >= least) and (most == nil or e.value <= most) then
					table.insert(all, { key = key, value = e.value })
				end
			end
			table.sort(all, function(a, b)
				if a.value ~= b.value then
					return (a.value < b.value) == ascending
				end
				return a.key < b.key
			end)
			return setmetatable({ left = all, size = size, store = s }, Pages)
		end,
	})
	function methods.GetOrderedDataStore(_, name: string, scope: string?)
		S.store_name(name, scope)
		local full = `{scope or "global"}/{name}`
		ordered[full] = ordered[full] or setmetatable({ keys = {}, ordered = true, called = name }, Ordered)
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
			if told ~= nil then
				gap("can't say how each thing `PreloadAsync` loads went")
			end
			if #list > 0 then
				S.task.wait()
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
