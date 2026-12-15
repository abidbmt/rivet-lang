--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 786 8 787 15 788 16 789 15 790 17 791 15 792 18 793 15 794 8 797 23 798 24 799 23 800 25 801 23 802 26 803 23 804 8 806 32 807 33 808 32 810 45 811 46 812 47 813 48 814 49 815 50 816 51 817 52 818 53 819 54 821 59 822 60 826 61 828 62 829 63 830 64 831 65 832 66 833 67 834 68 835 61 838 71 840 72 841 73 842 74 843 75 844 76 845 77 846 78 847 71 851 60 852 71 854 84 855 85 861 86 862 87 863 88 864 89 865 91 869 92 871 93 872 94 873 95 874 96 875 97 876 98 877 92 880 101 882 102 883 103 884 104 885 105 886 106 887 107 888 108 889 101 892 111 894 112 895 113 896 114 900 117 902 118 904 120 906 121 907 122 908 123 909 124 910 125 911 126 912 127 913 120 919 91 923 136 924 137 925 138 926 137 927 139 928 137 929 140 930 137 931 136 933 151 935 154 936 155 937 156 938 157 939 158 940 159 941 160 942 161 943 162 944 163 945 164 947 166 948 167 957 155 958 170 961 175 962 176 963 177 965 179 966 180 968 182 969 183 970 184 974 188 975 189 978 192 979 193 980 194 981 193 983 198 984 199 985 200 986 201 988 202 989 203 993 207 994 208 995 209 999 210 1000 209 1001 211 1002 209 1003 212 1004 209 1006 215 1007 216 1012 263 1014 264 1017 266 1018 267 1029 266 1031 270 1032 271 1036 274 1037 275 1058 278 1059 279 1060 280 1063 283 1069 284 1089 285 1095 286 1096 287 1098 288 1101 291 1102 292 1108 293 1112 297 1113 298 1115 300 1116 301 1133 302 1137 306 1144 302 1146 310 1147 311 1148 312 1149 313 1150 314 1154 317 1156 318 1158 319 1159 320 1161 321 1166 326 1167 327 1193 326 1195 330 1196 331 1213 330 1215 397 1216 398 1217 397 1219 407 1220 408 1221 409 1222 410 1225 411 1228 414 1231 411 1233 419 1234 420 1235 421 1238 420 1240 425 1241 426 1242 425 1244 599 1245 600 1246 601 1248 0", {"rules.rivet", 0, "look.rivet", 44, "meadow.rivet", 54, "flies.rivet", 131, "rivet/note.rivet", 219, "round.rivet", 233, "rivet/time.rivet", 395, "screen.rivet", 427, "main.rivet", 594}, debug.info(1, "l") - 11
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

	local function trace(message: any): string
		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)
			return if at then `{at}: ` else nil
		end)

		local out = { text }
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at then
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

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

			local ok, message = xpcall(f, trace, ...)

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

