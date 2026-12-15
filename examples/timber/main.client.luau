--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread

do
	local map, files, shift = "1 0 1413 446 1414 447 1415 446 1417 479 1418 480 1419 481 1420 482 1421 689 1432 690 1443 692 1445 695 1446 696 1448 697 1450 699 1451 700 1452 701 1458 695 1460 996 1461 997 1462 996 1464 1006 1465 1007 1466 1008 1467 1009 1470 1010 1473 1013 1476 1010 1478 1018 1479 1019 1480 1020 1483 1019 1485 1034 1486 1035 1487 1036 1498 1035 1500 1039 1501 1040 1505 1041 1506 1040 1508 1042 1509 1040 1510 1039 1512 1047 1513 1048 1514 1047 1516 1052 1517 1053 1522 1054 1524 1055 1525 1056 1526 1057 1527 1054 1530 1060 1532 1061 1533 1062 1534 1063 1535 1064 1536 1065 1537 1066 1538 1067 1539 1068 1540 1060 1544 1053 1545 1060 1547 1107 1561 1073 1563 1074 1564 1075 1570 1076 1572 1078 1573 1079 1574 1080 1575 1081 1577 1082 1583 1084 1584 1085 1587 1086 1592 1087 1593 1088 1594 1089 1595 1090 1596 1091 1597 1085 1601 1079 1604 1096 1609 1097 1610 1098 1611 1099 1612 1100 1613 1101 1614 1102 1616 1103 1617 1104 1623 1106 1625 1107 1639 1108 1640 1109 1641 1110 1642 1111 1643 1112 1644 1113 1645 1106 1648 1116 1651 1117 1687 1118 1688 1119 1689 1120 1690 1121 1691 1122 1692 1116 1696 1097 1697 1126 1699 1127 1704 1128 1705 1129 1706 1130 1707 1131 1709 1132 1710 1133 1716 1134 1717 1135 1720 1126 1721 1138 1722 1139 1723 1140 1724 1141 1725 1142 1726 1143 1728 1144 1729 1145 1735 1146 1743 1147 1749 1149 1751 1150 1752 1151 1753 1152 1754 1153 1755 1154 1756 1149 1759 1157 1761 1158 1764 1159 1769 1160 1770 1161 1771 1162 1772 1163 1773 1164 1774 1158 1787 1138 1788 1169 1790 1170 1796 1171 1801 1172 1802 1173 1803 1174 1804 1175 1805 1176 1806 1177 1807 1178 1809 1179 1810 1180 1817 1169 1820 1096 1826 0", {"rivet/players.rivet", 0, "rivet/lives.rivet", 155, "assets.rivet", 372, "rules.rivet", 427, "look.rivet", 472, "forest.rivet", 482, "round.rivet", 659, "rivet/time.rivet", 994, "screen.rivet", 1026, "main.rivet", 1183}, debug.info(1, "l") - 11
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
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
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

local rivet_clock: number? = nil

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

local function rivet_copy(v: any, depth: number): any
	if type(v) ~= "table" then
		return v
	elseif depth > 32 then
		return {}
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_copy(x, depth + 1)
	end

	return out
end

local rivet_row: (any, (any, any, number?) -> (), number?) -> () = nil :: any

local function rivet_made(row: any, instance: Instance)
	if row.made == nil then
		row.made = instance
	elseif row.more == nil then
		row.more = { instance }
	else
		table.insert(row.more, instance)
	end
end

