--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 780 8 781 9 782 11 783 12 785 13 786 14 787 15 788 16 789 17 794 11 795 28 796 29 797 30 798 31 799 37 800 40 801 41 802 40 803 79 804 80 805 81 806 80 807 82 808 80 809 83 810 80 811 79 812 87 813 88 814 89 815 88 816 90 817 88 818 91 819 88 820 87 821 95 822 96 823 97 824 96 825 98 826 96 827 99 828 96 829 95 830 104 831 105 832 106 833 105 834 107 835 105 836 108 837 105 838 104 839 112 840 113 843 114 844 113 846 115 847 113 848 116 849 113 850 117 851 113 852 112 853 121 854 122 857 123 858 122 860 124 861 122 862 125 863 122 864 126 865 122 866 121 867 130 868 131 869 132 870 133 872 135 873 133 874 164 875 165 876 166 878 167 881 168 884 169 888 173 889 169 890 186 891 187 892 188 893 187 894 189 895 187 896 190 897 187 898 191 899 187 900 186 901 196 902 197 903 198 904 199 906 201 907 199 908 350 909 352 910 353 913 352 916 544 917 545 918 546 919 548 920 549 924 550 925 549 927 551 928 549 930 552 931 549 932 548 933 556 934 557 938 558 939 557 941 559 942 557 944 560 945 557 946 556 947 564 948 565 949 566 950 567 952 569 953 570 955 572 956 570 957 575 958 576 959 577 962 578 963 577 964 581 965 582 966 583 968 584 970 586 973 589 974 590 975 591 976 592 977 593 978 594 979 595 980 596 981 597 982 598 983 599 989 590 990 599 991 603 992 604 993 605 994 606 996 607 997 608 1001 611 1002 608 1003 614 1004 615 1005 616 1006 617 1008 619 1009 617 1010 622 1011 623 1012 624 1014 626 1015 624 1016 629 1018 630 1019 631 1023 632 1027 633 1029 634 1033 635 1034 636 1035 637 1036 638 1037 639 1038 640 1039 641 1040 642 1041 633 1043 644 1045 645 1049 646 1050 647 1051 648 1052 649 1053 650 1054 651 1055 652 1056 644 1058 654 1064 655 1069 656 1081 657 1095 658 1109 659 1110 660 1111 661 1112 662 1113 663 1114 664 1115 665 1116 666 1117 667 1118 668 1119 669 1123 670 1124 671 1127 672 1129 674 1131 675 1132 676 1135 678 1137 679 1138 680 1141 682 1142 683 1143 684 1144 685 1145 686 1146 687 1147 688 1148 689 1149 690 1150 691 1151 692 1157 682 1158 694 1167 695 1173 694 1174 697 1175 698 1178 654 1179 701 1180 702 1184 703 1188 704 1189 705 1190 706 1191 707 1192 708 1193 709 1194 710 1195 711 1201 701 1203 632 1207 0", {"captain.rivet", 0, "look.rivet", 27, "rules.rivet", 48, "water.rivet", 242, "race.rivet", 338, "screen.rivet", 538, "main.rivet", 714}, debug.info(1, "l") - 11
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
					warn(`slow: the {started} ran {string.format("%.1f", took * 1000)} ms in one go (a frame has 16.7 ms)`)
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
				error(text, 0)
			end
		end
	end
end
local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end
	return n
