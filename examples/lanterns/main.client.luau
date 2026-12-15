--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 850 228 860 68 861 69 862 70 863 69 864 71 865 69 866 72 867 69 868 73 869 69 870 68 872 77 873 78 874 79 875 78 876 80 877 78 878 81 879 78 880 82 881 78 882 77 884 87 885 88 886 89 887 88 888 90 889 88 890 91 891 88 892 87 894 131 895 132 896 131 898 236 899 237 901 239 902 240 904 241 905 242 907 244 908 245 909 246 915 239 916 275 917 276 918 277 919 278 921 283 922 284 923 285 924 284 925 286 926 284 927 287 928 284 929 288 930 284 931 283 933 587 934 588 936 590 937 591 938 590 939 592 946 593 947 592 948 595 949 592 950 597 951 592 952 590 953 588 955 601 956 602 958 603 963 604 964 605 965 606 967 607 972 608 973 609 974 610 976 611 977 612 984 615 985 616 990 619 991 616 993 622 995 623 996 624 1002 626 1007 628 1010 629 1015 630 1016 631 1017 632 1018 633 1019 634 1020 635 1021 636 1022 637 1023 628 1026 640 1028 641 1029 642 1030 643 1031 644 1032 645 1033 646 1034 647 1035 648 1036 640 1039 652 1040 653 1041 654 1042 655 1043 656 1045 657 1046 658 1052 660 1053 661 1054 662 1055 663 1056 664 1057 665 1058 666 1059 667 1060 668 1062 669 1063 670 1070 660 1071 673 1072 674 1073 675 1074 676 1076 677 1081 678 1082 679 1083 680 1085 681 1086 682 1093 673 1095 685 1096 686 1097 687 1100 690 1101 691 1102 692 1103 693 1105 694 1106 695 1107 696 1108 697 1109 698 1112 690 1115 652 1116 702 1118 703 1124 704 1129 705 1130 706 1131 707 1132 708 1133 709 1134 710 1136 711 1137 712 1144 702 1147 626 1153 0", {"rules.rivet", 0, "keeper.rivet", 224, "look.rivet", 272, "meadow.rivet", 290, "lanterns.rivet", 396, "screen.rivet", 581, "main.rivet", 715}, debug.info(1, "l") - 9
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

local rivet_scope: { () -> () }? = nil
type RivetSet = { list: { () -> () }, live: { [() -> ()]: boolean }, dead: number }

local function rivet_set(): RivetSet
	return { list = {}, live = {}, dead = 0 }
end

local function rivet_show(...: RivetSet)
	local n = select("#", ...)

	if n == 1 then
		local set = ...
		local list, live = set.list, set.live

		for j = 1, #list do
			local show = list[j]

			if live[show] then
				show()
			end
		end

		return
	end

	-- What follows several of the changes runs once.
	local ran = {}

	for i = 1, n do
		local set = select(i, ...)
		local list, live = set.list, set.live

		for j = 1, #list do
			local show = list[j]

			if live[show] and not ran[show] then
				ran[show] = true
				show()
			end
		end
	end
end

local function rivet_join(sets: { RivetSet }, show: () -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
	end
end

local function rivet_leave(sets: { RivetSet }, show: () -> ())
	for _, set in sets do
		if set.live[show] then
			set.live[show] = nil
			set.dead += 1

			if set.dead > 16 and set.dead * 2 > #set.list then
				local list = {}

				for _, f in set.list do
					if set.live[f] then
						table.insert(list, f)
					end
				end

				set.list = list
				set.dead = 0
			end
		end
	end
end

local function rivet_follow(instance: Instance, property: string, value: () -> any, ...: RivetSet)
	(instance :: any)[property] = value()

	local function show()
		(instance :: any)[property] = value()
	end

	local sets = { ... }
	rivet_join(sets, show)

	local function stop()
		rivet_leave(sets, show)
	end

	-- A block that takes its Instance away stops it at once: Destroying may
	-- come later, after a change it can no longer read.
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, instance)
end

