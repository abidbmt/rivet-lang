--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from poses.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 619 21 620 22 622 24 623 25 626 28 627 29 630 0", {"poses.rivet", 0}, debug.info(1, "l") - 8
	local source = debug.info(1, "s")
	local starts, lines

	-- The Rivet place, as `file:line`, of one of this module's Luau lines.
	local function place(luau: number): string?
		if starts == nil then
			starts, lines = {}, {}

			for at, line in string.gmatch(map, "(%d+) (%d+)") do
				table.insert(starts, tonumber(at))
				table.insert(lines, tonumber(line))
			end
		end

		local low, high, found = 1, #starts, 0

		while low <= high do
			local mid = (low + high) // 2

			if starts[mid] <= luau - shift then
				found, low = mid, mid + 1
			else
				high = mid - 1
			end
		end

		local line = lines[found]

		if line == nil or line == 0 then
			return nil
		end

		for i = #files - 1, 1, -2 do
			if files[i + 1] < line then
				return `{files[i]}:{line - files[i + 1]}`
			end
		end

		return nil
	end

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		table.insert(out, 1, text)
		return table.concat(out, "\n")
	end

	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
	rivet_said, rivet_stamp = {}, os.clock() * 1000 // 1 * 4096

	do
		local first = table.create(3, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(3, false)
			row = row[1]
		end

		row[1] = first
		rivet_ring = first
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		rivet_stamp = os.clock() * 1000 // 1 * 4096
	end)

	local function said(v: any, how: any): string
		if v == nil then
			return "nil"
		elseif type(how) == "table" then
			return `.{how[v + 1]}`
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "s" then
			return string.format("%q", v)
		elseif how == "a" and type(v) == "table" then
			return `at: {said(v.at)}, part: {said(v.part, "i")}`
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		elseif typeof(v) == "Vector2" then
			return `Vector2({v.X}, {v.Y})`
		end

		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end

	-- A call of remote `n` as a stop writes it, from what came with it: the
	-- player, the call's number when `numbered`, then the values.
	local function call_text(n: number, numbered: boolean, player: Player, ...: any): string
		local remote = rivet_said[n]
		local values = if numbered then table.pack(select(2, ...)) else table.pack(...)
		local first = 1

		if remote[2] then
			local read = table.pack(pcall(remote[2], table.unpack(values, 1, values.n)))

			if read[1] and read[2] then
				values, first = read, 3
			end
		end

		local out = {}

		for k = 3, #remote do
			out[k - 2] = said(values[first + k - 3], remote[k])
		end

		return `{player.Name} ({player.UserId}): {remote[1]}({table.concat(out, ", ")})`
	end

	-- On Roblox, a stop's first line (its Rivet place and message) is the
	-- error, which the Error Report counts by its text; the rest goes just
	-- before it as a structured warning, which the Report counts by its
	-- template. Off Roblox there is no LogService:Warn, and a stop is whole.
	local logs = nil

	pcall(function()
		local service = game:GetService("LogService")

		if service.Warn ~= nil then
			logs = service
		end
	end)

	local slow, begin, finish = {}, debug.profilebegin, debug.profileend

	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory

	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?,
		heard: number?
	): (...any) -> ()
		return function(...)
			local t = 0

			if timed then
				if begin then
					begin(started)
				end

				t = os.clock()
			end

			if setcategory then
				setcategory(started)
			end

			local ok, message = xpcall(f, trace, ...)

			if setcategory then
				resetcategory()
			end

			if timed then
				local took = os.clock() - t

				if finish then
					finish()
				end

				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					local ms = string.format("%.1f", took * 1000)

					if logs == nil or not pcall(logs.Warn, logs, "slow: the " .. started .. " ran {ms} ms in one go (a frame has 16.7 ms)", { ms = ms }) then
						warn(`slow: the {started} ran {ms} ms in one go (a frame has 16.7 ms)`)
					end
				end
			end

			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end

				local text = `{message}\n  in the {started}`

				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end

				local rows, row, now = {}, rivet_ring, os.clock()

				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 3))
						local ago = now - row[3] // 4096 / 1000
						table.insert(rows, `\n    {call}, {string.format("%.1f", math.max(ago, 0))} s before`)
					end

					row = row[1]
				end

				if #rows > 0 then
					text ..= "\n  the last calls the server heard, oldest first:" .. table.concat(rows)
				end

				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_input_Body_grab = Instance.new("RemoteEvent")
