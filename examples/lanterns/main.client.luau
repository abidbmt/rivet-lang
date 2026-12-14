--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 907 228 917 68 918 69 919 70 920 69 921 71 922 69 923 72 924 69 925 73 926 69 927 68 929 77 930 78 931 79 932 78 933 80 934 78 935 81 936 78 937 82 938 78 939 77 941 87 942 88 943 89 944 88 945 90 946 88 947 91 948 88 949 87 951 131 952 132 953 131 955 236 956 237 958 239 959 240 961 241 962 242 964 244 965 245 966 246 972 239 973 276 974 277 975 278 976 279 978 284 979 285 980 286 981 285 982 287 983 285 984 288 985 285 986 289 987 285 988 284 990 588 991 589 993 591 994 592 995 591 996 593 1003 594 1004 593 1005 596 1006 593 1007 598 1008 593 1009 591 1010 589 1012 602 1013 603 1015 604 1020 605 1021 606 1022 607 1024 608 1029 609 1030 610 1031 611 1033 612 1034 613 1041 616 1042 617 1045 620 1046 617 1048 623 1050 624 1051 625 1057 627 1062 629 1065 630 1070 631 1071 632 1072 633 1073 634 1074 635 1075 636 1076 637 1077 638 1078 629 1081 641 1083 642 1084 643 1085 644 1086 645 1087 646 1088 647 1089 648 1090 649 1091 641 1094 653 1095 654 1096 655 1097 656 1098 657 1100 658 1101 659 1107 661 1108 662 1109 663 1110 664 1111 665 1112 666 1113 667 1114 668 1115 669 1117 670 1118 671 1125 661 1126 674 1127 675 1128 676 1129 677 1131 678 1136 679 1137 680 1138 681 1140 682 1141 683 1148 674 1150 686 1151 687 1152 688 1155 691 1156 692 1157 693 1158 694 1160 695 1161 696 1162 697 1163 698 1164 699 1167 691 1170 653 1171 703 1173 704 1179 705 1184 706 1185 707 1186 708 1187 709 1188 710 1189 711 1191 712 1192 713 1199 703 1202 627 1208 0", {"rules.rivet", 0, "keeper.rivet", 224, "look.rivet", 272, "meadow.rivet", 291, "lanterns.rivet", 397, "screen.rivet", 582, "main.rivet", 716}, debug.info(1, "l") - 9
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

	-- The last remote calls the server heard, for a stop to name: who sent
	-- what, in order. `how` says how to write each value: an Instance by its
	-- place, an enum's case, a string in quotes.
	local heard, at, hearing = {}, 0, setmetatable({}, { __mode = "k" })

	function rivet_heard(player: Player, name: string, how: string, ...: any)
		local call = { os.clock(), player, name, how, table.pack(...) }
		at = at % 12 + 1
		heard[at] = call
		hearing[coroutine.running()] = call
	end

	local function said(v: any, how: string): string
		if v == nil then
			return "nil"
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "e" then
			return `.{v}`
		elseif how == "s" then
			return string.format("%q", v)
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		end

		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end

	local function call_text(call: { any }): string
		local values = {}

		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end

		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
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
		stopped: ((...any) -> ())?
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
				local this = hearing[coroutine.running()]

				if this ~= nil and string.sub(started, 1, 6) == "remote" then
					text ..= `, sent by {call_text(this)}`
				end

				if at > 0 then
					text ..= "\n  the last calls the server heard, oldest first:"
					local now = os.clock()

					for k = 1, 12 do
						local call = heard[(at + k - 1) % 12 + 1]

						if call ~= nil then
							text ..= `\n    {call_text(call)}, {string.format("%.1f", now - call[1])} s before`
						end
					end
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

	local names_Hue = {"Gold", "Rose", "Jade", "Sky"}

	function rivet_pack.pick_hue(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, if a1 == "Gold" then 0 elseif a1 == "Rose" then 1 elseif a1 == "Jade" then 2 else 3)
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
		return type(raw) == "string" and shape.cases[raw] == true, raw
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
			local key = if shape.key == "int" then tonumber(k) else k
			local key_fits = rivet_decode(shape.key, key)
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
		return true, v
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

			out[tostring(k)] = value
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
	return {sparks = 20, hues = {["Gold"] = true}, hue = "Gold", released = 0, lit = 0}