local function rivet_remake(owner: Instance, body: () -> (), ...: RivetSet)
	local sets = { ... }
	local made, inner = {}, {}

	local function run()
		local before = {}

		for _, child in owner:GetChildren() do
			before[child] = true
		end

		local outer = rivet_scope
		rivet_scope = inner
		local ok, err = pcall(body)
		rivet_scope = outer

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
		rivet_leave(sets, show)
		clear()
	end

	rivet_join(sets, show)
	run()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, owner)
end

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- Keeper.hue
	rivet_set(), -- Keeper.hues
	rivet_set(), -- Keeper.lit
	rivet_set(), -- Keeper.released
	rivet_set(), -- Keeper.sparks
	rivet_set(), -- the entries of every [Hue: bool]
}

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

local function rivet_lacks(x: Instance, kind: any): string?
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

		local m = rivet_lacks(c, kind[i + 1])

		if m ~= nil then
			return m
		end
	end

	return nil
end

local function rivet_wait_kids(x: Instance?, name: string?, kind: any, at: string): Instance?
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

		return rivet_as_kids(c, kind)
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
			local why = if c == nil then `{x:GetFullName()} has no {name}` else rivet_lacks(c, kind)
			warn(`{at}: still waiting after 5 s: {why}`)
		end
	end)

	local v = coroutine.yield()
	added:Disconnect()
	gone:Disconnect()
	return v
end