end
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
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
	rivet_set(), -- stage
	rivet_set(), -- hull
	rivet_set(), -- fittings
	rivet_set(), -- Captain.coins
	rivet_set(), -- Captain.races
	rivet_set(), -- Captain.wins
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
local Fitting_Lantern = table.freeze({"Lantern"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_show_stage = rivet_remotes:WaitForChild("show_stage")
local remote_launch = rivet_remotes:WaitForChild("launch")
local rivet_pack, rivet_unpack = {}, {}
do
	local out, room = buffer.create(256), 256
	local function grow(need: number)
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
	local function uint(at: number, n: number): number
		while n >= 128 do
			buffer.writeu8(out, at, n % 128 + 128)
			n //= 128
			at += 1
		end
		buffer.writeu8(out, at, n)
		return at + 1
	end
	-- An int: zigzag, so a small negative int is small too, then as a count.
	-- Past 2^52 either way, eight bytes no count starts with, then the f64.
	local function int(at: number, n: number): number
		if n >= 0 then
			if n < 64 then
				buffer.writeu8(out, at, n + n)
				return at + 1
			elseif n < 4503599627370496 then
				return uint(at, n + n)
			end
		elseif n >= -64 then
			buffer.writeu8(out, at, -n - n - 1)
			return at + 1
		elseif n > -4503599627370496 then
			return uint(at, -n - n - 1)
		end
		buffer.writeu32(out, at, 0x80808080)
		buffer.writeu32(out, at + 4, 0x80808080)
		buffer.writef64(out, at + 8, n)
		return at + 16
	end
	local function str(at: number, s: string): number
		local n = #s
		if at + n + 8 > room then
			grow(at + n + 8)
		end
		at = uint(at, n)
		buffer.writestring(out, at, s, n)
		return at + n
	end
	-- A count at `at`, and where the next value starts; nil past the end, or
	-- when all eight bytes go on.
	local function readuint(b: buffer, at: number, len: number): (number?, number)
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
	local function readint(b: buffer, at: number, len: number): (number?, number)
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
	local cases_Stage = {Entries = 0, Racing = 1, Finished = 2}
	local names_Stage = {"Entries", "Racing", "Finished"}
	local cases_Hull = {Raft = 0, Sloop = 1, Clipper = 2}
	local names_Hull = {"Raft", "Sloop", "Clipper"}
	local cases_Fitting = {Sail = 0, Oars = 1, Flag = 2, Lantern = 3}
	local names_Fitting = {"Sail", "Oars", "Flag", "Lantern"}
	function rivet_unpack.show_stage(b, x)
		local len, at = buffer.len(b), 0
		local c1 = names_Stage[buffer.readu8(b, at) + 1]
		at += 1
		local a1
		if c1 == "Entries" then
			local v2
			v2, at = readint(b, at, len)
			local v3
			v3, at = readint(b, at, len)
			local v4
			v4, at = readint(b, at, len)
			a1 = {"Entries", v2, v3, v4}
		elseif c1 == "Racing" then
			local v5
			v5, at = readint(b, at, len)
			local v6
			v6, at = readint(b, at, len)
			local v7
			v7, at = readint(b, at, len)
			local v8
			v8, at = readint(b, at, len)
			a1 = {"Racing", v5, v6, v7, v8}
		else
			local v9
			local t10 = buffer.readu8(b, at)
			at += 1
			if t10 == 1 then
				local n12
				n12, at = readuint(b, at, len)
				local v11 = buffer.readstring(b, at, n12)
				at += n12
				v9 = v11
			end
			local v13
			v13, at = readint(b, at, len)
			a1 = {"Finished", v9, v13}
		end
		return a1
	end
	function rivet_pack.launch(a1)
		local at = 0
		if a1.name == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a1.name)
		end
		if at + 1 > room then
			grow(at + 1)
		end
		buffer.writeu8(out, at, cases_Hull[a1.hull])
		at += 1
		local l1 = a1.fittings
		if at + 8 > room then
			grow(at + 8)
		end
		at = uint(at, #l1)
		for i2 = 1, #l1 do
			local v3 = l1[i2]
			if at + 17 > room then
				grow(at + 17)
			end
			local c4 = v3[1]
			buffer.writeu8(out, at, cases_Fitting[c4])
			at += 1
			if c4 == "Sail" then
				at = int(at, v3[2])
			elseif c4 == "Oars" then
				at = int(at, v3[2])
			elseif c4 == "Flag" then
				buffer.writef32(out, at + 0, v3[2].R)
				buffer.writef32(out, at + 4, v3[2].G)
				buffer.writef32(out, at + 8, v3[2].B)
				at += 12
			end
		end
		return taken(at)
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
local Captain = rivet_mine("Captain", function()
	return {coins = 60, races = 0, wins = 0}
end, {
	{"coins", "int", nil},
	{"races", "int", nil},
	{"wins", "int", nil},
}, rivet_shows[5], rivet_shows[6], rivet_shows[7])
local note: string = ""
local notes: number = 0
@native local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes
	task.delay(5, rivet_thread("`after` at captain.rivet:15", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end
remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local PANEL: Color3 = Color3.fromRGB(24, 34, 48)
local LIGHT: Color3 = Color3.fromRGB(236, 240, 244)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(110, 118, 128)
local PICKED: Color3 = Color3.fromRGB(90, 170, 120)
local function flag_colors()
	return {Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 120, 220), Color3.fromRGB(240, 200, 60), Color3.fromRGB(60, 180, 90), Color3.fromRGB(150, 70, 200)}
end
local function hull_name(hull: string)
	if hull == "Raft" then
		return "Raft"
	elseif hull == "Sloop" then
		return "Sloop"
	else
		return "Clipper"
	end
end
local function slots(hull: string)
	if hull == "Raft" then
		return 3
	elseif hull == "Sloop" then
		return 5
	else
		return 7
	end
end
local function hull_cost(hull: string)
	if hull == "Raft" then
		return 0
	elseif hull == "Sloop" then
		return 20
	else
		return 60
	end
end
local function hull_speed(hull: string)
	if hull == "Raft" then
		return 2
	elseif hull == "Sloop" then
		return 3
	else
		return 4
	end
end
@native local function fitting_name(fitting: {any})
	local _1 = fitting[1]
	if _1 == "Sail" then
		local height = fitting[2]
		return `Sail {height}`
	elseif _1 == "Oars" then
		local pairs = fitting[2]
		return `Oars {pairs}`
	elseif _1 == "Flag" then
		return "Flag"
	else
		return "Lantern"
	end
end
@native local function fitting_cost(fitting: {any})
	local _2 = fitting[1]
	if _2 == "Sail" then
		local height = fitting[2]
		return 8 * height
	elseif _2 == "Oars" then
		local pairs = fitting[2]
		return 12 * pairs
	elseif _2 == "Flag" then
		return 3
	else
		return 5
	end
end
@native local function cost(design: {any})
	local sum: number = hull_cost(design.hull)
	for _, fitting: {any} in design.fittings do
		sum = sum + fitting_cost(fitting)
	end
	return sum
end
@native local function speed(design: {any}, wind: number)
	local push: number = hull_speed(design.hull)
	local design_fittings_: {any} = design.fittings
	for _, fitting: {any} in design_fittings_ do
		local _3 = fitting[1]
		if _3 == "Sail" then
			local height = fitting[2]
			push += 1.5 * height * wind
		elseif _3 == "Oars" then
			local pairs = fitting[2]
			push += 2.5 * pairs
		else
		end
	end
	return push / (1 + 0.1 * #design_fittings_)
end
local function wind_name(wind: number)
	if wind == 0 then
		return "Calm"
	elseif wind == 1 then
		return "Light wind"
	elseif wind == 2 then
		return "Fresh wind"
	else
		return "Gale"
	end
end
@native local function without_last(list: {any})
	local kept: {any} = {}
	for i = 1, #list - 1 do
		table.insert(kept, list[i] or rivet_past_end(list, i))
	end
	return kept
end
local stage: {any} = {"Entries", 1, 25, 0}
local function show_stage(now: {any})
	stage = now
	rivet_show(rivet_shows[2])
end
remote_show_stage.OnClientEvent:Connect(rivet_thread("remote `show_stage`", function(...)
	show_stage(rivet_unpack.show_stage(...))
end, true))
local hull: string = "Sloop"
local fittings: {any} = {}
local flag_at: number = 1
local function wind_now()
	local _4 = stage
	local _5 = _4[1]
	if _5 == "Entries" then
		local wind = _4[2]
		return wind
	elseif _5 == "Racing" then
		local wind = _4[2]
		return wind
	else
		local wind = _4[3]
		return wind
	end
end
local function stage_text()
	local _6 = stage
	local _7 = _6[1]
	if _7 == "Entries" then
		local wind, closes_in, boats = _6[2], _6[3], _6[4]
		return `{wind_name(wind)}. The dock takes boats for {closes_in} s more: {boats} in`
	elseif _7 == "Racing" then
		local wind, seconds, finished, boats = _6[2], _6[3], _6[4], _6[5]
		return `{wind_name(wind)}. Racing, {seconds} s: {finished} of {boats} home`
	else
		local winner_ = _6[2]
		return if winner_ ~= nil then `{winner_} wins!` else "Nobody finished"
	end
end
@native local function design_text()
	local parts: string = ""
	for _, fitting: {any} in fittings do
		parts = if parts == "" then fitting_name(fitting) else `{parts}, {fitting_name(fitting)}`
	end
	if parts == "" then
		parts = "bare"
	end
	return `{hull_name(hull)}: {parts}`
end
local function sums_text()
	local design: {any} = {name = nil, hull = hull, fittings = fittings}
	local _8 = math.round(speed(design, wind_now()) * 10)
	if _8 * 0 ~= 0 then rivet_whole("math.round") end
	local knots: number = _8 / 10
	return `{#fittings} of {slots(hull)} slots    {cost(design)} coins    {knots} studs a second in this wind`
end
local function add(fitting: {any})
	if #fittings >= slots(hull) then
		note = `A {hull_name(hull)} holds {slots(hull)} fittings`
		rivet_show(rivet_shows[1])
		return
	end
	table.insert(fittings, fitting)
	rivet_show(rivet_shows[4])
end
local function chip(text: string, column: number, row: number, color: Color3)
	local textbutton = Instance.new("TextButton")
	textbutton.Text = text
	textbutton.Position = UDim2.new(0, 12 + column * 86, 0, row)
	textbutton.Size = UDim2.new(0, 80, 0, 32)
	textbutton.BackgroundColor3 = color
	textbutton.TextColor3 = LIGHT
	textbutton.TextScaled = true
	textbutton.Font = Enum.Font.BuilderSansBold
	do
		do
			local _9 = Instance.new("UICorner")
			_9.CornerRadius = UDim.new(0, 6)
			_9.Parent = textbutton
		end
	end
	return textbutton
end
local function hull_chip(kind: string, column: number)
	local button = chip(`{hull_name(kind)} {hull_cost(kind)}`, column, 92, if hull == kind then PICKED else GREY)
	button.Activated:Connect(rivet_thread("`on` at screen.rivet:67", @native function()
		hull = kind
		rivet_show(rivet_shows[3])
		while #fittings > slots(kind) do
			fittings = without_last(fittings)
			rivet_show(rivet_shows[4])
		end
	end, true))
	return button
end
local function fitting_chip(fitting: {any}, column: number, row: number)
	local button = chip(fitting_name(fitting), column, row, GREY)
	button.Activated:Connect(rivet_thread("`on` at screen.rivet:78", function()
		add(fitting)
	end, true))
	return button
end
local function named(text: string)
	if text == "" then
		return nil
	end
	return text
end
do
	local function _10()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:93")
		if gui == nil then
			return
		end
		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Regatta"
		screengui.ResetOnSpawn = false
		do
			do
				local _11 = Instance.new("TextLabel")
				local function _12()
					return `{Captain.record.coins} coins    {Captain.record.wins} wins in {Captain.record.races} races`
				end
				rivet_follow(_11, "Text", _12, rivet_shows[5], rivet_shows[6], rivet_shows[7])
				_11.Position = UDim2.new(0, 16, 0, 16)
				_11.Size = UDim2.new(0, 420, 0, 30)
				_11.BackgroundTransparency = 1
				_11.TextColor3 = GOLD
				_11.TextStrokeTransparency = 0.4
				_11.TextScaled = true
				_11.TextXAlignment = Enum.TextXAlignment.Left
				_11.Font = Enum.Font.BuilderSansBold
				_11.Parent = screengui
			end
			do
				local _13 = Instance.new("TextLabel")
				local function _14()
					return stage_text()
				end
				rivet_follow(_13, "Text", _14, rivet_shows[2])
				_13.Position = UDim2.new(0, 16, 0, 48)
				_13.Size = UDim2.new(0, 520, 0, 24)
				_13.BackgroundTransparency = 1
				_13.TextColor3 = LIGHT
				_13.TextStrokeTransparency = 0.5
				_13.TextScaled = true
				_13.TextXAlignment = Enum.TextXAlignment.Left
				_13.Parent = screengui
			end
			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0, 16, 1, -330)
			frame.Size = UDim2.new(0, 360, 0, 314)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.1
			do
				do
					local _15 = Instance.new("UICorner")
					_15.CornerRadius = UDim.new(0, 10)
					_15.Parent = frame
				end
				do
					local _16 = Instance.new("TextLabel")
					_16.Text = "Draw your boat"
					_16.Position = UDim2.new(0, 12, 0, 8)
					_16.Size = UDim2.new(1, -24, 0, 26)
					_16.BackgroundTransparency = 1
					_16.TextColor3 = GOLD
					_16.TextScaled = true
					_16.TextXAlignment = Enum.TextXAlignment.Left
					_16.Font = Enum.Font.BuilderSansBold
					_16.Parent = frame
				end
				do
					local _17 = Instance.new("TextLabel")
					local function _18()
						return design_text()
					end
					rivet_follow(_17, "Text", _18, rivet_shows[3], rivet_shows[4])
					_17.Position = UDim2.new(0, 12, 0, 38)
					_17.Size = UDim2.new(1, -24, 0, 22)
					_17.BackgroundTransparency = 1
					_17.TextColor3 = LIGHT
					_17.TextScaled = true
					_17.TextXAlignment = Enum.TextXAlignment.Left
					_17.Parent = frame
				end
				do
					local _19 = Instance.new("TextLabel")
					local function _20()
						return sums_text()
					end
					rivet_follow(_19, "Text", _20, rivet_shows[2], rivet_shows[3], rivet_shows[4])
					_19.Position = UDim2.new(0, 12, 0, 62)
					_19.Size = UDim2.new(1, -24, 0, 18)
					_19.BackgroundTransparency = 1
					_19.TextColor3 = LIGHT
					_19.TextScaled = true
					_19.TextXAlignment = Enum.TextXAlignment.Left
					_19.Parent = frame
				end
				hull_chip("Raft", 0).Parent = frame
				hull_chip("Sloop", 1).Parent = frame
				hull_chip("Clipper", 2).Parent = frame
				fitting_chip({"Sail", 1}, 0, 132).Parent = frame
				fitting_chip({"Sail", 2}, 1, 132).Parent = frame
				fitting_chip({"Sail", 3}, 2, 132).Parent = frame
				fitting_chip(Fitting_Lantern, 3, 132).Parent = frame
				fitting_chip({"Oars", 1}, 0, 170).Parent = frame
				fitting_chip({"Oars", 2}, 1, 170).Parent = frame
				fitting_chip({"Oars", 3}, 2, 170).Parent = frame
				local _21 = flag_colors()
				local _22 = flag_at
				local flag = chip("Flag", 3, 170, _21[_22] or rivet_past_end(_21, _22))
				flag.Parent = frame
				flag.Activated:Connect(rivet_thread("`on` at screen.rivet:132", function()
					local _23 = flag_colors()
					local _24 = flag_at
					add({"Flag", _23[_24] or rivet_past_end(_23, _24)})
					flag_at = flag_at % rivet_nonzero(#flag_colors(), "%") + 1
				end, true))
				local undo = chip("Undo", 0, 208, GREY)
				undo.Parent = frame
				undo.Activated:Connect(rivet_thread("`on` at screen.rivet:137", function()
					fittings = without_last(fittings)
					rivet_show(rivet_shows[4])
				end, true))
				local clear = chip("Clear", 1, 208, GREY)
				clear.Parent = frame
				clear.Activated:Connect(rivet_thread("`on` at screen.rivet:141", function()
					fittings = {}
					rivet_show(rivet_shows[4])
				end, true))
				local name = Instance.new("TextBox")
				name.PlaceholderText = "Name your boat"
				name.Text = ""
				name.ClearTextOnFocus = false
				name.Position = UDim2.new(0, 184, 0, 208)
				name.Size = UDim2.new(0, 164, 0, 32)
				name.BackgroundColor3 = LIGHT
				name.TextColor3 = PANEL
				name.TextScaled = true
				do
					do
						local _25 = Instance.new("UICorner")
						_25.CornerRadius = UDim.new(0, 6)
						_25.Parent = name
					end
				end
				name.Parent = frame
				local go = Instance.new("TextButton")
				go.Text = "Launch"
				go.Position = UDim2.new(0, 12, 0, 252)
				go.Size = UDim2.new(1, -24, 0, 48)
				go.BackgroundColor3 = GOLD
				go.TextColor3 = PANEL
				go.TextScaled = true
				go.Font = Enum.Font.BuilderSansBold
				do
					do
						local _26 = Instance.new("UICorner")
						_26.CornerRadius = UDim.new(0, 8)
						_26.Parent = go
					end
				end
				go.Parent = frame
				go.Activated:Connect(rivet_thread("`on` at screen.rivet:159", function()
					remote_launch:FireServer(rivet_pack.launch({name = named(name.Text), hull = hull, fittings = fittings}))
				end, true))
			end
			frame.Parent = screengui
			local textlabel = Instance.new("TextLabel")
			local function _27()
				return note
			end
			rivet_follow(textlabel, "Text", _27, rivet_shows[1])
			local function _28()
				return note ~= ""
			end
			rivet_follow(textlabel, "Visible", _28, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -260, 1, -120)
			textlabel.Size = UDim2.new(0, 520, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			do
				do
					local _29 = Instance.new("UICorner")
					_29.CornerRadius = UDim.new(0, 8)
					_29.Parent = textlabel
				end
			end
			textlabel.Parent = screengui
		end
		screengui.Parent = gui
	end
	_10()
end
return nil