local function rivet_field(row: any, set: (any) -> (), field: string)
	local fields = row.fields

	if fields == nil then
		row.fields = { [field] = set }
	else
		local before = fields[field]

		fields[field] = if before == nil
			then set
			else function(item)
				before(item)
				set(item)
			end
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string, fields: { [string]: boolean }?, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local rows = {}

	-- Each item's row, or false when the item has two.
	local by_item = {}

	-- What a row made goes, with what follows inside it. When its owner was
	-- destroyed, what is still in the owner went with it.
	local function drop(child: Instance, gone: boolean?)
		if gone then
			local at = child.Parent

			if at == nil or at == owner then
				return
			end
		end

		child:Destroy()
	end

	local function clear(r, gone: boolean?)
		for i = 1, #r do
			r[i]()
		end

		if r.made ~= nil then
			drop(r.made, gone)
		end

		if r.more ~= nil then
			for _, child in r.more do
				drop(child, gone)
			end
		end
	end

	local function run(item: any?, field: string?)
		-- One item's field changed: its row's properties that read it are
		-- set again, and the row stays. Anything else runs the whole list.
		if field ~= nil and fields ~= nil and fields[field] then
			local r = by_item[item]

			if r then
				r.item[field] = if flat then item[field] else rivet_copy(item[field], 1)
				local setters = r.fields
				local set = setters and setters[field]

				if set ~= nil then
					set(item)
				end

				return
			end
		end

		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		table.clear(by_item)

		local function keep(r, item)
			by_item[item] = if by_item[item] == nil then r else false
			table.insert(new, r)
		end

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and r.place == place and rivet_same(r.item, item) then
				taken[at] = true
				keep(r, item)
				return
			end

			for i, r in old do
				if not taken[i] and r.place == place and rivet_same(r.item, item) then
					taken[i] = true
					keep(r, item)
					return
				end
			end

			r = { item = if flat then table.clone(item) else rivet_copy(item, 0), place = place }
			local outer = rivet_scope
			rivet_scope = r
			make(item, r, place)
			rivet_scope = outer

			if known ~= nil then
				for _, child in owner:GetChildren() do
					if not known[child] then
						known[child] = true
						rivet_made(r, child)
					end
				end
			end

			keep(r, item)
		end

		-- A stop in a row leaves the list as it was before this run.
		local outer, scope = rivet_row, rivet_scope
		rivet_row = row
		local ok, err = pcall(body)
		rivet_row, rivet_scope = outer, scope
		rows = new

		for i, r in old do
			if not taken[i] then
				clear(r)
			end
		end

		if not ok then
			error(err, 0)
		end
	end

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
		table.clear(by_item)
	end

	rivet_join(sets, run)
	run()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({
		Disconnect = function()
			stop(true)
		end,
	}, owner)
end

local rivet_ticking = false
local rivet_tick_gone: { () -> () } = {}

local function rivet_tick(list: { { any } }, instance: Instance, last: any, ...: any): { number? }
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
		if rivet_ticking then
			table.insert(rivet_tick_gone, stop)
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

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, instance)
	return handle
end

local rivet_tick_runs: { () -> () } = {}

local function rivet_tick_end()
	rivet_ticking = false

	if #rivet_tick_gone > 0 then
		local gone = rivet_tick_gone
		rivet_tick_gone = {}

		for _, stop in gone do
			stop()
		end
	end
end

-- A frame that stopped on an error ends its rows first.
@native local function rivet_tick_all(set: RivetSet)
	rivet_tick_end()
	rivet_ticking = true

	for i = 1, #rivet_tick_runs do
		rivet_tick_runs[i]()
	end

	rivet_tick_end()

	if #set.list > 0 then
		rivet_show(set)
	end
end

local rivet_ticks = { { {}, {}, {} } }

local rivet_shows = {
	rivet_set(), -- round
	rivet_set(), -- board
	rivet_set(), -- note
	rivet_set(), -- Row.logs
	rivet_set(), -- Row.score
	rivet_set(), -- Round.ends
	rivet_set(), -- Round.stage
	rivet_set(), -- Tree.size
	rivet_set(), -- Tree.hits
	rivet_set(), -- UserInputService.PreferredInput
	rivet_set(), -- the clock
}

local rivet_tags = game:GetService("CollectionService")

local function rivet_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end

	i:AddTag(tag)
	return i
end

local function rivet_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end

	return nil
