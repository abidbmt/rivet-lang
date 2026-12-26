--!nocheck
-- A Roblox server off Roblox, for the tests that reach Roblox: `rivet test`
-- runs each on it, unless `--roblox` sends them to a real server. A test's
-- task runs here as it runs in a Luau execution task on Roblox, with this
-- module's `game`, `Instance`, `task` and data types in place of Roblox's.
--
-- The rule: anything here gives Roblox's answer, or stops the test as one
-- this server can't run (a gap), never another answer. A gap is a property
-- read before the game sets it with no default known here, a method or
-- service not written here, an event Roblox fires that this server never
-- would (a touch, a death), and where a loose part is, since Roblox's
-- physics moves it. The facts copied here were read on Roblox 0.750 through
-- Open Cloud on 2026-12-14 (`tests/roblox/standin.py` asks both the same questions).
--
-- Its clock counts frames of 16,667 µs; a wait moves it on at once. Events are
-- deferred, as on the test place: a handler runs once the thread that fired
-- it yields or ends. Random numbers start from the same seed each run.
--
-- Each player who joins a test has a side of their own beside the server's
-- (`players.luau`): a world, with its own `game`, Instances, tags and threads.
-- What runs now is on one side, `current`; an Instance belongs to the side
-- that made it, and code of another that reaches it is this file's mistake.

local data = require("./data")

local S = {}

-- A frame is 16,667 µs, at least what Roblox's take at 60 a second, so a
-- wait always covers its time, as on Roblox.
local FRAME = 0.016667
local frame = 0
local epoch = 1797283421 -- the first run's clock on Roblox, so dates look real

---------------------------------------------------------------------------
-- Sides
---------------------------------------------------------------------------

local server = {
	server = true, name = "the server", services = {}, tags = {}, tag_added = {}, tag_removed = {},
	waiting = {}, driven = {}, class_methods = {}, server_time = 0,
}
local current = server
-- What tells the players' sides of the server's changes, once one is on.
local touched = nil

---------------------------------------------------------------------------
-- Gaps
---------------------------------------------------------------------------

local own_source = debug.info(1, "s")
local own_sources = { [own_source] = true }

-- The first line of the test's task (not of this server) on the stack.
local function where(): string
	for level = 2, 60 do
		local source, line = debug.info(level, "sl")
		if source == nil then
			break
		end
		if not own_sources[source] and source ~= "[C]" and line ~= nil and line > 0 then
			return `{string.gsub(source, "^@", "")}:{line}`
		end
	end
	return ""
end

local new_instance_service
local roblox_typeof

local function gap(what: string): never
	if S.on_gap ~= nil then
		-- Random play goes on past one (`random.luau`): only its thread ends.
		S.on_gap(what, where())
	elseif current.gap == nil then
		current.gap = { what, where() }
	end
	error(setmetatable({ rivet_gap = what }, {
		__tostring = function()
			return `the stand-in server {what}`
		end,
	}), 0)
end

-- `doing` is what physics would do, as "fire `Part.Touched`": the server
-- `rivet test --roblox` runs a test on has physics.
local function needs_physics(doing: string): never
	gap(`runs no physics, so it can't {doing}`)
end

-- An error Roblox gives, at the line of the test's task that caused it.
local function fail(message: string): never
	local level = 2
	while own_sources[debug.info(level, "s")] do
		level += 1
	end
	error(message, level)
end

-- A value of any kind that says it's a gap when used.
local function gap_value(what: string)
	return setmetatable({}, {
		__index = function(_, k)
			gap(`has no {string.sub(what, 1, -2)}.{k}\``)
		end,
		__call = function()
			gap(`has no {what}`)
		end,
	})
end

---------------------------------------------------------------------------
-- Numbers as Roblox keeps them
---------------------------------------------------------------------------

-- Luau's vectors hold 32-bit floats, as Roblox's properties do.
local function f32(n: number): number
	return vector.create(n, 0, 0).x
end

---------------------------------------------------------------------------
-- The clock and threads
---------------------------------------------------------------------------

-- A side's `waiting` holds { at, order, thread, values }.
local order = 0
local deferred = {} -- { thread, values, side }
local errored = nil -- the server's ScriptContext.Error signal, once made

-- A Luau vector has none of a Vector3's own methods, so an error for one is
-- the stand-in's gap, not the game's; any other name is the game's own error.
-- On the server, `outcome` in
-- `standin.rs` reads it; a player's side stops here.
local VECTOR = {
	Magnitude = true, Unit = true, Abs = true, Ceil = true, Floor = true, Sign = true, Cross = true, Angle = true,
	Dot = true, FuzzyEq = true, Lerp = true, Max = true, Min = true,
}
local function vector_gap(message: string)
	local method = string.match(message, "attempt to index vector with '(%w+)'")
	if method ~= nil and not VECTOR[method] then
		return
	end
	if method ~= nil and S.on_gap ~= nil then
		S.on_gap(`has no \`Vector3.{method}\``, string.match(message, "[%w%./_-]+:%d+") or "")
	elseif method ~= nil and current ~= server and current.gap == nil then
		current.gap = { `has no \`Vector3.{method}\``, string.match(message, "[%w%./_-]+:%d+") or "" }
	end
end

-- What the running side prints and warns, by whose it is when it's a player's.
-- A side that reached a gap warns no more: its thread's stop is the stand-in's.
local function say(line: string)
	if S.on_say then
		S.on_say(line)
		return
	end
	print(if current == server then line else `{current.name}: {line}`)
end
local function say_warning(line: string)
	vector_gap(line)
	if S.on_warning then
		S.on_warning(line)
		return
	end
	if current == server or current.gap == nil then
		print(`[warning] {if current == server then "" else `{current.name}: `}{line}`)
	end
end

local function report(message: any)
	vector_gap(tostring(message))
	if type(message) == "table" and message.rivet_gap or current ~= server and current.gap ~= nil then
		return
	end
	if errored then
		message = tostring(message)
		errored.fire(if current == server then message else `on {current.name}'s side: {message}`, "", nil)
	end
end

-- Resumes a thread on its side. A side that reached a gap runs no more: what
-- it would do from there, this server can't say.
local function resume_on(side, thread: thread, ...)
	if side.gap ~= nil and side ~= server or side.gone or coroutine.status(thread) ~= "suspended" then
		return
	end
	local was = current
	current = side
	-- Random play times what runs in one go, and what it runs inside.
	local outer = S.on_resume and S.on_resume()
	local ok, message = coroutine.resume(thread, ...)
	if S.on_resume ~= nil then
		S.on_resumed(outer)
	end
	if not ok then
		report(message)
	end
	current = was
end
local function resume(thread: thread, ...)
	resume_on(current, thread, ...)
end

local function thread_of(f: any): thread
	return if type(f) == "thread" then f else coroutine.create(f)
end

local function later(frames: number, thread: thread, ...)
	order += 1
	table.insert(current.waiting, { frame + frames, order, thread, table.pack(...) })
end

local function defer(thread: thread, ...)
	table.insert(deferred, { thread, table.pack(...), current })
end

-- Runs every deferred thread and handler, and those they defer, as Roblox
-- does at a resumption point.
local function run_deferred()
	local rounds = 0
	while #deferred > 0 do
		rounds += 1
		if rounds > 1000 then
			gap("can't end events that keep firing each other")
		end
		local list = deferred
		deferred = {}
		for _, d in list do
			resume_on(d[3], d[1], table.unpack(d[2], 1, d[2].n))
		end
	end
end

-- Roblox resumes a wait on the first frame at or past its time, and never on
-- the frame it began.
local function frames_for(seconds: number?): number
	local s = tonumber(seconds) or 0
	if s ~= s or s == math.huge then
		s = 0
	end
	return math.max(1, math.ceil(s / FRAME - 1e-9))
end

local task = {}
function task.spawn(f: any, ...): thread
	local thread = thread_of(f)
	resume(thread, ...)
	return thread
end
function task.defer(f: any, ...): thread
	local thread = thread_of(f)
	defer(thread, ...)
	return thread
end
function task.delay(seconds: number?, f: any, ...): thread
	local thread = thread_of(f)
	later(frames_for(seconds), thread, ...)
	return thread
end
function task.wait(seconds: number?): number
	local frames = frames_for(seconds)
	later(frames, coroutine.running())
	coroutine.yield()
	return frames * FRAME
end
function task.cancel(thread: thread)
	local waiting = current.waiting
	for i = #waiting, 1, -1 do
		if waiting[i][3] == thread then
			table.remove(waiting, i)
		end
	end
	for i = #deferred, 1, -1 do
		if deferred[i][1] == thread then
			table.remove(deferred, i)
		end
	end
	local status = coroutine.status(thread)
	if status == "running" or status == "normal" then
		error("cannot cancel thread", 2)
	end
	coroutine.close(thread)
end
function task.synchronize()
	gap("has no `task.synchronize`")
end
function task.desynchronize()
	gap("has no `task.desynchronize`")
end

local os = table.clone(os)
function os.clock(): number
	return frame * FRAME
end
function os.time(t: any): number
	if t ~= nil then
		gap("has no `os.time` of a date")
	end
	return epoch + math.floor(frame * FRAME)
end

---------------------------------------------------------------------------
-- Signals
---------------------------------------------------------------------------

local signal_meta = { __type = "RBXScriptSignal" }
local connection_meta = { __type = "RBXScriptConnection" }
signal_meta.__index = signal_meta
connection_meta.__index = connection_meta

function connection_meta.Disconnect(c)
	c.Connected = false
	-- Let go of, as Roblox does: a server is long.
	local k = table.find(c.of, c)
	if k ~= nil then
		table.remove(c.of, k)
	end
end

-- A signal's handlers in the order Roblox runs them: the newest first, for
-- every event it was asked about (`tests/standin/probe.luau`, "handlers of").
local function newest_first(s): { any }
	local list = {}
	for i = #s.list, 1, -1 do
		table.insert(list, s.list[i])
	end
	return list
end

-- A signal: `fire` defers each handler, as Roblox does with deferred events;
-- `now` runs them at once, as a frame's own events run.
local function signal(name: string?)
	local s = setmetatable({ list = {}, name = name or "Event" }, signal_meta)
	function s.fire(...)
		for _, c in newest_first(s) do
			if c.Connected then
				table.insert(deferred, { coroutine.create(function(...)
					if c.Connected then
						c.f(...)
					end
				end), table.pack(...), c.side })
			end
		end
	end
	function s.now(...)
		for _, c in newest_first(s) do
			if c.Connected then
				resume_on(c.side, coroutine.create(c.f), ...)
			end
		end
	end
	return s
end
function signal_meta.Connect(s, f)
	if type(f) ~= "function" then
		error("Attempt to connect failed: Passed value is not a function", 2)
	end
	local c = setmetatable({ Connected = true, f = f, side = current, of = s.list }, connection_meta)
	table.insert(s.list, c)
	-- What a remote kept until something listened.
	local held = s.held
	if held ~= nil then
		s.held = nil
		for _, values in held do
			s.fire(table.unpack(values, 1, values.n))
		end
	end
	return c
end
function signal_meta.Once(s, f)
	local c
	c = signal_meta.Connect(s, function(...)
		c:Disconnect()
		f(...)
	end)
	return c
end
function signal_meta.Wait(s)
	local me = coroutine.running()
	signal_meta.Once(s, function(...)
		resume(me, ...)
	end)
	return coroutine.yield()
end
function signal_meta.ConnectParallel()
	gap("has no `ConnectParallel`")
end

---------------------------------------------------------------------------
-- Data types
---------------------------------------------------------------------------

local function typed(name: string)
	local m = { __type = name }
	m.__index = m
	return m
end

-- Vector3 is Luau's vector, as on Roblox.
local Vector3 = {
	new = function(x: number?, y: number?, z: number?)
		return vector.create(x or 0, y or 0, z or 0)
	end,
	zero = vector.create(0, 0, 0),
	one = vector.create(1, 1, 1),
	xAxis = vector.create(1, 0, 0),
	yAxis = vector.create(0, 1, 0),
	zAxis = vector.create(0, 0, 1),
	FromNormalId = function(side): vector
		local ways = {
			Right = vector.create(1, 0, 0), Top = vector.create(0, 1, 0), Back = vector.create(0, 0, 1),
			Left = vector.create(-1, 0, 0), Bottom = vector.create(0, -1, 0), Front = vector.create(0, 0, -1),
		}
		return ways[side.Name]
	end,
	FromAxis = function(axis): vector
		return vector.create(
			if axis.Name == "X" then 1 else 0,
			if axis.Name == "Y" then 1 else 0,
			if axis.Name == "Z" then 1 else 0
		)
	end,
}
setmetatable(Vector3, {
	__index = function(_, k)
		gap(`has no \`Vector3.{k}\``)
	end,
})

-- Roblox's own arithmetic, to its last digit (`tests/standin/math.luau` asks
-- both): 32-bit floats, a step at a time, and the C library's functions.
local trig = require("./trig")
local sinf, cosf, atan2f, asinf, acosf = trig.sinf, trig.cosf, trig.atan2f, trig.asinf, trig.acosf
local sum, times, dot, cross = trig.sum, trig.times, trig.dot, trig.cross
-- One long, as Roblox makes it: times one over its length.
local function unit(v: vector): vector
	return v * f32(1 / f32(math.sqrt(dot(v, v))))
end

local FUZZY = 1e-5
local function near(a: number, b: number, eps: number): boolean
	return a == b or f32(math.abs(f32(a - b))) <= times(eps, sum(math.abs(a), 1))
end
local function fuzzy(eps: number?, wide: boolean?): number
	local e = f32(eps or FUZZY)
	if not (e > 0 and (wide or e <= f32(0.1))) then
		fail("The eps value provided to FuzzyEq should be a small positive value <= 0.1")
	end
	return e
end

-- The methods of a Vector3 that a Luau vector hasn't: `standin::with_methods`
-- writes each call as a call of `rivet_vector`.
local vector_methods = {
	-- Luau's own ends at `b` itself, and keep the other value beside a NaN.
	Lerp = function(a: vector, b: vector, t: number): vector
		return a + (b - a) * t
	end,
	Min = function(a: vector, ...: vector): vector
		local x, y, z = a.x, a.y, a.z
		for _, b in { ... } do
			x = if x < b.x then x else b.x
			y = if y < b.y then y else b.y
			z = if z < b.z then z else b.z
		end
		return vector.create(x, y, z)
	end,
	Max = function(a: vector, ...: vector): vector
		local x, y, z = a.x, a.y, a.z
		for _, b in { ... } do
			x = if x > b.x then x else b.x
			y = if y > b.y then y else b.y
			z = if z > b.z then z else b.z
		end
		return vector.create(x, y, z)
	end,
	Angle = function(a: vector, b: vector, axis: vector?): number
		local c = cross(a, b)
		if c == vector.zero and dot(a, b) < 0 then
			return math.pi
		end
		local angle = atan2f(f32(math.sqrt(dot(c, c))), dot(a, b))
		return if axis ~= nil and dot(c, axis) < 0 then -angle else angle
	end,
	FuzzyEq = function(a: vector, b: vector, eps: number?): boolean
		local e = fuzzy(eps, true)
		return near(a.x, b.x, e) and near(a.y, b.y, e) and near(a.z, b.z, e)
	end,
	Abs = vector.abs, Ceil = vector.ceil, Floor = vector.floor, Sign = vector.sign,
	Cross = cross, Dot = dot,
}

local V2 = typed("Vector2")
local Vector2
Vector2 = {
	new = function(x: number?, y: number?)
		return setmetatable({ X = f32(x or 0), Y = f32(y or 0) }, V2)
	end,
}
setmetatable(Vector2, {
	__index = function(_, k)
		gap(`has no \`Vector2.{k}\``)
	end,
})
Vector2.zero = Vector2.new(0, 0)
Vector2.one = Vector2.new(1, 1)
Vector2.xAxis = Vector2.new(1, 0)
Vector2.yAxis = Vector2.new(0, 1)
-- Its numbers as a Luau vector, for Luau's 32-bit arithmetic.
local function wide(v): vector
	return vector.create(v.X, v.Y, 0)
end
local function all_wide(a: any, ...): ...vector
	if a == nil then
		return
	end
	return wide(a), all_wide(...)
end
local function each_of(f)
	return function(a)
		return Vector2.new(f(a.X), f(a.Y))
	end
end
local v2_methods = {
	Dot = function(a, b): number
		return dot(wide(a), wide(b))
	end,
	Cross = function(a, b): number
		return cross(wide(a), wide(b)).z
	end,
	Abs = each_of(math.abs), Ceil = each_of(math.ceil), Floor = each_of(math.floor), Sign = each_of(math.sign),
	Angle = function(a, b, signed: boolean?): number
		local turn = cross(wide(a), wide(b)).z
		return atan2f(if signed then turn else math.abs(turn), dot(wide(a), wide(b)))
	end,
	Lerp = function(a, b, t: number)
		local v = vector_methods.Lerp(wide(a), wide(b), t)
		return Vector2.new(v.x, v.y)
	end,
	FuzzyEq = function(a, b, eps: number?): boolean
		local e = fuzzy(eps)
		return near(a.X, b.X, e) and near(a.Y, b.Y, e)
	end,
	Min = function(a, ...)
		local v = vector_methods.Min(wide(a), all_wide(...))
		return Vector2.new(v.x, v.y)
	end,
	Max = function(a, ...)
		local v = vector_methods.Max(wide(a), all_wide(...))
		return Vector2.new(v.x, v.y)
	end,
}
V2.__index = function(v, k)
	if k == "Magnitude" then
		return f32(math.sqrt(dot(wide(v), wide(v))))
	elseif k == "Unit" then
		local u = unit(wide(v))
		return Vector2.new(u.x, u.y)
	end
	return v2_methods[k] or gap(`has no \`Vector2.{k}\``)
end
V2.__add = function(a, b)
	return Vector2.new(a.X + b.X, a.Y + b.Y)
end
V2.__sub = function(a, b)
	return Vector2.new(a.X - b.X, a.Y - b.Y)
end
V2.__mul = function(a, b)
	if type(a) == "number" then
		return Vector2.new(a * b.X, a * b.Y)
	elseif type(b) == "number" then
		return Vector2.new(a.X * b, a.Y * b)
	end
	return Vector2.new(a.X * b.X, a.Y * b.Y)
end
V2.__div = function(a, b)
	if type(b) == "number" then
		return Vector2.new(a.X / b, a.Y / b)
	end
	return Vector2.new(a.X / b.X, a.Y / b.Y)