local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_pick_hue = rivet_remotes:WaitForChild("pick_hue")
local remote_release = rivet_remotes:WaitForChild("release")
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

	function rivet_pack.pick_hue(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end
end

-- How a data store keeps each kind of value: JSON, so a Vector3 is three
-- numbers and an enum's case is its name. A value that does not fit its
-- shape gives false.
local function rivet_decode(shape: any, raw: any): (boolean, any)
	if type(shape) == "string" then
		if shape == "int" then
			return type(raw) == "number" and raw // 1 == raw and raw * 0 == 0, raw
		elseif shape == "number" then
			return type(raw) == "number" and raw * 0 == 0, raw
		elseif shape == "string" then
			return type(raw) == "string" and utf8.len(raw) ~= nil, raw
		elseif shape == "bool" then
			return type(raw) == "boolean", raw
		end

		local count = if shape == "CFrame" then 12 else 3

		if type(raw) ~= "table" or #raw ~= count then
			return false, nil
		end

		for i = 1, count do
			local n = raw[i]

			if type(n) ~= "number" or n * 0 ~= 0 then
				return false, nil
			end
		end

		if shape == "Vector3" then
			return true, Vector3.new(raw[1], raw[2], raw[3])
		elseif shape == "Color3" then
			return true, Color3.new(raw[1], raw[2], raw[3])
		end

		return true, CFrame.new(table.unpack(raw))
	end

	if shape.cases then
		-- A case is kept by its name, and is its place from 0 in Luau.
		local at = if type(raw) == "string" then table.find(shape.cases, raw) else nil
		return at ~= nil, if at then at - 1 else nil
	elseif shape.maybe then
		if raw == nil then
			return true, nil
		end

		return rivet_decode(shape.maybe, raw)
	elseif type(raw) ~= "table" then
		return false, nil
	elseif shape.list then
		-- An item that does not fit is left out.
		local out = {}

		for _, item in ipairs(raw) do
			local fits, value = rivet_decode(shape.list, item)

			if fits and value ~= nil then
				table.insert(out, value)
			end
		end

		return true, out
	elseif shape.map then
		local out = {}

		for k, item in raw do
			local key_fits, key = rivet_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
			local fits, value = rivet_decode(shape.map, item)

			if key_fits and fits and value ~= nil then
				out[key] = value
			end
		end

		return true, out
	end

	-- A struct: a field that does not fit takes its default, and a struct
	-- missing a field with none does not fit.
	local out = {}

	for _, field in shape.fields do
		local v = raw[field[1]]

		if v == nil and field[4] ~= nil then
			v = raw[field[4]]
		end

		local fits, value = rivet_decode(field[2], v)

		if fits then
			out[field[1]] = value
		elseif field[3] ~= nil then
			out[field[1]] = field[3]()
		else
			return false, nil
		end
	end

	return true, out
end

-- The JSON a data store keeps for a value. A number that is NaN or infinite,
-- or a string that is not UTF-8, gives false: the save leaves it out.
local function rivet_encode(shape: any, v: any): (boolean, any)
	if type(shape) == "string" then
		if shape == "int" or shape == "number" then
			return v * 0 == 0, v
		elseif shape == "string" then
			return utf8.len(v) ~= nil, v
		elseif shape == "bool" then
			return true, v
		end

		local out = if shape == "Vector3" then { v.X, v.Y, v.Z }
			elseif shape == "Color3" then { v.R, v.G, v.B }
			else { v:GetComponents() }

		for _, n in out do
			if n * 0 ~= 0 then
				return false, nil
			end
		end

		return true, out
	end

	if shape.cases then
		return true, shape.cases[v + 1]
	elseif shape.maybe then
		if v == nil then
			return true, nil
		end

		return rivet_encode(shape.maybe, v)
	elseif shape.list then
		local out = {}

		for _, item in v do
			local fits, value = rivet_encode(shape.list, item)

			if not fits then
				return false, nil
			end

			table.insert(out, value)
		end

		return true, out
	elseif shape.map then
		local out = {}

		for k, item in v do
			local fits, value = rivet_encode(shape.map, item)

			if not fits or (shape.key == "string" and utf8.len(k) == nil) then
				return false, nil
			end

			out[if type(shape.key) == "table" then shape.key.cases[k + 1] else tostring(k)] = value
		end

		return true, out
	end

	local out = {}

	for _, field in shape.fields do
		local fits, value = rivet_encode(field[2], v[field[1]])

		if not fits then
			return false, nil
		end

		out[field[1]] = value
	end

	return true, out
end

local function rivet_merge(shape: any, old: any, new: any): any
	if type(shape) ~= "table" or shape.cases then
		return new
	elseif shape.maybe then
		if new == nil then
			return nil
		end

		return rivet_merge(shape.maybe, old, new)
	elseif type(old) ~= "table" or type(new) ~= "table" then
		return new
	elseif shape.list then
		local n = #old

		for i, item in new do
			old[i] = rivet_merge(shape.list, old[i], item)
		end

		for i = #new + 1, n do
			old[i] = nil
		end
	elseif shape.map then
		for k in old do
			if new[k] == nil then
				old[k] = nil
			end
		end

		for k, item in new do
			old[k] = rivet_merge(shape.map, old[k], item)
		end
	else
		for _, field in shape.fields do
			old[field[1]] = rivet_merge(field[2], old[field[1]], new[field[1]])
		end
	end

	return old
end

local function rivet_mine(name: string, fresh: () -> any, fields: { any }, ...: RivetSet)
	local shows = { ... }
	local mine = { record = fresh() }
	local remote = game:GetService("ReplicatedStorage"):WaitForChild("RivetSaved"):WaitForChild(name)

	remote.OnClientEvent:Connect(function(raw)
		if type(raw) ~= "table" then
			return
		end

		local record = mine.record
		local gone = raw["-nil"]

		for _, field in fields do
			local v = raw[field[1]]

			if v == nil and type(gone) == "table" and type(field[2]) == "table" and field[2].maybe
				and table.find(gone, field[1]) then
				record[field[1]] = nil
			elseif v ~= nil then
				local fits, value = rivet_decode(field[2], v)

				if fits then
					record[field[1]] = rivet_merge(field[2], record[field[1]], value)
				end
			end
		end

		rivet_show(table.unpack(shows))
	end)

	return mine
end

local Keeper = rivet_mine("Keeper", function()
	return {sparks = 20, hues = {[0] = true}, hue = 0, released = 0, lit = 0}
end, {
	{"sparks", "int", nil},
	{"hues", {key = {cases = {"Gold", "Rose", "Jade", "Sky"}}, map = "bool"}, nil},
	{"hue", {cases = {"Gold", "Rose", "Jade", "Sky"}}, nil},
	{"released", "int", nil},
	{"lit", "int", nil},
}, rivet_shows[2], rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7])