end

local function rivet_tagged(tag: string, class: string): { any }
	local out = {}

	for _, i in rivet_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end

	return out
end

local function rivet_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
					if i:IsA(class) then
						f(i)
					end
				end)
			end

			local seen = setmetatable({}, { __mode = "k" })

			local function run(i)
				if i:IsA(class) and not seen[i] then
					seen[i] = true
					f(i)
				end
			end

			local gone = rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)

			local came = rivet_tags:GetInstanceAddedSignal(tag):Connect(run)

			for _, i in rivet_tags:GetTagged(tag) do
				task.spawn(run, i)
			end

			return {
				Disconnect = function()
					came:Disconnect()
					gone:Disconnect()
				end,
			}
		end,
	}
end

local function rivet_watch_tag(tag: string, class: string, attribute: string?, set: any)
	local seen = setmetatable({}, { __mode = "k" })

	local function watch(i: Instance)
		if not i:IsA(class) then
			return
		end

		if attribute == nil then
			rivet_show(set)
		elseif not seen[i] then
			seen[i] = true

			i:GetAttributeChangedSignal(attribute):Connect(function()
				rivet_show(set)
			end)
		end
	end

	rivet_tags:GetInstanceAddedSignal(tag):Connect(watch)

	if attribute == nil then
		rivet_tags:GetInstanceRemovedSignal(tag):Connect(watch)
	else
		for _, i in rivet_tags:GetTagged(tag) do
			watch(i)
		end
	end
end

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[10]) end)
game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[11]) rivet_clock = nil if not ok then error(message, 0) end end)
rivet_watch_tag("Tree", "Part", "size", rivet_shows[8])
rivet_watch_tag("Tree", "Part", "hits", rivet_shows[9])

local function rivet_Tree_size(i: Instance): any
	local v = i:GetAttribute("size")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1
end

local function rivet_Tree_hits(i: Instance): any
	local v = i:GetAttribute("hits")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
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

