--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from main.av, the client's part, at -O1. Edit the Anvil file, not this one.
local Players = game:GetService("Players")
local anvil_thread

do
	local map, files, shift = "1 0 752 1 753 2 755 4 756 5 758 6 759 7 761 9 762 10 763 11 769 4 771 35 772 36 773 35 775 45 776 46 777 47 778 48 781 49 784 52 787 49 789 57 790 58 791 59 794 58 796 108 807 306 808 307 812 308 813 307 814 309 815 307 817 310 818 307 820 311 821 307 822 306 824 317 825 318 838 319 841 317 843 333 857 323 859 324 860 325 866 327 871 328 873 329 874 330 875 331 876 332 877 333 891 328 894 336 896 337 897 338 898 339 899 340 900 341 901 342 902 336 905 343 910 336 914 327 920 0", {"anvil/note.av", 0, "anvil/round.av", 14, "anvil/time.av", 33, "main.av", 65}, debug.info(1, "l") - 9
	local source = debug.info(1, "s")
	local starts, lines

	-- The Anvil place, as `file:line`, of one of this module's Luau lines.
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
		return string.find(at, "^anvil[/.]") ~= nil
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

	-- On Roblox, a stop's first line (its Anvil place and message) is the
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

	function anvil_thread(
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
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local function anvil_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local anvil_owned = setmetatable({}, { __mode = "k" })

local function anvil_until<T>(item: T, owner: Instance): T
	local bag = anvil_owned[owner]

	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		anvil_owned[owner] = bag

		owner.Destroying:Connect(function()
			anvil_owned[owner] = nil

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

local anvil_clock: number? = nil
local anvil_scope: { any }? = nil

type AnvilSet = {
	list: { (any?, string?) -> () },
	live: { [(any?, string?) -> ()]: boolean },
	dead: number,
	one: ((any?, string?) -> ())?,
}

local function anvil_set(): AnvilSet
	return { list = {}, live = {}, dead = 0, one = nil }
end

local function anvil_show_each(set: AnvilSet, item: any?, field: string?)
	local list, live = set.list, set.live

	for j = 1, #list do
		local show = list[j]

		if live[show] then
			show(item, field)
		end
	end
end

-- Small enough that Luau writes it in place at -O2.
local function anvil_show(set: AnvilSet, item: any?, field: string?)
	local one = set.one

	if one ~= nil then
		one(item, field)
	else
		anvil_show_each(set, item, field)
	end
end

-- What follows several of the changes runs once.
local function anvil_show_sets(item: any?, field: string?, ...: AnvilSet)
	local ran = {}

	for i = 1, select("#", ...) do
		local set = select(i, ...)
		local list, live = set.list, set.live

		for j = 1, #list do
			local show = list[j]

			if live[show] and not ran[show] then
				ran[show] = true
				show(item, field)
			end
		end
	end
end

-- A set with one function runs it alone, with no walk.
local function anvil_join(sets: { AnvilSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		set.one = if #set.list - set.dead == 1 then show else nil
	end
end

local function anvil_leave(sets: { AnvilSet }, show: (any?, string?) -> ())
	for _, set in sets do
		if set.live[show] then
			set.live[show] = nil
			set.dead += 1

			if set.dead * 2 > #set.list then
				local list = {}

				for _, f in set.list do
					if set.live[f] then
						table.insert(list, f)
					end
				end

				set.list = list
				set.dead = 0
			end

			set.one = nil

			if #set.list - set.dead == 1 then
				for _, f in set.list do
					if set.live[f] then
						set.one = f
					end
				end
			end
		end
	end
end

local function anvil_follow(instance: Instance, show: () -> (), ...: AnvilSet)
	show()
	local sets = { ... }
	anvil_join(sets, show)

	local function stop()
		anvil_leave(sets, show)
	end

	-- A block that takes its Instance away stops it at once: Destroying may
	-- come later, after a change it can no longer read.
	if anvil_scope ~= nil then
		table.insert(anvil_scope, stop)
	end

	anvil_until({ Disconnect = stop }, instance)
end

local function anvil_remake(owner: Instance, body: () -> (), ...: AnvilSet)
	local sets = { ... }
	local made, inner = {}, {}

	local function run()
		local before = {}

		for _, child in owner:GetChildren() do
			before[child] = true
		end

		local outer = anvil_scope
		anvil_scope = inner
		local ok, err = pcall(body)
		anvil_scope = outer

		if not ok then
			error(err, 0)
		end

		for _, child in owner:GetChildren() do
			if not before[child] then
				table.insert(made, child)
			end
		end
	end

	-- What it made goes, with what the blocks inside it made since.
	local function clear()
		for _, stop in inner do
			stop()
		end

		table.clear(inner)

		for _, child in made do
			child:Destroy()
		end

		table.clear(made)
	end

	local function show()
		clear()
		run()
	end

	local function stop()
		anvil_leave(sets, show)
		clear()
	end

	anvil_join(sets, show)
	run()

	if anvil_scope ~= nil then
		table.insert(anvil_scope, stop)
	end

	anvil_until({ Disconnect = stop }, owner)
end

local anvil_ticking = false
local anvil_tick_gone: { () -> () } = {}

local function anvil_tick(list: { { any } }, instance: Instance, last: any, ...: any): { number? }
	local insts = list[1]
	local n = #insts + 1
	local handle: { number? } = { n }
	insts[n] = instance
	list[2][n] = last
	list[3][n] = handle

	for k = 1, select("#", ...) do
		list[k + 3][n] = (select(k, ...))
	end

	local function stop()
		if anvil_ticking then
			table.insert(anvil_tick_gone, stop)
			return
		end

		local at = handle[1]

		if at ~= nil then
			handle[1] = nil
			local m = #insts

			for _, column in list do
				column[at] = column[m]
				column[m] = nil
			end

			if at ~= m then
				list[3][at][1] = at
			end
		end
	end

	if anvil_scope ~= nil then
		table.insert(anvil_scope, stop)
	end

	anvil_until({ Disconnect = stop }, instance)
	return handle
end

local anvil_tick_runs: { () -> () } = {}

local function anvil_tick_end()
	anvil_ticking = false

	if #anvil_tick_gone > 0 then
		local gone = anvil_tick_gone
		anvil_tick_gone = {}

		for _, stop in gone do
			stop()
		end
	end
end

-- A frame that stopped on an error ends its rows first.
@native local function anvil_tick_all(set: AnvilSet)
	anvil_tick_end()
	anvil_ticking = true

	for i = 1, #anvil_tick_runs do
		anvil_tick_runs[i]()
	end

	anvil_tick_end()

	if #set.list > 0 then
		anvil_show(set)
	end
end

local anvil_ticks = { { {}, {}, {} } }

local anvil_shows = {
	anvil_set(), -- note
	anvil_set(), -- stage
	false,
	anvil_set(), -- the clock
}

game:GetService("RunService").PreRender:Connect(@native function() anvil_clock = workspace:GetServerTimeNow() local ok, message = pcall(anvil_tick_all, anvil_shows[4]) anvil_clock = nil if not ok then error(message, 0) end end)

local function anvil_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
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
		elseif anvil_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function anvil_lacks(x: Instance, kind: any): string?
	if type(kind) == "string" then
		return if x:IsA(kind) then nil else `{x:GetFullName()} is not a {kind}`
	end

	if not x:IsA(kind[1]) then
		return `{x:GetFullName()} is not a {kind[1]}`
	end

	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])

		if c == nil then
			return `{x:GetFullName()} has no {kind[i]}`
		end

		local m = anvil_lacks(c, kind[i + 1])

		if m ~= nil then
			return m
		end
	end

	return nil
end

local function anvil_wait_kids(x: Instance?, name: string?, kind: any, at: string): Instance?
	if x == nil then
		return nil
	end

	local function look(): Instance?
		local c = if name == nil then x else x:FindFirstChild(name)

		if c == nil then
			return nil
		elseif type(kind) == "string" then
			return if c:IsA(kind) then c else nil
		end

		return anvil_as_kids(c, kind)
	end

	local found = look()

	if found ~= nil then
		return found
	end

	local me, done = coroutine.running(), false

	local function finish(v: Instance?)
		if not done then
			done = true

			if coroutine.status(me) == "suspended" then
				task.spawn(me, v)
			end
		end
	end

	local added = x.DescendantAdded:Connect(function()
		local c = look()

		if c ~= nil then
			finish(c)
		end
	end)

	local gone = x.Destroying:Connect(function()
		finish(nil)
	end)

	task.delay(5, function()
		if not done then
			local c = if name == nil then x else x:FindFirstChild(name)
			local why = if c == nil then `{x:GetFullName()} has no {name}` else anvil_lacks(c, kind)
			warn(`{at}: still waiting after 5 s: {why}`)
		end
	end)

	local v = coroutine.yield()
	added:Disconnect()
	gone:Disconnect()
	return v
end

local function anvil_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local anvil_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local Stage_Joining = table.freeze({"Joining"})
local anvil_remotes = game:GetService("ReplicatedStorage"):WaitForChild("AnvilRemotes")
local remote_tell = anvil_remotes:WaitForChild("tell")
local remote_knocked = anvil_remotes:WaitForChild("knocked")
local remote_synced_stage = anvil_remotes:WaitForChild("synced_stage")
local anvil_pack, anvil_unpack = {}, {}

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

	function anvil_unpack.synced_stage(b, x)
		local len, at = buffer.len(b), 0
		local c1 = buffer.readu8(b, at)
		at += 1
		local a1

		if c1 == 0 then
			a1 = Stage_Joining
		elseif c1 == 1 then
			a1 = {"Waiting"}
		elseif c1 == 2 then
			local v2 = buffer.readf64(b, at)
			a1 = {"Break", v2}
			at += 8
		else
			local v3
			v3, at = readint(b, at, len)
			local v4 = buffer.readf64(b, at)
			a1 = {"Match", v3, v4}
			at += 8
		end

		return a1
	end
end

local note: string = ""
local notes: number = 0

local function tell(text: string)
	note = text
	anvil_show(anvil_shows[1])
	notes += 1
	local this_note: number = notes

	task.delay(4, anvil_thread("`after` at anvil/note.av:9", function()
		if notes == this_note then
			note = ""
			anvil_show(anvil_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(anvil_thread("remote `tell`", tell, true))

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _1 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _1 * 0 ~= 0 then anvil_whole("math.floor") end
		local ticks: number = _1
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _2 = math.floor(math.max(seconds, 0) + 1e-6)
	if _2 * 0 ~= 0 then anvil_whole("math.floor") end
	return whole_clock(_2)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _3 = math.ceil((ends - (anvil_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _3 * 0 ~= 0 then anvil_whole("math.ceil") end
	return clock(_3 / scale, places)
end

local stage: {any} = Stage_Joining

local function synced_stage(value: {any})
	stage = value
	anvil_show(anvil_shows[2])
end

remote_synced_stage.OnClientEvent:Connect(anvil_thread("remote `synced_stage`", function(...)
	synced_stage(anvil_unpack.synced_stage(...))
end, true))

@native local function status()
	local _4 = stage
	local _5 = _4[1]

	if _5 == "Joining" then
		return "Joining"
	elseif _5 == "Waiting" then
		return "Waiting for players"
	elseif _5 == "Break" then
		local ends = _4[2]
		return "Next match in " .. clock_to(ends, 0)
	else
		local standing_, ends = _4[2], _4[3]
		return `{standing_} standing, {clock_to(ends, 0)} left`
	end
end

local function knocked(push: vector)
	local root
	local it = anvil_as_kids((Players.LocalPlayer or error("`Players.LocalPlayer` is nil")).Character, anvil_kids_Character, false)

	if it ~= nil then
		root = anvil_child_sure(it, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	root.AssemblyLinearVelocity = push
end

remote_knocked.OnClientEvent:Connect(anvil_thread("remote `knocked`", knocked, true))

table.insert(anvil_tick_runs, @native function()
	local _6 = anvil_ticks[1]
	local _7, _8 = _6[1], _6[2]

	for _9 = #_7, 1, -1 do
		local _10 = status()

		if _10 ~= _8[_9] then
			_8[_9] = _10
			_7[_9].Text = _10
		end
	end
end)

do
	local function _11()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = anvil_wait_kids(me, "PlayerGui", "PlayerGui", "main.av:260")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Lobby"
		screengui.ResetOnSpawn = false

		do
			do
				local _12 = Instance.new("TextLabel")
				_12.Size = UDim2.new(0, 420, 0, 36)
				_12.Position = UDim2.new(0.5, -210, 0, 12)
				_12.BackgroundTransparency = 0.4
				_12.TextScaled = true
				local _13 = anvil_tick(anvil_ticks[1], _12, nil)

				local function _14()
					local _15
					_15 = status()
					local _16 = _13[1]

					if _16 ~= nil and _15 ~= anvil_ticks[1][2][_16] then
						anvil_ticks[1][2][_16] = _15
						_12.Text = _15
					end
				end

				anvil_follow(_12, _14, anvil_shows[2])
				_12.Parent = screengui
			end

			do
				local _17 = Instance.new("TextLabel")
				_17.Size = UDim2.new(0, 600, 0, 60)
				_17.Position = UDim2.new(0.5, -300, 0.3, 0)
				_17.BackgroundTransparency = 1
				_17.TextScaled = true
				_17.TextColor3 = Color3.fromRGB(255, 255, 255)
				_17.TextStrokeTransparency = 0
				_17.AutoLocalize = false
				_17.RichText = true

				local function _18()
					_17.Text = note
				end

				anvil_follow(_17, _18, anvil_shows[1])
				_17.Parent = screengui
			end
		end

		screengui.Parent = gui
	end

	_11()
end

return nil
