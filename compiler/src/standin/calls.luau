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
			return eased(t, style, direction)
		end,
		Create = function(_, of: any, info: any, goals: { [string]: any })
			if of == nil then
				fail("TweenService:Create failed because Instance is null")
			end
			local c = rec[of].class
			for name, goal in goals do
				if c.kind[name] ~= "p" and name ~= "Name" then
					fail(`TweenService:Create no property named '{name}' for object '{rec[of].props.Name}'`)
				end
				local now = of[name]
				local is, wants = S.typeof(goal), S.typeof(now)
				if between[wants] == nil then
					if wants == "string" or wants == "Instance" then
						fail(`TweenService:Create property named '{name}' on object '{rec[of].props.Name}' is not a data type that can be tweened`)
					end
					gap(`can't tween {name}, a {wants}`)
				elseif is ~= wants then
					local called = { number = "double", boolean = "bool" }
					local kind = if c.ty[name] == "i" then "int" elseif I.doubles[`{c.name}.{name}`] then "double" else "float"
					fail(
						`TweenService:Create property named '{name}' cannot be tweened due to type mismatch (property is a '{if wants == "number" then kind else called[wants] or wants}', but given type is '{called[is] or is}')`
					)
				end
			end
			if ways_in[info.EasingStyle.Name] == nil then
				gap(`can't play a tween of EasingStyle.{info.EasingStyle.Name}`)
			end
			local i = I.make("Tween", nil, true)
			local props = rec[i].props
			props.Instance, props.TweenInfo, props.PlaybackState = of, info, State.Begin
			tweens[i] = { goals = table.clone(goals), running = false, t = 0, from = nil }
			return i
		end,
	}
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
				tween.t, tween.from = 0, nil
			end
			local mine = moves[props.Instance] or {}
			moves[props.Instance] = mine
			for name in tween.goals do
				mine[name] = i
			end
			local playing = rec[i].side.tweens or {}
			rec[i].side.tweens = playing
			if table.find(playing, i) == nil then
				table.insert(playing, i)
			end
			to_state(i, if tween.t < props.TweenInfo.DelayTime then State.Delayed else State.Playing)
		end,
		Pause = function(i)
			if tweens[i].running then
				tweens[i].running = false
				to_state(i, State.Paused)
			end
		end,
		Cancel = function(i)
			if rec[i].props.PlaybackState ~= State.Begin then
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
		for name, goal in tween.goals do
			had = true
			if moves[of][name] == i then
				left[name] = goal
			end
		end
		if had and next(left) == nil then
			ended(i, State.Cancelled)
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
	-- Each frame, after what waited for it and before its Heartbeat.
	function S.tween(side)
		local playing = side.tweens
		if playing == nil then
			return
		end
		side.tweens = nil
		for _, i in playing do
			if tweens[i].running then
				step(i)
				if tweens[i].running then
					side.tweens = side.tweens or {}
					table.insert(side.tweens, i)
				end
			end
		end
		I.run_deferred()
	end

	-----------------------------------------------------------------------
	-- Parts in a box
	-----------------------------------------------------------------------

	S.OverlapParams = I.record_type("OverlapParams", {}, function()
		return {
			FilterDescendantsInstances = {},
			FilterType = Enum.RaycastFilterType.Exclude,
			MaxParts = 0,
			CollisionGroup = "Default",
			RespectCanCollide = false,
			BruteForceAllSlow = false,
			Tolerance = 0,
		}
	end)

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

	-- The parts a query may count, in the order they were made: Roblox gives
	-- them in no order it promises.
	local function parts(world, params: any, about: vector, reach: number, meets: (at: any, half: vector) -> boolean): { any }
		local out = {}
		params = params or S.OverlapParams.new()
		local listed = params.FilterDescendantsInstances
		local include = params.FilterType == Enum.RaycastFilterType.Include
		local function visit(i)
			local r = rec[i]
			local collides = get(i, r, "CanCollide")
			local counts = collides or (get(i, r, "CanQuery") and not params.RespectCanCollide)
			if counts and S.groups_meet(params.CollisionGroup, get(i, r, "CollisionGroup")) then
				local named = false
				for _, l in listed do
					named = named or l == i or methods.IsDescendantOf(i, l)
				end
				if named == include and meets(I.where_part(i, r, "CFrame"), get(i, r, "Size") / 2) then
					table.insert(out, i)
				end
			end
		end
		for _, i in S.near.around(world, about, reach) do
			visit(i)
		end
		table.sort(out, function(a, b)
			return rec[a].made < rec[b].made
		end)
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
		return parts(world, params, at.Position, vector.magnitude(half), function(part, its)
			return boxes_touch(at, half, part, its)
		end)
	end
	class_methods.WorldRoot.GetPartBoundsInRadius = function(world, at: vector, radius: number, params: any)
		return parts(world, params, at, radius, function(part, its)
			local o: vector = part:PointToObjectSpace(at)
			local close = vector.max(vector.min(o, its), -its)
			return vector.magnitude(o - close) <= radius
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
			if not registered(name) then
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

	-- A table goes as a copy: a list keeps only its numbered values, and any
	-- other table's keys become text.
	local function sent(v: any): any
		if type(v) ~= "table" or getmetatable(v) ~= nil and S.typeof(v) ~= "table" then
			return v
		end
		local out = {}
		if #v > 0 then
			for n, x in ipairs(v) do
				out[n] = sent(x)
			end
			return out
		end
		for k, x in v do
			out[if S.typeof(k) == "Vector3" then `<Vector3> ({k.x}, {k.y}, {k.z})` else tostring(k)] = sent(x)
		end
		return out
	end
	local function all_sent(...: any): ...any
		local values = table.pack(...)
		for n = 1, values.n do
			values[n] = sent(values[n])
		end
		return table.unpack(values, 1, values.n)
	end
	class_methods.BindableEvent = {
		Fire = function(i, ...)
			I.fire(i, "Event", all_sent(...))
		end,
	}
	class_methods.BindableFunction = {
		-- Waits for a function when there is none, as Roblox does.
		Invoke = function(i, ...)
			local values = table.pack(all_sent(...))
			while rec[i].props.OnInvoke == nil do
				S.task.wait()
			end
			return all_sent(rec[i].props.OnInvoke(table.unpack(values, 1, values.n)))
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
	local store_methods = I.store_methods
	local Ordered = I.typed("OrderedDataStore")
	local function whole(v: any)
		if type(v) ~= "number" or v % 1 ~= 0 then
			fail(`103: {if type(v) == "number" then "double" else S.typeof(v)} is not allowed in data stores.`)
		end
	end
	local own = {
		SetAsync = function(s, key: string, v: any, ...)
			whole(v)
			return store_methods.SetAsync(s, key, v, ...)
		end,
		UpdateAsync = function(s, key: string, f)
			return store_methods.UpdateAsync(s, key, function(...)
				local v, users, meta = f(...)
				if v ~= nil then
					whole(v)
				end
				return v, users, meta
			end)
		end,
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
	}
	Ordered.__index = function(_, k)
		return own[k] or store_methods[k] or gap(`has no \`OrderedDataStore:{k}\``)
	end
	function methods.GetOrderedDataStore(_, name: string, scope: string?)
		local full = `{scope or "global"}/{name}`
		ordered[full] = ordered[full] or setmetatable({ keys = {}, ordered = true }, Ordered)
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
