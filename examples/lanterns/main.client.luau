--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 869 234 879 59 891 12 892 19 893 20 894 19 895 21 896 19 897 22 898 19 899 23 900 19 901 12 904 29 905 30 906 29 907 31 908 29 909 32 910 29 911 12 913 122 914 123 915 122 917 216 918 217 920 219 921 220 923 221 924 222 926 224 927 225 928 226 934 219 935 263 936 264 937 265 938 266 940 271 941 272 942 273 943 272 944 274 945 272 946 275 947 272 948 276 949 272 950 271 952 577 953 578 955 580 956 581 957 580 958 582 965 583 966 582 967 585 968 582 969 587 970 582 971 580 972 578 974 591 975 592 977 593 982 594 983 595 984 596 986 597 995 598 996 599 997 600 999 601 1000 602 1007 605 1008 606 1013 609 1014 606 1016 612 1018 613 1019 614 1025 616 1030 618 1033 619 1038 620 1039 621 1040 622 1041 623 1042 624 1043 625 1044 626 1045 627 1046 618 1049 630 1051 631 1052 632 1053 633 1054 634 1055 635 1056 636 1057 637 1058 638 1059 630 1062 642 1063 643 1064 644 1065 645 1066 646 1068 647 1069 648 1075 650 1076 651 1077 652 1078 653 1079 654 1080 655 1081 656 1082 657 1083 658 1085 659 1086 660 1093 650 1094 663 1095 664 1096 665 1097 666 1099 667 1108 668 1109 669 1110 670 1112 671 1113 672 1120 663 1122 675 1123 676 1124 677 1127 680 1128 681 1129 682 1130 683 1132 684 1133 685 1134 686 1135 687 1136 688 1139 680 1142 642 1143 692 1145 693 1151 694 1156 695 1157 696 1158 697 1159 698 1160 699 1161 700 1163 701 1164 702 1171 692 1174 616 1180 0", {"rules.rivet", 0, "rivet/note.rivet", 215, "keeper.rivet", 229, "look.rivet", 260, "meadow.rivet", 278, "lanterns.rivet", 384, "screen.rivet", 570, "main.rivet", 705}, debug.info(1, "l") - 9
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

local rivet_scope: { any }? = nil

type RivetSet = {
	list: { (any?, string?) -> () },
	live: { [(any?, string?) -> ()]: boolean },
	dead: number,
	one: ((any?, string?) -> ())?,
}

local function rivet_set(): RivetSet
	return { list = {}, live = {}, dead = 0, one = nil }
end

local function rivet_show_each(set: RivetSet, item: any?, field: string?)
	local list, live = set.list, set.live

	for j = 1, #list do
		local show = list[j]

		if live[show] then
			show(item, field)
		end
	end
end

-- Small enough that Luau writes it in place at -O2.
local function rivet_show(set: RivetSet, item: any?, field: string?)
	local one = set.one

	if one ~= nil then
		one(item, field)
	else
		rivet_show_each(set, item, field)
	end
end

-- What follows several of the changes runs once.
local function rivet_show_sets(item: any?, field: string?, ...: RivetSet)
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
local function rivet_join(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		set.one = if #set.list - set.dead == 1 then show else nil
	end
end

local function rivet_leave(sets: { RivetSet }, show: (any?, string?) -> ())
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

local function rivet_follow(instance: Instance, show: () -> (), ...: RivetSet)
	show()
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

		rivet_show_sets(nil, nil, table.unpack(shows))
	end)

	return mine
end

local Keeper = rivet_mine("Keeper", function()
	return {sparks = 20, hues = {[0] = true}, hue = 0, lit = 0, released = 0}
end, {
	{"sparks", "int", nil},
	{"hues", {key = {cases = {"Gold", "Rose", "Jade", "Sky"}}, map = "bool"}, nil},
	{"hue", {cases = {"Gold", "Rose", "Jade", "Sky"}}, nil},
	{"lit", "int", nil},
	{"released", "int", nil},
}, rivet_shows[2], rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7])

local function rivet_show_Hue(value: number)
	if value == 0 then
		return "Gold"
	elseif value == 1 then
		return "Rose"
	elseif value == 2 then
		return "Jade"
	else
		return "Sky"
	end
end

local function Hue_price(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 20
	elseif self == 2 then
		return 40
	else
		return 80
	end
end

local function Hue_needs(self: number)
	if self == 0 or self == 1 then
		return 0
	elseif self == 2 then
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

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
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
		return `{rivet_show_Hue(hue)} *`
	else
		local _1 = keeper.hues[hue]

		if _1 == nil then
			_1 = false
		end

		if _1 then
			return `{rivet_show_Hue(hue)}`
		elseif keeper.released < Hue_needs(hue) then
			return `{rivet_show_Hue(hue)}: {Hue_needs(hue)} lanterns`
		else
			return `{rivet_show_Hue(hue)}: {Hue_price(hue)}`
		end
	end
end

local function hue_button(hue: number, x: number)
	local button = Instance.new("TextButton")

	local function _2()
		button.Text = hue_text(hue)
	end

	rivet_follow(button, _2, rivet_shows[2], rivet_shows[3], rivet_shows[5], rivet_shows[7])
	button.Position = UDim2.new(x, 4, 0, 0)
	button.Size = UDim2.new(0.25, -8, 1, 0)
	button.BackgroundColor3 = hue_color(hue)

	local function _3()
		if Keeper.record.hue == hue then
			button.BackgroundTransparency = 0
		else
			button.BackgroundTransparency = 0.45
		end
	end

	rivet_follow(button, _3, rivet_shows[2])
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

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:35", function()
		local _5 = buffer.create(1)
		buffer.writeu8(_5, 0, hue)
		remote_pick_hue:FireServer(_5)
	end, true))

	return button
end

do
	local function _6()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:44")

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
					_7.Text = `{Keeper.record.sparks} sparks    {glow_title(Keeper.record.lit)}: {Keeper.record.lit} lit`
				end

				rivet_follow(_7, _8, rivet_shows[4], rivet_shows[6])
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
					if Keeper.record.sparks >= 10 then
						send.BackgroundColor3 = GOLD
					else
						send.BackgroundColor3 = GREY
					end
				end

				rivet_follow(send, _12, rivet_shows[6])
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

				send.Activated:Connect(rivet_thread("`on` at screen.rivet:105", function()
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
				textlabel.Text = note
			end

			rivet_follow(textlabel, _14, rivet_shows[1])

			local function _15()
				textlabel.Visible = note ~= ""
			end

			rivet_follow(textlabel, _15, rivet_shows[1])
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

return {
	["rules"] = {
		glow_title = glow_title,
		Hue = {
			Gold = 0,
			Rose = 1,
			Jade = 2,
			Sky = 3,
			price = Hue_price,
			needs = Hue_needs,
		},
		WishError = {
			Empty = 0,
			TooLong = 1,
			TooPoor = 2,
			TooSoon = 3,
		},
		BuyError = {
			Locked = 0,
			TooPoor = 1,
		},
		LightError = {
			Own = 0,
			Already = 1,
		},
	},
	["look"] = {
		hue_color = hue_color,
	},
	["meadow"] = {},
}
