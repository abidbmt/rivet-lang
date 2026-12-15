--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 633 15 634 16 635 17 636 16 637 18 638 16 639 19 640 16 641 15 643 23 644 24 645 25 646 24 647 26 648 24 649 27 650 24 651 23 653 32 654 33 655 32 657 37 658 38 659 39 660 40 661 39 663 58 664 59 665 60 666 61 667 62 668 63 669 64 670 65 671 66 672 67 674 72 675 73 679 74 681 75 682 76 683 77 684 78 685 79 686 80 687 81 688 74 691 84 693 85 694 86 695 87 696 88 697 89 698 90 699 91 700 84 704 73 705 84 707 97 708 98 714 99 715 100 716 101 717 102 718 104 722 105 724 106 725 107 726 108 727 109 728 110 729 111 730 105 733 114 735 115 736 116 737 117 738 118 739 119 740 120 741 121 742 114 746 104 748 125 749 126 750 127 751 128 754 131 755 132 757 134 759 135 760 136 761 137 762 138 763 139 764 140 765 141 766 142 767 134 770 146 771 134 773 152 774 153 775 154 776 153 777 155 778 153 779 156 780 153 781 152 783 167 785 170 786 171 787 172 788 173 789 174 790 175 791 176 792 177 793 178 794 179 795 180 797 182 798 183 807 171 808 186 811 189 812 190 813 189 815 195 816 196 817 197 819 199 820 200 822 202 823 203 824 204 828 208 829 209 832 212 833 213 834 214 835 213 837 218 838 219 839 220 840 221 842 222 843 223 847 227 848 228 849 229 851 231 852 232 856 233 857 232 858 234 859 232 860 235 861 232 863 238 864 239 870 272 872 273 875 287 876 288 877 289 878 290 882 294 883 290 885 297 886 298 890 301 891 302 912 305 913 306 914 307 917 310 923 311 943 312 949 313 950 314 952 315 955 318 956 319 962 320 966 324 967 325 969 327 970 328 973 329 977 333 984 329 986 337 987 338 988 339 989 340 990 341 994 344 996 345 999 347 1000 348 1001 349 1005 352 1007 353 1010 355 1011 356 1012 357 1019 363 1020 364 1021 365 1022 366 1026 370 1027 366 1029 373 1030 374 1031 375 1032 376 1036 380 1037 376 1039 623 1040 624 1041 625 1042 0", {"rules.rivet", 0, "look.rivet", 57, "meadow.rivet", 67, "flies.rivet", 147, "round.rivet", 243, "screen.rivet", 446, "main.rivet", 618}, debug.info(1, "l") - 16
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
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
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
local remote_input_Net = Instance.new("RemoteEvent")
remote_input_Net.Name = "input Net"
remote_input_Net.Parent = rivet_remotes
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

		if at + 16 > room then
			grow(at + 16)
		end

		at = int(at, a1.seconds)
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

local function rivet_heard(remote: RemoteEvent, names: { string }, kinds: { string })
	local heard = { states = {}, remote = remote, kinds = kinds }

	local signals = {}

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

	for i, n in names do
		signals[i] = { Pressed = event(), Released = event(), StateChanged = event() }
		heard[n] = signals[i]
	end

	local rest = { Bool = false, Direction1D = 0, Direction2D = Vector2.zero }

	local function fresh()
		local t = {}

		for i, n in names do
			t[n] = rest[kinds[i]]
		end

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh()
	end

	local calls = {}

	remote.OnServerEvent:Connect(function(player, i, v)
		local now = os.clock()

		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1

		if c[2] > 60 then
			return
		end

		local kind = type(i) == "number" and kinds[i]

		if not kind then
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

		local n = names[i]

		if state[n] == v then
			return
		end

		state[n] = v

		local s = signals[i]

		if kind == "Bool" then
			if v then
				s.Pressed.fire(player)
			else
				s.Released.fire(player)
			end
		end

		s.StateChanged.fire(player, v)
	end)

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
	end)

	return heard
end

local input_Net = rivet_heard(remote_input_Net, {"swing", "jar"}, {"Bool", "Bool"})

local function next_jar(jar_: number)
	if jar_ == 0 then
		return 1
	elseif jar_ == 1 then
		return 2
	else
		return 0
	end
end

local function glow_name(glow: number)
	if glow == 0 then
		return "amber"
	elseif glow == 1 then
		return "green"
	else
		return "blue"
	end
end

local function points(fly: number, jar_: number)
	return if fly == jar_ then 2 else 1
end

local function clock(seconds: number)
	local rest: number = seconds % 60
	local pad: string = if rest < 10 then "0" else ""
	return `{seconds // 60}:{pad}{rest}`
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

@native local function tree(at: vector, high: number)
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