local Stage_Chopping = table.freeze({"Chopping"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_synced_round = rivet_remotes:WaitForChild("synced_round")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
local remote_input_Net_chop = rivet_remotes:WaitForChild("input Net.chop")
local remote_input_Net_lift = rivet_remotes:WaitForChild("input Net.lift")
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

	function rivet_unpack.synced_round(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local c2 = buffer.readu8(b, at)
			at += 1
			local v1

			if c2 == 0 then
				v1 = Stage_Chopping
			else
				local v3
				local t4 = buffer.readu8(b, at)
				at += 1

				if t4 == 1 then
					local n6
					n6, at = readuint(b, at, len)
					local v5 = buffer.readstring(b, at, n6)
					at += n6
					v3 = v5
				end

				v1 = {"Resting", v3}
			end

			local v7 = buffer.readf64(b, at)
			a1 = {stage = v1, ends = v7}
		end

		return a1
	end

	@native function rivet_unpack.synced_board(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local n5
				n5, at = readuint(b, at, len)
				local v4 = buffer.readstring(b, at, n5)
				at += n5
				local v6
				v6, at = readint(b, at, len)
				local v7
				v7, at = readint(b, at, len)
				v3 = {name = v4, score = v6, logs = v7}
			end

			a1[i2] = v3
		end

		return a1
	end
end

local rivet_touch_column: Frame? = nil

local function rivet_touch_button(text: string, binding: InputBinding)
	local column = rivet_touch_column

	if column == nil then
		local input = game:GetService("UserInputService")
		local player = game:GetService("Players").LocalPlayer

		local gui = player and player:WaitForChild("PlayerGui", math.huge)

		if gui == nil then
			return
		end

		local screen = Instance.new("ScreenGui")
		screen.Name = "Rivet touch"
		screen.ResetOnSpawn = false

		screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch

		input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch
		end)

		-- A column at the right, above Roblox's jump button, each button
		-- a seventh of the screen's height across.
		column = Instance.new("Frame")
		column.Name = "Buttons"
		column.AnchorPoint = Vector2.new(1, 1)
		column.Position = UDim2.new(1, -16, 0.6, 0)
		column.Size = UDim2.new(0.15, 0, 0.6, 0)
		column.SizeConstraint = Enum.SizeConstraint.RelativeYY
		column.BackgroundTransparency = 1
		local list = Instance.new("UIListLayout")
		list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		list.HorizontalAlignment = Enum.HorizontalAlignment.Right
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0.03, 0)
		list.Parent = column
		column.Parent = screen
		screen.Parent = gui
		rivet_touch_column = column
	end

	local button = Instance.new("TextButton")
	button.Name = text
	button.Text = text
	button.LayoutOrder = -#column:GetChildren()
	button.Size = UDim2.new(1, 0, 1, 0)
	button.BackgroundColor3 = Color3.new(0, 0, 0)
	button.BackgroundTransparency = 0.45
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	local square = Instance.new("UIAspectRatioConstraint")
	square.Parent = button
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = button
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.15, 0)
	pad.PaddingRight = UDim.new(0.15, 0)
	pad.Parent = button
	button.Parent = column
	binding.UIButton = button
end

local function rivet_input(name: string, actions: { any })
	local context = Instance.new("InputContext")
	context.Name = name

	local out = {}

	for _, a in actions do
		local action = Instance.new("InputAction")
		action.Name = a[1]

		action.Type = Enum.InputActionType[a[2]]

		for _, keys in a[3] do
			local binding = Instance.new("InputBinding")

			for k, v in keys do
				binding[k] = v
			end

			binding.Parent = action
		end

		if a[4] ~= nil then
			local binding = Instance.new("InputBinding")
			binding.Name = "Touch"
			binding.Parent = action
			task.spawn(rivet_touch_button, a[4], binding)
		end

		action.Parent = context
		out[a[1]] = action

		local hears, remote = a[5], a[6]

		if remote ~= nil then
			if hears == "presses" then
				action.Pressed:Connect(function()
					remote:FireServer()
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					remote:FireServer()
				end)
			elseif a[2] == "Bool" then
				action.StateChanged:Connect(function(v)
					remote:FireServer(v == true)
				end)
			else
				local last, waiting = -1, false

				local function send()
					waiting = false
					last = os.clock()
					remote:FireServer(action:GetState())
				end

				action.StateChanged:Connect(function()
					if waiting then
						return
					end

					local wait = last + 0.05 - os.clock()

					if wait <= 0 then
						send()
					else
						waiting = true
						task.delay(wait, send)
					end
				end)
			end
		end
	end

	context.Parent = game:GetService("ReplicatedStorage")
	return context, out
end

local input_Net, input_Net_actions = rivet_input("Net", {
	{ "chop", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, "Chop", "presses", remote_input_Net_chop },
	{ "lift", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonX } }, "Lift", "presses", remote_input_Net_lift },
})

local function rivet_template(item: any): Instance
	local t = item.template

	if t == nil then
		t = Instance.new(item.class)
		t.Name = item.name

		if item.class == "Animation" then
			t.AnimationId = item.id
		else
			t.SoundId = item.id

			for k, v in item.props do
				t[k] = v
			end
		end

		item.template = t
	end

	return t
end

local function rivet_animator(x: Instance, ...): Animator
	if x:IsA("Animator") then
		return x
	end

	local holder = x

	if x:IsA("Model") then
		holder = x:FindFirstChildOfClass("Humanoid") or x:FindFirstChildOfClass("AnimationController")

		if holder == nil then
			error(`{x:GetFullName()} has no Humanoid or AnimationController to play an animation`, 3)
		end
	end

	local a = holder:FindFirstChildOfClass("Animator")

	if a == nil then
		if game:GetService("RunService"):IsClient() then
			error(`{holder:GetFullName()} has no Animator yet: the server makes it`, 3)
		end

		a = Instance.new("Animator")
		a.Parent = holder
	end

	return a