remote_input_Body_grab.Name = "input Body.grab"
remote_input_Body_grab.Parent = rivet_remotes
local remote_input_Body_reload = Instance.new("RemoteEvent")
remote_input_Body_reload.Name = "input Body.reload"
remote_input_Body_reload.Parent = rivet_remotes
local remote_input_Body_poses = Instance.new("RemoteEvent")
remote_input_Body_poses.Name = "input Body poses"
remote_input_Body_poses.Parent = rivet_remotes
local remote_input_Body_poses_stream = Instance.new("UnreliableRemoteEvent")
remote_input_Body_poses_stream.Name = "input Body poses~"
remote_input_Body_poses_stream.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function rivet_heard(actions: { any }, sure: RemoteEvent?, stream: UnreliableRemoteEvent?)
	local heard = { states = {}, actions = actions }

	local function event()
		local list = {}

		local e = {}

		function e.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		function e.fire(...)
			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], ...)
				end
			end
		end

		return e
	end

	local rest = { Bool = false, Direction1D = 0, Direction2D = Vector2.zero }

	-- The heads and hands the server hears, in the order a client sends
	-- them, and where each is before its client sent one: from the
	-- character, the head over its root and the hands before it.
	local tracked = {}

	for _, a in actions do
		if a[2] == "Pose" and a[3] ~= nil then
			table.insert(tracked, a)
		end
	end

	heard.tracked = tracked

	heard.sure = sure

	local function root_of(player)
		local c = player.Character
		local root = c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
		return if root ~= nil and root:IsA("BasePart") then root else nil
	end

	local function head_of(player, root)
		local h = player.Character and player.Character:FindFirstChild("Head")
		return if h ~= nil and h:IsA("BasePart") then h.CFrame else root.CFrame * CFrame.new(0, 1.5, 0)
	end

	local function resting(player, track)
		local root = root_of(player)

		if root == nil then
			return CFrame.identity
		end

		local head = head_of(player, root)

		if track == "Head" then
			return head
		end

		return head * CFrame.new(if track == "LeftHand" then -1 else 1, -1.5, -1)
	end

	heard.resting = resting

	local named = {}

	for _, a in actions do
		named[a[1]] = a
	end

	local function fresh(player)
		local t = {}

		for _, a in actions do
			if a[3] == "changes" and a[2] ~= "Pose" then
				t[a[1]] = rest[a[2]]
			end
		end

		setmetatable(t, {
			__index = function(_, k)
				local a = named[k]
				return if a ~= nil and a[2] == "Pose" then resting(player, a[4]) else nil
			end,
		})

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh(player)
	end

	local calls = {}

	-- At most 60 calls a second from one player over the whole struct, and
	-- as many as an action's own limit lets through.
	local function allowed(player, limit): boolean
		local now = os.clock()

		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1
		return c[2] <= 60 and (limit == nil or limit(player))
	end

	-- A press or release goes among the last calls the server heard, which
	-- a stop names: `n` is its event's number there, `aim` where it aimed.
	local function noted(player, n, aim)
		local r = rivet_ring
		rivet_ring, r[2], r[3], r[4] = r[1], player, rivet_stamp + n, aim
	end

	for _, a in actions do
		local n, kind, hears, remote, limit, pressed, released = a[1], a[2], a[3], a[4], a[5], a[6], a[7]

		if kind == "Pose" then
			heard[n] = { StateChanged = event() }
			continue
		end

		if remote == nil then
			continue
		end

		local s = { Pressed = event(), Released = event(), StateChanged = event() }

		heard[n] = s

		if hears == "presses" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, pressed)
					s.Pressed.fire(player)
				end
			end)

			continue
		elseif hears == "releases" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, released)
					s.Released.fire(player)
				end
			end)

			continue
		end

		remote.OnServerEvent:Connect(function(player, v)
			if not allowed(player) then
				return
			elseif kind == "Bool" then
				if type(v) ~= "boolean" then
					return
				end
			elseif kind == "Direction1D" then
				if type(v) ~= "number" or not (v >= -1 and v <= 1) then
					return
				end
			elseif typeof(v) ~= "Vector2" or not (math.abs(v.X) <= 1 and math.abs(v.Y) <= 1) then
				return
			end

			local state = heard.states[player]

			if state == nil then
				state = fresh(player)
				heard.states[player] = state
			end

			if state[n] == v or (v == true and limit ~= nil and not limit(player)) then
				return
			end

			state[n] = v

			if kind == "Bool" then
				if v then
					noted(player, pressed)
					s.Pressed.fire(player)
				else
					noted(player, released)
					s.Released.fire(player)
				end
			end

			s.StateChanged.fire(player, v)
		end)
	end

	-- A client's heads and hands, numbered so an older one that arrives
	-- late changes nothing: each a finite CFrame, the head pulled back to
	-- its reach of the character's root and each hand to its reach of the
	-- head. All are dropped while the player has no character.
	local numbers = {}

	local streamed = {}

	local function pulled(cf: CFrame, from: Vector3, reach: number): CFrame
		local d = cf.Position - from

		if vector.magnitude(d) <= reach then
			return cf
		end

		return cf.Rotation + (from + vector.normalize(d) * reach)
	end

	local function took(player, n, ...)
		local last = numbers[player]

		if type(n) ~= "number" or not (n > (last or -math.huge)) or select('#', ...) ~= #tracked then
			return
		end

		local root = root_of(player)

		if root == nil then
			return
		end

		local got = { ... }

		for i = 1, #tracked do
			local v = got[i]

			if typeof(v) ~= "CFrame" then
				return
			end

			local x, y, z, a, b, c, d, e, f, g, h, k = v:GetComponents()

			if (x + y + z + a + b + c + d + e + f + g + h + k) * 0 ~= 0 then
				return
			end
		end

		numbers[player] = n

		local head = nil

		for i, a in tracked do
			if a[4] == "Head" then
				got[i] = pulled(got[i], root.Position, a[5])
				head = got[i]
			end
		end

		head = head or head_of(player, root)

		for i, a in tracked do
			if a[4] ~= "Head" then
				got[i] = pulled(got[i], head.Position, a[5])
			end
		end

		local state = heard.states[player]

		if state == nil then
			state = fresh(player)
			heard.states[player] = state
		end

		for i, a in tracked do
			if rawget(state, a[1]) ~= got[i] then
				state[a[1]] = got[i]
				heard[a[1]].StateChanged.fire(player, got[i])
			end
		end
	end

	if sure ~= nil and stream ~= nil then
		-- With each press, as it goes; between them, at most 30 a second.
		sure.OnServerEvent:Connect(function(player, ...)
			if allowed(player) then
				took(player, ...)
			end
		end)

		stream.OnServerEvent:Connect(function(player, ...)
			local now = os.clock()

			local c = streamed[player]

			if c == nil or now - c[1] >= 1 then
				c = { now, 0 }
				streamed[player] = c
			end

			c[2] += 1

			if c[2] <= 30 then
				took(player, ...)
			end
		end)
	end

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
		numbers[player] = nil
		streamed[player] = nil
	end)

	return heard
end

local input_Body = rivet_heard({
	{ "head", "Pose", nil, "Head", 3 },
	{ "right", "Pose", "changes", "RightHand", 4 },
	{ "left", "Pose", nil, "LeftHand", 4 },
	{ "grab", "Bool", "presses", remote_input_Body_grab, nil, 2 },
	{ "reload", "Bool", "presses", remote_input_Body_reload, nil, 3 },
}, remote_input_Body_poses, remote_input_Body_poses_stream)

rivet_said[1] = {"Body.right.StateChanged", false, "v"}
rivet_said[2] = {"Body.grab.Pressed", false}
rivet_said[3] = {"Body.reload.Pressed", false}
local grabbed_at: {any} = {}
local reloads: number = 0

input_Body.grab.Pressed:Connect(rivet_thread("`on` at poses.rivet:24", function(player)
	table.insert(grabbed_at, input_Body.of(player).right.Position)
end, true, nil, 2))

input_Body.reload.Pressed:Connect(rivet_thread("`on` at poses.rivet:28", function()
	reloads += 1
end, true, nil, 3))

return nil