end
V2.__idiv = function(a, b)
	if type(b) == "number" then
		return Vector2.new(a.X // b, a.Y // b)
	end
	return Vector2.new(a.X // b.X, a.Y // b.Y)
end
V2.__unm = function(a)
	return Vector2.new(-a.X, -a.Y)
end
V2.__eq = function(a, b)
	return a.X == b.X and a.Y == b.Y
end
V2.__tostring = function(a)
	return `{a.X}, {a.Y}`
end

-- CFrame: a position and a rotation matrix, in 32-bit floats as Roblox's.
local CF = typed("CFrame")
local function cf(x, y, z, a, b, c, d, e, f, g, h, i)
	local p, q, r, s = vector.create(x, y, z), vector.create(a, b, c), vector.create(d, e, f), vector.create(g, h, i)
	return setmetatable({ p.x, p.y, p.z, q.x, q.y, q.z, r.x, r.y, r.z, s.x, s.y, s.z }, CF)
end
-- Rotations are worked out in 32-bit floats, a step at a time, as Roblox's are.
local function rot_x(t)
	local c, s = cosf(t), sinf(t)
	return 1, 0, 0, 0, c, -s, 0, s, c
end
local function rot_y(t)
	local c, s = cosf(t), sinf(t)
	return c, 0, s, 0, 1, 0, -s, 0, c
end
local function rot_z(t)
	local c, s = cosf(t), sinf(t)
	return c, -s, 0, s, c, 0, 0, 0, 1
end
local function dot3(a, b, c, d, e, f)
	return f32(f32(f32(a * b) + f32(c * d)) + f32(e * f))
end
-- Three `dot3`s at once, since Luau's vectors work each number out in 32
-- bits: each row of `a` times the rows of `b`.
local create = vector.create
local function mat_mul(a, b)
	local b1, b2, b3 = create(b[1], b[2], b[3]), create(b[4], b[5], b[6]), create(b[7], b[8], b[9])
	local x = b1 * a[1] + b2 * a[2] + b3 * a[3]
	local y = b1 * a[4] + b2 * a[5] + b3 * a[6]
	local z = b1 * a[7] + b2 * a[8] + b3 * a[9]
	return { x.x, x.y, x.z, y.x, y.y, y.z, z.x, z.y, z.z }
end
-- A CFrame of a rotation that is in 32 bits already.
local function from_mat(x, y, z, m)
	local p = create(x, y, z)
	return setmetatable({ p.x, p.y, p.z, m[1], m[2], m[3], m[4], m[5], m[6], m[7], m[8], m[9] }, CF)
end
-- A CFrame's rotation at another place.
local function moved_to(c, x, y, z)
	local p = create(x, y, z)
	return setmetatable({ p.x, p.y, p.z, c[4], c[5], c[6], c[7], c[8], c[9], c[10], c[11], c[12] }, CF)
end
local function rot_of(c)
	return { c[4], c[5], c[6], c[7], c[8], c[9], c[10], c[11], c[12] }
end
local function turn(c, v: vector): vector
	return create(c[4], c[7], c[10]) * v.x + create(c[5], c[8], c[11]) * v.y + create(c[6], c[9], c[12]) * v.z
end
local function apply(c, v: vector): vector
	return turn(c, v) + create(c[1], c[2], c[3])
end
local function inverse(c)
	local r = { c[4], c[7], c[10], c[5], c[8], c[11], c[6], c[9], c[12] }
	local x = -dot3(r[1], c[1], r[2], c[2], r[3], c[3])
	local y = -dot3(r[4], c[1], r[5], c[2], r[6], c[3])
	local z = -dot3(r[7], c[1], r[8], c[2], r[9], c[3])
	return from_mat(x, y, z, r)
end
-- A CFrame's inverse whatever its rotation, by the 3x3 matrix's cofactors:
-- exact where `inverse`, the transpose, is exact only for a pure rotation.
local function exact_inverse(c)
	local a, b, d = c[4], c[5], c[6]
	local e, f, g = c[7], c[8], c[9]
	local h, k, l = c[10], c[11], c[12]
	local det = a * (f * l - g * k) - b * (e * l - g * h) + d * (e * k - f * h)
	if det == 0 then
		return inverse(c)
	end
	local r = {
		(f * l - g * k) / det, (d * k - b * l) / det, (b * g - d * f) / det,
		(g * h - e * l) / det, (a * l - d * h) / det, (d * e - a * g) / det,
		(e * k - f * h) / det, (b * h - a * k) / det, (a * f - b * e) / det,
	}
	local x = -(r[1] * c[1] + r[2] * c[2] + r[3] * c[3])
	local y = -(r[4] * c[1] + r[5] * c[2] + r[6] * c[3])
	local z = -(r[7] * c[1] + r[8] * c[2] + r[9] * c[3])
	return cf(x, y, z, r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9])
end
-- A CFrame at a place, by its three axes.
local function by_axes(at: vector, x: vector, y: vector, z: vector)
	return setmetatable({ at.x, at.y, at.z, x.x, y.x, z.x, x.y, y.y, z.y, x.z, y.z, z.z }, CF)
end
local function look_along(at: vector, way: vector, up: vector?)
	local z = -unit(way)
	local right = cross(if up then unit(up) else vector.create(0, 1, 0), z)
	-- Looking along `up` itself: from the x axis, or along it, the y axis.
	if vector.magnitude(right) < 2 ^ -21 then
		right = cross(vector.create(1, 0, 0), z)
		if vector.magnitude(right) < 2 ^ -21 then
			right = cross(vector.create(0, 1, 0), z)
		end
	end
	local x = unit(right)
	return by_axes(at, x, cross(z, x), z)
end
-- `CFrame.new(at, target)`, whose steps are others.
local function look_at(at: vector, target: vector)
	local z = -unit(target - at)
	local up = if math.abs(z.y) > f32(0.99) then vector.create(1, 0, 0) else vector.create(0, 1, 0)
	local x = unit(cross(unit(up - z * dot(up, z)), z))
	return by_axes(at, x, cross(z, x), z)
end
-- The turns about x, y and z, one after another in the order named.
local function by_angles(order: string, rx: number, ry: number, rz: number)
	local function turned(nth: number)
		local axis = string.byte(order, nth)
		return if axis == 88 then { rot_x(rx) } elseif axis == 89 then { rot_y(ry) } else { rot_z(rz) }
	end
	return mat_mul(mat_mul(turned(1), turned(2)), turned(3))
end
-- The other way round: the angles about x, y and z that make this rotation
-- in that order. Turned a quarter about the middle axis, the first says it all.
local ROW = { X = 1, Y = 2, Z = 3 }
local function angles_of(m, order: string): (number, number, number)
	local i, j, k = ROW[string.sub(order, 1, 1)], ROW[string.sub(order, 2, 2)], ROW[string.sub(order, 3, 3)]
	local s = if (j - i) % 3 == 1 then 1 else -1
	local function at(row, column)
		return m[row * 3 - 3 + column]
	end
	local out = {}
	local middle = s * at(i, k)
	if middle >= 1 or middle <= -1 then
		out[j] = if middle > 0 then f32(math.pi / 2) else -f32(math.pi / 2)
		out[i] = atan2f(s * at(k, j), at(j, j))
		out[k] = 0
	else
		out[j] = asinf(middle)
		out[i] = atan2f(-s * at(j, k), at(k, k))
		out[k] = atan2f(-s * at(i, j), at(i, i))
	end
	return out[1], out[2], out[3]
end
-- A quaternion { x, y, z, w } one long, and as a rotation, which makes it so.
local function quat_unit(q: { number }): { number }
	local n = sum(sum(times(q[1], q[1]), times(q[2], q[2])), sum(times(q[3], q[3]), times(q[4], q[4])))
	local k = f32(1 / f32(math.sqrt(n)))
	return { times(q[1], k), times(q[2], k), times(q[3], k), times(q[4], k) }
end
local function quat_mat(q: { number }): { number }
	q = quat_unit(q)
	local x, y, z, w = q[1], q[2], q[3], q[4]
	local xx, yy, zz = times(x, x), times(y, y), times(z, z)
	local xy, xz, yz = times(x, y), times(x, z), times(y, z)
	local wx, wy, wz = times(x, w), times(y, w), times(z, w)
	local function off(a, b)
		return 2 * sum(a, b)
	end
	return {
		sum(1, -off(yy, zz)), off(xy, -wz), off(xz, wy),
		off(xy, wz), sum(1, -off(xx, zz)), off(yz, -wx),
		off(xz, -wy), off(yz, wx), sum(1, -off(xx, yy)),
	}
end
local function quat_of(m): { number }
	local a, b, c = m[1], m[5], m[9]
	local trace = sum(sum(a, b), c)
	if trace > 0 then
		local r = f32(math.sqrt(sum(trace, 1)))
		local k = f32(0.5 / r)
		return { times(sum(m[8], -m[6]), k), times(sum(m[3], -m[7]), k), times(sum(m[4], -m[2]), k), r / 2 }
	end
	local i = if a > b and a > c then 1 elseif b > c then 2 else 3
	local j, k = i % 3 + 1, (i + 1) % 3 + 1
	local function at(row, column)
		return m[row * 3 - 3 + column]
	end
	local n = if i == 1
		then sum(sum(sum(1, a), -b), -c)
		elseif i == 2 then sum(sum(sum(1, b), -a), -c)
		else sum(sum(sum(1, c), -a), -b)
	local r = f32(math.sqrt(n))
	local q = { 0, 0, 0, 0 }
	q[i] = r / 2
	r = f32(0.5 / r)
	q[4] = times(sum(at(k, j), -at(j, k)), r)
	q[j] = times(sum(at(j, i), at(i, j)), r)
	q[k] = times(sum(at(k, i), at(i, k)), r)
	return q
end
-- The angles Roblox shows as Orientation, in degrees to three places.
local function orientation(c): vector
	local rx, ry, rz = angles_of(rot_of(c), "YXZ")
	local function deg(r)
		return math.round(math.deg(r) * 1000) / 1000 + 0
	end
	return vector.create(deg(rx), deg(ry), deg(rz))
end

local CFrame = {}
function CFrame.new(...)
	local n = select("#", ...)
	local a, b, c = ...
	if n == 0 then
		return cf(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	elseif n == 1 then
		return setmetatable({ a.x, a.y, a.z, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, CF)
	elseif n == 2 then
		return look_at(a, b)
	elseif n == 3 then
		local p = create(a, b, c)
		return setmetatable({ p.x, p.y, p.z, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, CF)
	elseif n == 7 then
		local x, y, z, qx, qy, qz, qw = ...
		return from_mat(x, y, z, quat_mat({ f32(qx), f32(qy), f32(qz), f32(qw) }))
	elseif n == 12 then
		return cf(...)
	end
	error("Invalid number of arguments: " .. n, 2)
end
CFrame.identity = CFrame.new()
function CFrame.Angles(rx: number, ry: number, rz: number)
	return from_mat(0, 0, 0, by_angles("XYZ", rx, ry, rz))
end
CFrame.fromEulerAnglesXYZ = CFrame.Angles
function CFrame.fromOrientation(rx: number, ry: number, rz: number)
	return from_mat(0, 0, 0, by_angles("YXZ", rx, ry, rz))
end
CFrame.fromEulerAnglesYXZ = CFrame.fromOrientation
function CFrame.fromEulerAngles(rx: number, ry: number, rz: number, order: any)
	return from_mat(0, 0, 0, by_angles(if order then order.Name else "XYZ", rx, ry, rz))
end
function CFrame.lookAt(at: vector, target: vector, up: vector?)
	return look_along(at, target - at, up)
end
function CFrame.lookAlong(at: vector, way: vector, up: vector?)
	return look_along(at, way, up)
end
function CFrame.fromAxisAngle(axis: vector, t: number)
	local u = unit(axis)
	local c, s = cosf(t), sinf(t)
	local k = sum(1, -c)
	local x, y, z = u.x, u.y, u.z
	local xy, xz, yz = times(times(x, y), k), times(times(x, z), k), times(times(y, z), k)
	local xs, ys, zs = times(x, s), times(y, s), times(z, s)
	return cf(
		0, 0, 0,
		sum(times(times(x, x), k), c), xy - zs, xz + ys,
		xy + zs, sum(times(times(y, y), k), c), yz - xs,
		xz - ys, yz + xs, sum(times(times(z, z), k), c)
	)
end
function CFrame.fromMatrix(p: vector, x: vector, y: vector, z: vector?)
	return by_axes(p, x, y, z or unit(cross(x, y)))
end
function CFrame.fromRotationBetweenVectors(from: vector, to: vector)
	local c = dot(from, to)
	local long = f32(math.sqrt(times(dot(from, from), dot(to, to))))
	local v, w = cross(from, to), sum(c, long)
	if w < 1e-5 * long then
		-- Half a turn, about an axis across the first.
		v = if math.abs(from.x) > math.abs(from.y)
			then vector.create(-from.z, 0, from.x)
			else vector.create(0, -from.z, from.y)
		w = 0
	end
	return from_mat(0, 0, 0, quat_mat(quat_unit({ v.x, v.y, v.z, w })))
end
setmetatable(CFrame, {
	__index = function(_, k)
		gap(`has no \`CFrame.{k}\``)
	end,
})

-- One value for each it is given, as Roblox gives.
local function each(f)
	local function go(c, v, ...)
		if select("#", ...) == 0 then
			return f(c, v)
		end
		return f(c, v), go(c, ...)
	end
	return go
end

local cf_methods = {
	Inverse = inverse,
	GetComponents = function(c)
		return table.unpack(c, 1, 12)
	end,
	ToWorldSpace = each(function(c, o)
		return c * o
	end),
	ToObjectSpace = each(function(c, o)
		return inverse(c) * o
	end),
	PointToWorldSpace = each(apply),
	PointToObjectSpace = each(function(c, v)
		return turn(inverse(c), v - create(c[1], c[2], c[3]))
	end),
	VectorToWorldSpace = each(turn),
	VectorToObjectSpace = each(function(c, v)
		return turn(inverse(c), v)
	end),
	ToOrientation = function(c)
		return angles_of(rot_of(c), "YXZ")
	end,
	ToEulerAnglesXYZ = function(c)
		return angles_of(rot_of(c), "XYZ")
	end,
	ToEulerAngles = function(c, order: any)
		return angles_of(rot_of(c), if order then order.Name else "XYZ")
	end,
	ToAxisAngle = function(c): (vector, number)
		local a, b, d = c[4], c[8], c[12]
		local angle = f32(math.acos(math.clamp(times(sum(sum(sum(a, b), d), -1), 0.5), -1, 1)))
		if angle == 0 then
			return vector.create(1, 0, 0), 0
		elseif angle < f32(math.pi) then
			return unit(vector.create(c[11] - c[9], c[6] - c[10], c[7] - c[5])), angle
		end
		-- Half a turn, whose axis the matrix says only twice over.
		local function long(p, q, r)
			return times(f32(math.sqrt(sum(sum(sum(p, -q), -r), 1))), 0.5)
		end
		if a >= b and a >= d then
			local x = long(a, b, d)
			local k = f32(0.5 / x)
			return vector.create(x, k * c[5], k * c[6]), angle
		elseif a < b and b >= d then
			local y = long(b, a, d)
			local k = f32(0.5 / y)
			return vector.create(k * c[5], y, k * c[9]), angle
		end
		local z = long(d, a, b)
		local k = f32(0.5 / z)
		return vector.create(k * c[6], k * c[9], z), angle
	end,
	-- In 64 bits, unlike the rest.
	AngleBetween = function(c, o): number
		local dot = 0
		for i = 4, 12 do
			dot += c[i] * o[i]
		end
		return math.acos(math.clamp((dot - 1) / 2, -1, 1))
	end,
	FuzzyEq = function(c, o, eps: number?): boolean
		local e = fuzzy(eps)
		if not (near(c[1], o[1], e) and near(c[2], o[2], e) and near(c[3], o[3], e)) then
			return false
		end
		local off = 0
		for i = 4, 12 do
			off += (c[i] - o[i]) ^ 2
		end
		return off <= 2 * e * e
	end,
	-- Its axes made one long and square to each other, x first.
	Orthonormalize = function(c)
		local x = unit(vector.create(c[4], c[7], c[10]))
		local y, z = vector.create(c[5], c[8], c[11]), vector.create(c[6], c[9], c[12])
		y = unit(y - x * dot(x, y))
		z = unit(z - (x * dot(x, z) + y * dot(y, z)))
		return by_axes(vector.create(c[1], c[2], c[3]), x, y, z)
	end,
	-- Part of the way to another: the place straight, and the turn at one speed
	-- the short way about, or straight too where the two are 2 degrees apart.
	Lerp = function(a, b, t: number)
		t = f32(t)
		if t == 0 or t == 1 then
			return if t == 0 then a else b
		end
		local p = vector.create(a[1], a[2], a[3])
		p += (vector.create(b[1], b[2], b[3]) - p) * t
		local from, to = quat_of(rot_of(a)), quat_of(rot_of(b))
		local c = sum(
			sum(times(from[1], to[1]), times(from[2], to[2])),
			sum(times(from[3], to[3]), times(from[4], to[4]))
		)
		local side = if c < 0 then -1 else 1
		c *= side
		local fa, fb = sum(1, -t), t
		if c < 0.9998104 then
			local angle = acosf(c)
			local k = f32(1 / f32(math.sqrt(sum(1, -times(c, c)))))
			fa, fb = times(sinf(times(fa, angle)), k), times(sinf(times(t, angle)), k)
		end
		fb *= side
		local q = {}
		for i = 1, 4 do
			q[i] = sum(times(from[i], fa), times(to[i], fb))
		end
		return from_mat(p.x, p.y, p.z, quat_mat(if c < 0.9998104 then q else quat_unit(q)))
	end,
}
cf_methods.components = cf_methods.GetComponents
cf_methods.toWorldSpace = cf_methods.ToWorldSpace
cf_methods.toObjectSpace = cf_methods.ToObjectSpace
cf_methods.inverse = cf_methods.Inverse
cf_methods.ToEulerAnglesYXZ = cf_methods.ToOrientation
CF.__index = function(c, k)
	if k == "X" or k == "x" then
		return c[1]
	elseif k == "Y" or k == "y" then
		return c[2]
	elseif k == "Z" or k == "z" then
		return c[3]
	elseif k == "Position" or k == "p" then
		return vector.create(c[1], c[2], c[3])
	elseif k == "LookVector" or k == "lookVector" then
		return vector.create(-c[6], -c[9], -c[12])
	elseif k == "RightVector" or k == "XVector" then
		return vector.create(c[4], c[7], c[10])
	elseif k == "UpVector" or k == "YVector" then
		return vector.create(c[5], c[8], c[11])
	elseif k == "ZVector" then
		return vector.create(c[6], c[9], c[12])
	elseif k == "Rotation" then
		return moved_to(c, 0, 0, 0)
	end
	local m = cf_methods[k]
	if m then
		return m
	end
	gap(`has no \`CFrame.{k}\``)
end
CF.__mul = function(a, b)
	if type(b) == "vector" then
		return apply(a, b)
	end
	-- `mat_mul` and `apply` at once: a game's screens ask this most of all.
	local a1, a2, a3, a4, a5, a6, a7, a8, a9 = a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12]
	local b1, b2, b3 = create(b[4], b[5], b[6]), create(b[7], b[8], b[9]), create(b[10], b[11], b[12])
	local x = b1 * a1 + b2 * a2 + b3 * a3
	local y = b1 * a4 + b2 * a5 + b3 * a6
	local z = b1 * a7 + b2 * a8 + b3 * a9
	local p = create(a1, a4, a7) * b[1] + create(a2, a5, a8) * b[2] + create(a3, a6, a9) * b[3] + create(a[1], a[2], a[3])
	return setmetatable({ p.x, p.y, p.z, x.x, x.y, x.z, y.x, y.y, y.z, z.x, z.y, z.z }, CF)
end
CF.__add = function(a, v)
	return moved_to(a, a[1] + v.x, a[2] + v.y, a[3] + v.z)
end
CF.__sub = function(a, v)
	return moved_to(a, a[1] - v.x, a[2] - v.y, a[3] - v.z)
end
CF.__eq = function(a, b)
	for i = 1, 12 do
		if a[i] ~= b[i] then
			return false
		end
	end
	return true
end
CF.__tostring = function(c)
	local parts = {}
	for i = 1, 12 do
		parts[i] = tostring(c[i])
	end
	return table.concat(parts, ", ")
end

-- Color3, in 32-bit floats; a part keeps its colour as bytes.
local C3 = typed("Color3")
local Color3 = {}
local function color(r, g, b)
	return setmetatable({ R = f32(r), G = f32(g), B = f32(b) }, C3)
end
function Color3.new(r, g, b)
	return color(r or 0, g or 0, b or 0)
end
function Color3.fromRGB(r, g, b)
	return color((r or 0) / 255, (g or 0) / 255, (b or 0) / 255)
end
function Color3.fromHSV(h, s, v)
	local i = math.floor(h * 6)
	local f = h * 6 - i
	local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
	i %= 6
	if i == 0 then
		return color(v, t, p)
	elseif i == 1 then
		return color(q, v, p)
	elseif i == 2 then
		return color(p, v, t)
	elseif i == 3 then
		return color(p, q, v)
	elseif i == 4 then
		return color(t, p, v)
	end
	return color(v, p, q)
end
setmetatable(Color3, {
	__index = function(_, k)
		gap(`has no \`Color3.{k}\``)
	end,
})
local c3_methods = {
	Lerp = function(a, b, t)
		return color(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
	end,
	ToHSV = function(c)
		local mx, mn = math.max(c.R, c.G, c.B), math.min(c.R, c.G, c.B)
		local d = mx - mn
		local h = 0
		if d ~= 0 then
			if mx == c.R then
				h = ((c.G - c.B) / d) % 6
			elseif mx == c.G then
				h = (c.B - c.R) / d + 2
			else
				h = (c.R - c.G) / d + 4
			end
			h /= 6
		end
		return h, if mx == 0 then 0 else d / mx, mx
	end,
}
C3.__index = function(_, k)
	local m = c3_methods[k]
	if m then
		return m
	end
	gap(`has no \`Color3.{k}\``)
end
C3.__eq = function(a, b)
	return a.R == b.R and a.G == b.G and a.B == b.B
end
C3.__tostring = function(c)
	return `{string.format("%.6g", c.R)}, {string.format("%.6g", c.G)}, {string.format("%.6g", c.B)}`
end
-- What a part keeps of a colour: 0.5 becomes 127 of 255, as on Roblox.
local function as_bytes(c)
	local function byte(x)
		return math.clamp(math.floor(x * 255 + 1e-4), 0, 255) / 255
	end
	return color(byte(c.R), byte(c.G), byte(c.B))
end

-- BrickColor: every one of Roblox's, by number, name and bytes, then the
-- numbers of the palette of 128 that `palette` and `random` pick from (0.751,
-- 2026-12-24).
local BC = typed("BrickColor")
local BRICKS = "1:White:242:243:243|2:Grey:161:165:162|3:Light yellow:249:233:153|5:Brick yellow:215:197:154|\
6:Light green (Mint):194:218:184|9:Light reddish violet:232:186:200|11:Pastel Blue:128:187:219|\
12:Light orange brown:203:132:66|18:Nougat:204:142:105|21:Bright red:196:40:28|\
22:Med. reddish violet:196:112:160|23:Bright blue:13:105:172|24:Bright yellow:245:205:48|\
25:Earth orange:98:71:50|26:Black:27:42:53|27:Dark grey:109:110:108|28:Dark green:40:127:71|\
29:Medium green:161:196:140|36:Lig. Yellowich orange:243:207:155|37:Bright green:75:151:75|\
38:Dark orange:160:95:53|39:Light bluish violet:193:202:222|40:Transparent:236:236:236|\
41:Tr. Red:205:84:75|42:Tr. Lg blue:193:223:240|43:Tr. Blue:123:182:232|44:Tr. Yellow:247:241:141|\
45:Light blue:180:210:228|47:Tr. Flu. Reddish orange:217:133:108|48:Tr. Green:132:182:141|\
49:Tr. Flu. Green:248:241:132|50:Phosph. White:236:232:222|100:Light red:238:196:182|\
101:Medium red:218:134:122|102:Medium blue:110:153:202|103:Light grey:199:193:183|\
104:Bright violet:107:50:124|105:Br. yellowish orange:226:155:64|106:Bright orange:218:133:65|\
107:Bright bluish green:0:143:156|108:Earth yellow:104:92:67|110:Bright bluish violet:67:84:147|\
111:Tr. Brown:191:183:177|112:Medium bluish violet:104:116:172|113:Tr. Medi. reddish violet:229:173:200|\
115:Med. yellowish green:199:210:60|116:Med. bluish green:85:165:175|118:Light bluish green:183:215:213|\
119:Br. yellowish green:164:189:71|120:Lig. yellowish green:217:228:167|\
121:Med. yellowish orange:231:172:88|123:Br. reddish orange:211:111:76|\
124:Bright reddish violet:146:57:120|125:Light orange:234:184:146|\
126:Tr. Bright bluish violet:165:165:203|127:Gold:220:188:129|128:Dark nougat:174:122:89|\
131:Silver:156:163:168|133:Neon orange:213:115:61|134:Neon green:216:221:86|135:Sand blue:116:134:157|\
136:Sand violet:135:124:144|137:Medium orange:224:152:100|138:Sand yellow:149:138:115|\
140:Earth blue:32:58:86|141:Earth green:39:70:45|143:Tr. Flu. Blue:207:226:247|\
145:Sand blue metallic:121:136:161|146:Sand violet metallic:149:142:163|\
147:Sand yellow metallic:147:135:103|148:Dark grey metallic:87:88:87|149:Black metallic:22:29:50|\
150:Light grey metallic:171:173:172|151:Sand green:120:144:130|153:Sand red:149:121:119|\
154:Dark red:123:46:47|157:Tr. Flu. Yellow:255:246:123|158:Tr. Flu. Red:225:164:194|\
168:Gun metallic:117:108:98|176:Red flip/flop:151:105:91|178:Yellow flip/flop:180:132:85|\
179:Silver flip/flop:137:135:136|180:Curry:215:169:75|190:Fire Yellow:249:214:46|\
191:Flame yellowish orange:232:171:45|192:Reddish brown:105:64:40|193:Flame reddish orange:207:96:36|\
194:Medium stone grey:163:162:165|195:Royal blue:70:103:164|196:Dark Royal blue:35:71:139|\
198:Bright reddish lilac:142:66:133|199:Dark stone grey:99:95:98|200:Lemon metalic:130:138:93|\
208:Light stone grey:229:228:223|209:Dark Curry:176:142:68|210:Faded green:112:149:120|\
211:Turquoise:121:181:181|212:Light Royal blue:159:195:233|213:Medium Royal blue:108:129:183|\
216:Rust:144:76:42|217:Brown:124:92:70|218:Reddish lilac:150:112:159|219:Lilac:107:98:155|\
220:Light lilac:167:169:206|221:Bright purple:205:98:152|222:Light purple:228:173:200|\
223:Light pink:220:144:149|224:Light brick yellow:240:213:160|225:Warm yellowish orange:235:184:127|\
226:Cool yellow:253:234:141|232:Dove blue:125:187:221|268:Medium lilac:52:43:117|\
301:Slime green:80:109:84|302:Smoky grey:91:93:105|303:Dark blue:0:16:176|304:Parsley green:44:101:29|\
305:Steel blue:82:124:174|306:Storm blue:51:88:130|307:Lapis:16:42:220|308:Dark indigo:61:21:133|\
309:Sea green:52:142:64|310:Shamrock:91:154:76|311:Fossil:159:161:172|312:Mulberry:89:34:89|\
313:Forest green:31:128:29|314:Cadet blue:159:173:192|315:Electric blue:9:137:207|316:Eggplant:123:0:123|\
317:Moss:124:156:107|318:Artichoke:138:171:133|319:Sage green:185:196:177|320:Ghost grey:202:203:209|\
321:Lilac:167:94:155|322:Plum:123:47:123|323:Olivine:148:190:129|324:Laurel green:168:189:153|\
325:Quill grey:223:223:222|327:Crimson:151:0:0|328:Mint:177:229:166|329:Baby blue:152:194:219|\
330:Carnation pink:255:152:220|331:Persimmon:255:89:89|332:Maroon:117:0:0|333:Gold:239:184:56|\
334:Daisy orange:248:217:109|335:Pearl:231:231:236|336:Fog:199:212:228|337:Salmon:255:148:148|\
338:Terra Cotta:190:104:98|339:Cocoa:86:36:36|340:Wheat:241:231:199|341:Buttermilk:254:243:187|\
342:Mauve:224:178:208|343:Sunrise:212:144:189|344:Tawny:150:85:85|345:Rust:143:76:42|\
346:Cashmere:211:190:150|347:Khaki:226:220:188|348:Lily white:237:234:234|349:Seashell:233:218:218|\
350:Burgundy:136:62:62|351:Cork:188:155:93|352:Burlap:199:172:120|353:Beige:202:191:163|\
354:Oyster:187:179:178|355:Pine Cone:108:88:75|356:Fawn brown:160:132:79|357:Hurricane grey:149:137:136|\
358:Cloudy grey:171:168:158|359:Linen:175:148:131|360:Copper:150:103:102|361:Medium brown:86:66:54|\
362:Bronze:126:104:63|363:Flint:105:102:92|364:Dark taupe:90:76:66|365:Burnt Sienna:106:57:9|\
1001:Institutional white:248:248:248|1002:Mid gray:205:205:205|1003:Really black:17:17:17|\
1004:Really red:255:0:0|1005:Deep orange:255:176:0|1006:Alder:180:128:255|1007:Dusty Rose:163:75:75|\
1008:Olive:193:190:66|1009:New Yeller:255:255:0|1010:Really blue:0:0:255|1011:Navy blue:0:32:96|\
1012:Deep blue:33:84:185|1013:Cyan:4:175:236|1014:CGA brown:170:85:0|1015:Magenta:170:0:170|\
1016:Pink:255:102:204|1017:Deep orange:255:175:0|1018:Teal:18:238:212|1019:Toothpaste:0:255:255|\
1020:Lime green:0:255:0|1021:Camo:58:125:21|1022:Grime:127:142:100|1023:Lavender:140:91:159|\
1024:Pastel light blue:175:221:255|1025:Pastel orange:255:201:201|1026:Pastel violet:177:167:255|\
1027:Pastel blue-green:159:243:233|1028:Pastel green:204:255:204|1029:Pastel yellow:255:255:204|\
1030:Pastel brown:255:204:153|1031:Royal purple:98:37:209|1032:Hot pink:255:0:191"
local PALETTE = string.split("141,301,107,26,1012,303,1011,304,28,1018,302,305,306,307,308,1021,309,310,1019,135,102,23,1010,312,313,\
37,1022,1020,1027,311,315,1023,1031,316,151,317,318,319,1024,314,1013,1006,321,322,104,1008,119,323,324,\
325,320,11,1026,1016,1032,1015,327,1005,1009,29,328,1028,208,45,329,330,331,1004,21,332,333,24,334,226,\
1029,335,336,342,343,338,1007,339,133,106,340,341,1001,1,9,1025,337,344,345,1014,105,346,347,348,349,\
1030,125,101,350,192,351,352,353,354,1002,5,18,217,355,356,153,357,358,359,360,38,361,362,199,194,363,\
364,365,1003", ",")
local bricks, brick_list = {}, {}
for _, row in string.split(BRICKS, "|") do
	local number, name, r, g, b = table.unpack(string.split(string.gsub(row, "\n", ""), ":"))
	-- A palette colour is its bytes times 1/255, in 32 bits.
	local step = f32(1 / 255)
	local c = color(tonumber(r) * step, tonumber(g) * step, tonumber(b) * step)
	local brick = setmetatable({ Name = name, Number = tonumber(number), Color = c, r = c.R, g = c.G, b = c.B }, BC)
	table.insert(brick_list, brick)
	bricks[name] = brick
	bricks[brick.Number] = brick
end
-- Of two with one name, the palette's is called by it.
for _, n in PALETTE do
	local brick = bricks[tonumber(n)]
	bricks[brick.Name] = brick
end
-- The nearest BrickColor, by the three channels' differences added up, and
-- the lowest number of those as near.
local function nearest_brick(c)
	local best, near = nil, math.huge
	for _, b in brick_list do
		local d = f32(f32(math.abs(b.r - c.R) + math.abs(b.g - c.G)) + math.abs(b.b - c.B))
		if d < near then
			best, near = b, d
		end
	end
	return best
end
BC.__index = function(_, k)
	gap(`has no \`BrickColor.{k}\``)
end
BC.__tostring = function(b)
	return b.Name
end
local BrickColor = {
	new = function(x, g, b)
		if g ~= nil then
			x = color(x, g, b)
		end
		if type(x) == "table" and getmetatable(x) == C3 then
			return nearest_brick(x)
		end
		return bricks[x] or bricks["Medium stone grey"]
	end,
	palette = function(n: number)
		return bricks[tonumber(PALETTE[n + 1])]
	end,
	random = function()
		return bricks[tonumber(PALETTE[math.random(1, 128)])]
	end,
	Red = function()
		return bricks["Bright red"]
	end,
	Blue = function()
		return bricks["Bright blue"]
	end,
	White = function()
		return bricks.White
	end,
	Black = function()
		return bricks.Black
	end,
	Yellow = function()
		return bricks["Bright yellow"]
	end,
	Gray = function()
		return bricks["Medium stone grey"]
	end,
}
BrickColor.Random = BrickColor.random
setmetatable(BrickColor, {
	__index = function(_, k)
		gap(`has no \`BrickColor.{k}\``)
	end,
})

-- Values that only carry their fields.
local function record_type(name: string, fields: { string }, make: ((...any) -> { [string]: any })?)
	local m = typed(name)
	m.__index = function(_, k)
		gap(`has no \`{name}.{k}\``)
	end
	m.__eq = function(a, b)
		for _, f in fields do
			if a[f] ~= b[f] then
				return false
			end
		end
		return true
	end
	local t = {
		new = function(...)
			local v
			if make then
				v = make(...)
			else
				v = {}
				for i, f in fields do
					v[f] = (select(i, ...))
				end
			end
			return setmetatable(v, m)
		end,
	}
	return setmetatable(t, {
		__index = function(_, k)
			gap(`has no \`{name}.{k}\``)
		end,
	}), m
end

local UDim, UD = record_type("UDim", { "Scale", "Offset" }, function(s, o)
	return { Scale = f32(s or 0), Offset = math.floor(o or 0) }
end)
-- Roblox shows a 32-bit scale to 9 digits.
local function scale_shown(x: number): string
	return string.format("%.9g", x)
end
UD.__tostring = function(u)
	return `{scale_shown(u.Scale)}, {u.Offset}`
end
local UDim2, UD2 = record_type("UDim2", { "X", "Y" }, function(xs, xo, ys, yo)
	if type(xs) == "table" then
		return { X = xs, Y = xo }
	end
	return { X = UDim.new(xs, xo), Y = UDim.new(ys, yo) }
end)
UD2.__index = function(u, k)
	if k == "Width" then
		return u.X
	elseif k == "Height" then
		return u.Y
	end
	gap(`has no \`UDim2.{k}\``)
end
UD2.__tostring = function(u)
	return `\{{scale_shown(u.X.Scale)}, {u.X.Offset}}, \{{scale_shown(u.Y.Scale)}, {u.Y.Offset}}`
end
UD2.__add = function(a, b)
	return UDim2.new(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset)
end
UD2.__sub = function(a, b)
	return UDim2.new(a.X.Scale - b.X.Scale, a.X.Offset - b.X.Offset, a.Y.Scale - b.Y.Scale, a.Y.Offset - b.Y.Offset)
end
rawset(UDim2, "fromScale", function(x, y)
	return UDim2.new(x, 0, y, 0)
end)
rawset(UDim2, "fromOffset", function(x, y)
	return UDim2.new(0, x, 0, y)
end)

local NumberRange = record_type("NumberRange", { "Min", "Max" }, function(a, b)
	return { Min = f32(a), Max = f32(b or a) }
end)
local NumberSequenceKeypoint = record_type("NumberSequenceKeypoint", { "Time", "Value", "Envelope" }, function(t, v, e)
	return { Time = f32(t), Value = f32(v), Envelope = f32(e or 0) }
end)
local NumberSequence = record_type("NumberSequence", { "Keypoints" }, function(a, b)
	if type(a) == "table" then
		return { Keypoints = a }
	end
	return { Keypoints = { NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, b or a) } }
end)
local ColorSequenceKeypoint = record_type("ColorSequenceKeypoint", { "Time", "Value" })
local ColorSequence = record_type("ColorSequence", { "Keypoints" }, function(a, b)
	if getmetatable(a) ~= C3 then
		return { Keypoints = a }
	end
	return { Keypoints = { ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(1, b or a) } }
end)
local TweenInfo = record_type(
	"TweenInfo",
	{ "Time", "EasingStyle", "EasingDirection", "RepeatCount", "Reverses", "DelayTime" },
	function(time, style, direction, again, back, wait)
		return {
			Time = f32(time or 1), EasingStyle = style or S.Enum.EasingStyle.Quad,
			EasingDirection = direction or S.Enum.EasingDirection.Out, RepeatCount = again or 0,
			Reverses = back == true, DelayTime = f32(wait or 0),
		}
	end
)
local PhysicalProperties = record_type(
	"PhysicalProperties",
	{ "Density", "Friction", "Elasticity", "FrictionWeight", "ElasticityWeight" }
)
-- What a part shows: a mesh or a picture made in the game, one by its address, or none (asked of Roblox 0.751, 2026-12-25).
local Content, CM = record_type("Content", { "Object", "Uri" })
CM.__index = function(_, k)
	if k ~= "Object" and k ~= "Uri" then
		gap(`has no \`Content.{k}\``)
	end
	return nil
end
rawset(Content, "fromObject", Content.new)
local User = record_type("User", { "Id" })
User.fromId = User.new
local Rect = record_type("Rect", { "Min", "Max" }, function(a, b, c, d)
	if type(a) == "number" then
		return { Min = Vector2.new(a, b), Max = Vector2.new(c, d) }
	end
	return { Min = a, Max = b }
end)

local DT = typed("DateTime")
DT.__index = function(_, k)
	gap(`has no \`DateTime.{k}\``)
end
local function date_time(ms: number)
	return setmetatable({ UnixTimestampMillis = ms, UnixTimestamp = ms // 1000 }, DT)
end
local DateTime = setmetatable({
	now = function()
		return date_time(epoch * 1000 + math.floor(frame * FRAME * 1000))
	end,
	fromUnixTimestamp = function(s)
		return date_time(math.floor(s * 1000))
	end,
	fromUnixTimestampMillis = function(ms)
		return date_time(ms)
	end,
}, {
	__index = function(_, k)
		gap(`has no \`DateTime.{k}\``)
	end,
})

-- Random: the same numbers each run, though not Roblox's numbers. Park and
-- Miller's: every product stays below 2^53, so none loses its last bits, and
-- the 2,147,483,646 states make one circle.
local RN = typed("Random")
local Random
local function next_state(r)
	r.state = r.state * 48271 % 2147483647
	return r.state / 2147483647
end
-- Where a seed starts, never at 0, which stays 0. Seeds side by side start
-- far apart, as Roblox's do: 1, 2 and 3 as states would all begin near 0.
local function first_state(seed)
	local s = math.floor(seed) % 4294967296
	for _ = 1, 3 do
		s = (bit32.bxor(s, bit32.rshift(s, 15)) + 1013904223) * 48271 % 2147483647
	end
	return math.max(s, 1)
end
RN.__index = function(_, k)
	local m = Random[k]
	if m then
		return m
	end
	gap(`has no \`Random.{k}\``)
end
Random = {
	new = function(seed: number?)
		return setmetatable({ state = first_state(seed or S.luck or 1) }, RN)
	end,
	NextNumber = function(r, a, b)
		local x = next_state(r)
		if a == nil then
			return x
		end
		return a + (b - a) * x
	end,
	NextInteger = function(r, a, b)
		return a + math.floor(next_state(r) * (b - a + 1))
	end,
	Clone = function(r)
		return setmetatable({ state = r.state }, RN)
	end,
	-- Roblox's: a Fisher-Yates shuffle of the list part in place, one
	-- NextInteger a place from the last to the second; an error on a hole.
	Shuffle = function(r, tb)
		local n = rawlen(tb)
		for i = 1, n do
			if rawget(tb, i) == nil then
				error("Attempted to shuffle table containing nil values. This is not allowed because the table length may change.", 2)
			end
		end
		for i = n, 2, -1 do
			local j = Random.NextInteger(r, 1, i)
			local a, b = rawget(tb, i), rawget(tb, j)
			rawset(tb, i, b)
			rawset(tb, j, a)
		end
	end,
}

-- Enum items, read from Roblox's API for the enums the program names.
local EI = typed("EnumItem")
local EN = typed("Enum")
local enum_items = {}
EI.__index = function(_, k)
	gap(`has no \`EnumItem.{k}\``)
end
EI.__tostring = function(i)
	return `Enum.{tostring(i.EnumType)}.{i.Name}`
end
EN.__tostring = function(e)
	return rawget(e, "rivet_name")
end
local Enum = setmetatable({}, {
	__index = function(t, name)
		local items = data.enums[name]
		if items == nil then
			gap(`has no \`Enum.{name}\``)
		end
		local e = setmetatable({ rivet_name = name }, EN)
		local list = {}
		for item, value in items do
			local i = setmetatable({ Name = item, Value = value, EnumType = e }, EI)
			rawset(e, item, i)
			table.insert(list, i)
		end
		table.sort(list, function(a, b)
			return a.Value < b.Value
		end)
		enum_items[e] = list
		rawset(t, name, e)
		return e
	end,
})
EN.__index = function(e, k)
	if k == "GetEnumItems" then
		return function(self)
			return table.clone(enum_items[self])
		end
	elseif k == "FromName" then
		return function(self, n)
			return rawget(self, n)
		end
	elseif k == "FromValue" then
		return function(self, v)
			for _, i in enum_items[self] do
				if i.Value == v then
					return i
				end
			end
			return nil
		end
	end
	error(`{k} is not a valid member of "Enum.{rawget(e, "rivet_name")}"`, 2)
end

---------------------------------------------------------------------------
-- Classes, as Roblox's API names their members
---------------------------------------------------------------------------

local classes = {}

-- A class's members, its own and those it inherits: `kind[name]` is "p" for
-- a property, "e" an event, "m" a method, "c" a callback; `ty[name]` is a
-- property's type, "n" a number, "i" a whole number, "o" an Instance, "x"
-- anything else.
local function class(name: string)
	local c = classes[name]
	if c ~= nil then
		return c
	end
	local d = data.classes[name]
	if d == nil then
		return nil
	end
	local super = if d[1] ~= "" then class(d[1]) else nil
	c = {
		name = name,
		super = super,
		creatable = d[6],
		service = d[7],
		kind = if super then table.clone(super.kind) else {},
		ty = if super then table.clone(super.ty) else {},
		chain = { name },
		is = { Instance = true },
	}
	if super then
		for _, n in super.chain do
			table.insert(c.chain, n)
		end
	end
	for _, n in c.chain do
		c.is[n] = true
	end
	for prop, t in string.gmatch(d[2], "([%w_]+):(%a)") do
		c.kind[prop] = "p"
		c.ty[prop] = t
	end
	for word in string.gmatch(d[3], "[%w_]+") do
		c.kind[word] = "e"
	end
	for word in string.gmatch(d[4], "[%w_]+") do
		c.kind[word] = "m"
	end
	for word in string.gmatch(d[5], "[%w_]+") do
		c.kind[word] = "c"
	end
	classes[name] = c
	return c
end

local function is_a(c, name: string): boolean
	return c.is[name] == true
end

-- What a property is before the game sets it, as Roblox 0.750 gives it.
local defaults = {
	["InputContext.Enabled"] = true,
	["StarterPlayer.EnableMouseLockOption"] = true,
	["BasePart.Anchored"] = false,
	["BasePart.CanCollide"] = true,
	["BasePart.CanTouch"] = true,
	["BasePart.CanQuery"] = true,
	["BasePart.Transparency"] = 0,
	["BasePart.Reflectance"] = 0,
	["BasePart.CastShadow"] = true,
	["BasePart.Massless"] = false,
	["BasePart.Locked"] = false,
	["BasePart.CollisionGroup"] = "Default",
	["BasePart.PivotOffset"] = function()
		return CFrame.identity
	end,
	["BasePart.Material"] = function()
		return Enum.Material.Plastic
	end,
	["BasePart.Color"] = function()
		return Color3.fromRGB(163, 162, 165)
	end,
	["JointInstance.C0"] = function()
		return CFrame.identity
	end,
	["JointInstance.C1"] = function()
		return CFrame.identity
	end,
	["Part.Size"] = vector.create(4, 1.2, 2),
	["Part.Shape"] = function()
		return Enum.PartType.Block
	end,
	-- Nothing is drawn here, and what waits for the first picture goes on.
	["Stats.SceneTriangleCount"] = 1,
	["ContentProvider.RequestQueueSize"] = 0,
	["BasePart.MaterialVariant"] = "",
	["MeshPart.MeshId"] = "",
	["MeshPart.TextureID"] = "",
	["MaterialVariant.BaseMaterial"] = function()
		return Enum.Material.Plastic
	end,
	["SpawnLocation.Neutral"] = true,
	["Humanoid.Health"] = 100,
	["Humanoid.MaxHealth"] = 100,
	["Humanoid.WalkSpeed"] = 16,
	["Humanoid.JumpPower"] = 50,
	["Humanoid.JumpHeight"] = f32(7.2),
	["Humanoid.UseJumpPower"] = true,
	["Humanoid.RequiresNeck"] = true,
	["Humanoid.BreakJointsOnDeath"] = true,
	["Humanoid.HipHeight"] = 0,
	["Humanoid.DisplayName"] = "",
	["IntValue.Value"] = 0,
	["NumberValue.Value"] = 0,
	["StringValue.Value"] = "",
	["BoolValue.Value"] = false,
	["Team.TeamColor"] = function()
		return bricks.White
	end,
	["Team.AutoAssignable"] = true,
	["AudioPlayer.IsReady"] = true,
	["AudioPlayer.TimeLength"] = 1,
	["AudioPlayer.Volume"] = 1,
	["AudioTextToSpeech.TimeLength"] = 1,
	["AudioPlayer.Asset"] = "",
	["Sound.SoundId"] = "",
	["Sound.Volume"] = 0.5,
	["Sound.Looped"] = false,
	["Sound.PlaybackSpeed"] = 1,
	["Sound.RollOffMaxDistance"] = 10000,
	["Sound.RollOffMinDistance"] = 10,
	["Sound.Playing"] = false,
	["Sound.IsPlaying"] = false,
	["Sound.TimePosition"] = 0,
	["AnimationTrack.IsPlaying"] = false,
	["AnimationTrack.Speed"] = 1,
	["AnimationTrack.TimePosition"] = 0,
	["AnimationTrack.WeightTarget"] = 0,
	["GuiObject.Visible"] = true,
	["GuiObject.Position"] = function()
		return UDim2.new(0, 0, 0, 0)
	end,
	["GuiObject.Size"] = function()
		return UDim2.new(0, 0, 0, 0)
	end,
	["GuiObject.AnchorPoint"] = function()
		return Vector2.new(0, 0)
	end,
	["GuiObject.BackgroundTransparency"] = 0,
	["GuiObject.BackgroundColor3"] = function()
		return Color3.fromRGB(163, 162, 165)
	end,
	["GuiObject.BorderSizePixel"] = 1,
	["GuiObject.LayoutOrder"] = 0,
	["GuiObject.ZIndex"] = 1,
	["GuiObject.Rotation"] = 0,
	["TextLabel.Text"] = "Label",
	["TextButton.Text"] = "Button",
	["TextBox.Text"] = "TextBox",
	["TextLabel.TextColor3"] = function()
		return Color3.fromRGB(27, 42, 53)
	end,
	["TextButton.TextColor3"] = function()
		return Color3.fromRGB(27, 42, 53)
	end,
	["TextBox.TextColor3"] = function()
		return Color3.fromRGB(27, 42, 53)
	end,
}
-- The light of a new place of Studio's, asked of Roblox on a server (2026-12-24).
for _, name in { "Ambient", "OutdoorAmbient" } do
	defaults["Lighting." .. name] = function()
		return Color3.fromRGB(70, 70, 70)
	end
end
for _, name in { "ColorShift_Top", "ColorShift_Bottom" } do
	defaults["Lighting." .. name] = function()
		return Color3.new(0, 0, 0)
	end
end
defaults["Lighting.FogColor"] = function()
	return Color3.fromRGB(192, 192, 192)
end
defaults["Lighting.FogStart"] = 0
defaults["Lighting.FogEnd"] = 100000
defaults["Lighting.Brightness"] = 4
defaults["Lighting.ExposureCompensation"] = 0
defaults["Lighting.EnvironmentDiffuseScale"] = 1
defaults["Lighting.EnvironmentSpecularScale"] = 1
defaults["Lighting.ClockTime"] = 14.5
defaults["Lighting.GeographicLatitude"] = 0
defaults["Lighting.GlobalShadows"] = true
defaults["ColorCorrectionEffect.Contrast"] = 0
defaults["ColorCorrectionEffect.Brightness"] = 0
defaults["ColorCorrectionEffect.Saturation"] = 0
for _, class in { "TextLabel", "TextButton", "TextBox" } do
	defaults[class .. ".TextScaled"] = false
	defaults[class .. ".TextSize"] = 8
	defaults[class .. ".TextTransparency"] = 0
	defaults[class .. ".TextStrokeTransparency"] = 1
	defaults[class .. ".TextWrapped"] = false
	defaults[class .. ".RichText"] = false
	defaults[class .. ".TextXAlignment"] = function()
		return Enum.TextXAlignment.Center
	end
	defaults[class .. ".TextYAlignment"] = function()
		return Enum.TextYAlignment.Center
	end
end
for _, class in { "ImageLabel", "ImageButton" } do
	defaults[class .. ".Image"] = ""
	defaults[class .. ".ImageTransparency"] = 0
	defaults[class .. ".ImageColor3"] = function()
		return Color3.new(1, 1, 1)
	end
end
for _, name in { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" } do
	defaults[`SurfaceAppearance.{name}Content`] = Content.new
end
defaults["ScreenGui.Enabled"] = true
defaults["ScreenGui.ResetOnSpawn"] = true
defaults["ScreenGui.DisplayOrder"] = 0
defaults["ScreenGui.IgnoreGuiInset"] = false
defaults["UICorner.CornerRadius"] = function()
	return UDim.new(0, 8)
end
defaults["UIListLayout.Padding"] = function()
	return UDim.new(0, 0)
end
for _, key in { "KeyCode", "PrimaryModifier", "SecondaryModifier", "Forward", "Up", "Left", "Backward", "Down", "Right" } do
	defaults[`InputBinding.{key}`] = function()
		return Enum.KeyCode.None
	end
end
-- What a screen's objects are before the game sets it, asked of Roblox 0.751 on a server (2026-12-24).
for name, value in {
	["GuiObject.ClipsDescendants"] = false, ["GuiObject.Selectable"] = false, ["GuiObject.Active"] = false,
	["GuiObject.Interactable"] = true, ["GuiObject.SelectionOrder"] = 0, ["GuiObject.SelectionGroup"] = false,
	["GuiButton.Selectable"] = true, ["GuiButton.Active"] = true, ["GuiButton.AutoButtonColor"] = true,
	["GuiButton.Modal"] = false, ["TextBox.Selectable"] = true, ["TextBox.Active"] = true,
	["TextBox.PlaceholderText"] = "", ["TextBox.TextEditable"] = true, ["TextBox.ClearTextOnFocus"] = true,
	["TextBox.MultiLine"] = false, ["CanvasGroup.ClipsDescendants"] = true, ["CanvasGroup.GroupTransparency"] = 0,
	["ScrollingFrame.ClipsDescendants"] = true, ["ScrollingFrame.Selectable"] = true,
	["ScrollingFrame.ScrollBarThickness"] = 12, ["ScrollingFrame.ScrollBarImageTransparency"] = 0,
	["ScrollingFrame.ScrollingEnabled"] = true, ["UIListLayout.Wraps"] = false, ["UIGridLayout.FillDirectionMaxCells"] = 0,
	["UIScale.Scale"] = 1, ["UITextSizeConstraint.MinTextSize"] = 1, ["UITextSizeConstraint.MaxTextSize"] = 100,
	["UIAspectRatioConstraint.AspectRatio"] = 1, ["UIFlexItem.GrowRatio"] = 0, ["UIFlexItem.ShrinkRatio"] = 0,
	["UIStroke.Thickness"] = 1, ["UIStroke.Transparency"] = 0, ["UIStroke.Enabled"] = true, ["UIGradient.Rotation"] = 0,
	["UIGradient.Enabled"] = true, ["UIDragDetector.Enabled"] = true,
	["ProximityPrompt.ActionText"] = "Interact", ["ProximityPrompt.ObjectText"] = "", ["ProximityPrompt.Enabled"] = true,
	["ProximityPrompt.HoldDuration"] = 0, ["ProximityPrompt.MaxActivationDistance"] = 10,
	["ProximityPrompt.RequiresLineOfSight"] = true, ["ProximityPrompt.ClickablePrompt"] = true,
	["ProximityPrompt.AutoLocalize"] = true, ["ClickDetector.MaxActivationDistance"] = 32, ["ClickDetector.CursorIcon"] = "",
} do
	defaults[name] = value
end
for _, class in { "TextLabel", "TextButton", "TextBox" } do
	defaults[class .. ".LineHeight"] = 1
	defaults[class .. ".MaxVisibleGraphemes"] = -1
end
-- And those that are a value of Roblox's own: an enum's item by its name, or made anew each time.
local function item(enum: string, name: string)
	return function()
		return Enum[enum][name]
	end
end
for name, value in {
	["ProximityPrompt.KeyboardKeyCode"] = item("KeyCode", "E"), ["ProximityPrompt.GamepadKeyCode"] = item("KeyCode", "ButtonX"),
	["ProximityPrompt.Exclusivity"] = item("ProximityPromptExclusivity", "OnePerButton"),
	["ProximityPrompt.Style"] = item("ProximityPromptStyle", "Default"),
	["ProximityPrompt.UIOffset"] = function()
		return Vector2.new(0, 0)
	end,
	["GuiObject.AutomaticSize"] = item("AutomaticSize", "None"), ["GuiObject.SizeConstraint"] = item("SizeConstraint", "RelativeXY"),
	["GuiObject.BorderColor3"] = function()
		return Color3.fromRGB(27, 42, 53)
	end,
	["ScreenGui.ScreenInsets"] = item("ScreenInsets", "CoreUISafeInsets"), ["LayerCollector.ZIndexBehavior"] = item("ZIndexBehavior", "Global"),
	["ImageLabel.ScaleType"] = item("ScaleType", "Stretch"), ["ImageButton.ScaleType"] = item("ScaleType", "Stretch"),
	["TextLabel.Font"] = item("Font", "Legacy"), ["TextButton.Font"] = item("Font", "Legacy"), ["TextBox.Font"] = item("Font", "Legacy"),
	["TextLabel.TextTruncate"] = item("TextTruncate", "None"), ["TextButton.TextTruncate"] = item("TextTruncate", "None"),
	["TextBox.TextTruncate"] = item("TextTruncate", "None"),
	["TextLabel.TextStrokeColor3"] = function()
		return Color3.new(0, 0, 0)
	end,
	["TextButton.TextStrokeColor3"] = function()
		return Color3.new(0, 0, 0)
	end,
	["TextBox.TextStrokeColor3"] = function()
		return Color3.new(0, 0, 0)
	end,
	["TextBox.PlaceholderColor3"] = function()
		return Color3.new(0.5, 0.5, 0.5)
	end,
	["ScrollingFrame.CanvasSize"] = function()
		return UDim2.new(0, 0, 2, 0)
	end,
	["ScrollingFrame.CanvasPosition"] = function()
		return Vector2.new(0, 0)
	end,
	["ScrollingFrame.AutomaticCanvasSize"] = item("AutomaticSize", "None"),
	["ScrollingFrame.VerticalScrollBarInset"] = item("ScrollBarInset", "None"),
	["ScrollingFrame.HorizontalScrollBarInset"] = item("ScrollBarInset", "None"),
	["ScrollingFrame.ScrollingDirection"] = item("ScrollingDirection", "XY"),
	["ScrollingFrame.ScrollBarImageColor3"] = function()
		return Color3.new(1, 1, 1)
	end,
	["UIListLayout.FillDirection"] = item("FillDirection", "Vertical"), ["UIGridLayout.FillDirection"] = item("FillDirection", "Horizontal"),
	["UIGridStyleLayout.HorizontalAlignment"] = item("HorizontalAlignment", "Left"),
	["UIGridStyleLayout.VerticalAlignment"] = item("VerticalAlignment", "Top"), ["UIGridStyleLayout.SortOrder"] = item("SortOrder", "Name"),
	["UIListLayout.HorizontalFlex"] = item("UIFlexAlignment", "None"), ["UIListLayout.VerticalFlex"] = item("UIFlexAlignment", "None"),
	["UIListLayout.ItemLineAlignment"] = item("ItemLineAlignment", "Automatic"),
	["UIGridLayout.CellSize"] = function()
		return UDim2.new(0, 100, 0, 100)
	end,
	["UIGridLayout.CellPadding"] = function()
		return UDim2.new(0, 5, 0, 5)
	end,
	["UIGridLayout.StartCorner"] = item("StartCorner", "TopLeft"),
	["UIAspectRatioConstraint.AspectType"] = item("AspectType", "FitWithinMaxSize"),
	["UIAspectRatioConstraint.DominantAxis"] = item("DominantAxis", "Width"), ["UIFlexItem.FlexMode"] = item("UIFlexMode", "None"),
	["UIFlexItem.ItemLineAlignment"] = item("ItemLineAlignment", "Automatic"),
	["UISizeConstraint.MinSize"] = function()
		return Vector2.new(0, 0)
	end,
	["UISizeConstraint.MaxSize"] = function()
		return Vector2.new(math.huge, math.huge)
	end,
	["UIStroke.Color"] = function()
		return Color3.new(0, 0, 0)
	end,
	["UIStroke.ApplyStrokeMode"] = item("ApplyStrokeMode", "Contextual"),
	["UIGradient.Color"] = function()
		return ColorSequence.new(Color3.new(1, 1, 1))
	end,
	["UIGradient.Transparency"] = function()
		return NumberSequence.new(0)
	end,
	["UIGradient.Offset"] = function()
		return Vector2.new(0, 0)
	end,
} do
	defaults[name] = value
end
for _, side in { "Left", "Right", "Top", "Bottom" } do
	defaults["UIPadding.Padding" .. side] = function()
		return UDim.new(0, 0)
	end
end
-- Properties Roblox keeps as 64-bit numbers; the rest of the numbers are 32-bit.
local doubles = { ["NumberValue.Value"] = true, ["DoubleConstrainedValue.Value"] = true, ["Sound.TimePosition"] = true }

-- Events this server fires as Roblox does, and those nothing fires in a test
-- on either, since only a real client's input fires them.
local driven = {
	Destroying = true, ChildAdded = true, ChildRemoved = true, DescendantAdded = true,
	DescendantRemoving = true, AncestryChanged = true, Changed = true, AttributeChanged = true,
	Heartbeat = true, Error = true,
	ServerRestartScheduled = true, Activated = true, Deactivated = true, MouseClick = true,
	RightMouseClick = true, MouseHoverEnter = true, MouseHoverLeave = true, Triggered = true,
	TriggerEnded = true, PromptButtonHoldBegan = true, PromptButtonHoldEnded = true,
	PlayerAdded = true, PlayerRemoving = true, Stopped = true, HealthChanged = true, Event = true,
	Completed = true,
}
-- Events only Roblox's physics fires, by class: this server never does, and
-- the one `rivet test --roblox` starts does. There (Roblox 0.751, 2026-12-24)
-- a falling part touched the floor, a Humanoid walked where `MoveTo` said and
-- died at 0 health, an Explosion hit a part, a track looped and ended, and
-- each of RunService's frame events fired. A Humanoid's `HealthChanged` and a
-- track's `Stopped` fire without physics.
local physics_events = {
	BasePart = { Touched = true, TouchEnded = true },
	Humanoid = {
		Died = true, StateChanged = true, Running = true, Jumping = true, FreeFalling = true,
		Climbing = true, GettingUp = true, FallingDown = true, Ragdoll = true, Seated = true,
		PlatformStanding = true, Swimming = true, Strafing = true, MoveToFinished = true,
		Touched = true,
	},
	Explosion = { Hit = true },
	RunService = { Stepped = true, PreSimulation = true, PostSimulation = true },
	AnimationTrack = { Ended = true, DidLoop = true, KeyframeReached = true },
}

-- Sounds: every one that plays, in the order they began, and what one fires as it plays (`class_methods.Sound`), which
-- other classes' events of the same name don't.
local sounds = {
	playing = {},
	events = { Played = true, Paused = true, Resumed = true, Ended = true, DidLoop = true },
}

---------------------------------------------------------------------------
-- Instances
---------------------------------------------------------------------------

local NIL = {} -- a property set to nil
-- A value kept from Studio that this server has no way to make, such as a
-- `PhysicalProperties` or a BrickColor it doesn't know: reading it is a gap.
local KEPT_AS_READ = {}
local function kept_as_read(v): boolean
	return type(v) == "table" and getmetatable(v) == KEPT_AS_READ
end
local rec = setmetatable({}, { __mode = "k" }) -- each Instance's record
S.near = require("./near")(rec)
local instance_meta = {}

local function record(i)
	return rec[i]
end

local function full_name(i): string
	local r = rec[i]
	local name = r.props.Name
	local p = r.parent
	while p ~= nil and not rec[p].top do
		name = rec[p].props.Name .. "." .. name
		p = rec[p].parent
	end
	return name
end

local function in_game(i): boolean
	local p = i
	while p ~= nil do
		local r = rec[p]
		if r.top then
			return true
		end
		p = r.parent
	end
	return false
end

local function each_below(i, f)
	for _, k in rec[i].kids do
		f(k)
		each_below(k, f)
	end
end

local function event(i, name: string)
	local r = rec[i]
	local s = r.signals[name]
	if s == nil then
		s = signal(name)
		r.signals[name] = s
	end
	return s
end

-- An event of this Instance that someone listens to, fired (deferred).
local function fire(i, name: string, ...)
	local s = rec[i].signals[name]
	if s ~= nil then
		s.fire(...)
	end
end

-- A side's `tags`: tag -> { [Instance]: true }.
local function tag_signal(list, tag)
	local s = list[tag]
	if s == nil then
		s = signal(tag)
		list[tag] = s
	end
	return s
end

-- Counts every change, so a screen is laid out again only after one.
local stir = 0
local function changed(i, prop: string, value: any)
	stir += 1
	local r = rec[i]
	if touched ~= nil and r.side == server then
		touched(i, r, prop)
	end
	local heard = r.signals.Changed
	if heard ~= nil then
		heard.fire(if prop == "Value" and r.class.is.ValueBase then value else prop)
	end
	local s = r.prop_signals[prop]
	if s ~= nil then
		s.fire()
	end
end

local function set_parent(i, parent)
	local r = rec[i]
	if r.fixed then
		fail(`Cannot change Parent of type {r.class.name}`)
	end
	if r.locked then
		fail(
			`The Parent property of {r.props.Name} is locked, current parent: NULL, new parent {if parent then rec[parent].props.Name else "NULL"}`
		)
	end
	if parent == r.parent then
		return
	end
	if parent ~= nil then
		local p = parent
		while p ~= nil do
			if p == i then
				fail(`Attempt to set {full_name(i)} as its own parent`)
			end
			p = rec[p].parent
		end
	end
	local old = r.parent
	local was = in_game(i)
	if old ~= nil then
		local kids = rec[old].kids
		table.remove(kids, table.find(kids, i))
		local up = old
		while up ~= nil do
			fire(up, "DescendantRemoving", i)
			each_below(i, function(d)
				fire(up, "DescendantRemoving", d)
			end)
			up = rec[up].parent
		end
		fire(old, "ChildRemoved", i)
	end
	r.parent = parent
	if parent ~= nil then
		table.insert(rec[parent].kids, i)
		fire(parent, "ChildAdded", i)
		local up = parent
		while up ~= nil do
			fire(up, "DescendantAdded", i)
			each_below(i, function(d)
				fire(up, "DescendantAdded", d)
			end)
			up = rec[up].parent
		end
	end
	fire(i, "AncestryChanged", i, parent)
	each_below(i, function(d)
		fire(d, "AncestryChanged", i, parent)
	end)
	local now = in_game(i)
	if was ~= now then
		local function moved(x)
			for tag in rec[x].tags do
				local s = (if now then rec[x].side.tag_added else rec[x].side.tag_removed)[tag]
				if s then
					s.fire(x)
				end
			end
		end
		moved(i)
		each_below(i, moved)
	end
	S.near.parent(i, parent)
	changed(i, "Parent")
end

local function rotation_of(c)
	return moved_to(c, 0, 0, 0)
end

-- Where a part is, when Roblox's physics can't have moved it. In random play
-- a loose part stays where the game put it, so the game goes on.
local function where_part(i, r, prop: string)
	if S.random_fires == nil and r.props.Anchored ~= true and in_game(i) and not (r.side ~= server and r.side.own_body(i)) then
		local p = i
		while p ~= nil and not rec[p].top do
			if rec[p].class.name == "Workspace" then
				needs_physics(`move a loose part (\`{r.class.name}.{prop}\`)`)
			end
			p = rec[p].parent
		end
	end
	return r.props.CFrame or CFrame.identity
end

-- Where a screen's objects are and how big, on a side whose screen is known (`side.screen`): `screen.luau` lays the
-- screen out as Roblox does.
local LAID = {
	AbsolutePosition = true, AbsoluteSize = true, AbsoluteContentSize = true, AbsoluteCanvasSize = true,
	AbsoluteWindowSize = true, TextBounds = true, TextFits = true,
}
local layout = nil
local function laid_out(root, side)
	local r = rec[root]
	if r.laid == nil or r.laid_at ~= stir then
		if layout == nil then
			layout = require("./screen")(S, require("./letters"))
		end
		r.laid = layout.lay(root, side.screen)
		r.laid_at = stir
	end
	return r.laid
end
local function laid(i, r, key: string)
	local root = i
	while root ~= nil and not is_a(rec[root].class, "ScreenGui") do
		root = rec[root].parent
	end
	if root == nil then
		return if key == "TextFits" then false else Vector2.new(0, 0)
	end
	local all = laid_out(root, r.side)
	if is_a(r.class, "UILayout") then
		local up = all.at[r.parent]
		return up and up.content or Vector2.new(0, 0)
	end
	local at = all.at[i]
	if at == nil then
		return if key == "TextFits" then false else Vector2.new(0, 0)
	elseif key == "AbsolutePosition" then
		return Vector2.new(at.x - all.zero.X, at.y - all.zero.Y)
	elseif key == "AbsoluteCanvasSize" then
		return at.canvas
	elseif key == "AbsoluteWindowSize" then
		return at.window
	elseif key == "TextBounds" then
		return Vector2.new(at.said.wide, at.said.high)
	elseif key == "TextFits" then
		return at.said.wide <= at.said.room_w + 0.5 and at.said.high <= at.said.room_h + 0.5 and (at.said.left_out or 0) == 0
	end
	return Vector2.new(at.w, at.h)
end

local get

-- What an attachment in `p` moves with: a part's place, or a bone's, moved as
-- its animation moves it (Roblox 0.751, 24 December 2026).
local function under(p)
	local at = p ~= nil and rec[p]
	if not at then
		return CFrame.identity
	elseif is_a(at.class, "BasePart") then
		return get(p, at, "CFrame")
	elseif is_a(at.class, "Bone") then
		return get(p, at, "WorldCFrame") * (at.props.Transform or CFrame.identity)
	end
	return CFrame.identity
end

function get(i, r, key: string)
	local c = r.class
	if LAID[key] and r.side.screen ~= nil and (is_a(c, "GuiBase2d") or is_a(c, "UILayout")) then
		return laid(i, r, key)
	end
	if key == "Name" then
		return r.props.Name
	elseif key == "Parent" then
		return r.parent
	elseif key == "ClassName" then
		return c.name
	elseif key == "Archivable" then
		return r.props.Archivable ~= false
	end
	if key == "MoveDirection" and r.unsure_move then
		gap("can't say `Humanoid.MoveDirection` after a `Move` in a direction not one long")
	end
	local is = c.is
	if is.Attachment then
		-- An attachment is where its part puts it.
		local at = r.props.CFrame or CFrame.identity
		if key == "Position" then
			return at.Position
		elseif key == "WorldCFrame" or key == "WorldPosition" then
			local world = under(r.parent) * at
			return if key == "WorldCFrame" then world else world.Position
		end
	end
	if is.BasePart then
		if key == "CFrame" then
			return where_part(i, r, key)
		elseif key == "Position" then
			return where_part(i, r, key).Position
		elseif key == "Orientation" then
			return orientation(where_part(i, r, key))
		elseif key == "Rotation" then
			gap("has no `BasePart.Rotation`")
		elseif key == "BrickColor" then
			return BrickColor.new(get(i, r, "Color"))
		elseif key == "AssemblyLinearVelocity" then
			-- A loose part's speed is its physics'; an anchored one keeps
			-- what a game gives it.
			where_part(i, r, key)
			return r.props.AssemblyLinearVelocity or vector.zero
		end
	end
	if key == "TimeLength" and c.name == "Sound" and r.attrs.TimeLength ~= nil then
		return r.attrs.TimeLength
	end
	local v = r.props[key]
	if v == nil and c.name == "MeshPart" and (key == "MeshId" or key == "TextureID") then
		-- A model keeps them under their newer names.
		v = r.props[if key == "MeshId" then "MeshContent" else "TextureContent"]
		if type(v) ~= "string" then
			v = nil
		end
	elseif type(v) == "string" and string.sub(key, -7) == "Content" then
		return Content.new(nil, v)
	end
	if v == NIL then
		return nil
	elseif v ~= nil then
		if kept_as_read(v) then
			gap(`can't read \`{c.name}.{key}\` as kept from Studio: it has no {v.what}`)
		end
		return v
	end
	for _, n in c.chain do
		local d = defaults[n .. "." .. key]
		if d ~= nil then
			if type(d) == "function" then
				return d()
			end
			return d
		end
	end
	if c.ty[key] == "o" then
		return nil
	end
	-- What Roblox works out itself, near enough for random play to go on.
	local near = S.on_read and S.on_read(i, key)
	if near ~= nil then
		return near
	end
	gap(`can't read \`{c.name}.{key}\` before the game sets it`)
end

local function set(i, r, key: string, v: any)
	local c = r.class
	if key == "Parent" then
		set_parent(i, v)
		return
	elseif key == "Name" then
		v = tostring(v)
	elseif key == "ClassName" then
		fail("Unable to assign property ClassName. Property is read only")
	end
	local is = c.is
	if is.Attachment and (key == "Position" or key == "WorldCFrame" or key == "WorldPosition") then
		local at = r.props.CFrame or CFrame.identity
		local part = under(r.parent)
		if key == "Position" then
			v, key = CFrame.new(v) * rotation_of(at), "CFrame"
		elseif key == "WorldCFrame" then
			v, key = part:Inverse() * v, "CFrame"
		elseif key == "WorldPosition" then
			v, key = CFrame.new(part:PointToObjectSpace(v)) * rotation_of(at), "CFrame"
		end
	end
	if is.BasePart then
		local at = r.props.CFrame or CFrame.identity
		if key == "Position" then
			v, key = CFrame.new(v) * rotation_of(at), "CFrame"
		elseif key == "Orientation" then
			v, key = CFrame.new(at.Position) * CFrame.fromOrientation(math.rad(v.x), math.rad(v.y), math.rad(v.z)), "CFrame"
		elseif key == "Color" then
			v = as_bytes(v)
		elseif key == "BrickColor" then
			v, key = v.Color, "Color"
		elseif key == "Size" then
			v = vector.max(v, vector.create(0.001, 0.001, 0.001))
		end
		if key == "CFrame" and r.side ~= server and r.side.moved ~= nil then
			r.side.moved(i)
		end
	end
	if key == "FontFace" and rawget(v, "font") ~= nil then
		r.props.Font = rawget(v, "font")
	end
	if is.Humanoid then
		if key == "Health" then
			v = math.clamp(v, 0, get(i, r, "MaxHealth"))
		elseif key == "MaxHealth" then
			if get(i, r, "Health") > v then
				r.props.Health = f32(v)
			end
		end
	end
	if c.ty[key] == "n" and type(v) == "number" and not doubles[c.name .. "." .. key] then
		v = f32(v)
	end
	local old = r.props[key]
	r.props[key] = if v == nil then NIL else v
	if r.near ~= nil and (key == "CFrame" or key == "Size" or key == "Anchored") then
		S.near.moved(r.near)
	end
	if old ~= v then
		changed(i, key, v)
	end
	if key == "Enabled" and v == false and is.InputContext and r.side ~= server and r.side.let_go ~= nil then
		r.side.let_go(r)
	end
	if key == "Health" and old ~= v and is_a(c, "Humanoid") then
		fire(i, "HealthChanged", v)
	end
	if c.name == "Sound" then
		if key == "Playing" then
			set(i, r, "IsPlaying", v)
			if v then
				sounds.begin(i, r)
			end
		elseif key == "TimePosition" then
			r.begins = v
		end
	end
end

-- The methods this server has, for whichever class Roblox gives them to, and
-- those a class has its own way.
local methods = {}
local class_methods = {}
local add_tag, remove_tag

-- What Roblox calls a new Instance whose name isn't its class (0.751,
-- 2026-12-24).
local NAMED: { [string]: string } = {}
for _, row in string.split(string.gsub("Bloom=BloomEffect;Blur=BlurEffect;Body Colors=BodyColors;Clothing=Pants \
Shirt;ColorCorrection=ColorCorrectionEffect;ColorGrading=ColorGradingEffect;CornerWedge=CornerWedgePart;DepthOfField=DepthOfFieldEffect;Event=BindableEvent;Folder=GeneratedFolder;Function=BindableFunction;Instance=AnimationGraphDefinition \
AnimationNodeDefinition AnimationValueNodeDefinition AnimationValueOutputDefinition Annotation \
AudioSearchParams BubbleChatMessageProperties CompositeValueCurve CurveAnimation DataStoreGetOptions \
DataStoreIncrementOptions DataStoreOptions DataStoreSetOptions EulerRotationCurve \
ExperienceInviteOptions FloatCurve FunctionalTest GetTextBoundsParams HiddenSurfaceRemovalAsset \
HumanoidController MarkerCurve PartOperationAsset RotationCurve StateMachineTransitionDefinition \
TeleportOptions TextChatMessageProperties ValueCurve Vector3Curve VehicleController \
VisualizationMode VisualizationModeCategory \
WorkspaceAnnotation;Intersection=IntersectOperation;Mesh=BlockMesh CylinderMesh FileMesh \
SpecialMesh;Message=Hint;NegativePart=NegateOperation;PlaneConstraint=Plane;Pose=NumberPose;Shirt \
Graphic=ShirtGraphic;SunRays=SunRaysEffect;Truss=TrussPart;Union=UnionOperation;Value=BinaryStringValue \
BoolValue BrickColorValue CFrameValue Color3Value DoubleConstrainedValue IntConstrainedValue \
IntValue NumberValue ObjectValue RayValue StringValue Vector3Value;Wedge=WedgePart", "\n", ""), ";") do
	local name, classes = table.unpack(string.split(row, "="))
	for _, c in string.split(classes, " ") do
		NAMED[c] = name
	end
end

local made_count = 0
local function make(class_name: string, parent: any?, any_class: boolean?)
	local c = class(class_name)
	if c == nil or not (c.creatable or any_class) then
		fail(`Unable to create an Instance of type "{class_name}"`)
	end
	local i = newproxy(true)
	local meta = getmetatable(i)
	for k, v in instance_meta do
		meta[k] = v
	end
	made_count += 1
	rec[i] = {
		made = made_count, class = c, props = { Name = NAMED[class_name] or class_name }, kids = {}, parent = nil, attrs = {},
		tags = {}, signals = {}, prop_signals = {}, attr_signals = {}, locked = false, side = current,
	}
	if parent ~= nil then
		set_parent(i, parent)
	end
	return i
end
local function new_instance(class_name: string, parent: any?)
	return make(class_name, parent)
end

instance_meta.__index = function(i, key)
	local r = rec[i]
	if r.side ~= current then
		error(`the stand-in let {current.name} reach {full_name(i)} of {r.side.name}`)
	end
	local c = r.class
	local kind = c.kind[key]
	if kind == "p" or key == "Name" or key == "Parent" or key == "ClassName" then
		return get(i, r, key)
	elseif kind == "m" then
		local theirs = r.side.class_methods
		for _, n in c.chain do
			local own = theirs[n]
			if own and own[key] then
				return own[key]
			end
			own = class_methods[n]
			if own and own[key] then
				return own[key]
			end
		end
		local m = methods[key]
		if m == nil then
			gap(`has no \`{c.name}:{key}\``)
		end
		return m
	elseif kind == "e" then
		-- On a player's side nobody's hands and no physics fire it: it is
		-- heard and never comes, as the run's first lines said.
		if r.side ~= server then
			return event(i, key)
		end
		for _, n in c.chain do
			local own = physics_events[n]
			if own and own[key] and not r.side.driven[key] then
				if S.on_gap ~= nil and S.random_fires[key] then
					return event(i, key)
				end
				needs_physics(`fire \`{c.name}.{key}\``)
			end
		end
		local quiet = S.random_fires ~= nil and S.random_fires[key]
		if not quiet and not driven[key] and not r.side.driven[key] and not (c.name == "Sound" and sounds.events[key]) then
			gap(`never fires \`{c.name}.{key}\`: Roblox fires it on its own`)
		end
		return event(i, key)
	elseif kind == "c" then
		fail(`{key} is a callback member of {c.name}; you can only set the callback value, get is not available`)
	end
	for _, k in r.kids do
		if rec[k].props.Name == key then
			return k
		end
	end
	fail(`{key} is not a valid member of {c.name} "{full_name(i)}"`)
end
instance_meta.__newindex = function(i, key, v)
	-- Roblox takes `0 / 0` without a word: a part is then a million studs down. A test says it, at the line.
	local sum = v
	if type(v) == "table" and getmetatable(v) == CF then
		sum = 0
		for k = 1, 12 do
			sum += v[k]
		end
	elseif type(v) == "table" and getmetatable(v) == UD2 then
		sum = v.X.Scale + v.X.Offset + v.Y.Scale + v.Y.Offset
	end
	if sum ~= sum then
		fail(`{key} of {full_name(i)} is set to 0 / 0, which is no number. Roblox takes it without a word, and the thing is gone or stays as it was. A frame can take 0 seconds, and two places can be one: ask before you divide`)
	end
	local r = rec[i]
	if r.side ~= current then
		error(`the stand-in let {current.name} set {full_name(i)} of {r.side.name}`)
	end
	local kind = r.class.kind[key]
	if kind == "p" or key == "Name" or key == "Parent" then
		set(i, r, key, v)
	elseif kind == "c" then
		r.props[key] = v
	else
		fail(`{key} is not a valid member of {r.class.name} "{full_name(i)}"`)
	end
end
instance_meta.__tostring = function(i)
	return rec[i].props.Name
end
instance_meta.__type = "Instance"

local function find(i, f, deep: boolean?)
	for _, k in rec[i].kids do
		if f(k) then
			return k
		end
	end
	if deep then
		for _, k in rec[i].kids do
			local found = find(k, f, true)
			if found then
				return found
			end
		end
	end
	return nil
end

function methods.FindFirstChild(i, name: string, deep: boolean?)
	return find(i, function(k)
		return rec[k].props.Name == name
	end, deep)
end
function methods.FindFirstChildOfClass(i, name: string)
	return find(i, function(k)
		return rec[k].class.name == name
	end)
end
function methods.FindFirstChildWhichIsA(i, name: string, deep: boolean?)
	return find(i, function(k)
		return is_a(rec[k].class, name)
	end, deep)
end
function methods.FindFirstDescendant(i, name: string)
	return methods.FindFirstChild(i, name, true)
end
local function ancestor(i, f)
	local p = rec[i].parent
	while p ~= nil do
		if f(p) then
			return p
		end
		p = rec[p].parent
	end
	return nil
end
function methods.FindFirstAncestor(i, name)
	return ancestor(i, function(p)
		return rec[p].props.Name == name
	end)
end
function methods.FindFirstAncestorOfClass(i, name)
	return ancestor(i, function(p)
		return rec[p].class.name == name
	end)
end
function methods.FindFirstAncestorWhichIsA(i, name)
	return ancestor(i, function(p)
		return is_a(rec[p].class, name)
	end)
end
function methods.GetChildren(i)
	return table.clone(rec[i].kids)
end
function methods.GetDescendants(i)
	local out = {}
	each_below(i, function(d)
		table.insert(out, d)
	end)
	return out
end
function methods.IsA(i, name)
	return is_a(rec[i].class, name)
end
function methods.IsDescendantOf(i, other)
	return ancestor(i, function(p)
		return p == other
	end) ~= nil
end
function methods.IsAncestorOf(i, other)
	return methods.IsDescendantOf(other, i)
end
function methods.GetFullName(i)
	return full_name(i)
end
function methods.Destroy(i)
	local r = rec[i]
	if r.fixed then
		fail(`The Parent property of {full_name(i)} is locked`)
	end
	if r.locked then
		return
	end
	for _, k in table.clone(r.kids) do
		methods.Destroy(k)
	end
	fire(i, "Destroying")
	set_parent(i, nil)
	r.locked = true
	for name, s in r.signals do
		if name ~= "Destroying" then
			for _, c in s.list do
				c.Connected = false
			end
		end
	end
end
function methods.ClearAllChildren(i)
	for _, k in table.clone(rec[i].kids) do
		methods.Destroy(k)
	end
end
-- A copy of an Instance and everything in it. As on Roblox, a property that
-- names an Instance inside it, such as a Model's `PrimaryPart` or a Weld's
-- `Part0`, names that Instance's copy.
local function copy_of(i, made)
	local r = rec[i]
	if r.props.Archivable == false then
		return nil
	end
	local copy = new_instance(r.class.name)
	made[i] = copy
	local cr = rec[copy]
	for k, v in r.props do
		cr.props[k] = v
	end
	if r.class.name == "Sound" and r.props.Playing then
		sounds.begin(copy, cr)
	end
	cr.attrs = table.clone(r.attrs)
	cr.tags = table.clone(r.tags)
	for tag in cr.tags do
		cr.side.tags[tag][copy] = true
	end
	for _, k in r.kids do
		local kc = copy_of(k, made)
		if kc then
			set_parent(kc, copy)
		end
	end
	return copy
end
function methods.Clone(i)
	local made = {}
	local copy = copy_of(i, made)
	for _, c in made do
		local props = rec[c].props
		for k, v in props do
			if made[v] ~= nil then
				props[k] = made[v]
			end
		end
	end
	return copy
end
function methods.WaitForChild(i, name: string, timeout: number?)
	local started = frame
	local warned = false
	while true do
		local k = methods.FindFirstChild(i, name)
		if k then
			return k
		end
		-- A story has no server: what its screen would send one is heard by nobody.
		if S.device ~= nil and (name == "RivetRemotes" or rec[i].props.Name == "RivetRemotes") then
			local made = make(if name == "RivetRemotes" then "Folder" else "RemoteEvent", i, true)
			rec[made].props.Name = name
			return made
		end
		local waited = (frame - started) * FRAME
		if timeout ~= nil and waited >= timeout then
			return nil
		end
		if timeout == nil and not warned and waited >= 5 then
			warned = true
			say_warning(`Infinite yield possible on '{full_name(i)}:WaitForChild("{name}")'`)
		end
		task.wait()
	end
end
function methods.GetAttribute(i, name: string)
	local v = rec[i].attrs[name]
	if kept_as_read(v) then
		gap(`can't read the attribute \`{name}\` as kept from Studio: it has no {v.what}`)
	end
	return v
end
function methods.GetAttributes(i)
	for name in rec[i].attrs do
		methods.GetAttribute(i, name)
	end
	return table.clone(rec[i].attrs)
end
-- What an attribute that holds an Instance holds, and what names one to a
-- side that may not have it yet: `find` looks for that side's own. On the
-- server `Get()` gives the Instance even once destroyed.
local handle_meta = { __type = "InstanceHandle" }
handle_meta.__index = handle_meta
function handle_meta.Get(h)
	if h.find ~= nil then
		return h.find(h.instance)
	end
	return h.instance
end
function handle_meta.Wait(h, timeout: number?)
	local started = frame
	while true do
		local i = h:Get()
		if i ~= nil or timeout ~= nil and (frame - started) * FRAME >= timeout then
			return i
		end
		task.wait()
	end
end
handle_meta.__eq = function(a, b)
	return a.instance == b.instance
end
handle_meta.__tostring = function(h)
	return tostring(h:Get())
end
local function handle_of(i, find: any)
	return setmetatable({ instance = i, find = find }, handle_meta)
end
-- What a value takes of the bytes an Instance's attributes hold, as
-- `attributes.rs` has it: beside it, its name and 6 more.
S.ATTRIBUTE = {
	boolean = 1, number = 8, Vector2 = 8, UDim = 8, Vector3 = 12, Color3 = 12, UDim2 = 16, CFrame = 49,
	EnumItem = 4, BrickColor = 2, InstanceHandle = 5,
}
function S.attribute_bytes(name: string, v: any): number
	local t = roblox_typeof(v)
	return #name + 6 + (if t == "string" then 4 + #v else S.ATTRIBUTE[t] or 0)
end
function methods.SetAttribute(i, name: string, v: any)
	local t = roblox_typeof(v)
	if t == "table" or t == "function" or t == "thread" then
		fail(`{t} is not a supported attribute type`)
	end
	if t == "Instance" then
		v = handle_of(v)
	end
	if name == "" then
		fail(`Attribute name cannot be empty ("")`)
	end
	-- At a letter that is none of English a real server ends without a word.
	local wrong = string.match(name, "[^%w_./-]")
	if wrong ~= nil then
		fail(`Attribute name contains illegal character '{wrong}' ("{name}")`)
	end
	-- Where `Workspace.NextGenerationReplication` is on, as in a place Rivet
	-- builds (asked of 0.752, 2026-12-24).
	-- It says characters and counts bytes.
	if #name > 50 then
		fail(`Attribute name exceeds 50 character limit ("{name}")`)
	end
	if t == "string" and #v > 50 then
		fail(`Attribute string value exceeds 50 character limit ("{name}")`)
	end
	local r = rec[i]
	local had = r.attrs[name]
	if had == v then
		return
	end
	-- Asked of a server only.
	if v ~= nil and r.side == server and (t == "string" or roblox_typeof(had) ~= t) then
		local count, bytes = 1, S.attribute_bytes(name, v)
		for other, value in r.attrs do
			if other ~= name then
				count += 1
				bytes += S.attribute_bytes(other, value)
			end
		end
		if count > 64 then
			fail("Attribute count exceeds 64 attributes")
		elseif bytes > 1024 then
			fail("Attribute total payload exceeds 1024 bytes")
		end
	end
	r.attrs[name] = v
	if touched ~= nil and r.side == server then
		touched(i, r, "@" .. name)
	end
	fire(i, "AttributeChanged", name)
	local s = r.attr_signals[name]
	if s ~= nil then
		s.fire()
	end
end
function methods.GetAttributeChangedSignal(i, name: string)
	local r = rec[i]
	r.attr_signals[name] = r.attr_signals[name] or signal(name)
	return r.attr_signals[name]
end
function methods.GetPropertyChangedSignal(i, name: string)
	local r = rec[i]
	if r.class.kind[name] ~= "p" and name ~= "Name" and name ~= "Parent" then
		fail(`{name} is not a valid property name.`)
	end
	r.prop_signals[name] = r.prop_signals[name] or signal(name)
	if LAID[name] and r.side.screen ~= nil then
		r.side.watched = r.side.watched or {}
		r.side.watched[r.prop_signals[name]] = { i, name, get(i, r, name), stir }
	end
	return r.prop_signals[name]
end
-- Once a frame: what lies elsewhere on the screen than it did tells whoever listens.
local function tell_moved(side)
	for s, w in side.watched or {} do
		if #s.list > 0 and w[4] ~= stir then
			local now = get(w[1], rec[w[1]], w[2])
			w[4] = stir
			if now ~= w[3] then
				w[3] = now
				s.fire()
			end
		end
	end
end
function methods.AddTag(i, tag: string)
	add_tag(i, tag)
end
function methods.RemoveTag(i, tag: string)
	remove_tag(i, tag)
end
function methods.HasTag(i, tag: string)
	return rec[i].tags[tag] == true
end
function methods.GetTags(i)
	local out = {}
	for tag in rec[i].tags do
		table.insert(out, tag)
	end
	return out
end
-- The middle of the box round every part below, along the world's axes.
local function middle_of(i): vector
	local low, high = nil, nil
	each_below(i, function(d)
		local dr = rec[d]
		if is_a(dr.class, "BasePart") then
			local at: any, half = get(d, dr, "CFrame"), get(d, dr, "Size") / 2
			local x, y, z = at.RightVector * half.X, at.UpVector * half.Y, at.ZVector * half.Z
			local far = vector.abs(x) + vector.abs(y) + vector.abs(z)
			low = if low == nil then at.Position - far else vector.min(low, at.Position - far)
			high = if high == nil then at.Position + far else vector.max(high, at.Position + far)
		end
	end)
	return if low == nil then vector.zero else (low + high) / 2
end
function methods.GetPivot(i)
	local r = rec[i]
	if is_a(r.class, "BasePart") then
		return get(i, r, "CFrame") * get(i, r, "PivotOffset")
	end
	local primary = r.props.PrimaryPart
	if primary ~= nil and primary ~= NIL then
		return primary.CFrame * primary.PivotOffset
	end
	-- Without one it is the middle of its parts, along the world's axes, until something moves the model, and from then
	-- on where that put it (Roblox 0.751, 2026-12-25: `tests/standin/probe.luau`).
	return r.props.WorldPivot or CFrame.new(middle_of(i))
end
function methods.PivotTo(i, to)
	local r = rec[i]
	if is_a(r.class, "BasePart") then
		set(i, r, "CFrame", to * exact_inverse(get(i, r, "PivotOffset")))
		return
	end
	-- Each part keeps its place relative to the pivot, as on Roblox: the
	-- pivot's own inverse, not its transpose, so the float rounding of one
	-- move doesn't grow with every move after it.
	local from = methods.GetPivot(i)
	local move = to * exact_inverse(from)
	each_below(i, function(d)
		local dr = rec[d]
		if is_a(dr.class, "BasePart") then
			set(d, dr, "CFrame", move * (dr.props.CFrame or CFrame.identity))
		end
	end)
	if r.props.PrimaryPart == nil or r.props.PrimaryPart == NIL then
		set(i, r, "WorldPivot", to)
	end
end
-- A model made larger or smaller about its pivot: its parts, what hangs on them, and the joints between them
-- (Roblox 0.751, 2026-12-26: `tests/standin/calls.luau`).
function methods.GetScale(i): number
	return rec[i].props.Scale or 1
end
function methods.ScaleTo(i, to: number)
	local r = rec[i]
	local by, at = to / methods.GetScale(i), methods.GetPivot(i)
	local function nearer(d, dr, name: string, from: any)
		local cf = get(d, dr, name)
		set(d, dr, name, cf.Rotation + from + (cf.Position - from) * by)
	end
	each_below(i, function(d)
		local dr = rec[d]
		if is_a(dr.class, "BasePart") then
			nearer(d, dr, "CFrame", at.Position)
			nearer(d, dr, "PivotOffset", vector.zero)
			set(d, dr, "Size", get(d, dr, "Size") * by)
		elseif is_a(dr.class, "Attachment") then
			nearer(d, dr, "CFrame", vector.zero)
		elseif is_a(dr.class, "JointInstance") then
			nearer(d, dr, "C0", vector.zero)
			nearer(d, dr, "C1", vector.zero)
		end
	end)
	r.props.Scale = to
	if r.props.PrimaryPart == nil or r.props.PrimaryPart == NIL then
		set(i, r, "WorldPivot", at)
	end
end
methods.SetPrimaryPartCFrame = methods.PivotTo
function methods.GetPrimaryPartCFrame(i)
	return methods.GetPivot(i)
end
function methods.TakeDamage(i, amount: number)
	local r = rec[i]
	set(i, r, "Health", get(i, r, "Health") - amount)
end
-- Who simulates a loose part's physics: the server (nil) unless a game
-- hands it to a player. Roblox refuses an anchored part, and one outside
-- the Workspace.
local function owned_part(i)
	local r = rec[i]
	if r.props.Anchored == true then
		fail("Network Ownership API cannot be called on Anchored parts or parts welded to Anchored parts.")
	end
	local p = i
	while p ~= nil and rec[p].class.name ~= "Workspace" do
		p = rec[p].parent
	end
	if p == nil then
		fail("Can only call Network Ownership API on a part that is descendant of Workspace")
	end
	return r
end
-- As `AssemblyLinearVelocity`, of an anchored part: what a game gives it.
function methods.GetVelocityAtPosition(i, _at: vector): vector
	return get(i, rec[i], "AssemblyLinearVelocity")
end
function methods.SetNetworkOwner(i, player)
	owned_part(i).owner = player
end
function methods.GetNetworkOwner(i)
	return owned_part(i).owner
end
-- A humanoid told to walk: only Roblox's physics walks it, and a Luau
-- execution task runs none, so there it goes nowhere either; it only takes
-- the direction or the point (Roblox 0.751, 2026-12-15, a task on the test
-- place: `Move(Vector3.new(1, 0, 0))` gives `MoveDirection` 1, 0, 0 and
-- `MoveTo` its `WalkToPoint`). How Roblox scales a direction not one long
-- is unasked, so reading `MoveDirection` after one is a gap.
function methods.Move(i, direction, relative: boolean?)
	local r = rec[i]
	local long = vector.magnitude(direction)
	if long == 1 or long == 0 then
		r.unsure_move = nil
		set(i, r, "MoveDirection", direction)
	else
		r.unsure_move = true
	end
end
function methods.MoveTo(i, at, part)
	local r = rec[i]
	set(i, r, "WalkToPoint", at)
	set(i, r, "WalkToPart", part)
end
-- Which states a humanoid may enter: every one until a game turns it off.
-- The stand-in moves no humanoid between states, so only the asking shows it.
function methods.SetStateEnabled(i, state, enabled: boolean)
	local r = rec[i]
	r.disabled = r.disabled or {}
	r.disabled[state] = if enabled then nil else true
end
function methods.GetStateEnabled(i, state)
	local d = rec[i].disabled
	return not (d and d[state])
end
-- A sound plays to its end, as on a running server (Roblox 0.751,
-- 2026-12-25): from where a script last set it, only while it is in the
-- world and has a file, faster by its `PlaybackSpeed`. At its end it is at 0
-- and fires `Ended`, which `Stop` doesn't; a looped one goes on. Setting
-- `Playing` fires nothing. In a Luau execution task none moves.
class_methods.Sound = {
	Play = function(i)
		local r = rec[i]
		r.props.TimePosition = r.begins or 0
		if in_game(i) and not get(i, r, "Playing") then
			fire(i, "Played", get(i, r, "SoundId"))
		end
		set(i, r, "Playing", true)
	end,
	Stop = function(i)
		local r = rec[i]
		if get(i, r, "Playing") then
			fire(i, "Stopped", r.props.SoundId)
		end
		set(i, r, "Playing", false)
		r.props.TimePosition, r.begins, r.loops = 0, nil, nil
	end,
	Pause = function(i)
		local r = rec[i]
		if get(i, r, "Playing") then
			fire(i, "Paused", r.props.SoundId)
		end
		set(i, r, "Playing", false)
	end,
	Resume = function(i)
		local r = rec[i]
		if not get(i, r, "Playing") then
			fire(i, "Resumed", r.props.SoundId)
		end
		set(i, r, "Playing", true)
	end,
}
function sounds.begin(i, r)
	if r.sounds == nil then
		r.sounds = true
		table.insert(sounds.playing, i)
	end
end
-- Every one a frame on. How long a file is only Roblox knows: here a second, or what the sound's attribute
-- `TimeLength` says.
function sounds.on()
	local was = current
	for n = #sounds.playing, 1, -1 do
		local r = rec[sounds.playing[n]]
		if not r.props.Playing or r.locked or r.side.gone or r.side ~= server and r.side.gap ~= nil then
			r.sounds = nil
			table.remove(sounds.playing, n)
		end
	end
	for _, i in table.clone(sounds.playing) do
		local r = rec[i]
		local id = r.props.SoundId
		if id == nil or id == "" or not in_game(i) then
			continue
		end
		current = r.side
		local long = r.attrs.TimeLength or 1
		local at = (r.props.TimePosition or 0) + FRAME * get(i, r, "PlaybackSpeed")
		if at < long then
			r.props.TimePosition = at
		elseif get(i, r, "Looped") then
			r.loops = (r.loops or 0) + 1
			r.props.TimePosition = at % long
			fire(i, "DidLoop", id, r.loops)
		else
			r.props.TimePosition, r.begins, r.loops = 0, nil, nil
			set(i, r, "Playing", false)
			fire(i, "Ended", id)
		end
	end
	current = was
end
-- The newer audio objects: a file is never fetched here, so an `AudioPlayer`
-- is never ready, and what would play waits, as on a player's machine before
-- the file has come.
class_methods.AudioPlayer = {
	Play = function() end,
	Stop = function() end,
}
-- Words are as if made at once, and a second long.
class_methods.AudioTextToSpeech = {
	LoadAsync = function()
		return S.Enum.AssetFetchStatus.Success
	end,
	Play = function() end,
}
class_methods.AudioEmitter = {
	SetDistanceAttenuation = function() end,
}
class_methods.AudioListener = {
	SetDistanceAttenuation = function() end,
}
-- On Roblox it was 2^32 seconds below 0 as a place began (measured 2026-12-24), so a time that starts at 0 is wrong there.
function methods.GetMixerTime(_)
	return frame * FRAME - 4294967296
end
-- An animation track a server plays: playing from `Play` until `Stop`,
-- which fires `Stopped` a frame later. Its priority, whether it loops and
-- its length come from the animation's asset, which the stand-in never
-- loads: a read before the game sets them is a gap.
class_methods.Animator = {
	LoadAnimation = function(i, animation)
		local track = make("AnimationTrack", nil, true)
		local r = rec[track]
		r.props.Name = rec[animation].props.Name
		r.props.Animation = animation
		return track
	end,
}
class_methods.AnimationTrack = {
	Play = function(i, _fade: number?, _weight: number?, speed: number?)
		local r = rec[i]
		set(i, r, "Speed", speed or 1)
		set(i, r, "IsPlaying", true)
	end,
	Stop = function(i)
		local r = rec[i]
		if get(i, r, "IsPlaying") then
			set(i, r, "IsPlaying", false)
			fire(i, "Stopped")
		end
	end,
	AdjustSpeed = function(i, speed: number?)
		set(i, rec[i], "Speed", speed or 1)
	end,
	AdjustWeight = function() end,
}
-- A ray: the nearest part it meets, as Roblox's `WorldRoot:Raycast` finds
-- it. A part counts when it collides or can be queried (Roblox lets
-- `CanQuery` be false only where `CanCollide` is: a part that collides is met
-- either way, checked on 0.751), passes the filter (`ExcludeInstances` first,
-- then `IncludeInstances`, then `FilterDescendantsInstances`) and, with
-- `RespectCanCollide`, collides. A ray meets a part only past its start and
-- short of its end: one that starts inside a part or on its face passes
-- through it, and one that ends on a face misses it, while one that starts the
-- least bit outside meets it at once (probe.luau, checked on 0.751). A Block is
-- its box, a Ball its sphere and a Cylinder a true one along its X, as thick as
-- the smaller of its Y and Z; a ray that meets the box of any other shape is a
-- gap. Terrain is never met. A ball and a box let along a line, `Spherecast` and
-- `Blockcast`, go by the same rules.
local RaycastResult = record_type("RaycastResult", { "Instance", "Position", "Normal", "Distance", "Material" })
local ray = {}
function ray.box(o: vector, d: vector, half: vector): (number?, vector)
	local near, far, normal = -math.huge, math.huge, vector.zero
	for axis = 1, 3 do
		local oa = if axis == 1 then o.x elseif axis == 2 then o.y else o.z
		local da = if axis == 1 then d.x elseif axis == 2 then d.y else d.z
		local h = if axis == 1 then half.x elseif axis == 2 then half.y else half.z
		if math.abs(da) < 1e-12 then
			if oa < -h or oa > h then
				return nil, vector.zero
			end
		else
			local t1, t2 = (-h - oa) / da, (h - oa) / da
			local n = -math.sign(da)
			if t1 > t2 then
				t1, t2 = t2, t1
			end
			if t1 > near then
				near = t1
				normal = vector.create(if axis == 1 then n else 0, if axis == 2 then n else 0, if axis == 3 then n else 0)
			end
			far = math.min(far, t2)
			if near > far then
				return nil, vector.zero
			end
		end
	end
	if near <= 0 or near >= 1 then
		return nil, vector.zero
	end
	return near, normal
end
function ray.ball(o: vector, d: vector, r: number): (number?, vector)
	local a = vector.dot(d, d)
	local b = 2 * vector.dot(o, d)
	local c = vector.dot(o, o) - r * r
	local q = b * b - 4 * a * c
	if c <= 0 or q < 0 then
		return nil, vector.zero
	end
	local t = (-b - math.sqrt(q)) / (2 * a)
	if t <= 0 or t >= 1 then
		return nil, vector.zero
	end
	return t, vector.normalize(o + d * t)
end
-- A cylinder lies along X. Along its side a ray must come nearer than the side
-- itself, on an end's rim it is met, and where a ray meets end and side at
-- once, the way out lies between both (1,229 rays at 1,201 cylinders on 0.751).
function ray.cylinder(o: vector, d: vector, half: number, r: number): (number?, vector)
	local near, far, normal = -math.huge, math.huge, vector.zero
	if math.abs(d.x) < 1e-12 then
		if math.abs(o.x) > half then
			return nil, vector.zero
		end
	else
		local t1, t2 = (-half - o.x) / d.x, (half - o.x) / d.x
		near, far = math.min(t1, t2), math.max(t1, t2)
		normal = vector.create(-math.sign(d.x), 0, 0)
	end
	local a = d.y * d.y + d.z * d.z
	local c = o.y * o.y + o.z * o.z - r * r
	if a < 1e-12 then
		if c > 0 then
			return nil, vector.zero
		end
	else
		local b = o.y * d.y + o.z * d.z
		local q = b * b - a * c
		if q <= 0 then
			return nil, vector.zero
		end
		local root = math.sqrt(q)
		local t = (-b - root) / a
		local out = vector.create(0, (o.y + d.y * t) / r, (o.z + d.z * t) / r)
		if math.abs(t - near) < 1e-6 then
			normal = vector.normalize(normal + out)
		elseif t > near then
			near, normal = t, out
		end
		far = math.min(far, (-b + root) / a)
	end
	if near > far or near <= 0 or near >= 1 then
		return nil, vector.zero
	end
	return near, normal
end
-- The first part a cast meets: `test` gives how far along it is, from 0 to 1,
-- the way out of the part and where they touch, for a part's place, size and
-- shape. `reach` is how far from its line the cast can touch. Only a ray
-- (`reach` 0) knows a cylinder.
local function first_met(world, origin: vector, direction: vector, reach: number, params, test)
	local filter = if params then params.FilterDescendantsInstances else {}
	local include = params ~= nil and params.FilterType == Enum.RaycastFilterType.Include
	local respect = params ~= nil and params.RespectCanCollide == true
	local group = if params then params.CollisionGroup else "Default"
	local function within(i, list)
		for _, f in list do
			if i == f or methods.IsDescendantOf(i, f) then
				return true
			end
		end
		return false
	end
	local function skipped(i)
		local exclude = if params then rawget(params, "ExcludeInstances") else nil
		local only = if params then rawget(params, "IncludeInstances") else nil
		if exclude ~= nil and within(i, exclude) then
			return true
		elseif only ~= nil and not within(i, only) then
			return true
		end
		return within(i, filter) ~= include
	end
	local best, best_t, best_n, best_p = nil, math.huge, vector.zero, nil
	local long = vector.dot(direction, direction)
	local function meet(i)
		local r = rec[i]
		-- An anchored part whose middle is further from the line than half
		-- its size corner to corner can't be met.
		local props = r.props
		local c, s = props.CFrame, props.Size
		if c ~= nil and s ~= nil and props.Anchored == true then
			local to = vector.create(c[1], c[2], c[3]) - origin
			local off = to - direction * (if long > 0 then math.clamp(vector.dot(to, direction) / long, 0, 1) else 0)
			local near = vector.magnitude(s) * 0.5001 + reach
			if vector.dot(off, off) > near * near + 0.01 then
				return
			end
		end
		local collides = get(i, r, "CanCollide")
		if (not collides and not get(i, r, "CanQuery")) or (respect and not collides) or skipped(i) then
			return
		end
		if group ~= "Default" and not S.groups_meet(group, get(i, r, "CollisionGroup")) then
			return
		end
		-- These are Parts too, with a Shape of their own.
		local named = r.class.name
		local part = named == "Part" or named == "SpawnLocation" or named == "Seat"
		local shape = if part then get(i, r, "Shape") else nil
		local t, n, p = test(where_part(i, r, "CFrame"), get(i, r, "Size"), shape)
		if t ~= nil and S.random_fires == nil then
			-- Random play takes any other shape for its box.
			local round = shape == Enum.PartType.Ball or shape == Enum.PartType.Cylinder and reach == 0
			if shape ~= nil and shape ~= Enum.PartType.Block and not round then
				gap(`can't cast at a part of shape {shape.Name}`)
			elseif not part and named ~= "VehicleSeat" then
				gap(`can't cast at a {named}`)
			end
		end
		-- Of two met at once, the first in the tree.
		if t ~= nil and (t < best_t or t == best_t and S.near.before(i, best)) then
			best, best_t, best_n, best_p = i, t, n, p
		end
	end
	for _, i in S.near.along(world, origin, direction, reach) do
		meet(i)
	end
	if best == nil then
		return nil
	end
	return RaycastResult.new(
		best,
		best_p or origin + direction * best_t,
		best_n,
		vector.magnitude(direction) * best_t,
		get(best, rec[best], "Material")
	)
end
-- A ball let along a line, against a box: goes on by as much as is still
-- between them until nothing is. One that starts in the box passes through it.
local function sphere_box(o: vector, d: vector, r: number, half: vector): (number?, vector, vector)
	local long = vector.magnitude(d)
	local gone = 0
	for _ = 1, 200 do
		local at = o + d * (if long > 0 then gone / long else 0)
		local near = vector.clamp(at, -half, half)
		local off = at - near
		local apart = vector.magnitude(off) - r
		if apart <= 1e-6 then
			if gone == 0 then
				return nil, vector.zero, vector.zero
			end
			return gone / long, vector.normalize(off), near
		end
		-- Not coming nearer.
		if vector.dot(off, d) >= 0 then
			return nil, vector.zero, vector.zero
		end
		gone += apart
		if gone >= long then
			return nil, vector.zero, vector.zero
		end
	end
	return nil, vector.zero, vector.zero
end
local function sides(at): { vector }
	return { turn(at, vector.create(1, 0, 0)), turn(at, vector.create(0, 1, 0)), turn(at, vector.create(0, 0, 1)) }
end
local function reach_of(axes: { vector }, half: vector, way: vector): number
	return half.x * math.abs(vector.dot(axes[1], way)) + half.y * math.abs(vector.dot(axes[2], way)) + half.z * math.abs(vector.dot(axes[3], way))
end
-- The corners of a box that lie farthest along a way.
local function foremost(at, half: vector, way: vector): { vector }
	local all, most = {}, -math.huge
	for x = -1, 1, 2 do
		for y = -1, 1, 2 do
			for z = -1, 1, 2 do
				local corner = apply(at, half * vector.create(x, y, z))
				local far = vector.dot(corner, way)
				table.insert(all, { corner, far } :: any)
				most = math.max(most, far)
			end
		end
	end
	local found = {}
	for _, one in all do
		if one[2] > most - 1e-3 then
			table.insert(found, one[1])
		end
	end
	return found
end
-- A box let along a line, growing by `grows` of its size on the way, against
-- another: on each of 15 ways, from when to when they overlap. The way that
-- comes last says when they touch. Where two faces lie on each other, Roblox
-- gives some place on both; this gives the middle of the corners in reach.
local function box_box(frame, half: vector, d: vector, grows: number, at, other: vector): (number?, vector, vector)
	local a, b = sides(frame), sides(at)
	local gap = vector.create(frame[1] - at[1], frame[2] - at[2], frame[3] - at[3])
	local ways = { a[1], a[2], a[3], b[1], b[2], b[3] }
	for _, p in a do
		for _, q in b do
			local cross = vector.cross(p, q)
			if vector.magnitude(cross) > 1e-4 then
				table.insert(ways, vector.normalize(cross))
			end
		end
	end
	local enter, leave, normal = -math.huge, math.huge, vector.zero
	for _, way in ways do
		local own, room = reach_of(a, half, way), reach_of(b, other, way)
		for _, out in { way, -way } do
			-- Apart while gap + d t > room + own (1 + grows t).
			local over = vector.dot(gap, out) - room - own
			local closes = own * grows - vector.dot(d, out)
			if math.abs(closes) < 1e-12 then
				if over > 0 then
					return nil, vector.zero, vector.zero
				end
			elseif closes > 0 then
				if over / closes > enter + 1e-6 then
					enter, normal = over / closes, out
				end
			else
				leave = math.min(leave, over / closes)
			end
		end
	end
	if enter <= 0 or enter > 1 or enter > leave then
		return nil, vector.zero, vector.zero
	end
	local now = table.clone(frame)
	now[1] += d.x * enter
	now[2] += d.y * enter
	now[3] += d.z * enter
	local size = half * (1 + grows * enter)
	local sum, count = vector.zero, 0
	local function add(from, room, corners)
		local back = inverse(from)
		for _, corner in corners do
			local inside = vector.abs(apply(back, corner)) - room
			if math.max(inside.x, inside.y, inside.z) < 2e-3 then
				sum += corner
				count += 1
			end
		end
	end
	local mine, theirs = foremost(now, size, -normal), foremost(at, other, normal)
	add(at, other, mine)
	add(now, size, theirs)
	if count == 0 then
		local near = vector.clamp(apply(inverse(at), vector.create(now[1], now[2], now[3])), -other, other)
		return enter, normal, apply(at, near)
	end
	return enter, normal, sum / count
end
class_methods.WorldRoot = {
	Raycast = function(world, origin: vector, direction: vector, params)
		return first_met(world, origin, direction, 0, params, function(at, size: vector, shape)
			local back = inverse(at)
			local o, d = apply(back, origin), turn(back, direction)
			local t, n
			if shape == Enum.PartType.Ball then
				t, n = ray.ball(o, d, math.min(size.x, size.y, size.z) / 2)
			elseif shape == Enum.PartType.Cylinder then
				t, n = ray.cylinder(o, d, size.x / 2, math.min(size.y, size.z) / 2)
			else
				t, n = ray.box(o, d, size / 2)
			end
			return t, if t ~= nil then turn(at, n) else n, nil
		end)
	end,
	Spherecast = function(world, origin: vector, radius: number, direction: vector, params)
		return first_met(world, origin, direction, radius, params, function(at, size: vector, shape)
			local back = inverse(at)
			local o, d = apply(back, origin), turn(back, direction)
			local t, n, p
			if shape == Enum.PartType.Ball then
				local ball = math.min(size.x, size.y, size.z) / 2
				t, n = ray.ball(o, d, ball + radius)
				p = n * ball
			else
				t, n, p = sphere_box(o, d, radius, size / 2)
			end
			if t == nil then
				return nil
			end
			return t, turn(at, n), apply(at, p)
		end)
	end,
	Blockcast = function(world, frame, size: vector, direction: vector, params)
		local grows = if params then params.SizeGradient or 0 else 0
		local reach = vector.magnitude(size) / 2 * math.max(1, 1 + grows)
		return first_met(world, vector.create(frame[1], frame[2], frame[3]), direction, reach, params, function(at, other: vector, shape)
			local t, n, p = box_box(frame, size / 2, direction, grows, at, other / 2)
			if t ~= nil and shape == Enum.PartType.Ball and S.random_fires == nil then
				gap("can't cast a box at a ball")
			end
			return t, n, p
		end)
	end,
}
local function nothing() end
-- What only a client sees or hears does nothing on a server.
methods.Emit = nothing
methods.Clear = nothing
methods.Play = nothing
methods.Stop = nothing
methods.Pause = nothing
methods.Resume = nothing

-- Services
function methods.GetService(i, name: string)
	local s = rec[i].side.services[name]
	if s then
		return s
	end
	local c = class(name)
	if c == nil or not c.service then
		fail(`'{name}' is not a valid Service name`)
	end
	s = new_instance_service(name)
	return s
end
function methods.FindService(i, name: string)
	return rec[i].side.services[name]
end

new_instance_service = function(name: string)
	local i = newproxy(true)
	local meta = getmetatable(i)
	for k, v in instance_meta do
		meta[k] = v
	end
	rec[i] = {
		class = class(name), props = { Name = name }, kids = {}, parent = nil, attrs = {},
		tags = {}, signals = {}, prop_signals = {}, attr_signals = {}, locked = true, side = current,
	}
	current.services[name] = i
	local game = current.game
	if game ~= nil then
		rec[i].parent = game
		table.insert(rec[game].kids, i)
	end
	return i
end

local close_handlers = {}
function methods.BindToClose(_, f)
	table.insert(close_handlers, f)
end
function methods.IsLoaded()
	return true
end
function methods.GetMemoryUsageMbForTag()
	return 0
end

-- RunService
function methods.IsServer(i)
	return rec[i].side == server
end
function methods.IsClient(i)
	return rec[i].side ~= server
end
function methods.IsStudio()
	return false
end
function methods.IsRunning(i)
	return rec[i].side ~= server
end
function methods.IsEdit()
	return false
end

-- CollectionService. The tags of a side hold on to nothing: what was destroyed goes, tagged or not.
add_tag = function(i, tag: string)
	local r = rec[i]
	if r.tags[tag] then
		return
	end
	r.tags[tag] = true
	if touched ~= nil and r.side == server then
		touched(i, r, "#" .. tag)
	end
	local side = r.side
	side.tags[tag] = side.tags[tag] or setmetatable({}, { __mode = "k" })
	side.tags[tag][i] = true
	if in_game(i) and side.tag_added[tag] then
		side.tag_added[tag].fire(i)
	end
end
remove_tag = function(i, tag: string)
	local r = rec[i]
	if not r.tags[tag] then
		return
	end
	r.tags[tag] = nil
	if touched ~= nil and r.side == server then
		touched(i, r, "#" .. tag)
	end
	local side = r.side
	side.tags[tag][i] = nil
	if in_game(i) and side.tag_removed[tag] then
		side.tag_removed[tag].fire(i)
	end
end
-- A structured line, written with its values filled in, as Roblox's Output
-- and server logs show it: `{{` and `}}` are a brace, `{key}` its value, any
-- text as the key, and a key without a value stays as written.
local function fill_template(template: string, context: { [string]: any }?): string
	local out, at = {}, 1
	while true do
		local brace = string.find(template, "[{}]", at)
		if brace == nil then
			table.insert(out, string.sub(template, at))
			return table.concat(out)
		end
		table.insert(out, string.sub(template, at, brace - 1))
		local c = string.sub(template, brace, brace)
		local close = string.find(template, "}", brace + 1, true)
		if string.sub(template, brace + 1, brace + 1) == c then
			table.insert(out, c)
			at = brace + 2
		elseif c == "{" and close ~= nil then
			local v = context and context[string.sub(template, brace + 1, close - 1)]
			table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
			at = close + 1
		else
			table.insert(out, c)
			at = brace + 1
		end
	end
end
-- Base64 as Roblox writes it, and Zstandard without making anything smaller: its blocks hold the bytes as they are,
-- which any reader takes, and what is read here is only what was written here.
local LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local BLOCK = 65536
class_methods.EncodingService = {
	Base64Encode = function(_, from: buffer): buffer
		local size = buffer.len(from)
		local into = buffer.create((size + 2) // 3 * 4)
		for i = 0, (size + 2) // 3 - 1 do
			local all = 0
			for k = 0, 2 do
				all = all * 256 + if i * 3 + k < size then buffer.readu8(from, i * 3 + k) else 0
			end
			for k = 0, 3 do
				local letter = string.byte(LETTERS, all // 64 ^ (3 - k) % 64 + 1)
				buffer.writeu8(into, i * 4 + k, if i * 3 + k <= size then letter else 61)
			end
		end
		return into
	end,
	Base64Decode = function(_, from: buffer): buffer
		local text = string.gsub(buffer.tostring(from), "=+$", "")
		local value = {}
		for i = 1, 64 do
			value[string.byte(LETTERS, i)] = i - 1
		end
		local into = buffer.create(#text * 3 // 4)
		local held, bits, at = 0, 0, 0
		for i = 1, #text do
			held = held * 64 + (value[string.byte(text, i)] or error("this is no Base64", 0))
			bits += 6
			if bits >= 8 then
				bits -= 8
				buffer.writeu8(into, at, held // 2 ^ bits)
				held %= 2 ^ bits
				at += 1
			end
		end
		return into
	end,
	CompressBuffer = function(_, from: buffer): buffer
		local size = buffer.len(from)
		local blocks = math.max(1, math.ceil(size / BLOCK))
		local into = buffer.create(9 + blocks * 3 + size)
		buffer.writeu32(into, 0, 0xFD2FB528)
		buffer.writeu8(into, 4, 0xA0)
		buffer.writeu32(into, 5, size)
		local at = 9
		for i = 0, blocks - 1 do
			local long = math.min(BLOCK, size - i * BLOCK)
			local head = long * 8 + if i == blocks - 1 then 1 else 0
			buffer.writeu16(into, at, head % 65536)
			buffer.writeu8(into, at + 2, head // 65536)
			buffer.copy(into, at + 3, from, i * BLOCK, long)
			at += 3 + long
		end
		return into
	end,
	DecompressBuffer = function(_, from: buffer): buffer
		local into = buffer.create(buffer.readu32(from, 5))
		local at, done = 9, 0
		while at < buffer.len(from) do
			local long = (buffer.readu16(from, at) + buffer.readu8(from, at + 2) * 65536) // 8
			buffer.copy(into, done, from, at + 3, long)
			done += long
			at += 3 + long
		end
		return into
	end,
}
class_methods.LogService = {
	Output = function(_, template: string, context: { [string]: any }?)
		say(fill_template(template, context))
	end,
	Warn = function(_, template: string, context: { [string]: any }?)
		say_warning(fill_template(template, context))
	end,
}
-- What a game counts goes to Roblox's dashboard, which nothing in a game reads.
class_methods.AnalyticsService = {
	LogCustomEvent = function() end,
	LogEconomyEvent = function() end,
	LogFunnelStepEvent = function() end,
	LogOnboardingFunnelStepEvent = function() end,
	LogProgressionEvent = function() end,
}

class_methods.UserInputService = {
	-- In a story nobody holds a key or writes.
	IsKeyDown = function()
		return false
	end,
	GetFocusedTextBox = function()
		return nil
	end,
	-- The space bar's name is a blank, as a player's Roblox showed it.
	GetStringForKeyCode = function(_, code)
		return if code.Name == "Space" then " " else code.Name
	end,
	GetImageForKeyCode = function(_, code)
		return `rbxasset://textures/ui/Controls/{code.Name}.png`
	end,
}

class_methods.CollectionService = {
	AddTag = function(_, i, tag)
		add_tag(i, tag)
	end,
	RemoveTag = function(_, i, tag)
		remove_tag(i, tag)
	end,
	HasTag = function(_, i, tag)
		return rec[i].tags[tag] == true
	end,
	GetTags = function(_, i)
		return methods.GetTags(i)
	end,
	-- In the order the Instances were made, so every run is the same: Luau
	-- walks a table of Instances by where each is in memory.
	GetTagged = function(service, tag: string)
		local out = {}
		for i in rec[service].side.tags[tag] or {} do
			if in_game(i) then
				table.insert(out, i)
			end
		end
		table.sort(out, function(a, b)
			return rec[a].made < rec[b].made
		end)
		return out
	end,
	GetInstanceAddedSignal = function(service, tag: string)
		return tag_signal(rec[service].side.tag_added, tag)
	end,
	GetInstanceRemovedSignal = function(service, tag: string)
		return tag_signal(rec[service].side.tag_removed, tag)
	end,
	GetAllTags = function(service)
		local out = {}
		for tag in rec[service].side.tags do
			table.insert(out, tag)
		end
		return out
	end,
}

-- Debris
function methods.AddItem(_, i, seconds: number?)
	task.delay(seconds or 10, function()
		methods.Destroy(i)
	end)
end

-- Teams
function methods.GetTeams(i)
	local out = {}
	for _, k in rec[i].kids do
		if rec[k].class.name == "Team" then
			table.insert(out, k)
		end
	end
	return out
end

-- Workspace
-- Roblox's server time moves between two reads in one frame, by about a
-- microsecond (probe.luau), so each read is a microsecond past the last.
function methods.GetServerTimeNow(i)
	local side = rec[i].side
	side.server_time = math.max(side.server_time + 1e-6, epoch + frame * FRAME)
	return side.server_time
end

-- Roughly where the hour and the latitude put it: up at 6 in the east, at noon as far from overhead as the latitude.
function methods.GetSunDirection(i)
	local light = rec[i].props
	local hour, north = math.rad(((light.ClockTime or 14) - 6) * 15), math.rad(light.GeographicLatitude or 0)
	return vector.create(math.cos(hour), math.sin(hour) * math.cos(north), math.sin(hour) * math.sin(north))
end

-- HttpService
local guids = 0
do
	local OUT = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\t"] = "\\t", ["\r"] = "\\r", ["\b"] = "\\b", ["\f"] = "\\f" }
	local IN = { n = "\n", t = "\t", r = "\r", b = "\b", f = "\f" }
	local function text_of(s: string): string
		return '"' .. string.gsub(s, '[%c"\\]', function(c) return OUT[c] or string.format("\\u%04x", string.byte(c)) end) .. '"'
	end
	local function encode(v: any): string
		local t = type(v)
		if t == "string" then
			return text_of(v)
		elseif t == "number" then
			return if v ~= v then "NaN" elseif math.abs(v) == math.huge then (if v > 0 then "Infinity" else "-Infinity") else string.format("%.17g", v)
		elseif t == "boolean" then
			return tostring(v)
		elseif t ~= "table" or getmetatable(v) ~= nil then
			return "null"
		end
		local parts = {}
		if #v > 0 then
			for _, item in ipairs(v) do table.insert(parts, encode(item)) end
			return "[" .. table.concat(parts, ",") .. "]"
		end
		for key, item in v do
			if type(key) == "string" then table.insert(parts, text_of(key) .. ":" .. encode(item)) end
		end
		return if #parts == 0 then "[]" else "{" .. table.concat(parts, ",") .. "}"
	end
	local function decode(s: string): any
		local at = 1
		local function skip() at = string.find(s, "[^ \n\r\t]", at) or #s + 1 end
		local function bad(): never error("Can't parse JSON", 0) end
		local function text(): string
			local out = {}
			at += 1
			while true do
				local from, to = string.find(s, '^[^"\\]+', at)
				if from then
					table.insert(out, string.sub(s, from, to))
					at = to :: number + 1
				end
				local c = string.sub(s, at, at)
				if c == '"' then
					at += 1
					return table.concat(out)
				elseif c ~= "\\" then
					bad()
				end
				local e = string.sub(s, at + 1, at + 1)
				at += 2
				if e == "u" then
					local code = tonumber(string.sub(s, at, at + 3), 16) or bad()
					at += 4
					if code >= 0xD800 and code < 0xDC00 then
						local low = tonumber(string.sub(s, at + 2, at + 5), 16) or bad()
						at += 6
						code = 0x10000 + (code - 0xD800) * 0x400 + (low - 0xDC00)
					end
					table.insert(out, utf8.char(code))
				else
					table.insert(out, IN[e] or e)
				end
			end
		end
		local function value(): any
			skip()
			local c = string.sub(s, at, at)
			if c == '"' then return text() end
			if c == "{" or c == "[" then
				local out: any, close = {}, if c == "{" then "}" else "]"
				local n = 0
				at += 1
				skip()
				if string.sub(s, at, at) == close then
					at += 1
					return out
				end
				while true do
					if c == "{" then
						skip()
						if string.sub(s, at, at) ~= '"' then bad() end
						local key = text()
						skip()
						if string.sub(s, at, at) ~= ":" then bad() end
						at += 1
						out[key] = value()
					else
						n += 1
						out[n] = value()
					end
					skip()
					local d = string.sub(s, at, at)
					at += 1
					if d == close then return out elseif d ~= "," then bad() end
				end
			end
			local from, to = string.find(s, "^[%w%.%+%-]+", at)
			if not from then bad() end
			local word = string.sub(s, from :: number, to :: number)
			at = to :: number + 1
			if word == "true" then return true elseif word == "false" then return false elseif word == "null" then return nil end
			return tonumber(word) or bad()
		end
		local out = value()
		skip()
		if at <= #s then bad() end
		return out
	end
	function methods.JSONEncode(_, v: any): string return encode(v) end
	function methods.JSONDecode(_, s: string): any return decode(s) end
end
function methods.GenerateGUID(_, braces: boolean?)
	guids += 1
	local hex = string.format("%032X", guids)
	local text = `{hex:sub(1, 8)}-{hex:sub(9, 12)}-4{hex:sub(14, 16)}-A{hex:sub(18, 20)}-{hex:sub(21, 32)}`
	return if braces == false then text else `\{{text}}`
end

-- DataStoreService: each data store in memory, copied in and out as Roblox
-- keeps them. Each call takes a frame, and there are as many as Roblox takes.
local stores = {}
S.limits = require("./limits")(S, methods, gap, function()
	return frame
end)
local function copy(v)
	if type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		out[copy(k)] = copy(x)
	end
	return out
end
local KI = typed("DataStoreKeyInfo")
KI.__index = function(_, k)
	if k == "GetMetadata" then
		return function(self)
			return copy(self.meta)
		end
	elseif k == "GetUserIds" then
		return function(self)
			return copy(self.users)
		end
	end
	gap(`has no \`DataStoreKeyInfo.{k}\``)
end
local function key_info(e)
	return setmetatable({
		CreatedTime = e.created, UpdatedTime = e.updated, Version = tostring(e.version),
		meta = e.meta, users = e.users,
	}, KI)
end
local DS = typed("DataStore")
local store_methods = {}
DS.__index = function(_, k)
	local m = store_methods[k]
	if m == nil then
		gap(`has no \`DataStore:{k}\``)
	end
	return m
end
local function now_ms()
	return epoch * 1000 + math.floor(frame * FRAME * 1000)
end
function store_methods.GetAsync(s, key: string)
	S.limits.take(s, "Read", key)
	task.wait()
	local e = s.keys[key]
	if e == nil then
		return nil, nil
	end
	return copy(e.value), key_info(e)
end
do
	local function put(s, key: string, value: any, users: any, meta: any)
		local t = now_ms()
		local e = s.keys[key] or { created = t, version = 0 }
		e.value, e.users, e.meta = copy(value), copy(users or {}), copy(meta or {})
		e.updated, e.version = t, e.version + 1
		s.keys[key] = e
		return e
	end
	function store_methods.UpdateAsync(s, key: string, f)
		while true do
			S.limits.take(s, "Read", key)
			task.wait()
			local e = s.keys[key]
			local before = if e then e.version else 0
			local value, users, meta
			if e then
				value, users, meta = f(copy(e.value), key_info(e))
			else
				value, users, meta = f(nil, nil)
			end
			if value == nil then
				return nil, nil
			end
			S.limits.take(s, "Write", key)
			-- Written by another while this one waited: it is asked again.
			e = s.keys[key]
			if before == (if e then e.version else 0) then
				e = put(s, key, value, users, meta)
				return copy(e.value), key_info(e)
			end
		end
	end
	function store_methods.SetAsync(s, key: string, value: any, users: { number }?, options: any?)
		if options ~= nil then
			gap("has no `DataStoreSetOptions`")
		end
		S.limits.take(s, "Write", key)
		task.wait()
		return tostring(put(s, key, value, users, nil).version)
	end
	function store_methods.RemoveAsync(s, key: string)
		S.limits.take(s, "Remove", key)
		task.wait()
		local e = s.keys[key]
		s.keys[key] = nil
		if e == nil then
			return nil, nil
		end
		return copy(e.value), key_info(e)
	end
	function store_methods.IncrementAsync(s, key: string, by: number?)
		S.limits.take(s, "Write", key)
		task.wait()
		local e = s.keys[key]
		return put(s, key, (if e then e.value else 0) + (by or 1), nil, nil).value
	end
end
function methods.GetDataStore(_, name: string, scope: string?)
	-- As Roblox does, 0.751.
	if name == "" then
		error("DataStore name can't be empty string", 2)
	elseif #name > 50 then
		error("DataStore name is too long", 2)
	end
	local full = `{scope or "global"}/{name}`
	stores[full] = stores[full] or setmetatable({ keys = {}, ordered = false }, DS)
	return stores[full]
end

-- MessagingService: this is the one server there is, which hears what it says
-- itself, a frame later.
local topics = {}
function methods.PublishAsync(_, topic: string, message: any)
	task.wait()
	if topics[topic] then
		topics[topic].fire({ Data = copy(message), Sent = now_ms() / 1000 })
	end
end
function methods.SubscribeAsync(_, topic: string, f)
	task.wait()
	topics[topic] = topics[topic] or signal(topic)
	return signal_meta.Connect(topics[topic], f)
end

---------------------------------------------------------------------------
-- The DataModel
---------------------------------------------------------------------------

-- A side's DataModel, with the services every one has.
local function new_game()
	local game = new_instance_service("DataModel")
	current.services.DataModel = nil
	current.game = game
	local r = rec[game]
	r.top = true
	r.props.Name = "Game"
	for _, name in {
		"Workspace", "Players", "Lighting", "ReplicatedFirst", "ReplicatedStorage", "ServerScriptService",
		"ServerStorage", "StarterGui", "StarterPack", "StarterPlayer", "Teams", "SoundService",
		"CollectionService", "RunService", "DataStoreService", "HttpService", "MessagingService", "ScriptContext",
	} do
		methods.GetService(game, name)
	end
	r.props.PlaceId = 1
	r.props.GameId = 1
	r.props.JobId = "rivet-stand-in"
	r.props.PlaceVersion = 1
	r.props.CreatorId = 0
	r.props.CreatorType = Enum.CreatorType.User
	return game
end
local game = new_game()
local services = server.services
-- StarterPlayer's two folders stay where they are, as on Roblox (asked of a
-- Luau execution task on 0.751, 2026-12-15).
for _, name in { "StarterPlayerScripts", "StarterCharacterScripts" } do
	rec[make(name, services.StarterPlayer, true)].fixed = true
end
errored = event(services.ScriptContext, "Error")

local workspace = services.Workspace

local Instance = {
	new = new_instance,
	fromExisting = function(i)
		return methods.Clone(i)
	end,
}

-- `typeof` as Roblox's: a vector is a Vector3, and each of these values says
-- its own type.
roblox_typeof = function(v: any): string
	local t = type(v)
	if t == "vector" then
		return "Vector3"
	elseif t == "userdata" and rec[v] ~= nil then
		return "Instance"
	elseif t == "table" then
		if rawget(v, "rivet_root") ~= nil then
			return "Instance" -- a test's player, a table only here
		end
		local m = getmetatable(v)
		if type(m) == "table" and type(rawget(m, "__type")) == "string" then
			return m.__type
		end
	end
	return t
end

-- `type` as Roblox's: what isn't Luau's own, a CFrame or a data store, is userdata there, and a table only here. A
-- `Result` that holds one is told from an `Err` by it.
local function roblox_type(v: any): string
	local t = type(v)
	if t == "table" then
		local m = getmetatable(v)
		if type(m) == "table" and rawget(m, "__type") ~= nil then
			return "userdata"
		end
	end
	return t
end

local function roblox_print(...)
	local parts = table.pack(...)
	for k = 1, parts.n do
		parts[k] = tostring(parts[k])
	end
	say(table.concat(parts, " ", 1, parts.n))
end
local function roblox_warn(...)
	local parts = table.pack(...)
	for k = 1, parts.n do
		parts[k] = tostring(parts[k])
	end
	say_warning(table.concat(parts, " ", 1, parts.n))
end

local roblox_debug = table.clone(debug)
roblox_debug.profilebegin = nothing
roblox_debug.profileend = nothing
roblox_debug.setmemorycategory = nothing
roblox_debug.resetmemorycategory = nothing

---------------------------------------------------------------------------
-- Running a task
---------------------------------------------------------------------------

local heartbeat = event(services.RunService, "Heartbeat")
local stepped = event(services.RunService, "Stepped")
local pre = event(services.RunService, "PreSimulation")
local post = event(services.RunService, "PostSimulation")

-- Resumes a side's threads due this frame, in the order they began to wait.
local function run_due(side)
	local waiting = side.waiting
	local due = {}
	for k = #waiting, 1, -1 do
		if waiting[k][1] <= frame then
			table.insert(due, table.remove(waiting, k))
		end
	end
	table.sort(due, function(a, b)
		return a[2] < b[2]
	end)
	for _, w in due do
		resume_on(side, w[3], table.unpack(w[4], 1, w[4].n))
		run_deferred()
	end
end

-- Where a test begins: with a luck of its own (`$RIVET_LUCK`), up to a second
-- into the game, since what a game does every so many frames falls elsewhere
-- in a test each time on Roblox.
function S.begin()
	for _ = 1, S.late or 0 do
		S.task.wait()
	end
end

-- Runs a task's body until it ends, frame by frame, then says whether it
-- reached a gap, after a line `--rivet-gap--`. The players' sides, when the
-- task has any, hear and run each frame after the server.
function S.run(main: () -> ())
	math.randomseed(S.luck or 1) -- random play's begin elsewhere in each play
	if S.device ~= nil then
		S.story_player()
	end
	local thread = coroutine.create(main)
	resume(thread)
	run_deferred()
	while coroutine.status(thread) ~= "dead" and server.gap == nil do
		frame += 1
		-- Tests start once the game's top lines have ended.
		if S.starting and frame * FRAME > 600 then
			local at, level = "", 0
			while at == "" and debug.info(thread, level, "s") ~= nil do
				local source, line = debug.info(thread, level, "sl")
				if source == "[C]" or own_sources[source] or line <= 0 then
					level += 1
				else
					at = `{string.gsub(source, "^@", "")}:{line}`
				end
			end
			print(`--rivet--\nerror\n{at}: the game's top lines still run after ten minutes here, so no test started. What waits for something goes in an \`on\` or a \`spawn\``)
			break
		end
		if S.on_frame ~= nil then
			S.on_frame()
		end
		if S.sides ~= nil then
			S.sides.arrive()
			run_deferred()
		end
		if #sounds.playing > 0 then
			sounds.on()
			run_deferred()
		end
		run_due(server)
		S.tween(server)
		stepped.now(frame * FRAME, FRAME)
		pre.now(FRAME)
		post.now(FRAME)
		run_deferred()
		heartbeat.now(FRAME)
		run_deferred()
		-- A story's screen is a player's, so its frames are drawn.
		if S.device ~= nil then
			local signals = rec[methods.GetService(game, "RunService")].signals
			for _, name in { "PreRender", "RenderStepped" } do
				if signals[name] ~= nil then
					signals[name].fire(FRAME)
				end
			end
			run_deferred()
			tell_moved(server)
			run_deferred()
		end
		if S.on_step ~= nil then
			S.on_step()
		end
		if S.sides ~= nil then
			S.sides.frame()
		end
	end
	if server.gap ~= nil then
		print(`--rivet-gap--\n{server.gap[1]}\n{server.gap[2]}`)
	end
	return nil
end

S.game = game
-- A test's data stores, as `runtime::OWN_STORES` is on Roblox.
S.stores = { service = methods.GetService(game, "DataStoreService"), empty = nothing, crowd = S.limits.crowd }
-- The player whose client a story shows (`rivet story`): Players.LocalPlayer,
-- named You, with a PlayerGui, at the device `S.device` names (`shown.luau`).
local shown = nil
S.story_player = function()
	shown = require("./shown")(S, function(i, name: string): boolean
		local s = rec[i].signals[name]
		return s ~= nil and #s.list > 0
	end)
	local device = shown.devices[S.device or "computer"]
	local size = Vector2.new(device.w, device.h)
	server.screen = { size = size, insets = device.insets, top = shown.top, buttons = shown.buttons }
	-- What a player does, or Roblox to their screen, never happens in a story: it is only heard.
	for _, name in {
		"MouseEnter", "MouseLeave", "MouseMoved", "MouseButton1Click", "MouseButton1Down", "MouseButton1Up", "MouseButton2Click",
		"InputBegan", "InputChanged", "InputEnded", "SelectionGained", "SelectionLost", "SelectionChanged", "Focused", "FocusLost", "DragStart",
		"DragContinue", "DragEnd", "TouchTap", "TouchSwipe", "TouchLongPress", "TouchPan", "MouseWheelForward", "MouseWheelBackward",
		"LastInputTypeChanged", "OnClientEvent", "PreRender", "RenderStepped", "ReturnPressedFromOnScreenKeyboard", "Pressed", "Released", "StateChanged",
	} do
		server.driven[name] = true
	end
	methods.FireServer = function() end
	local player = make("Player", nil, true)
	rec[player].props.Name = "You"
	rec[player].props.DisplayName = "You"
	rec[player].props.LocaleId = "en-us"
	rec[player].props.UserId = 1
	make("PlayerGui", player, true)
	set_parent(player, services.Players)
	rec[services.Players].props.LocalPlayer = player
	local camera = make("Camera", workspace, true)
	local seen = rec[camera].props
	seen.CFrame, seen.FieldOfView, seen.ViewportSize = CFrame.new(0, 20, 20), 70, size
	seen.CameraType = Enum.CameraType.Custom
	rec[workspace].props.CurrentCamera = camera
	local input = rec[methods.GetService(game, "UserInputService")].props
	input.PreferredInput = Enum.PreferredInput[device.input]
	input.MouseBehavior, input.MouseIconEnabled = Enum.MouseBehavior.Default, true
	input.KeyboardEnabled, input.MouseEnabled = device.input == "KeyboardAndMouse", device.input == "KeyboardAndMouse"
	input.TouchEnabled, input.GamepadEnabled, input.VREnabled = device.input == "Touch", device.input == "Gamepad", false
	local gui = rec[methods.GetService(game, "GuiService")].props
	gui.ViewportDisplaySize = Enum.DisplaySize[device.display]
	gui.PreferredTextSize = Enum.PreferredTextSize.Medium
	gui.ReducedMotionEnabled, gui.PreferredTransparency = false, 1
	gui.TopbarInset = Rect.new(device.insets[1] + shown.buttons, device.insets[2], device.w - device.insets[3], device.insets[2] + shown.top)
	return player
end
-- Presses every button of a story's screen as its device's player would: the mouse goes over it first, and a gamepad
-- picks it. What stops says which button did it.
S.story_pressed = function(root)
	local device = shown.devices[S.device or "computer"]
	local gui = methods.GetService(game, "GuiService")
	for _, x in methods.GetDescendants(root) do
		local r = rec[x]
		if is_a(r.class, "GuiButton") and x.Visible and x.Active and x.Interactable and methods.IsDescendantOf(x, root) then
			print(`--rivet-press--\n{if is_a(r.class, "TextButton") and x.Text ~= "" then x.Text else x.Name}`)
			local at = x.AbsolutePosition + x.AbsoluteSize / 2
			if device.input == "Gamepad" then
				set(gui, rec[gui], "SelectedObject", x)
				fire(x, "SelectionGained")
			elseif device.input == "KeyboardAndMouse" then
				fire(x, "MouseEnter", at.X, at.Y)
			end
			S.task.wait()
			fire(x, "Activated", nil, 1)
			S.task.wait()
			if device.input == "Gamepad" then
				fire(x, "SelectionLost")
			elseif device.input == "KeyboardAndMouse" then
				fire(x, "MouseLeave", at.X, at.Y)
			end
			S.task.wait()
			-- Roblox leaves a destroyed button picked and tells nobody (measured in Studio, 2026-12-24), so a gamepad is
			-- stuck there until the game picks another.
			if device.input == "Gamepad" and gui.SelectedObject == x and not methods.IsDescendantOf(x, game) then
				for _, k in methods.GetDescendants(root) do
					if is_a(rec[k].class, "GuiButton") and k.Visible and k.Selectable then
						error("the button is gone and a gamepad is still on it: pick another as `GuiService.SelectedObject`, or open the screen as a `window`, which does", 0)
					end
				end
			end
		end
	end
end
-- What a story's screen looks like on its device and what is wrong with it, twice: as it is, and with Roblox's largest
-- text and words 40% longer.
S.story_shown = function(root)
	local device = shown.devices[S.device or "computer"]
	-- What was wrong already isn't said again.
	local before = {}
	for _, hard in { false, true } do
		if hard then
			server.screen.larger, server.screen.longer = layout.larger.Largest, 0.4
			set(methods.GetService(game, "GuiService"), rec[methods.GetService(game, "GuiService")], "PreferredTextSize", Enum.PreferredTextSize.Largest)
			for _ = 1, 3 do
				S.task.wait()
			end
		end
		local at = laid_out(root, server)
		-- The touch buttons of the game's own `input struct`s lie over it, unless it is above them.
		local others = {}
		for _, gui in rec[rec[root].parent].kids do
			if gui ~= root and is_a(rec[gui].class, "ScreenGui") and gui.Enabled and gui.DisplayOrder >= root.DisplayOrder then
				table.insert(others, laid_out(gui, server))
			end
		end
		local found = {}
		for _, f in shown.faults(at, device, others) do
			local x = f.node.object
			before[x] = before[x] or {}
			if not before[x][f.kind] and not (hard and f.soft) then
				table.insert(found, f)
			end
			before[x][f.kind] = true
		end
		print(`--rivet-screen--\n{if hard then "hard" else "plain"}`)
		for _, what in at.unsure do
			print(`unsure\t{what}`)
		end
		for _, line in shown.said(found) do
			print(`{if line.kind == "covered" then "covered" elseif line.soft then "soft" else "fault"}\t{line.text}{if line.more > 0 then ` ({line.more} more like it)` else ""}`)
		end
		if S.pictures then
			print(`picture\t{shown.draw(at, device, found, others)}`)
		end
	end
	S.story_pressed(root)
end
S.Instance = Instance
S.workspace = workspace
S.task = task
S.os = os
S.typeof = roblox_typeof
S.type = roblox_type
S.print = roblox_print
S.warn = roblox_warn
S.debug = roblox_debug
S.tick = function()
	return epoch + frame * FRAME
end
S.time = function()
	return frame * FRAME
end
S.Vector3 = Vector3
S.vector_methods = vector_methods
-- `v:Min(w)` in a module, where `v` may be a vector.
S.rivet_method = function(v: any, name: string, ...): ...any
	if type(v) == "vector" then
		return vector_methods[name](v, ...)
	end
	return v[name](v, ...)
end
S.Vector2 = Vector2
S.CFrame = CFrame
S.Color3 = Color3
S.BrickColor = BrickColor
S.UDim = UDim
S.UDim2 = UDim2
S.Enum = Enum
S.NumberRange = NumberRange
S.NumberSequence = NumberSequence
S.NumberSequenceKeypoint = NumberSequenceKeypoint
S.ColorSequence = ColorSequence
S.ColorSequenceKeypoint = ColorSequenceKeypoint
S.TweenInfo = TweenInfo
S.PhysicalProperties = PhysicalProperties
S.Rect = Rect
S.User = User
S.DateTime = DateTime
S.InstanceHandle = {
	new = function(i)
		-- A test's player is a table with its Instance beside.
		local player = type(i) == "table" and rawget(i, "rivet_root") ~= nil
		if i ~= nil and not player and roblox_typeof(i) ~= "Instance" then
			fail(`invalid argument #1 to 'new' (Instance expected, got {roblox_typeof(i)})`)
		end
		return handle_of(i)
	end,
}
S.Random = Random
-- What a ray skips: none of it, unless a game says.
S.RaycastParams = record_type("RaycastParams", {}, function()
	return {
		FilterDescendantsInstances = {},
		FilterType = Enum.RaycastFilterType.Exclude,
		IgnoreWater = false,
		RespectCanCollide = false,
		CollisionGroup = "Default",
		Margin = 0,
		SizeGradient = 0,
	}
end)
S.require = function()
	gap("can't run a package's `require`")
end
for _, name in {
	"Ray", "Region3", "Region3int16", "Vector3int16", "Vector2int16",
	"Axes", "Faces", "Content", "SharedTable", "CatalogSearchParams", "Path2DControlPoint",
	"FloatCurveKey", "RotationCurveKey", "ValueCurveKey", "settings", "UserSettings", "stats", "wait",
	"delay", "spawn", "elapsedTime", "version", "plugin",
} do
	S[name] = gap_value(`\`{name}\``)
end
-- A font by its family. It keeps the `Enum.Font` nearest to it, since a screen is laid out by one.
local Font, FM = record_type("Font", { "Family", "Weight", "Style" })
do
	-- Each `Enum.Font` whose family isn't its own name, regular and upright (asked of Roblox 0.751, 2026-12-25).
	local FAMILIES = {
		Legacy = "LegacyArial", ArialBold = "Arial Bold", SourceSans = "SourceSansPro", SourceSansBold = "SourceSansPro Bold",
		SourceSansLight = "SourceSansPro Light", SourceSansItalic = "SourceSansPro Regular Italic", Bodoni = "AccanthisADFStd",
		Garamond = "Guru", Cartoon = "ComicNeueAngular", Code = "Inconsolata", Highway = "HighwayGothic", SciFi = "Zekton",
		Arcade = "PressStart2P", Fantasy = "Balthazar", Antique = "RomanAntique", SourceSansSemibold = "SourceSansPro SemiBold",
		Gotham = "GothamSSm", GothamMedium = "GothamSSm Medium", GothamBold = "GothamSSm Bold", GothamBlack = "GothamSSm Heavy",
		BuilderSansMedium = "BuilderSans Medium", BuilderSansBold = "BuilderSans Bold", BuilderSansExtraBold = "BuilderSans ExtraBold",
		ArimoBold = "Arimo Bold",
	}
	local new = Font.new
	local function of_enum(item): { any }
		local parts = string.split(FAMILIES[item.Name] or item.Name, " ")
		return { `rbxasset://fonts/families/{parts[1]}.json`, Enum.FontWeight[parts[2] or "Regular"], Enum.FontStyle[parts[3] or "Normal"] }
	end
	-- The `Enum.Font` it is, or `Unknown`, and the nearest of its family.
	local function which(family: string, weight, style)
		local near, far = nil, math.huge
		for _, item in Enum.Font:GetEnumItems() do
			if item.Name ~= "Unknown" then
				local of = of_enum(item)
				if of[1] == family then
					local off = math.abs(of[2].Value - weight.Value) + if of[3] == style then 0 else 50
					if off == 0 then
						return item, item
					elseif off < far then
						near, far = item, off
					end
				end
			end
		end
		return Enum.Font.Unknown, near or Enum.Font.Unknown
	end
	Font.new = function(family: string, weight, style)
		weight, style = weight or Enum.FontWeight.Regular, style or Enum.FontStyle.Normal
		local made = new(family, weight, style)
		local font, near = which(family, weight, style)
		rawset(made, "Bold", weight.Value >= Enum.FontWeight.SemiBold.Value)
		rawset(made, "font", font)
		rawset(made, "near", near)
		return made
	end
	Font.fromEnum = function(font)
		if font == Enum.Font.Unknown then
			error("Enum.Font.Unknown can't be passed to Font.fromEnum", 2)
		end
		local of = of_enum(font)
		return Font.new(of[1], of[2], of[3])
	end
	Font.fromName = function(name: string, weight, style)
		if string.find(name, "[^%w_-]") then
			error("Name passed to Font.fromName must only contain alphanumeric characters, underscores, and hyphens.", 2)
		end
		return Font.new(`rbxasset://fonts/families/{name}.json`, weight, style)
	end
	Font.fromId = function(id: number, weight, style)
		return Font.new(`rbxassetid://{id}`, weight, style)
	end
	FM.__tostring = function(f)
		return `Font \{ Family = {f.Family}, Weight = {f.Weight.Name}, Style = {f.Style.Name} }`
	end
end
S.Font = Font
-- What a game keeps of its place, from the bytes Rivet writes
-- (`standin::kept_luau`): a Folder holding, for each kept instance, a Folder
-- named by its path with the instance in it, made as the place file has it.
-- Nothing listens yet, so each is made and parented without its events.
S.kept = function(bytes: string)
	local unpack = string.unpack
	local at = 1
	local count
	count, at = unpack("<I4", bytes, at)
	local strings = table.create(count)
	for k = 1, count do
		strings[k], at = unpack("<s4", bytes, at)
	end
	local function made(class_name: string, parent)
		local i = make(class_name, nil, true)
		if parent ~= nil then
			local r = rec[i]
			r.parent = parent
			table.insert(rec[parent].kids, i)
		end
		return i
	end
	local function as_read(what: string)
		return setmetatable({ what = what }, KEPT_AS_READ)
	end
	-- One value of a kept property or attribute, after its kind's byte.
	local function value()
		local kind, n, a, b, c
		kind, at = unpack("B", bytes, at)
		if kind == 4 then
			n, at = unpack("<d", bytes, at)
			return n
		elseif kind == 1 then
			n, at = unpack("<I4", bytes, at)
			return strings[n]
		elseif kind == 2 then
			return true
		elseif kind == 3 then
			return false
		elseif kind == 10 then
			a, b, c, at = unpack("<fff", bytes, at)
			return vector.create(a, b, c)
		elseif kind == 11 then
			local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22
			x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22, at = unpack("<ffffffffffff", bytes, at)
			return CFrame.new(x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22)
		elseif kind == 18 then
			a, b, c, at = unpack("BBB", bytes, at)
			return Color3.fromRGB(a, b, c)
		elseif kind == 8 then
			a, b, c, at = unpack("<fff", bytes, at)
			return Color3.new(a, b, c)
		elseif kind == 13 then
			n, a, at = unpack("<I4I4", bytes, at)
			local items = data.enums[strings[n]]
			if items == nil then
				return as_read(`\`Enum.{strings[n]}\``)
			end
			local item = Enum[strings[n]]:FromValue(a)
			return item or as_read(`item {a} of \`Enum.{strings[n]}\``)
		elseif kind == 7 then
			n, at = unpack("<I4", bytes, at)
			return bricks[n] or as_read(`BrickColor \`{n}\``)
		elseif kind == 9 then
			a, b, at = unpack("<ff", bytes, at)
			return Vector2.new(a, b)
		elseif kind == 5 then
			a, b, at = unpack("<fd", bytes, at)
			return UDim.new(a, b)
		elseif kind == 6 then
			local xs, xo, ys, yo
			xs, xo, ys, yo, at = unpack("<fdfd", bytes, at)
			return UDim2.new(xs, xo, ys, yo)
		elseif kind == 12 then
			a, b, at = unpack("<ff", bytes, at)
			return NumberRange.new(a, b)
		elseif kind == 15 then
			local x0, y0, x1, y1
			x0, y0, x1, y1, at = unpack("<ffff", bytes, at)
			return Rect.new(x0, y0, x1, y1)
		elseif kind == 16 then
			n, at = unpack("<I4", bytes, at)
			local keys = table.create(n)
			for k = 1, n do
				a, b, c, at = unpack("<fff", bytes, at)
				keys[k] = NumberSequenceKeypoint.new(a, b, c)
			end
			return NumberSequence.new(keys)
		elseif kind == 17 then
			n, at = unpack("<I4", bytes, at)
			local keys = table.create(n)
			for k = 1, n do
				local t, r, g, bl
				t, r, g, bl, _, at = unpack("<fffff", bytes, at)
				keys[k] = ColorSequenceKeypoint.new(t, Color3.new(r, g, bl))
			end
			return ColorSequence.new(keys)
		end
		n, at = unpack("<I4", bytes, at)
		return as_read(strings[n])
	end
	-- Each property or attribute with its value, made once.
	local pairs_count
	pairs_count, at = unpack("<I4", bytes, at)
	local pair_names, pair_values = table.create(pairs_count), table.create(pairs_count)
	for k = 1, pairs_count do
		local p
		p, at = unpack("<I4", bytes, at)
		pair_names[k] = strings[p]
		pair_values[k] = value()
	end
	local kept = make("Folder", nil, true)
	rec[kept].props.Name = "Kept"
	local files
	files, at = unpack("<I4", bytes, at)
	for _ = 1, files do
		local key, total
		key, total, at = unpack("<I4I4", bytes, at)
		local holder = made("Folder", kept)
		rec[holder].props.Name = strings[key]
		local n = table.create(total)
		local refs = {}
		for k = 1, total do
			local class_name, parent, name, props
			class_name, parent, name, props, at = unpack("<I4I4I4I2", bytes, at)
			class_name = strings[class_name]
			local up = if parent == 0 then holder else n[parent]
			local c = class(class_name)
			local i
			if c ~= nil and up ~= nil then
				i = made(class_name, up)
				n[k] = i
			end
			local r = i and rec[i]
			if r then
				r.props.Name = strings[name]
			end
			for _ = 1, props do
				local p
				p, at = unpack("<I4", bytes, at)
				if r then
					local prop, v = pair_names[p], pair_values[p]
					if type(v) == "number" and c.ty[prop] == "n" and not doubles[class_name .. "." .. prop] then
						v = f32(v)
					elseif prop == "BrickColor" and is_a(c, "BasePart") then
						prop, v = "Color", if kept_as_read(v) then v else v.Color
					end
					r.props[prop] = v
				end
			end
			local ref_count
			ref_count, at = unpack("<I2", bytes, at)
			for _ = 1, ref_count do
				local p, to
				p, to, at = unpack("<I4I4", bytes, at)
				if r then
					table.insert(refs, { r, strings[p], to })
				end
			end
			local tag_count
			tag_count, at = unpack("<I2", bytes, at)
			for _ = 1, tag_count do
				local t
				t, at = unpack("<I4", bytes, at)
				if r then
					local tag = strings[t]
					r.tags[tag] = true
					server.tags[tag] = server.tags[tag] or setmetatable({}, { __mode = "k" })
					server.tags[tag][i] = true
				end
			end
			local attr_count
			attr_count, at = unpack("<I2", bytes, at)
			for _ = 1, attr_count do
				local a
				a, at = unpack("<I4", bytes, at)
				if r then
					r.attrs[pair_names[a]] = pair_values[a]
				end
			end
		end
		for _, ref in refs do
			ref[1].props[ref[2]] = n[ref[3]]
		end
		-- A service's own file: its settings are the service's now, and what
		-- it holds is left in a Folder, for `tests::PUT_KEPT` to put in it.
		if n[1] ~= nil and string.find(strings[key], "/", 1, true) == nil then
			local own, r = rec[S.game:GetService(strings[key])], rec[n[1]]
			for prop, v in r.props do
				if prop ~= "Name" then
					own.props[prop] = v
				end
			end
			for name, v in r.attrs do
				own.attrs[name] = v
			end
			r.class, r.props = class("Folder"), { Name = r.props.Name }
			r.attrs = {}
		end
	end
	return kept
end

-- What the players' sides are built on (`players.luau`).
S.inside = {
	FRAME = FRAME, NIL = NIL, server = server, rec = rec, own_sources = own_sources, methods = methods,
	class_methods = class_methods, store_methods = store_methods, doubles = doubles, typed = typed,
	where_part = where_part, driven = driven, physics_events = physics_events, sounds = sounds,
	class = class, is_a = is_a, make = make, get = get, set = set, set_parent = set_parent, changed = changed,
	event = event, fire = fire, signal = signal, in_game = in_game, new_game = new_game, gap = gap, fail = fail,
	handle_of = handle_of, handle_meta = handle_meta, add_tag = add_tag, remove_tag = remove_tag,
	run_due = run_due, run_deferred = run_deferred, resume_on = resume_on, record_type = record_type, Content = Content,
	print = roblox_print,
	frame = function()
		return frame
	end,
	where = where,
	running = function()
		return current
	end,
	-- A frame on, for the sides alone, once the test is over.
	next_frame = function()
		frame += 1
	end,
	on = function(side, f, ...)
		local was = current
		current = side
		f(...)
		current = was
	end,
	watch = function(f)
		touched = f
	end,
}

require("./calls")(S)

return S