local function hue_name(hue: number)
	if hue == 0 then
		return "Gold"
	elseif hue == 1 then
		return "Rose"
	elseif hue == 2 then
		return "Jade"
	else
		return "Sky"
	end
end

local function hue_price(hue: number)
	if hue == 0 then
		return 0
	elseif hue == 1 then
		return 20
	elseif hue == 2 then
		return 40
	else
		return 80
	end
end

local function hue_needs(hue: number)
	if hue == 0 or hue == 1 then
		return 0
	elseif hue == 2 then
		return 2
	else
		return 5
	end
end

local function glow_title(lit: number)
	return if lit < 3 then "Ember" else if lit < 10 then "Glow" else if lit < 30 then "Beacon" else "Star"
end

local note: string = ""
local notes: number = 0

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes

	task.delay(5, rivet_thread("`after` at keeper.rivet:20", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local PANEL: Color3 = Color3.fromRGB(24, 26, 44)
local GOLD: Color3 = Color3.fromRGB(255, 196, 92)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 226)
local GREY: Color3 = Color3.fromRGB(86, 88, 104)

local function hue_color(hue: number)
	if hue == 0 then
		return Color3.fromRGB(255, 176, 64)
	elseif hue == 1 then
		return Color3.fromRGB(255, 110, 140)
	elseif hue == 2 then
		return Color3.fromRGB(90, 220, 150)
	else
		return Color3.fromRGB(110, 170, 255)
	end
end

local function hue_text(hue: number)
	local keeper: {any} = Keeper.record

	if keeper.hue == hue then
		return `{hue_name(hue)} *`
	else
		local _1 = keeper.hues[hue]

		if _1 == nil then
			_1 = false
		end

		if _1 then
			return hue_name(hue)
		elseif keeper.released < hue_needs(hue) then
			return `{hue_name(hue)}: {hue_needs(hue)} lanterns`
		else
			return `{hue_name(hue)}: {hue_price(hue)}`
		end
	end
end

local function hue_button(hue: number, x: number)
	local button = Instance.new("TextButton")

	local function _2()
		return hue_text(hue)
	end

	rivet_follow(button, "Text", _2, rivet_shows[2], rivet_shows[3], rivet_shows[5], rivet_shows[7])
	button.Position = UDim2.new(x, 4, 0, 0)
	button.Size = UDim2.new(0.25, -8, 1, 0)
	button.BackgroundColor3 = hue_color(hue)

	local function _3()
		return if Keeper.record.hue == hue then 0 else 0.45
	end

	rivet_follow(button, "BackgroundTransparency", _3, rivet_shows[2])
	button.TextColor3 = PANEL
	button.TextScaled = true
	button.Font = Enum.Font.BuilderSansBold

	do
		do
			local _4 = Instance.new("UICorner")
			_4.CornerRadius = UDim.new(0, 8)
			_4.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:34", function()
		local _5 = buffer.create(1)
		buffer.writeu8(_5, 0, hue)
		remote_pick_hue:FireServer(_5)
	end, true))

	return button
end