local function rivet_every(seconds: number, turn: () -> (), ...): () -> ()
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`, 2)
	end

	return function()
		local start, n = os.clock(), 1

		while true do
			task.wait(start + n * seconds - os.clock())
			local ok, message = pcall(turn)

			if not ok then
				task.spawn(error, message, 0)
			end

			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local rivet_owned = setmetatable({}, { __mode = "k" })

local function rivet_until<T>(item: T, owner: Instance): T
	local bag = rivet_owned[owner]

	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		rivet_owned[owner] = bag

		owner.Destroying:Connect(function()
			rivet_owned[owner] = nil

			for _, connection in bag.connections do
				connection:Disconnect()
			end

			for thread in bag.threads do
				if not pcall(task.cancel, thread) then
					task.defer(task.cancel, thread)
				end
			end
		end)
	end

	if type(item) == "thread" then
		bag.threads[item] = true
	else
		table.insert(bag.connections, item)
	end

	return item
end

local function rivet_same(a: any, b: any): boolean
	if a == b then
		return true
	elseif type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	for k, v in a do
		if not rivet_same(v, b[k]) then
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

local rivet_syncs = {}
local rivet_sync_due = {}
local rivet_sync_going = false

local function rivet_sync_copy(v: any): any
	if type(v) ~= "table" then
		return v
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_sync_copy(x)
	end

	return out
end

local function rivet_sync_send()
	rivet_sync_going = false

	for s in rivet_sync_due do
		local v = s.get()

		if not rivet_same(v, s.sent) then
			s.sent = rivet_sync_copy(v)
			s.all(v)
		end
	end

	table.clear(rivet_sync_due)
end

local function rivet_synced(i: number)
	local s = rivet_syncs[i]

	if s == nil then
		return
	end

	rivet_sync_due[s] = true

	if not rivet_sync_going then
		rivet_sync_going = true
		task.defer(rivet_sync_send)
	end
end

local function rivet_sync(get: () -> any, all: (any) -> (), one: (Player, any) -> ())
	local s = { get = get, all = all, sent = rivet_sync_copy(get()) }
	local first = rivet_sync_copy(s.sent)

	game:GetService("Players").PlayerAdded:Connect(function(player)
		if not rivet_same(s.sent, first) then
			one(player, s.sent)
		end
	end)

	return s
end

local function rivet_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
	if x == nil or class ~= false and not x:IsA(kids[1]) then
		return nil
	end

	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		local kind = kids[i + 1]

		if type(kind) == "string" then
			if c == nil or not c:IsA(kind) then
				return nil
			end
		elseif rivet_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local Stage_Catching = table.freeze({"Catching"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_synced_round = Instance.new("RemoteEvent")
remote_synced_round.Name = "synced_round"
remote_synced_round.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
local remote_input_Net_swing = Instance.new("RemoteEvent")
remote_input_Net_swing.Name = "input Net.swing"
remote_input_Net_swing.Parent = rivet_remotes
local remote_input_Net_jar = Instance.new("RemoteEvent")
remote_input_Net_jar.Name = "input Net.jar"
remote_input_Net_jar.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local rivet_pack, rivet_unpack = {}, {}

do
	local out, room = buffer.create(256), 256

	@native local function grow(need: number)
		while room < need do
			room *= 2
		end

		local bigger = buffer.create(room)
		buffer.copy(bigger, 0, out)
		out = bigger
	end

	local function taken(at: number): buffer
		local b = buffer.create(at)
		buffer.copy(b, 0, out, 0, at)
		return b
	end

	-- A count: 7 bits a byte, low first, the high bit on all but the last.
	@native local function uint(b: buffer, at: number, n: number): number
		while n >= 128 do
			buffer.writeu8(b, at, n % 128 + 128)
			n //= 128
			at += 1
		end

		buffer.writeu8(b, at, n)
		return at + 1
	end

	-- The bytes a count takes.
	@native local function uintsize(n: number): number
		local size = 1

		while n >= 128 do
			n //= 128
			size += 1
		end

		return size
	end

	-- An int: zigzag, so a small negative int is small too, then as a count.
	-- Past 2^52 either way, eight bytes no count starts with, then the f64.
	@native local function int(at: number, n: number): number
		if n >= 0 then
			if n < 64 then
				buffer.writeu8(out, at, n + n)
				return at + 1
			elseif n < 4503599627370496 then
				return uint(out, at, n + n)
			end
		elseif n >= -64 then
			buffer.writeu8(out, at, -n - n - 1)
			return at + 1
		elseif n > -4503599627370496 then
			return uint(out, at, -n - n - 1)
		end

		buffer.writeu32(out, at, 0x80808080)
		buffer.writeu32(out, at + 4, 0x80808080)
		buffer.writef64(out, at + 8, n)
		return at + 16
	end

	@native local function str(at: number, s: string): number
		local n = #s

		if at + n + 8 > room then
			grow(at + n + 8)
		end

		at = uint(out, at, n)
		buffer.writestring(out, at, s, n)
		return at + n
	end

	-- A count at `at`, and where the next value starts; nil past the end, or
	-- when all eight bytes go on.
	@native local function readuint(b: buffer, at: number, len: number): (number?, number)
		local n, scale = 0, 1

		for i = at, math.min(at + 7, len - 1) do
			local c = buffer.readu8(b, i)

			if c < 128 then
				return n + c * scale, i + 1
			end

			n += (c - 128) * scale
			scale *= 128
		end

		return nil, at
	end

	@native local function readint(b: buffer, at: number, len: number): (number?, number)
		if at < len then
			local c = buffer.readu8(b, at)

			if c < 128 then
				return if c % 2 == 0 then c // 2 else -(c + 1) // 2, at + 1
			end
		end

		local z, after = readuint(b, at, len)

		if z ~= nil then
			return if z % 2 == 0 then z // 2 else -(z + 1) // 2, after
		end

		if at + 16 <= len and buffer.readu32(b, at) == 0x80808080 and buffer.readu32(b, at + 4) == 0x80808080 then
			local n = buffer.readf64(b, at + 8)

			if n // 1 == n and n * 0 == 0 then
				return n, at + 16
			end
		end

		return nil, at
	end

	function rivet_pack.synced_round(a1)
		local at = 0
		local c1 = a1.stage[1]
		buffer.writeu8(out, at, if c1 == "Catching" then 0 else 1)
		at += 1

		if c1 == "Resting" then
			if at + 1 > room then
				grow(at + 1)
			end

			if a1.stage[2] == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, a1.stage[2])
			end
		end

		if at + 8 > room then
			grow(at + 8)
		end

		buffer.writef64(out, at, a1.ends)
		at += 8
		return taken(at)
	end

	@native function rivet_pack.synced_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 17 > room then
				grow(at + 17)
			end

			at = int(at, v3.caught)
			buffer.writeu8(out, at, v3.jar)
			at += 1
		end

		return taken(at)
	end
end

local function rivet_heard(actions: { any })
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

	local function fresh()
		local t = {}

		for _, a in actions do
			if a[3] == "changes" then
				t[a[1]] = rest[a[2]]
			end
		end

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh()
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
				state = fresh()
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

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
	end)

	return heard
end

local input_Net = rivet_heard({
	{ "swing", "Bool", "presses", remote_input_Net_swing, nil, 1 },
	{ "jar", "Bool", "presses", remote_input_Net_jar, nil, 2 },
})

rivet_said[1] = {"Net.swing.Pressed", false}
rivet_said[2] = {"Net.jar.Pressed", false}

local function Glow_next_jar(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 2
	else
		return 0
	end
end

local function Glow_name(self: number)
	if self == 0 then
		return "amber"
	elseif self == 1 then
		return "green"
	else
		return "blue"
	end
end

local function points(fly: number, jar_: number)
	return if fly == jar_ then 2 else 1
end

local GRASS: Color3 = Color3.fromRGB(34, 52, 40)
local BARK: Color3 = Color3.fromRGB(58, 44, 36)
local LEAF: Color3 = Color3.fromRGB(28, 64, 44)
local STONE: Color3 = Color3.fromRGB(86, 90, 98)
local AMBER: Color3 = Color3.fromRGB(255, 186, 70)
local GREEN: Color3 = Color3.fromRGB(150, 255, 120)
local BLUE: Color3 = Color3.fromRGB(110, 190, 255)
local PANEL: Color3 = Color3.fromRGB(14, 18, 30)
local LIGHT: Color3 = Color3.fromRGB(236, 238, 246)
local DIM: Color3 = Color3.fromRGB(150, 156, 176)

local function tree(at: vector, high: number)
	local model = Instance.new("Model")
	model.Name = "Tree"

	do
		do
			local _1 = Instance.new("Part")
			_1.Name = "Trunk"
			_1.Shape = Enum.PartType.Cylinder
			_1.Size = Vector3.new(high, 2, 2)
			_1.CFrame = CFrame.new(at + Vector3.new(0, high / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
			_1.Color = BARK
			_1.Material = Enum.Material.Wood
			_1.Anchored = true
			_1.Parent = model
		end

		do
			local _2 = Instance.new("Part")
			_2.Name = "Crown"
			_2.Shape = Enum.PartType.Ball
			_2.Size = Vector3.new(high, high, high)
			_2.Position = at + Vector3.new(0, high, 0)
			_2.Color = LEAF
			_2.Material = Enum.Material.Grass
			_2.Anchored = true
			_2.Parent = model
		end
	end

	return model
end

local function build_meadow()
	local it = workspace:FindFirstChild("Baseplate")

	if it ~= nil then
		it:Destroy()
	end

	Lighting.ClockTime = 0.5
	Lighting.Brightness = 0.6
	Lighting.Ambient = Color3.fromRGB(40, 46, 70)
	Lighting.OutdoorAmbient = Color3.fromRGB(54, 60, 90)
	local folder = Instance.new("Folder")
	folder.Name = "Meadow"

	do
		do
			local _3 = Instance.new("Part")
			_3.Name = "Grass"
			_3.Size = Vector3.new(160, 2, 160)
			_3.CFrame = CFrame.new(0, -1, 0)
			_3.Color = GRASS
			_3.Material = Enum.Material.Grass
			_3.Anchored = true
			_3.Parent = folder
		end

		do
			local _4 = Instance.new("SpawnLocation")
			_4.Name = "Start"
			_4.Size = Vector3.new(8, 1, 8)
			_4.CFrame = CFrame.new(0, 0.5, 0)
			_4.Color = STONE
			_4.Material = Enum.Material.Slate
			_4.Anchored = true
			_4.Neutral = true
			_4.Parent = folder
		end

		do
			for i = 0, 11 do
				local turn: number = math.rad(i * 30)
				local at: vector = Vector3.new(math.cos(turn) * 68, 0, math.sin(turn) * 68)
				tree(at, 14 + i % 3 * 4).Parent = folder
			end
		end

		do
			for i = 0, 4 do
				local turn: number = math.rad(i * 72 + 20)

				do
					local _5 = Instance.new("Part")
					_5.Name = "Stone"
					_5.Shape = Enum.PartType.Ball
					_5.Size = Vector3.new(5, 3, 5)
					_5.Position = Vector3.new(math.cos(turn) * 30, 0.6, math.sin(turn) * 30)
					_5.Color = STONE
					_5.Material = Enum.Material.Slate
					_5.Anchored = true
					_5.Parent = folder
				end
			end
		end
	end

	folder.Parent = workspace
	return folder
end

local function color_of(glow: number)
	if glow == 0 then
		return AMBER
	elseif glow == 1 then
		return GREEN
	else
		return BLUE
	end
end

local flies: {any} = {}

local function let_fly(glow: number, at: vector)
	local part = Instance.new("Part")
	part.Name = "Firefly"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(0.7, 0.7, 0.7)
	part.Position = at
	part.Color = color_of(glow)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false

	do
		do
			local _6 = Instance.new("PointLight")
			_6.Color = color_of(glow)
			_6.Range = 10
			_6.Brightness = 2
			_6.Parent = part
		end
	end

	part.Parent = workspace
	table.insert(flies, {part = part, glow = glow, home = at, phase = math.random() * 6})
end

@native local function catch_near(at: vector)
	local best_: number = 0
	local studs: number = 9

	for i: number, fly: {any} in flies do
		local away: number = vector.magnitude(fly.part.Position - at)

		if away <= studs then
			best_ = i
			studs = away
		end
	end

	if best_ == 0 then
		return nil
	end

	local fly: {any} = rivet_list_remove(flies, best_)
	fly.part:Destroy()
	return fly.glow
end

local function swarm(meadow)
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at flies.rivet:68", @native function(dt: number)
		for _, fly: {any} in flies do
			local fly_phase: number = fly.phase + dt
			fly.phase = fly_phase
			local t: number = fly_phase
			fly.part.Position = fly.home + Vector3.new(math.sin(t * 0.7) * 3, math.sin(t * 1.3) * 1.2, math.cos(t * 0.5) * 3)
		end
	end, true)), meadow)

	task.spawn(rivet_until(coroutine.create(rivet_every(1, rivet_thread("`every` at flies.rivet:76", function()
		if #flies < 30 then
			local glow: number
			local _7 = math.random(1, 3)

			if _7 == 1 then
				glow = 0
			elseif _7 == 2 then
				glow = 1
			else
				glow = 2
			end

			local half: number = 54
			let_fly(glow, Vector3.new(math.random(-54, 54), math.random(3, 7), math.random(-54, 54)))
		end
	end, true))), meadow))
end

local round: {any} = {stage = Stage_Catching, ends = workspace:GetServerTimeNow()}
rivet_syncs[1] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)
local board: {any} = {}
rivet_syncs[2] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)

local function row_of(player)
	local _8 = board
	local _9 = nil

	for _, row: {any} in _8 do
		if row.name == player.Name then
			_9 = row
			break
		end
	end

	return _9
end

Players.PlayerAdded:Connect(rivet_thread("`on` at round.rivet:37", function(player)
	table.insert(board, {name = player.Name, caught = 0, jar = 0})
	rivet_synced(2)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:41", @native function(player)
	do
		local _10 = board
		local _11 = 0

		for _12 = 1, #_10 do
			local row = _10[_12]

			if row.name ~= player.Name then
				_11 += 1
				_10[_11] = row
			end
		end

		for _12 = #_10, _11 + 1, -1 do
			_10[_12] = nil
		end
	end

	rivet_synced(2)
end, true))

input_Net.swing.Pressed:Connect(rivet_thread("`on` at round.rivet:45", function(player)
	if round.stage ~= Stage_Catching then
		return
	end

	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	local at: vector
	local it__
	local it_ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it_ ~= nil then
		it__ = rivet_child_sure(it_, "HumanoidRootPart")
	else
		it__ = nil
	end

	if it__ ~= nil then
		at = it__.Position
	else
		at = nil
	end

	if at == nil then
		return
	end

	local glow: number = catch_near(at)

	if glow == nil then
		return
	end

	local got: number = points(glow, row.jar)
	row.caught += got
	rivet_synced(2)
	remote_tell:FireClient(player, if got == 2 then "A " .. Glow_name(glow) .. " one, in its own jar: 2" else "A " .. Glow_name(glow) .. " one: 1")
end, true, nil, 1))

input_Net.jar.Pressed:Connect(rivet_thread("`on` at round.rivet:58", function(player)
	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	row.jar = Glow_next_jar(row.jar)
	rivet_synced(2)
end, true, nil, 2))

@native local function best()
	local top: {any}? = nil

	for _, row: {any} in board do
		local _13 = row.caught
		local _15
		local it___: {any}? = top

		if it___ ~= nil then
			_15 = it___.caught
		else
			_15 = nil
		end

		local _14 = _15

		if _14 == nil then
			_14 = 0
		end

		if _13 > _14 then
			top = row
		end
	end

	local it____: {any}? = top

	if it____ ~= nil then
		return it____.name
	else
		return nil
	end
end

local function rounds()
	task.spawn(rivet_thread("`spawn` at round.rivet:78", @native function()
		while true do
			for _, row: {any} in board do
				row.caught = 0
				rivet_synced(2)
			end

			round.stage = Stage_Catching
			rivet_synced(1)
			round.ends = workspace:GetServerTimeNow() + 90
			rivet_synced(1)
			task.wait(90)
			round.stage = {"Resting", best()}
			rivet_synced(1)
			task.wait(8)
		end
	end))
end

local function caught_by(name: string)
	local _17
	local _18 = board
	local _19 = nil

	for _, row: {any} in _18 do
		if row.name == name then
			_19 = row
			break
		end
	end

	local it_____: {any}? = _19

	if it_____ ~= nil then
		_17 = it_____.caught
	else
		_17 = nil
	end

	local _16 = _17

	if _16 == nil then
		_16 = -1
	end

	return _16
end

local function jar_of(name: string)
	local _20 = board
	local _21 = nil

	for _, row: {any} in _20 do
		if row.name == name then
			_21 = row
			break
		end
	end

	local it______: {any}? = _21

	if it______ ~= nil then
		return it______.jar
	else
		return nil
	end
end

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale_: number = 10 ^ places
		local _22 = math.floor(math.max(seconds, 0) * scale_ + 1e-6)
		if _22 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _22
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale_), ticks % scale_)
	end

	local _23 = math.floor(math.max(seconds, 0) + 1e-6)
	if _23 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_23)
end

@native local function clock_to(ends: number, places: number)
	local scale_: number = 10 ^ places
	local _24 = math.ceil((ends - workspace:GetServerTimeNow()) * scale_ - 1e-6)
	if _24 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_24 / scale_, places)
end

local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

local meadow = build_meadow()
swarm(meadow)
rounds()

return {
	["rules"] = {
		points = points,
		Glow = {
			Amber = 0,
			Green = 1,
			Blue = 2,
			next_jar = Glow_next_jar,
			name = Glow_name,
		},
	},
	["meadow"] = {
		build_meadow = build_meadow,
	},
	["flies"] = {
		color_of = color_of,
		let_fly = let_fly,
		catch_near = catch_near,
		swarm = swarm,
	},
	["round"] = {
		rounds = rounds,
	},
}