end

local rivet_held = setmetatable({}, { __mode = "k" })
local rivet_voices = setmetatable({}, { __mode = "k" })

local function rivet_asset(item: any, x: Instance, ...): any
	local held = rivet_held[x]

	if held == nil then
		held = {}
		rivet_held[x] = held

		x.Destroying:Connect(function()
			rivet_held[x] = nil
		end)
	end

	local v = held[item]

	if v == nil then
		if item.class == "Animation" then
			v = rivet_animator(x):LoadAnimation(rivet_template(item))

			for k, value in item.props do
				v[k] = value
			end
		else
			v = rivet_template(item):Clone()
			v.Parent = x
			rivet_voices[v] = {}
		end

		held[item] = v
	end

	return v
end

local function rivet_sound_play(s: Sound)
	local copies = rivet_voices[s]

	if copies == nil or not s.IsPlaying or s.Looped then
		s:Play()
		return
	end

	local copy = s:Clone()
	copy.TimePosition = 0
	copy.Parent = s.Parent
	copies[copy] = true

	copy.Ended:Once(function()
		copies[copy] = nil
		copy:Destroy()
	end)

	copy:Play()
end

local function rivet_sound_stop(s: Sound)
	s:Stop()
	local copies = rivet_voices[s]

	if copies ~= nil then
		for copy in copies do
			copy:Destroy()
		end

		table.clear(copies)
	end
end

local asset_Forest = {
	birds = { name = "birds", class = "Sound", id = "rbxassetid://9116971178", props = { Volume = 0.35, Looped = true } },
	ding = { name = "ding", class = "Sound", id = "rbxassetid://10128760939", props = { Volume = 0.5 } },
}

local function hits_for(size: number)
	return size + 2
end

local PANEL: Color3 = Color3.fromRGB(28, 24, 20)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 228)
local DIM: Color3 = Color3.fromRGB(176, 166, 150)
local GOLD: Color3 = Color3.fromRGB(255, 204, 92)
local round: {any} = {stage = Stage_Chopping, ends = (rivet_clock or workspace:GetServerTimeNow())}

local function synced_round(value: {any})
	round = value
	rivet_show(rivet_shows[1])
end

remote_synced_round.OnClientEvent:Connect(rivet_thread("remote `synced_round`", function(...)
	synced_round(rivet_unpack.synced_round(...))
end, true))

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[2])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

local note: string = ""

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[3])
	rivet_sound_play(rivet_asset(asset_Forest.ding, SoundService))

	task.delay(3, rivet_thread("`after` at round.rivet:40", function()
		if note == text then
			note = ""
			rivet_show(rivet_shows[3])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _1 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _1 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _1
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _2 = math.floor(math.max(seconds, 0) + 1e-6)
	if _2 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_2)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _3 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _3 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_3 / scale, places)
end

local function mine()
	local me: string = (Players.LocalPlayer or error("`Players.LocalPlayer` is nil")).Name
	local _4 = board
	local _5 = nil

	for _, row: {any} in _4 do
		if row.name == me then
			_5 = row
			break
		end
	end

	return _5
end

@native local function headline()
	local _6 = round.stage
	local _7 = _6[1]

	if _7 == "Chopping" then
		return clock_to(round.ends, 0) .. " left"
	else
		local winner = _6[2]
		return (winner or "Nobody") .. " sawed the most!"
	end
end

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function hint(action, text: string)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 30)
	frame.BackgroundTransparency = 1

	do
		do
			local _8 = Instance.new("InputActionLabel")
			_8.InputAction = action
			_8.Size = UDim2.new(0, 30, 0, 30)
			_8.TextColor3 = LIGHT
			_8.Parent = frame
		end

		do
			local _9 = Instance.new("TextLabel")
			_9.Text = text
			_9.Position = UDim2.new(0, 38, 0, 0)
			_9.Size = UDim2.new(1, -38, 1, 0)
			_9.BackgroundTransparency = 1
			_9.TextColor3 = LIGHT
			_9.TextStrokeTransparency = 0.5
			_9.TextScaled = true
			_9.TextXAlignment = Enum.TextXAlignment.Left
			_9.Parent = frame
		end
	end

	return frame