@native local function build_meadow()
	local it = workspace:FindFirstChild("Baseplate")

	if it ~= nil then
		it:Destroy()
	end

	Lighting.ClockTime = 0.5
	Lighting.Brightness = 0.6
	Lighting.Ambient = Color3.fromRGB(40, 46, 70)
	Lighting.OutdoorAmbient = Color3.fromRGB(54, 60, 90)
	local meadow = Instance.new("Folder")
	meadow.Name = "Meadow"

	do
		do
			local _3 = Instance.new("Part")
			_3.Name = "Grass"
			_3.Size = Vector3.new(160, 2, 160)
			_3.CFrame = CFrame.new(0, -1, 0)
			_3.Color = GRASS
			_3.Material = Enum.Material.Grass
			_3.Anchored = true
			_3.Parent = meadow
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
			_4.Parent = meadow
		end
	end

	meadow.Parent = workspace

	for i = 0, 11 do
		local turn: number = math.rad(i * 30)
		local at: vector = Vector3.new(math.cos(turn) * 68, 0, math.sin(turn) * 68)
		tree(at, 14 + i % 3 * 4).Parent = meadow
	end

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
			_5.Parent = meadow
		end
	end

	return meadow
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

local function fly_count()
	return #flies
end

@native local function catch_near(at: vector)
	local best_: number = 0
	local studs: number = 9

	for i = 1, #flies do
		local away: number = vector.magnitude((flies[i] or rivet_past_end(flies, i)).part.Position - at)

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
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at flies.rivet:72", @native function(dt: number)
		for _, fly: {any} in flies do
			local fly_phase: number = fly.phase + dt
			fly.phase = fly_phase
			local t: number = fly_phase
			fly.part.Position = fly.home + Vector3.new(math.sin(t * 0.7) * 3, math.sin(t * 1.3) * 1.2, math.cos(t * 0.5) * 3)
		end
	end, true)), meadow)

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at flies.rivet:80", @native function()
		while true do
			task.wait(1)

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
		end
	end)), meadow))
end

local round: {any} = {stage = Stage_Catching, seconds = 90}
rivet_syncs[1] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)
local board: {any} = {}
rivet_syncs[2] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)

@native local function row_of(player)
	for _, row: {any} in board do
		if row.name == player.Name then
			return row
		end
	end

	return nil
end

Players.PlayerAdded:Connect(rivet_thread("`on` at round.rivet:54", function(player)
	table.insert(board, {name = player.Name, caught = 0, jar = 0})
	rivet_synced(2)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:58", @native function(player)
	do
		local _8 = board
		local _9 = 0

		for _10 = 1, #_8 do
			local row = _8[_10]

			if row.name ~= player.Name then
				_9 += 1
				_8[_9] = row
			end
		end

		for _10 = #_8, _9 + 1, -1 do
			_8[_10] = nil
		end
	end

	rivet_synced(2)
end, true))

input_Net.swing.Pressed:Connect(rivet_thread("`on` at round.rivet:62", function(player)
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
	remote_tell:FireClient(player, if got == 2 then `A {glow_name(glow)} one, in its own jar: 2` else `A {glow_name(glow)} one: 1`)
end, true))

input_Net.jar.Pressed:Connect(rivet_thread("`on` at round.rivet:75", function(player)
	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	row.jar = next_jar(row.jar)
	rivet_synced(2)
end, true))

@native local function best()
	local top: {any}? = nil

	for _, row: {any} in board do
		local row_caught: number = row.caught

		if row_caught > 0 and (top == nil or row_caught > (top or error("`top` is nil")).caught) then
			top = row
		end
	end

	local it___: {any}? = top

	if it___ ~= nil then
		return it___.name
	else
		return nil
	end
end

local function rounds()
	task.spawn(rivet_thread("`spawn` at round.rivet:95", @native function()
		while true do
			for _, row: {any} in board do
				row.caught = 0
				rivet_synced(2)
			end

			round.stage = Stage_Catching
			rivet_synced(1)
			round.seconds = 90
			rivet_synced(1)

			while round.seconds > 0 do
				task.wait(1)
				round.seconds -= 1
				rivet_synced(1)
			end

			round.stage = {"Resting", best()}
			rivet_synced(1)
			round.seconds = 8
			rivet_synced(1)

			while round.seconds > 0 do
				task.wait(1)
				round.seconds -= 1
				rivet_synced(1)
			end
		end
	end))
end

@native local function caught_by(name: string)
	for _, row: {any} in board do
		if row.name == name then
			return row.caught
		end
	end

	return -1
end

@native local function jar_of(name: string)
	for _, row: {any} in board do
		if row.name == name then
			return row.jar
		end
	end

	return nil
end

local meadow = build_meadow()
swarm(meadow)
rounds()
return nil