end, {
	{"sparks", "int", nil},
	{"hues", {key = {cases = {Gold = true, Rose = true, Jade = true, Sky = true}}, map = "bool"}, nil},
	{"hue", {cases = {Gold = true, Rose = true, Jade = true, Sky = true}}, nil},
	{"released", "int", nil},
	{"lit", "int", nil},
}, rivet_shows[2], rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7])

local function hue_name(hue: string)
	if hue == "Gold" then
		return "Gold"
	elseif hue == "Rose" then
		return "Rose"
	elseif hue == "Jade" then
		return "Jade"
	else
		return "Sky"
	end
end

local function hue_price(hue: string)
	if hue == "Gold" then
		return 0
	elseif hue == "Rose" then
		return 20
	elseif hue == "Jade" then
		return 40
	else
		return 80
	end
end

local function hue_needs(hue: string)
	if hue == "Gold" or hue == "Rose" then
		return 0
	elseif hue == "Jade" then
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

local function hue_color(hue: string)
	if hue == "Gold" then
		return Color3.fromRGB(255, 176, 64)
	elseif hue == "Rose" then
		return Color3.fromRGB(255, 110, 140)
	elseif hue == "Jade" then
		return Color3.fromRGB(90, 220, 150)
	else
		return Color3.fromRGB(110, 170, 255)
	end
end

local function hue_text(hue: string)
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

local function hue_button(hue: string, x: number)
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
		remote_pick_hue:FireServer(rivet_pack.pick_hue(hue))
	end, true))

	return button
end

do
	local function _5()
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
				local _6 = Instance.new("TextLabel")

				local function _7()
					return `{Keeper.record.sparks} sparks    {glow_title(Keeper.record.lit)}: {Keeper.record.lit} lit`
				end

				rivet_follow(_6, "Text", _7, rivet_shows[4], rivet_shows[6])
				_6.Position = UDim2.new(0, 16, 0, 16)
				_6.Size = UDim2.new(0, 380, 0, 32)
				_6.BackgroundTransparency = 1
				_6.TextColor3 = GOLD
				_6.TextStrokeTransparency = 0.4
				_6.TextScaled = true
				_6.TextXAlignment = Enum.TextXAlignment.Left
				_6.Font = Enum.Font.BuilderSansBold
				_6.Parent = screengui
			end

			do
				local _8 = Instance.new("TextLabel")
				_8.Text = "Walk into sparks to gather them. Click a lantern in the sky to light it"
				_8.Position = UDim2.new(0, 16, 0, 50)
				_8.Size = UDim2.new(0, 480, 0, 22)
				_8.BackgroundTransparency = 1
				_8.TextColor3 = LIGHT
				_8.TextStrokeTransparency = 0.6
				_8.TextScaled = true
				_8.TextXAlignment = Enum.TextXAlignment.Left
				_8.Parent = screengui
			end

			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0.5, -280, 1, -150)
			frame.Size = UDim2.new(0, 560, 0, 134)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.15

			do
				do
					local _9 = Instance.new("UICorner")
					_9.CornerRadius = UDim.new(0, 12)
					_9.Parent = frame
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
						local _10 = Instance.new("UICorner")
						_10.CornerRadius = UDim.new(0, 8)
						_10.Parent = wish
					end
				end

				wish.Parent = frame
				local send = Instance.new("TextButton")
				send.Text = `Release: {10}`
				send.Position = UDim2.new(1, -164, 0, 12)
				send.Size = UDim2.new(0, 152, 0, 50)

				local function _11()
					return if Keeper.record.sparks >= 10 then GOLD else GREY
				end

				rivet_follow(send, "BackgroundColor3", _11, rivet_shows[6])
				send.TextColor3 = PANEL
				send.TextScaled = true
				send.Font = Enum.Font.BuilderSansBold

				do
					do
						local _12 = Instance.new("UICorner")
						_12.CornerRadius = UDim.new(0, 8)
						_12.Parent = send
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
					hue_button("Gold", 0).Parent = frame_
					hue_button("Rose", 0.25).Parent = frame_
					hue_button("Jade", 0.5).Parent = frame_
					hue_button("Sky", 0.75).Parent = frame_
				end

				frame_.Parent = frame
			end

			frame.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _13()
				return note
			end

			rivet_follow(textlabel, "Text", _13, rivet_shows[1])

			local function _14()
				return note ~= ""
			end

			rivet_follow(textlabel, "Visible", _14, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -280, 1, -196)
			textlabel.Size = UDim2.new(0, 560, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true

			do
				do
					local _15 = Instance.new("UICorner")
					_15.CornerRadius = UDim.new(0, 8)
					_15.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_5()
end

return nil