end

table.insert(rivet_tick_runs, @native function()
	local _10 = rivet_ticks[1]
	local _11, _12 = _10[1], _10[2]

	for _13 = #_11, 1, -1 do
		local _14 = headline()

		if _14 ~= _12[_13] then
			_12[_13] = _14
			_11[_13].Text = _14
		end
	end
end)

do
	local function _15()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:49")

		if gui == nil then
			return
		end

		rivet_sound_play(rivet_asset(asset_Forest.birds, SoundService))

		rivet_tag_signal("Tree", "Part", true):Connect(rivet_thread("`on` at screen.rivet:52", function(tree)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 90, 0, 26)
			billboardgui.StudsOffset = Vector3.new(tree.Size.X / 2 + 1, 0, 0)

			local function _16()
				billboardgui.Enabled = rivet_Tree_hits(tree) > 0
			end

			rivet_follow(billboardgui, _16, rivet_shows[9])

			do
				do
					local _17 = Instance.new("TextLabel")

					local function _18()
						_17.Text = `{hits_for(rivet_Tree_size(tree)) - rivet_Tree_hits(tree)} to go`
					end

					rivet_follow(_17, _18, rivet_shows[8], rivet_shows[9])
					_17.Size = UDim2.new(1, 0, 1, 0)
					_17.BackgroundTransparency = 1
					_17.TextColor3 = LIGHT
					_17.TextStrokeTransparency = 0.3
					_17.TextScaled = true
					_17.Parent = billboardgui
				end
			end

			billboardgui.Parent = tree
		end, true))

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Timber"
		screengui.ResetOnSpawn = false

		do
			local frame_ = Instance.new("Frame")
			frame_.AnchorPoint = Vector2.new(0.5, 0)
			frame_.Position = UDim2.new(0.5, 0, 0, 10)
			frame_.Size = UDim2.new(0, 360, 0, 76)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.25

			do
				do
					local _19 = Instance.new("UICorner")
					_19.CornerRadius = UDim.new(0, 10)
					_19.Parent = frame_
				end

				do
					local _20 = Instance.new("TextLabel")
					local _21 = rivet_tick(rivet_ticks[1], _20, nil)

					local function _22()
						local _23
						_23 = headline()
						local _24 = _21[1]

						if _24 ~= nil and _23 ~= rivet_ticks[1][2][_24] then
							rivet_ticks[1][2][_24] = _23
							_20.Text = _23
						end
					end

					rivet_follow(_20, _22, rivet_shows[1], rivet_shows[6], rivet_shows[7])
					_20.Position = UDim2.new(0, 12, 0, 6)
					_20.Size = UDim2.new(1, -24, 0, 36)
					_20.BackgroundTransparency = 1
					_20.TextColor3 = LIGHT
					_20.TextScaled = true
					_20.Font = Enum.Font.BuilderSansBold
					_20.Parent = frame_
				end

				do
					local _25 = Instance.new("TextLabel")

					local function _26()
						local _28
						local it___________: {any}? = mine()

						if it___________ ~= nil then
							_28 = it___________.score
						else
							_28 = nil
						end

						local _27 = _28

						if _27 == nil then
							_27 = 0
						end

						local _29 = _27
						local _31
						local it____________: {any}? = mine()

						if it____________ ~= nil then
							_31 = it____________.logs
						else
							_31 = nil
						end

						local _30 = _31

						if _30 == nil then
							_30 = 0
						end

						_25.Text = `{_29} points, {_30} logs sawn`
					end

					rivet_follow(_25, _26, rivet_shows[2], rivet_shows[4], rivet_shows[5])
					_25.Position = UDim2.new(0, 12, 0, 44)
					_25.Size = UDim2.new(1, -24, 0, 24)
					_25.BackgroundTransparency = 1
					_25.TextColor3 = GOLD
					_25.TextScaled = true
					_25.Parent = frame_
				end
			end

			frame_.Parent = screengui
			local frame__ = Instance.new("Frame")

			local function _32()
				frame__.Visible = not by_touch()
			end

			rivet_follow(frame__, _32, rivet_shows[10])
			frame__.AnchorPoint = Vector2.new(0, 1)
			frame__.Position = UDim2.new(0, 16, 1, -16)
			frame__.Size = UDim2.new(0, 220, 0, 66)
			frame__.BackgroundTransparency = 1

			do
				do
					local _33 = Instance.new("UIListLayout")
					_33.Padding = UDim.new(0, 6)
					_33.Parent = frame__
				end

				hint(input_Net_actions.chop, "Chop").Parent = frame__
				hint(input_Net_actions.lift, "Lift or put down a log").Parent = frame__
			end

			frame__.Parent = screengui
			local frame___ = Instance.new("Frame")
			frame___.AnchorPoint = Vector2.new(1, 0)
			frame___.Position = UDim2.new(1, -16, 0, 10)
			frame___.Size = UDim2.new(0, 200, 0, 220)
			frame___.BackgroundColor3 = PANEL
			frame___.BackgroundTransparency = 0.35

			do
				do
					local _34 = Instance.new("UICorner")
					_34.CornerRadius = UDim.new(0, 10)
					_34.Parent = frame___
				end

				do
					local _35 = Instance.new("UIPadding")
					_35.PaddingTop = UDim.new(0, 8)
					_35.PaddingLeft = UDim.new(0, 12)
					_35.PaddingRight = UDim.new(0, 12)
					_35.Parent = frame___
				end

				do
					local _36 = Instance.new("UIListLayout")
					_36.Padding = UDim.new(0, 4)
					_36.Parent = frame___
				end

				do
					local _37 = Instance.new("TextLabel")
					_37.Text = "Sawn this round"
					_37.Size = UDim2.new(1, 0, 0, 24)
					_37.BackgroundTransparency = 1
					_37.TextColor3 = DIM
					_37.TextScaled = true
					_37.Parent = frame___
				end

				@native local function _38()
					local function _39(row: {any}, _40)
						do
							local _41 = Instance.new("TextLabel")

							local function _42()
								_41.Text = `{row.name}: {row.score}`
							end

							rivet_follow(_41, _42, rivet_shows[5])
							_41.Size = UDim2.new(1, 0, 0, 22)
							_41.BackgroundTransparency = 1
							_41.TextColor3 = LIGHT
							_41.TextScaled = true
							_41.TextXAlignment = Enum.TextXAlignment.Left
							_41.Parent = frame___
							rivet_made(_40, _41)
						end
					end

					for _, row: {any} in board do
						rivet_row(row, _39)
					end
				end

				rivet_rows(frame___, _38, true, "flat", { logs = true }, rivet_shows[2])
			end

			frame___.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _43()
				textlabel.Text = note
			end

			rivet_follow(textlabel, _43, rivet_shows[3])

			local function _44()
				textlabel.Visible = note ~= ""
			end

			rivet_follow(textlabel, _44, rivet_shows[3])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 96)
			textlabel.Size = UDim2.new(0, 260, 0, 30)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.3
			textlabel.TextColor3 = GOLD
			textlabel.TextScaled = true

			do
				do
					local _45 = Instance.new("UICorner")
					_45.CornerRadius = UDim.new(0, 8)
					_45.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_15()
end

return {
	["assets"] = {},
	["rules"] = {
		hits_for = hits_for,
	},
	["forest"] = {},
	["round"] = {},
}