do
	local function _6()
		local player = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(player, "PlayerGui", "PlayerGui", "screen.rivet:43")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Lanterns"
		screengui.ResetOnSpawn = false

		do
			do
				local _7 = Instance.new("TextLabel")

				local function _8()
					return `{Keeper.record.sparks} sparks    {glow_title(Keeper.record.lit)}: {Keeper.record.lit} lit`
				end

				rivet_follow(_7, "Text", _8, rivet_shows[4], rivet_shows[6])
				_7.Position = UDim2.new(0, 16, 0, 16)
				_7.Size = UDim2.new(0, 380, 0, 32)
				_7.BackgroundTransparency = 1
				_7.TextColor3 = GOLD
				_7.TextStrokeTransparency = 0.4
				_7.TextScaled = true
				_7.TextXAlignment = Enum.TextXAlignment.Left
				_7.Font = Enum.Font.BuilderSansBold
				_7.Parent = screengui
			end

			do
				local _9 = Instance.new("TextLabel")
				_9.Text = "Walk into sparks to gather them. Click a lantern in the sky to light it"
				_9.Position = UDim2.new(0, 16, 0, 50)
				_9.Size = UDim2.new(0, 480, 0, 22)
				_9.BackgroundTransparency = 1
				_9.TextColor3 = LIGHT
				_9.TextStrokeTransparency = 0.6
				_9.TextScaled = true
				_9.TextXAlignment = Enum.TextXAlignment.Left
				_9.Parent = screengui
			end

			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0.5, -280, 1, -150)
			frame.Size = UDim2.new(0, 560, 0, 134)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.15

			do
				do
					local _10 = Instance.new("UICorner")
					_10.CornerRadius = UDim.new(0, 12)
					_10.Parent = frame
				end

				local wish = Instance.new("TextBox")
				wish.Text = ""
				wish.PlaceholderText = `Write a wish, up to {60} letters`
				wish.ClearTextOnFocus = false
				wish.Position = UDim2.new(0, 12, 0, 12)
				wish.Size = UDim2.new(1, -184, 0, 50)
				wish.BackgroundColor3 = LIGHT
				wish.TextColor3 = PANEL
				wish.TextScaled = true

				do
					do
						local _11 = Instance.new("UICorner")
						_11.CornerRadius = UDim.new(0, 8)
						_11.Parent = wish
					end
				end

				wish.Parent = frame
				local send = Instance.new("TextButton")
				send.Text = `Release: {10}`
				send.Position = UDim2.new(1, -164, 0, 12)
				send.Size = UDim2.new(0, 152, 0, 50)

				local function _12()
					return if Keeper.record.sparks >= 10 then GOLD else GREY
				end

				rivet_follow(send, "BackgroundColor3", _12, rivet_shows[6])
				send.TextColor3 = PANEL
				send.TextScaled = true
				send.Font = Enum.Font.BuilderSansBold

				do
					do
						local _13 = Instance.new("UICorner")
						_13.CornerRadius = UDim.new(0, 8)
						_13.Parent = send
					end
				end

				send.Parent = frame

				send.Activated:Connect(rivet_thread("`on` at screen.rivet:104", function()
					remote_release:FireServer(wish.Text)
					wish.Text = ""
				end, true))

				local frame_ = Instance.new("Frame")
				frame_.Position = UDim2.new(0, 8, 0, 74)
				frame_.Size = UDim2.new(1, -16, 0, 48)
				frame_.BackgroundTransparency = 1

				do
					hue_button(0, 0).Parent = frame_
					hue_button(1, 0.25).Parent = frame_
					hue_button(2, 0.5).Parent = frame_
					hue_button(3, 0.75).Parent = frame_
				end

				frame_.Parent = frame
			end

			frame.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _14()
				return note
			end

			rivet_follow(textlabel, "Text", _14, rivet_shows[1])

			local function _15()
				return note ~= ""
			end

			rivet_follow(textlabel, "Visible", _15, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -280, 1, -196)
			textlabel.Size = UDim2.new(0, 560, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true

			do
				do
					local _16 = Instance.new("UICorner")
					_16.CornerRadius = UDim.new(0, 8)
					_16.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_6()
end

return nil
