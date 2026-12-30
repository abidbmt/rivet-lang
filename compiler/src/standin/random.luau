--!optimize 2
--!nocheck
-- A game that plays itself, beside the stand-in server (`server.luau`): test
-- players who join, act and leave at random. `crate::random` writes the
-- actions, a `test` for each remote and key, and reads what this prints.
--
-- One number decides a whole play: who joins, what each does and when, how far
-- they are from the server. Its own random numbers never come from
-- `math.random`, so the game's are what they would be in a test. Each thing
-- done is an op, printed at the end; given a list of ops instead of a number,
-- it does those, which is how a fault is played again and cut down.
--
-- What an action's Rivet asks of `math.random` while its values are made is
-- answered here, and kept with the op: so a list of ops holds every value.

return function(S, args, load_script)
	local I = S.inside
	local FRAME, rec, methods = I.FRAME, I.rec, I.methods
	I.own_sources[debug.info(1, "s")] = true
	S.stands_still = true -- each player's machine, now and then: see players.luau
	local real_clock = os.clock

	-- `12`, or `12.340.57`: play 12 until 340 things were done, then 57's
	-- choices from there.
	local names = string.split(args[1] or "1", ".")
	local seconds = tonumber(args[2]) or 60
	local real_limit = tonumber(args[3]) or 10
	local script = if args[4] and args[4] ~= "" then load_script(args[4]) else nil
	local most_players = tonumber(args[5]) or 200
	local fixed_ping, fixed_loss = tonumber(args[6]), tonumber(args[7])
	-- `--hour`: one play that lasts `seconds`, with the first player here to
	-- its end, and what is held told every minute.
	local hour = args[8] == "hour"

	-----------------------------------------------------------------------
	-- Numbers
	-----------------------------------------------------------------------

	-- Two of Lehmer's generators, one over the other, so plays whose numbers
	-- are neighbours have nothing in common.
	local a, b = 1, 1
	local function unit(): number
		a = a * 40014 % 2147483563
		b = b * 40692 % 2147483399
		return ((a - b) % 2147483562) / 2147483562
	end
	local function choices_of(seed: number)
		a, b = seed % 2147483562 + 1, (seed * 40692 + 77) % 2147483398 + 1
		for _ = 1, 8 do
			unit()
		end
	end
	choices_of(tonumber(names[1]) or 1)
	S.salt = (tonumber(names[1]) or 1) % 1000000
	local function int(n: number): number
		return math.min(math.floor(unit() * n) + 1, n)
	end
	local function chance(p: number): boolean
		return unit() < p
	end
	local function pick(list)
		return list[int(#list)]
	end

	local out = {}
	-- How far this play's players are, and how many there are of them.
	out.ping, out.loss = 0, 0
	if chance(0.4) then
		out.ping, out.loss = pick({ 40, 80, 150, 300 }), pick({ 0, 0, 1, 3, 10 })
	end
	local crowd = pick({ 1, 2, 2, 3, 3, 4, 4, 6, 8, 8, 12, 30 })
	if chance(0.02) then
		crowd = 200
	end
	crowd = math.min(crowd, most_players)
	-- A player's side costs as much as the server does, so most plays have
	-- one or two; the others are here without theirs.
	out.sides = pick({ 1, 1, 2, 2, 4, 8 })
	if hour then
		crowd, out.sides = math.min(most_players, 8), 2
	end
	if script ~= nil then
		out.ping, out.loss, out.sides = script.ping or 0, script.loss or 0, script.sides or 8
	end
	-- The game's own dice begin elsewhere in each play.
	S.luck = if script then script.luck or 1 else (tonumber(names[1]) or 1) * 48271 % 2147483647
	if fixed_ping ~= nil then
		out.ping = fixed_ping
	end
	if fixed_loss ~= nil then
		out.loss = fixed_loss
	end

	-----------------------------------------------------------------------
	-- What it says, for `crate::random` to read
	-----------------------------------------------------------------------

	local lines = {}
	local function plain(v): string
		if type(v) == "number" then
			return if v == math.floor(v) and math.abs(v) < 1e15 then string.format("%d", v) else string.format("%.9g", v)
		end
		return (string.gsub(tostring(v), "[\\\n\t\r]", { ["\\"] = "\\\\", ["\n"] = "\\n", ["\t"] = "\\t", ["\r"] = "" }))
	end
	local function say(kind: string, ...)
		local parts = { `--rivet-random--{kind}` }
		for k = 1, select("#", ...) do
			parts[k + 1] = plain((select(k, ...)))
		end
		table.insert(lines, table.concat(parts, "\t"))
	end

	local began = false -- once the players come; the game's start is its own
	local ops = {} -- all that was done, in order
	local current_op = 0
	local faults = 0
	local seen = {} -- how often each fault was seen, by kind and message
	local over = false -- what comes after a loop cut off is no fault of its own
	local function fault(kind: string, message: string)
		if over then
			return
		end
		local key = kind .. "\0" .. message
		seen[key] = (seen[key] or 0) + 1
		if seen[key] > 1 or faults >= 40 then
			return
		end
		faults += 1
		say("fault", kind, current_op, I.frame(), message)
	end
	local gaps = {}
	local function gapped(what: string, at: string)
		local key = what .. "\t" .. at
		if gaps[key] == nil then
			gaps[key] = true
			say("gap", what, at)
		end
	end
	function S.on_gap(what: string, at: string)
		gapped(what, at)
	end
	-- Events of Roblox's physics that this fires itself, where a real server
	-- would: a body walks into a part, a Humanoid dies.
	S.random_fires = {
		Touched = true, TouchEnded = true, Died = true, StateChanged = true, Running = true, Jumping = true,
		FreeFalling = true, Climbing = true, GettingUp = true, FallingDown = true, Ragdoll = true,
		Seated = true, PlatformStanding = true, Swimming = true, Strafing = true, MoveToFinished = true,
		Hit = true, Ended = true, DidLoop = true, KeyframeReached = true, Stepped = true,
		PreSimulation = true, PostSimulation = true,
		OnServerEvent = true, OnClientEvent = true,
	}

	local cheated = {} -- who sent what no client would, by name
	local left_at = {} -- the frame each player last left, by name
	-- Each stop of the game's code, from ScriptContext.Error.
	function out.failed(message: string)
		message = tostring(message)
		if string.find(message, "the stand-in server ", 1, true) then
			local what = string.match(message, "the stand%-in server ([^\n]*)")
			gapped(what or message, "")
		elseif string.find(message, "attempt to index vector with '", 1, true) then
			gapped(`has no Vector3.{string.match(message, "attempt to index vector with '(%w+)'")}`, "")
		elseif string.find(message, "the server dropped this call to", 1, true) then
			return -- the answer a refused call gets, or one by a player who left since
		elseif left_at[string.match(message, "^(%w+).* did not %a+ in 60 s") or ""] ~= nil then
			return -- they left before they were in
		elseif cheated[string.match(message, "^on (%w+)'s side: ") or ""] then
			return -- a cheat harms their own side: the others and the server count
		else
			fault("stop", message)
		end
	end
	-- What Rivet itself warns of when a game's data goes wrong; a game's own
	-- warnings are its own.
	local WARNED = {
		"has not loaded", "did not load in", "holds what this game can't read", "was not saved",
		"a value was NaN, infinite or not UTF%-8", "was taken by another server",
		"was still open on another server",
	}
	local warned = {}
	function S.on_warning(text: string)
		for _, p in WARNED do
			if string.find(text, p) then
				fault("save", text)
				return
			end
		end
		-- Rivet says each call it refuses.
		if string.find(text, "^the server dropped ") then
			return
		end
		local kind = string.gsub(text, "%d+", "#")
		warned[kind] = (warned[kind] or 0) + 1
	end
	-- What a game prints says nothing here, and a night of it is long.
	local sizes = nil -- while the game's own lists are counted (`rivet:size`)
	function S.on_say(text: string)
		if string.sub(text, 1, 9) == "--rivet--" then
			print(text) -- the game stopped as it started
		end
		if sizes ~= nil then
			local n, name = string.match(text, "^rivet%-size (%d+) (.*)$")
			if n then
				sizes[name] = tonumber(n)
			end
		end
	end

	-----------------------------------------------------------------------
	-- Time: turns of loops, and what runs in one go
	-----------------------------------------------------------------------

	local depth, since = 0, 0
	local own = 0 -- what of this frame's time went to the stand-in and to this file
	local turns = 0
	local slow = nil -- where the code was when it had run for too long
	function S.on_resume()
		depth += 1
		if depth == 1 then
			since, turns, slow = real_clock(), 0, nil
		end
		return true
	end
	-- Seconds. A whole valley is made for more than two in one go on a busy machine, and is no endless loop.
	local LONG, NEVER = 0.25, 10
	-- While `rivet.loading` keeps the screen dark, a game builds what it shows, and nobody sees a frame that takes longer.
	local DARK = 1
	local function dark(side): boolean
		local gui = side.player and methods.FindFirstChild(side.player, "PlayerGui")
		return gui and methods.FindFirstChild(gui, "Loading") ~= nil
	end
	function S.on_resumed(_, side)
		depth -= 1
		if depth == 0 and S.inside.loading then
			S.inside.loading, slow = false, nil -- a side's first run, before anything is on its screen
		end
		if depth == 0 and slow ~= nil and not (real_clock() - since < DARK and dark(side)) then
			fault("long", `ran more than {LONG * 1000} ms in one go{slow}`)
		end
		if depth == 0 then
			slow = nil
		end
	end
	-- The lines of the game's Luau under way, the innermost first; `random.rs`
	-- keeps the first that is the game's own Rivet.
	local function lines_under_way(): string
		local at = {}
		for level = 2, 60 do
			local source, line = debug.info(level, "sl")
			if source == nil then
				break
			elseif line > 0 and (string.find(source, "task", 1, true) or string.find(source, "client", 1, true)) then
				table.insert(at, `\n  at {string.gsub(source, "^@", "")}:{line}`)
			end
		end
		return table.concat(at)
	end
	-- Each turn of each loop of the game's Luau comes here (`random.rs`
	-- writes the call in), so one that never waits is found where it turns.
	function out.tick()
		turns += 1
		if turns % 2048 ~= 0 then
			return
		end
		local took = real_clock() - since
		if took < LONG or depth == 0 then
			return
		end
		if began and slow == nil then
			slow = lines_under_way()
		end
		if took > (if began then NEVER else 60) then
			since, slow = real_clock(), nil
			fault("never", `a loop here never waits and never ends{lines_under_way()}`)
			over = true
			error("a loop that never waits and never ends", 2)
		end
	end

	-- Roblox's own window over the screen: nobody buys.
	local market = I.class_methods.MarketplaceService or {}
	I.class_methods.MarketplaceService = market
	for _, k in { "PromptProductPurchase", "PromptPurchase", "PromptGamePassPurchase", "PromptBulkPurchase", "PromptPremiumPurchase", "PromptSubscriptionPurchase" } do
		market[k] = market[k] or function() end
	end
	table.clear(S.found)

	-- What a game asks of Roblox as it starts, or before it goes on.
	local function add(service: string, name: string, f)
		local all = I.class_methods[service] or {}
		I.class_methods[service] = all
		all[name] = all[name] or f
		table.clear(S.found)
	end
	for _, k in { "RegisterCollisionGroup", "UnregisterCollisionGroup", "RenameCollisionGroup", "CollisionGroupSetCollidable" } do
		add("PhysicsService", k, function() end)
	end
	add("LocalizationService", "GetCountryRegionForPlayerAsync", function()
		S.task.wait(0.1)
		return "US"
	end)
	add("TextService", "FilterStringAsync", function(_, text: string)
		S.task.wait(0.1)
		local function same()
			return text
		end
		return { GetNonChatStringForBroadcastAsync = same, GetNonChatStringForUserAsync = same, GetChatForUserAsync = same }
	end)
	function S.rivet_angle(a, b, axis)
		return if type(a) == "vector" then vector.angle(a, b, axis) else a:Angle(b, axis)
	end
	-- Where a screen's things are, though not what a layout moves.
	local function box(i): (vector, vector)
		local r = rec[i]
		if r == nil or not I.is_a(r.class, "GuiObject") then
			return vector.zero, vector.create(1280, 720, 0)
		end
		local at, size = box(r.parent)
		local p, s, a = r.props.Position, r.props.Size, r.props.AnchorPoint
		local w = if s then size.x * s.X.Scale + s.X.Offset else 0
		local h = if s then size.y * s.Y.Scale + s.Y.Offset else 0
		local x = at.x + (if p then size.x * p.X.Scale + p.X.Offset else 0) - (if a then a.X * w else 0)
		local y = at.y + (if p then size.y * p.Y.Scale + p.Y.Offset else 0) - (if a then a.Y * h else 0)
		return vector.create(x, y, 0), vector.create(w, h, 0)
	end
	function S.on_read(i, key: string)
		if key == "MoveDirection" then
			return vector.zero
		elseif key == "AbsolutePosition" or key == "AbsoluteSize" then
			local at, size = box(i)
			local v = if key == "AbsoluteSize" then size else at
			return S.Vector2.new(v.x, v.y)
		end
		return nil
	end

	-- A ray looks at every part here, and at a few on Roblox: its time is not
	-- the game's.
	local world = I.class_methods.WorldRoot
	local cast = world.Raycast
	function world.Raycast(...)
		local from = real_clock()
		local met = cast(...)
		local took = real_clock() - from
		own += took
		since += took
		return met
	end
	table.clear(S.found)

	-----------------------------------------------------------------------
	-- What each side knows, beside what the server holds
	-----------------------------------------------------------------------

	-- Each struct a client reads as `.mine`, by its name; each `synced var`; and
	-- on a side, its own `.mine`s. `random.rs` writes the calls that fill them in.
	local CALM = 120 -- frames from one look to the next
	local mirrors, synced = {}, {}
	local mines = setmetatable({}, { __mode = "k" })
	local held = setmetatable({}, { __mode = "k" }) -- each save that a player here has had
	local traded = nil -- a save that a trade has just written, and says so
	function S.traded(record)
		traded = record
	end
	function S.mirrored(saved, record)
		mirrors[saved.remote.Name] = saved
		if record == nil or saved.sessions == nil then
			return
		elseif record == traded then
			traded = nil
			return
		end
		for _, theirs in saved.saves do
			if theirs == record then
				held[record] = true
				return
			end
		end
		if held[record] then
			fault("save", `{saved.remote.Name}: the game changed the save of a player who had left, after it was written for the last time, so this change is lost\n{debug.traceback()}`)
		end
	end
	function S.synced(s)
		table.insert(synced, s)
	end
	function S.mine(name: string, mine)
		local side = I.running()
		mines[side] = mines[side] or {}
		mines[side][name] = mine
	end
	local function copy(v)
		if type(v) ~= "table" or getmetatable(v) ~= nil then
			return v
		end
		local out = {}
		for k, x in v do
			out[k] = copy(x)
		end
		return out
	end
	-- The same, but for the last bits a number loses on its way.
	local function same(a, b): boolean
		if a == b or a ~= a and b ~= b then
			return true
		elseif type(a) == "number" and type(b) == "number" then
			return math.abs(a - b) <= 1e-5 * math.max(1, math.abs(a))
		elseif type(a) == "vector" and type(b) == "vector" then
			return vector.magnitude(a - b) <= 1e-5 * math.max(1, vector.magnitude(a))
		elseif type(a) ~= "table" or type(b) ~= "table" then
			return false
		elseif getmetatable(a) ~= nil or getmetatable(b) ~= nil then
			return tostring(a) == tostring(b)
		end
		for k, v in a do
			if not same(v, b[k]) then
				return false
			end
		end
		for k in b do
			if a[k] == nil then
				return false
			end
		end
		return true
	end
	local function short(v): string
		if type(v) ~= "table" or getmetatable(v) ~= nil then
			return tostring(v)
		end
		local n = 0
		for _ in v do
			n += 1
		end
		return `{n} thing{if n == 1 then "" else "s"}`
	end
	-- One player at a time, for three looks: a field that stayed as it was on
	-- the server from one look to the next, twice, and is something else on the
	-- player's side at both, never got there.
	local side, looks, seen, off = nil, 0, {}, {}
	-- What was behind at the last look, watched each frame until the next: what
	-- goes up and down on the server is as it was again now and then.
	local watched = {}
	local function watch()
		for k, w in watched do
			if not same(w.record[w.field], seen[k]) then
				off[k], watched[k] = nil, nil
			end
		end
	end
	local behind = {} -- how many looks in a row a `synced var` wasn't sent
	local function compare()
		for _, s in synced do
			local now = s.get()
			behind[s] = if same(now, s.sent) then nil else (behind[s] or 0) + 1
			if behind[s] == 2 then
				local source, line = debug.info(s.get, "sl")
				fault("differs", `{string.gsub(source, "^@", "")}:{line}: this \`synced var\` changed, and no player was sent it: here {short(now)}, there {short(s.sent)}`)
			end
		end
		if side == nil or looks == 3 or side.gone or side.gap ~= nil then
			local all = if S.sides then S.sides.sides else {}
			watched = {}
			side, looks, seen, off = if #all > 0 then all[int(#all)] else nil, 0, {}, {}
		end
		-- A machine that stands still hears nothing until it goes on.
		local still = side ~= nil and (side.still or 1) <= 0
		if side == nil or mines[side] == nil or side.gone or side.gap ~= nil or still or side.p.Parent == nil then
			side, watched = nil, {}
			return
		end
		looks += 1
		for name, mine in mines[side] do
			local saved = mirrors[name]
			local record = saved and saved.saves[side.p]
			if record ~= nil then
				for _, field in saved.fields do
					local k = `{name}.{field[1]}`
					local now, there = record[field[1]], mine.record[field[1]]
					local still = looks > 1 and same(now, seen[k]) and not same(now, there)
					off[k] = if still then (off[k] or 0) + 1 else nil
					if off[k] == 2 then
						fault("differs", `{k} is {short(there)} on {side.p.Name}'s side, and has been {short(now)} on the server for {CALM / 60 * 2} s`)
					end
					seen[k] = copy(now)
					watched[k] = if off[k] then { record = record, field = field[1] } else nil
				end
			end
		end
	end

	-- A step of the server: its last 60 frames, less what is done here.
	local step_began = 0
	local last, last_at = table.create(60, 0), 0
	local worst = 0
	local spent, steps = 0, 0 -- on the server's steps since the last minute of an hour
	function S.on_frame()
		step_began, own = real_clock(), 0
	end
	function S.on_step()
		last_at = last_at % 60 + 1
		last[last_at] = real_clock() - step_began - own
		spent, steps = spent + last[last_at], steps + 1
		if last_at == 60 and began then
			local sorted = table.clone(last)
			table.sort(sorted)
			worst = math.max(worst, sorted[30])
			-- Reading a property here takes several times what it takes on
			-- Roblox, so a frame's time here says little; three do.
			if sorted[30] > 3 / 60 then
				fault("step", "a step of the server takes longer than three frames, second after second")
			end
		end
		if next(watched) ~= nil then
			watch()
		end
		if began and I.frame() % CALM == 0 then
			compare()
		end
	end

	-----------------------------------------------------------------------
	-- The test's players
	-----------------------------------------------------------------------

	local NAMES = { "Ana", "Bo", "Cy", "Di", "Eli", "Fay", "Gus", "Hal" }
	local function name_of(n: number): string
		return NAMES[n] or `P{n}`
	end

	local play, tests, list, used, remotes, by_player -- the task's own (`runtime::PLAY`)
	local by_name = {} -- each action's test
	local making = nil -- the op whose values are being made
	local reading = 0
	local real_random = math.random
	out.math = table.clone(math)
	out.math.random = function(from: number?, to: number?)
		if making == nil or from == nil then
			if from == nil then
				return real_random()
			elseif to == nil then
				return real_random(from)
			end
			return real_random(from, to)
		end
		if to == nil then
			from, to = 1, from
		end
		if making.who ~= nil then
			local who = table.find(list, making.who) or 1
			making.who = nil
			return who
		end
		local draws = making.draws
		reading += 1
		local v = draws[reading]
		if v == nil then
			-- The first ones are the sensible ones, and of a distance, nothing.
			local plain, few = from, math.min(to - from + 1, 4)
			if from < 0 and to > 0 then
				plain, few = 0, math.min(to + 1, 3)
			end
			v = plain
			if making.new then
				-- Every other call is what a player's own client would send.
				if making.sane == nil then
					making.sane = chance(0.5)
				end
				if making.sane then
					v = if chance(0.6) then plain else plain + int(few) - 1
				elseif chance(0.7) then
					v = from + int(to - from + 1) - 1
				else
					v = plain + int(few) - 1
				end
			end
			draws[reading] = v
		end
		return math.clamp(v, from, to)
	end

	local function player(name: string)
		for _, p in list do
			if p.Name == name then
				return p
			end
		end
		return nil
	end
	local function root_of(p)
		local body = p.Character
		return body and body:FindFirstChild("HumanoidRootPart")
	end

	-- What was last sent to each remote, for one who sends it again changed.
	local heard = {} -- by remote: the values
	local function note(r, ...)
		making = nil
		heard[r] = table.pack(...)
	end

	-----------------------------------------------------------------------
	-- Ops
	-----------------------------------------------------------------------

	local reached = {}
	local run = {}

	function run.wait(_, frames: number)
		S.task.wait(frames / 60)
	end
	function run.join(_, name: string, x: number?, y: number?, z: number?, loading: number?)
		if player(name) == nil then
			play.join(name, if x then vector.create(x, y, z) else nil, if loading and loading > 0 then loading else nil)
		end
	end
	-- Who joins, or leaves, while the others go on.
	function run.joining(op, ...)
		S.task.spawn(run.join, op, ...)
	end
	function run.leave(_, name: string)
		local p = player(name)
		if p ~= nil then
			local loading = play.joined ~= nil and table.find(play.joined, p) == nil
			for _, kind in play.kinds do
				loading = loading or kind.sessions[p] == nil
			end
			if loading then
				-- Gone while they load: on Roblox a player who leaves is out
				-- of the game at once, and here `leave` waits for the load.
				S.task.spawn(play.leave, p)
				p.Parent = nil
			else
				play.leave(p)
			end
			left_at[name] = I.frame()
			local k = table.find(used, p)
			if k then
				table.remove(used, k)
			end
			for _, t in by_player do
				t[p] = nil
			end
		end
	end
	function run.leaving(op, ...)
		S.task.spawn(run.leave, op, ...)
	end
	-- What a body stands in, that hears a touch.
	local function touch(p, at: vector)
		local root = root_of(p)
		for _, i in methods.GetDescendants(S.workspace) do
			local s = rec[i].signals.Touched
			if s ~= nil and #s["\0list"] > 0 and I.is_a(rec[i].class, "BasePart") and not i:IsDescendantOf(p.Character) then
				local d, half = i.CFrame:PointToObjectSpace(at), i.Size / 2 + vector.create(1, 3, 1)
				if math.abs(d.x) <= half.x and math.abs(d.y) <= half.y and math.abs(d.z) <= half.z then
					s["\0fire"](root)
				end
			end
		end
	end
	-- What the parts of the map are, by their name and what holds them.
	local function kind_of(r): string
		return `{r.parent and rec[r.parent].props.Name or ""}/{r.props.Name}`
	end
	function run.go(_, name: string, x: number, y: number, z: number, kind: string?, up: number?)
		local p = player(name)
		-- Done again, what they walked to may be somewhere else.
		if kind ~= nil and script ~= nil and script.repeats ~= nil then
			for _, i in methods.GetDescendants(S.workspace) do
				if I.is_a(rec[i].class, "BasePart") and kind_of(rec[i]) == kind then
					local at = i.Position
					x, y, z = at.x, at.y + up, at.z
					break
				end
			end
		end
		if p ~= nil and p.Character ~= nil then
			local at = vector.create(x, y, z)
			p.Character:PivotTo(S.CFrame.new(at))
			touch(p, at)
		end
	end
	function run.die(_, name: string)
		local p = player(name)
		local human = p and p.Character and p.Character:FindFirstChild("Humanoid")
		if human ~= nil and human.Health > 0 then
			human.Health = 0
			I.fire(human, "Died")
		end
	end
	-- Off the edge of the world: Roblox destroys the parts, so the Humanoid
	-- dies, and the empty body stays until they respawn.
	function run.fall(_, name: string)
		local p = player(name)
		local body = p and p.Character
		if body ~= nil then
			run.die(nil, name)
			for _, i in table.clone(rec[body].kids) do
				if I.is_a(rec[i].class, "BasePart") then
					methods.Destroy(i)
				end
			end
		end
	end
	function run.respawn(_, name: string)
		local p = player(name)
		if p ~= nil then
			p.LoadCharacterAsync(p)
		end
	end
	function run.act(op, k, name: string, ...)
		local p = player(name)
		local f = by_name[k]
		if p == nil or f == nil then
			return
		end
		op.draws = op.draws or { ... }
		op.who, reading, making = p, 0, op
		S.task.spawn(f)
		making, op.who = nil, nil
	end

	-- A button on a player's screen: every one that shows and hears a press.
	local function buttons(p)
		local found = {}
		for _, side in S.sides.sides do
			if side.p == p and side.started then
				local function look(i, path: string)
					local r = rec[i]
					local props = r.props
					if props.Visible == false or props.Enabled == false then
						return
					end
					if I.is_a(r.class, "GuiButton") then
						for _, event in { "Activated", "MouseButton1Click", "MouseButton1Down" } do
							local s = r.signals[event]
							if s ~= nil and #s["\0list"] > 0 then
								table.insert(found, { side = side, signal = s, path = path, text = props.Text })
								break
							end
						end
					end
					for n, k in r.kids do
						look(k, `{path}/{rec[k].props.Name}`)
					end
				end
				local gui = methods.FindFirstChild(side.player, "PlayerGui")
				if gui ~= nil then
					look(gui, "")
				end
			end
		end
		local count = {}
		for _, b in found do
			count[b.path] = (count[b.path] or 0) + 1
			b.key = if count[b.path] > 1 then `{b.path}#{count[b.path]}` else b.path
		end
		return found
	end
	-- What Roblox gives a button's `Activated`: where the pointer was.
	local PRESS = setmetatable({
		Position = vector.create(640, 360, 0), Delta = vector.zero, KeyCode = nil,
	}, { __type = "InputObject", rivet_own = true, __index = function(_, k)
		if k == "UserInputType" then
			return S.Enum.UserInputType.MouseButton1
		elseif k == "UserInputState" then
			return S.Enum.UserInputState.End
		end
		return I.gap(`has no \`InputObject.{k}\``)
	end })
	function run.click(_, name: string, key: string)
		local p = player(name)
		if p == nil then
			return
		end
		for _, b in buttons(p) do
			if b.key == key then
				I.on(b.side, function()
					b.signal["\0now"](PRESS, 1)
					I.run_deferred()
				end)
				return
			end
		end
	end

	-- A player's mouse, where their screen hears it move.
	local function mouse_of(p)
		for _, side in S.sides.sides do
			if side.p == p and side.started then
				local input = rec[methods.GetService(side.game, "UserInputService")]
				local s = input.signals.InputChanged
				if s ~= nil and #s["\0list"] > 0 then
					return side, s
				end
			end
		end
		return nil
	end
	function run.look(_, name: string, x: number, y: number)
		local p = player(name)
		local side, s = nil, nil
		if p ~= nil then
			side, s = mouse_of(p)
		end
		if side == nil then
			return
		end
		local moved = setmetatable({
			Position = vector.create(640 + x, 360 + y, 0), Delta = vector.create(x, y, 0),
		}, { __type = "InputObject", rivet_own = true, __index = function(_, k)
			if k == "UserInputType" then
				return S.Enum.UserInputType.MouseMovement
			elseif k == "UserInputState" then
				return S.Enum.UserInputState.Change
			elseif k == "KeyCode" then
				local ok, none = pcall(function()
					return S.Enum.KeyCode.Unknown
				end)
				return if ok then none else nil
			end
			return I.gap(`has no \`InputObject.{k}\``)
		end })
		side.mouse_went = S.Vector2.new(x, y)
		I.on(side, function()
			s["\0now"](moved, false)
			I.run_deferred()
		end)
	end

	-- What a player at it uses: a ProximityPrompt, a ClickDetector.
	local function usable()
		local found = {}
		for _, i in methods.GetDescendants(S.workspace) do
			local r = rec[i]
			local s = if I.is_a(r.class, "ProximityPrompt")
				then r.signals.Triggered
				elseif I.is_a(r.class, "ClickDetector") then r.signals.MouseClick
				else nil
			if s ~= nil and #s["\0list"] > 0 and r.props.Enabled ~= false then
				local part = r.parent
				while part ~= nil and not I.is_a(rec[part].class, "BasePart") do
					part = rec[part].parent
				end
				table.insert(found, { signal = s, part = part, key = methods.GetFullName(i) })
			end
		end
		local count = {}
		for _, u in found do
			count[u.key] = (count[u.key] or 0) + 1
			u.key = if count[u.key] > 1 then `{u.key}#{count[u.key]}` else u.key
		end
		return found
	end
	function run.use(_, name: string, key: string)
		local p = player(name)
		if p == nil or p.Character == nil then
			return
		end
		for _, u in usable() do
			if u.key == key then
				if u.part ~= nil then
					p.Character:PivotTo(S.CFrame.new(u.part.Position + vector.create(0, 3, 3)))
				end
				u.signal["\0now"](p)
				return
			end
		end
	end

	-- The tools a player has: in hand, in their Backpack, and those Roblox
	-- gives each new character from the StarterPack.
	local function tools_of(p)
		local all, held = {}, nil
		if p.Character ~= nil then
			held = p.Character:FindFirstChildOfClass("Tool")
		end
		local pack = p:FindFirstChild("Backpack")
		for _, from in { pack or S.game:GetService("StarterPack"), S.game:GetService("StarterPack") } do
			for _, t in from:GetChildren() do
				if t:IsA("Tool") and not (held and held.Name == t.Name) then
					table.insert(all, t.Name)
				end
			end
		end
		return all, held
	end
	-- What Roblox fires for a tool, on the server and on its player's screen.
	local function tool_fires(p, held, what: string)
		I.fire(held, what)
		for _, side in S.sides.sides do
			local body = side.p == p and side.started and rec[side.player].props.Character
			local theirs = body and body ~= I.NIL and methods.FindFirstChildOfClass(body, "Tool")
			if theirs then
				I.on(side, function()
					I.fire(theirs, what)
					I.run_deferred()
				end)
			end
		end
	end
	function run.hold(_, name: string, tool: string)
		local p = player(name)
		if p == nil or p.Character == nil then
			return
		end
		local pack = p:FindFirstChild("Backpack")
		local _, held = tools_of(p)
		local new = pack and pack:FindFirstChild(tool)
		if new == nil then
			local one = S.game:GetService("StarterPack"):FindFirstChild(tool)
			new = one and one:Clone()
		end
		if new == nil then
			return
		end
		if held ~= nil then
			if pack ~= nil then
				held.Parent = pack
			else
				held:Destroy()
			end
			I.fire(held, "Unequipped")
		end
		new.Parent = p.Character
		tool_fires(p, new, "Equipped")
	end
	function run.swing(_, name: string)
		local p = player(name)
		if p == nil then
			return
		end
		local _, held = tools_of(p)
		if held ~= nil then
			tool_fires(p, held, "Activated")
		end
	end

	-- A cheat's call: what was last sent to a remote, with something wrong.
	local function spoilt(v, turn)
		local t = type(v)
		if t == "buffer" and turn(3) > 1 then
			local n = buffer.len(v)
			local how = turn(4)
			local new = buffer.create(if how == 1 then turn(n + 1) - 1 elseif how == 2 then n + turn(8) else n)
			buffer.copy(new, 0, v, 0, math.min(n, buffer.len(new)))
			if how > 2 and n > 0 then
				for _ = 1, turn(3) do
					buffer.writeu8(new, turn(n) - 1, turn(256) - 1)
				end
			end
			return new
		end
		local others = { false, "", 0, -1, 0 / 0, math.huge, 1e300, {}, { {} }, true, "\255", buffer.create(0), S.workspace }
		local k = turn(#others + 1)
		return if k > #others then nil else others[k]
	end
	function run.cheat(_, name: string, k: number, how: number)
		cheated[name] = true
		local p = player(name)
		local r = remotes[k]
		if p == nil or r == nil or #r.handlers == 0 then
			return
		end
		local state = how
		local function turn(n: number): number
			state = state * 16807 % 2147483647
			return state % n + 1
		end
		local values = heard[r] or table.pack(false)
		local sent = table.clone(values)
		if sent.n > 0 then
			local at = turn(sent.n)
			sent[at] = spoilt(sent[at], turn)
		end
		for _, f in r.handlers do
			S.task.spawn(f, p, table.unpack(sent, 1, sent.n))
		end
	end

	local keeping = not hour -- not while a visit is done again: it is printed once
	local stays = nil -- who is here for the whole hour
	local function perform(op)
		if op[2] == stays and (op[1] == "leave" or op[1] == "leaving") then
			return
		end
		if keeping then
			table.insert(ops, op)
			current_op = #ops
		end
		reached[op[1]] = (reached[op[1]] or 0) + 1
		run[op[1]](op, table.unpack(op, 2, op.n or #op))
	end

	-----------------------------------------------------------------------
	-- Choosing
	-----------------------------------------------------------------------

	local actions = {} -- { k, weight }
	local function weigh()
		-- Each play leaves some actions out and likes others, so that what
		-- some hide the rest can show.
		local total = 0
		for _, w in ipairs(actions) do
			w.weight = if #actions > 2 and chance(0.3) then 0 else 1 + unit() * unit() * 9
			total += w.weight
		end
		if total == 0 then
			for _, w in ipairs(actions) do
				w.weight = 1
				total += 1
			end
		end
		actions.total = total
	end
	local function an_action()
		local at = unit() * actions.total
		for _, w in ipairs(actions) do
			at -= w.weight
			if at <= 0 and w.weight > 0 then
				return w.k
			end
		end
		return actions[#actions].k
	end

	local function tenth(n: number): number
		return math.round(n * 10) / 10
	end
	-- Somewhere to walk: a part of the map, each kind as likely as another
	-- however many there are of it, or another player.
	local kinds, kinds_at = nil, -1000
	local function a_place(p): (vector, string?, number?)
		local others = #list
		if others > 1 and chance(0.2) then
			local other = pick(list)
			local root = other ~= p and root_of(other)
			if root then
				local at = root.Position
				return vector.create(tenth(at.x + 3), tenth(at.y), tenth(at.z))
			end
		end
		if kinds == nil or I.frame() - kinds_at > 120 then
			kinds, kinds_at = {}, I.frame()
			local by = {}
			local n = 0
			for _, i in methods.GetDescendants(S.workspace) do
				local r = rec[i]
				if I.is_a(r.class, "BasePart") and r.props.Name ~= "HumanoidRootPart" and r.props.Name ~= "Head" then
					local kind = kind_of(r)
					if by[kind] == nil then
						by[kind] = {}
						table.insert(kinds, by[kind])
					end
					table.insert(by[kind], i)
				end
				n += 1
				if n > 20000 then
					break
				end
			end
		end
		for _ = 1, 5 do
			if #kinds == 0 then
				break
			end
			local part = pick(pick(kinds))
			if not rec[part].locked and methods.IsDescendantOf(part, S.workspace) then
				local at = part.Position
				local up = if chance(0.5) then part.Size.y / 2 + 3 else 0
				return vector.create(tenth(at.x), tenth(at.y + up), tenth(at.z)), kind_of(rec[part]), tenth(up)
			end
		end
		return vector.create(int(100) - 50, 3, int(100) - 50)
	end

	local dead = {} -- who died, and when they come back
	local since_gone = {}
	local staying = {} -- who stays where they walked to, and until when
	local pace, roam, bold, screens
	local function a_wait(): number
		return if chance(pace) then pick({ 0, 0, 1, 2, 6 }) else pick({ 6, 12, 30, 30, 60, 60, 120, 200 })
	end
	local function an_op(target: number)
		for name, at in dead do
			if player(name) == nil then
				dead[name] = nil
			elseif I.frame() >= at then
				dead[name] = nil
				return { "respawn", name }
			end
		end
		local count = #list
		if count < target and (count == 0 or chance(if target > 12 then 0.6 else 0.25)) then
			-- Whoever was here before comes back as often as not.
			for _ = 1, 20 do
				local name = name_of(int(target + math.ceil(target / 2)))
				if player(name) == nil then
					local at = a_place(nil)
					return {
						if chance(0.15) then "joining" else "join", name, at.x, at.y, at.z,
						if chance(0.08) then int(12) else nil,
					}
				end
			end
		end
		if count == 0 then
			return { "wait", 30 }
		end
		local p = pick(list)
		local roll = unit()
		if roll < 0.02 or (count > target and roll < 0.2) then
			return { if chance(0.4) then "leaving" else "leave", p.Name }
		elseif roll < 0.03 and p.Character ~= nil then
			dead[p.Name] = I.frame() + 300
			return { if chance(0.3) then "fall" else "die", p.Name }
		elseif roll < 0.03 + bold and #remotes > 0 then
			return { "cheat", p.Name, int(#remotes), int(1000000) }
		elseif roll < 0.03 + bold + roam and p.Character ~= nil and dead[p.Name] == nil and I.frame() >= (staying[p.Name] or 0) then
			staying[p.Name] = if chance(0.4) then I.frame() + 60 + int(600) else nil
			if chance(0.3) then
				local found = usable()
				if #found > 0 then
					return { "use", p.Name, pick(found).key }
				end
			end
			local at, kind, up = a_place(p)
			return { "go", p.Name, at.x, at.y, at.z, kind, up }
		elseif chance(0.08) and mouse_of(p) ~= nil then
			return { "look", p.Name, int(1200) - 600, int(300) - 150 }
		elseif p.Character ~= nil and dead[p.Name] == nil and chance(0.1) then
			local all, held = tools_of(p)
			if #all > 0 and (held == nil or chance(0.3)) then
				return { "hold", p.Name, pick(all) }
			elseif held ~= nil then
				return { "swing", p.Name }
			end
		elseif chance(screens) then
			local found = buttons(p)
			if #found > 0 then
				return { "click", p.Name, pick(found).key }
			end
		end
		if #actions == 0 then
			return { "wait", 30 }
		end
		return { "act", an_action(), p.Name, new = true }
	end

	-----------------------------------------------------------------------
	-- A play
	-----------------------------------------------------------------------

	local function settle()
		-- What the test's stand-ins keep of every call, for `.last`.
		for _, r in remotes do
			if #r.sent > 64 and not r.answers then
				table.clear(r.sent)
			end
		end
	end

	local a_minute -- told below, with what is held

	-- How each player is this time: quick or slow, roaming, a cheat.
	local function manners(): number
		pace, roam, bold, screens = unit(), 0.05 + unit() * 0.5, if chance(0.3) then 0.15 else 0, unit() * 0.6
		weigh()
		return math.floor(seconds * pick({ 0.15, 0.3, 0.6, 1 }) / FRAME)
	end
	local function visit(target: number, started: number)
		local next_name = 2
		local until_frame = I.frame() + manners()
		local first, minute = I.frame(), 0
		while real_clock() - started < real_limit and faults < 40 and not over do
			if hour then
				-- They change every four minutes, and nobody ends it.
				if I.frame() - first >= seconds * 60 then
					break
				elseif I.frame() >= until_frame then
					manners()
					until_frame = I.frame() + 4 * 3600
				end
				if I.frame() - first >= (minute + 1) * 3600 then
					minute += 1
					a_minute(minute)
				end
			end
			local on = tonumber(names[next_name])
			if on ~= nil and #ops >= on then
				choices_of(tonumber(names[next_name + 1]) or 1)
				next_name += 2
				until_frame = I.frame() + manners()
			elseif I.frame() >= until_frame then
				break
			end
			local t = real_clock()
			local op = an_op(target)
			own += real_clock() - t
			perform(op)
			settle()
			if op[1] == "act" and chance(0.12) then
				-- The same again at once, by them or by somebody else.
				local again = { "act", op[2], if chance(0.5) then op[3] else pick(list).Name, draws = table.clone(op.draws or {}) }
				perform(again)
			end
			-- Whoever did it leaves while it goes on, or somebody else does.
			if op[1] == "act" and chance(0.03) then
				perform({ "leaving", op[3] })
			elseif op[1] == "act" and chance(0.03) and #list > 0 then
				perform({ "leaving", pick(list).Name })
			end
			-- Everybody does something: more of them, less time between.
			local frames = math.floor(a_wait() * 3 / math.max(3, #list) + unit())
			if frames > 0 then
				perform({ "wait", frames })
			end
		end
	end

	-- The stand-in's records name one another, so Luau can't let go of a
	-- player's whole world once they left, nor of what was destroyed while
	-- handlers of its own name it: Roblox lets go of both.
	local function let_go()
		for _, r in remotes do
			table.clear(r.sent)
		end
		for side in mines do
			if side.gone then
				mines[side] = nil
			end
		end
		for i, r in rec do
			if r.side.gone then
				rec[i] = nil
			elseif r.locked and r.parent == nil then
				r.signals, r.prop_signals, r.attr_signals = {}, {}, {}
			end
		end
	end

	-- What is held once nobody is here, to see what grew.
	local function held(names: boolean)
		let_go()
		collectgarbage("collect")
		collectgarbage("collect")
		local memory = collectgarbage("count")
		sizes = {}
		for _, t in tests do
			if string.sub(t[1], 1, 11) == "rivet:size " then
				S.task.spawn(t[2])
			end
		end
		local counted = sizes
		sizes = nil
		local instances, listening = 0, 0
		local kinds = {}
		local function count(i)
			local r = rec[i]
			instances += 1
			local kind = `{r.class.name} "{r.props.Name}"`
			kinds[kind] = (kinds[kind] or 0) + 1
			for _, s in r.signals do
				for _, c in s["\0list"] do
					if c.Connected then
						listening += 1
					end
				end
			end
			for _, k in r.kids do
				count(k)
			end
		end
		count(S.game)
		-- An Instance taken out of the game but never destroyed is kept by its
		-- own `on` blocks.
		for i, r in rec do
			if r.parent == nil and not r.locked and r.side == I.server and i ~= S.game then
				local before, kind = listening, `{r.class.name} "{r.props.Name}"`
				local was, all = kinds[kind], instances
				count(i)
				if listening > before then
					local out = `{kind} taken out of the game but not destroyed`
					kinds[out] = (kinds[out] or 0) + 1
				else
					instances = all
				end
				kinds[kind] = was
			end
		end
		-- Where each waiting thread waits, by the line of the game's code.
		local waits = {}
		for _, w in I.server.waiting do
			local place = "nowhere"
			for level = 0, 12 do
				local source, line = nil, nil
				if type(w[3]) == "thread" then
					source, line = debug.info(w[3], level, "sl")
				elseif level == 0 then
					source, line = debug.info(w[3], "sl")
				end
				if source == nil then
					if level > 1 then
						break
					end
				elseif string.find(source, "task", 1, true) then
					place = `./task.luau:{line}`
					break
				end
			end
			waits[place] = (waits[place] or 0) + 1
		end
		-- The names are kept of two of them only, or they would be what grows.
		return {
			instances = instances, waiting = #I.server.waiting, listening = listening, memory = memory,
			waits = if names then waits else nil,
			kinds = if names then kinds else nil, sizes = counted,
		}
	end

	-- An hour: each minute what is held while they play, by the server and by
	-- the first of them, whose side is there from the start to the end.
	local minutes = {}
	local heard_before = 0
	local function side_of_first()
		for _, side in S.sides.sides do
			if side.started and side.p.Name == stays then
				return side
			end
		end
		return nil
	end
	local function hers(side, kinds): number
		local n = 0
		local function count(i)
			local r = rec[i]
			n += 1
			local kind = `{r.class.name} "{r.props.Name}"`
			kinds[kind] = (kinds[kind] or 0) + 1
			for _, k in r.kids do
				count(k)
			end
		end
		count(side.game)
		return n
	end
	function a_minute(n: number)
		local t = real_clock()
		local h = held(true)
		-- Only the Luau that `tools/heap.py` builds can write down all it holds.
		if _G.heapdump ~= nil then
			_G.heapdump(n)
		end
		local side, kinds = side_of_first(), {}
		local got = {
			step = spent / math.max(steps, 1) * 1000, memory = h.memory / 1024, instances = h.instances,
			waiting = h.waiting, listening = h.listening, sizes = h.sizes, waits = h.waits, kinds = h.kinds,
			hers = if side then hers(side, kinds) else 0, her_waiting = if side then #side.waiting else 0,
			heard = if side then side.heard - heard_before else 0, her_kinds = kinds,
		}
		heard_before = if side then side.heard else 0
		spent, steps = 0, 0
		-- The names are kept of two minutes only, or they would be what grows.
		if minutes[n - 1] ~= nil and n - 1 ~= 15 then
			minutes[n - 1].kinds, minutes[n - 1].her_kinds, minutes[n - 1].waits = nil, nil, nil
		end
		minutes[n] = got
		-- At once, and not with all the rest at the end: a pipe gives on what is
		-- printed 4,096 bytes at a time.
		say("minute", n, #list, got.step, got.memory, got.instances, got.waiting, got.listening, got.hers, got.her_waiting, got.heard)
		print(table.remove(lines))
		print(string.rep(" ", 4096))
		own += real_clock() - t
	end
	-- What still rises after the first quarter of an hour: the middle of each
	-- ten minutes lies over the ten before, and the last over the first by more
	-- than a tenth.
	local function judge_hour()
		local n = #minutes
		if n < 45 then
			return
		end
		local function middle(from: number, of: (any) -> number): number
			local all = {}
			for k = from, from + 9 do
				table.insert(all, of(minutes[k]))
			end
			table.sort(all)
			return (all[5] + all[6]) / 2
		end
		local function rises(of: (any) -> number, least: number): string?
			local was, first, last = -math.huge, nil, 0
			for from = 16, n - 9, 10 do
				local now = middle(from, of)
				if now <= was then
					return nil
				end
				was, first, last = now, first or now, from
			end
			if was - first < math.max(first * 0.1, least) then
				return nil
			end
			return `{math.round(first * 10) / 10} in minutes 16 to 25, {math.round(was * 10) / 10} in minutes {last} to {last + 9}`
		end
		local function most(kinds, from): string
			local kind, by = "nothing by name", 0
			for name, k in kinds do
				local d = k - ((from or {})[name] or 0)
				if d > by then
					kind, by = name, d
				end
			end
			return `{by} more of {kind}`
		end
		local at_first, at_last = minutes[15], minutes[n]
		for _, one in {
			{ "Instances on the server", "instances", 20, at_first.kinds, at_last.kinds },
			{ "Instances on a player's side", "hers", 20, at_first.her_kinds, at_last.her_kinds },
			{ "threads that wait on the server", "waiting", 10, at_first.waits, at_last.waits },
			{ "threads that wait on a player's side", "her_waiting", 10 },
			{ "`on` blocks on the server", "listening", 10 },
			{ "memory, in MB", "memory", 5 },
			{ "a step of the server, in ms", "step", 0.2 },
		} do
			local rose = rises(function(m)
				return m[one[2]]
			end, one[3])
			if rose then
				local what = if one[5] then `, {most(one[5], one[4])}` else ""
				fault("grows", `{one[1]}: {rose}{what}`)
			end
		end
		for name in at_last.sizes do
			local rose = rises(function(m)
				return m.sizes[name] or 0
			end, 10)
			if rose then
				fault("grows", `{name}: {rose}`)
			end
		end
	end

	-- How long a server stays empty before what is left counts, in frames:
	-- Rivet's own save loop lets go of a player within a minute.
	local EMPTY = 3700

	-- What each of the last visits left more of than the one before.
	local function judge_growth(left)
		local n = #left
		if n < 5 then
			return
		end
		-- What seems to grow, and how much of it there is in what was `held`.
		local found = {}
		local function suspect(message: string, amount: (any) -> number)
			table.insert(found, { message = message, amount = amount })
		end
		-- Each of the last visits left more behind than the one before.
		local first = math.max(3, n - 3)
		local function grew(what: string, least: number): number?
			for k = first, n do
				if left[k][what] - left[k - 1][what] < least then
					return nil
				end
			end
			return (left[n][what] - left[first - 1][what]) / (n - first + 1)
		end
		local more = grew("instances", 1)
		if more then
			local kind, by = "", 0
			for name, k in left[n].kinds do
				local d = k - (left[first - 1].kinds[name] or 0)
				if d > by then
					kind, by = name, d
				end
			end
			suspect(`Instances nobody takes away: each visit leaves more behind, most of all {kind}`, function(h)
				return h.instances
			end)
		end
		for place, count in left[n].waits do
			if count - (left[first - 1].waits[place] or 0) > n - first then
				suspect(`threads that wait at {place}: each visit leaves more behind`, function(h)
					return h.waits[place] or 0
				end)
			end
		end
		if grew("listening", 1) and not more then
			suspect("`on` blocks that never end: each visit leaves more behind", function(h)
				return h.listening
			end)
		end
		local named = false
		for name in left[n].sizes do
			local by = math.huge
			for k = first, n do
				by = math.min(by, left[k].sizes[name] - left[k - 1].sizes[name])
			end
			if by >= 1 then
				named = true
				suspect(`{name}: each visit leaves {by} more in it, though nobody is here`, function(h)
					return h.sizes[name] or 0
				end)
			end
		end
		-- Tables that fill up grow in jumps, so only 128 bytes for each thing
		-- done count.
		local memory = n >= 12 and grew("memory", math.max(24, #script / 8))
		if memory and not more and not named then
			suspect("memory: each visit leaves more behind, though nobody is here", function(h)
				return h.memory
			end)
		end
		-- A timer of minutes is still to come after many visits, and then what
		-- it holds goes: what grows without end is there once the last one ran.
		if #found > 0 then
			local last_at = 0
			for _, w in I.server.waiting do
				last_at = math.max(last_at, w[1])
			end
			local from, frames = real_clock(), math.min(last_at - I.frame() + 60, 60 * 3600)
			while frames > 0 and real_clock() - from < 10 do
				S.task.wait(1)
				frames -= 60
			end
			local later = held(true)
			for _, f in found do
				local at_first, at_last = f.amount(left[first - 1]), f.amount(left[n])
				if frames > 0 or f.amount(later) - at_first > (at_last - at_first) / 2 then
					fault("grows", f.message)
				end
			end
		end
		for k, l in left do
			say("growth", k, l.instances, l.waiting, l.listening, math.floor(l.memory * 10) / 10)
		end
	end

	-- What a play left behind that wasn't there before it: no fault yet, but
	-- worth doing the same play over and over to see whether it grows.
	local function left_behind(before)
		local after = held(true)
		for kind, n in after.kinds do
			if n > (before.kinds[kind] or 0) then
				say("left", kind)
			end
		end
		for name, n in after.sizes do
			if n > (before.sizes[name] or 0) then
				say("left", name)
			end
		end
		if after.waiting > before.waiting then
			for place, n in after.waits do
				if n > (before.waits[place] or 0) then
					say("left", `waiting at {place}`)
				end
			end
		end
		if after.listening > before.listening then
			say("left", "listening")
		end
		-- A play's own list of things done weighs something too: as much as a
		-- copy of it does.
		local copy = {}
		for k, op in ops do
			copy[k] = table.clone(op)
			copy[k].draws = op.draws and table.clone(op.draws)
		end
		collectgarbage("collect")
		local more = after.memory - before.memory - (collectgarbage("count") - after.memory)
		say("growth", more, #copy)
		if more > 100 then
			say("left", "memory", math.floor(more), #ops)
		end
	end

	function out.play(context)
		play, tests, list, used, remotes = context.play, context.tests, context.list, context.used, context.remotes
		by_player = context.by_player
		for _, t in tests do
			local k = string.match(t[1], "^rivet:(%d+)$")
			if k then
				by_name[tonumber(k)] = t[2]
				table.insert(actions, { k = tonumber(k), weight = 1 })
			end
		end
		local from, ask = play.from, play.ask
		play.from = function(p, r, on)
			local to = from(p, r, on)
			local fire = to.FireServer
			to.FireServer = function(self, ...)
				note(r, ...)
				return fire(self, ...)
			end
			return to
		end
		play.ask = function(p, r, reply, ...)
			making = nil
			reply.answers = true
			local got = table.pack(pcall(ask, p, r, reply, ...))
			if got[1] then
				return table.unpack(got, 2, got.n)
			elseif table.find(list, p) == nil then
				error("the server dropped this call to one who left", 0)
			end
			error(got[2], 0)
		end
		local input = play.input
		play.input = function(...)
			making = nil
			return input(...)
		end
		local function whole()
			-- The server's first moments, with nobody in it yet, are its start.
			S.task.wait(1)
			began = true
			local started = real_clock()
			local before = held(true)
			if script ~= nil then
				if script.repeats == nil then
					for _, op in ipairs(script) do
						perform(table.clone(op))
						settle()
					end
				else
					local one = script
					local left = {}
					for round = 1, script.repeats do
						if real_clock() - started > real_limit then
							break
						end
						keeping = round == 1
						for _, op in ipairs(one) do
							perform(table.clone(op))
						end
						for _, p in table.clone(list) do
							perform({ "leave", p.Name })
						end
						perform({ "wait", EMPTY })
						settle()
						table.insert(left, held(round == math.max(3, script.repeats - 3) - 1 or round == script.repeats))
					end
					judge_growth(left)
				end
			else
				if hour then
					perform({ "join", name_of(1) })
					stays = name_of(1)
				end
				visit(crowd, started)
				if hour then
					judge_hour()
				end
			end
			-- A second of calm, so what was under way ends.
			S.task.wait(1.5)
			for _, p in table.clone(list) do
				S.task.spawn(run.leave, nil, p.Name)
			end
			-- In a game with a costly step, what is held is not counted after
			-- a long play: the wait for it would take longer than the play.
			local empty, waited = real_clock(), 0
			while waited < (if script == nil then EMPTY else 480) and real_clock() - empty < math.max(3, real_limit / 3) do
				S.task.wait(1)
				waited += 60
			end
			if script == nil and not over and waited >= EMPTY then
				left_behind(before)
			end
			began = false
			out.done()
		end
		return function()
			-- A mistake of this file's own, or one of the stand-in's under it.
			local ok, why = xpcall(whole, function(message)
				return `{message}\n{debug.traceback()}`
			end)
			if not ok then
				say("broke", why)
				out.done()
			end
		end
	end

	-- What was done and seen, printed once at the end.
	function out.done()
		for k, op in ops do
			if op[1] == "act" and op.draws then
				say("op", "act", op[2], op[3], table.unpack(op.draws))
			else
				say("op", table.unpack(op, 1, op.n or #op))
			end
		end
		for key, n in seen do
			local kind, message = string.match(key, "^([^%z]*)%z(.*)$")
			say("seen", n, kind, message)
		end
		for text, n in warned do
			say("warned", n, text)
		end
		say("end", I.frame(), math.floor(worst * 1e6), out.ping, out.loss, crowd, #ops, out.sides, S.luck)
		print(table.concat(lines, "\n"))
	end

	return out
end
