--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1419 161 1429 6 1430 8 1431 9 1432 10 1433 11 1434 12 1435 13 1437 244 1438 245 1439 244 1441 259 1442 260 1445 261 1448 264 1449 265 1452 268 1454 270 1455 271 1458 274 1459 271 1461 319 1462 320 1464 322 1465 323 1467 324 1468 325 1470 327 1471 328 1472 329 1478 322 1480 334 1481 335 1482 334 1484 344 1485 345 1486 346 1487 347 1490 348 1493 351 1496 348 1498 356 1499 357 1500 358 1503 357 1505 390 1516 393 1517 394 1521 395 1522 394 1523 396 1524 394 1525 397 1526 394 1528 398 1529 394 1531 399 1532 394 1533 393 1535 755 1536 756 1537 755 1539 759 1540 760 1541 759 1543 763 1544 764 1545 763 1547 767 1548 768 1549 767 1551 771 1552 772 1553 771 1555 783 1556 784 1557 785 1560 788 1561 789 1564 792 1565 789 1567 795 1568 796 1569 795 1571 830 1585 804 1587 805 1588 806 1594 808 1598 809 1601 810 1606 811 1607 812 1608 813 1609 814 1610 815 1611 816 1612 817 1613 818 1614 809 1617 821 1618 822 1619 823 1620 824 1621 825 1623 826 1624 827 1630 829 1632 830 1646 831 1647 832 1648 833 1650 834 1655 835 1656 836 1657 829 1660 839 1663 840 1668 841 1669 842 1670 843 1671 844 1672 845 1673 839 1677 821 1678 849 1680 850 1686 851 1691 852 1692 853 1694 854 1703 855 1704 856 1705 857 1706 858 1708 859 1709 860 1716 849 1718 863 1719 864 1722 867 1723 868 1725 869 1730 870 1731 871 1732 872 1733 873 1734 874 1735 875 1737 876 1738 877 1745 867 1747 880 1748 881 1751 884 1753 885 1758 886 1759 887 1760 888 1761 889 1763 890 1764 891 1770 892 1776 894 1778 895 1779 896 1780 897 1781 898 1782 899 1783 900 1784 894 1787 903 1789 904 1791 905 1792 906 1793 907 1794 908 1795 909 1796 904 1809 884 1811 914 1813 915 1814 916 1815 917 1816 918 1817 919 1818 920 1819 921 1820 914 1823 924 1827 925 1833 926 1838 927 1839 928 1840 929 1841 930 1842 931 1843 932 1845 933 1846 934 1853 924 1854 808 1856 938 1857 939 1858 940 1866 0", {"look.rivet", 0, "courtyard.rivet", 13, "keeper.rivet", 159, "rules.rivet", 171, "rivet/note.rivet", 318, "rivet/time.rivet", 332, "round.rivet", 364, "screen.rivet", 748, "main.rivet", 943}, debug.info(1, "l") - 9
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

local function rivet_made(row: { any }, instance: Instance)
	if row[3] == false then
		row[3] = instance
	elseif row[4] == false then
		row[4] = { instance }
	else
		table.insert(row[4], instance)
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string | { string }, size: number, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local fields = if type(copy) == "table" then copy else nil
	local rows = {}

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
		for i = size + 1, #r do
			r[i]()
		end

		local made = r[3]

		if made then
			drop(made, gone)
		end

		local more = r[4]

		if more then
			for _, child in more do
				drop(child, gone)
			end
		end
	end

	-- Whether a row was made for an item the same as this one.
	local function same(r, item: any): boolean
		if fields == nil then
			return rivet_same(r[1], item)
		end

		for j, field in fields do
			if r[4 + j] ~= item[field] then
				return false
			end
		end

		return true
	end

	local function all()
		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local where = if place == nil then false else place
			local r = old[at]

			if r ~= nil and not taken[at] and r[2] == where and same(r, item) then
				taken[at] = true
			else
				r = nil

				for i, o in old do
					if not taken[i] and o[2] == where and same(o, item) then
						taken[i] = true
						r = o
						break
					end
				end

				if r == nil then
					r = table.create(size, false)

					if fields ~= nil then
						for j, field in fields do
							r[4 + j] = item[field]
						end
					else
						r[1] = if flat then table.clone(item) else rivet_copy(item, 0)
					end

					r[2] = where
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
				end
			end

			new[at] = r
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

	local run = all

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
	end

	rivet_join(sets, run)
	all()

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
	rivet_set(), -- note
	rivet_set(), -- round
	rivet_set(), -- Keeper.coins
	rivet_set(), -- Keeper.wins
	rivet_set(), -- Round.ends
	rivet_set(), -- Round.flaring
	rivet_set(), -- Round.holder
	rivet_set(), -- Round.out
	rivet_set(), -- Round.playing
	rivet_set(), -- Round.ready
	rivet_set(), -- Round.stage
	rivet_set(), -- the items of every [string]
	rivet_set(), -- the clock
}

game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[13]) rivet_clock = nil if not ok then error(message, 0) end end)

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

local Stage_Waiting = table.freeze({"Waiting"})
local Stage_Starting = table.freeze({"Starting"})
local Stage_Burning = table.freeze({"Burning"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_ready = rivet_remotes:WaitForChild("ready")
local remote_pass = rivet_remotes:WaitForChild("pass")
local remote_synced_round = rivet_remotes:WaitForChild("synced_round")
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

	local cases_Stage = {Waiting = 0, Starting = 1, Burning = 2, Flared = 3, Won = 4}

	@native function rivet_unpack.synced_round(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local c2 = buffer.readu8(b, at)
			at += 1
			local v1

			if c2 == 0 then
				v1 = Stage_Waiting
			elseif c2 == 1 then
				v1 = Stage_Starting
			elseif c2 == 2 then
				v1 = Stage_Burning
			elseif c2 == 3 then
				local n4
				n4, at = readuint(b, at, len)
				local v3 = buffer.readstring(b, at, n4)
				at += n4
				v1 = {"Flared", v3}
			else
				local n6
				n6, at = readuint(b, at, len)
				local v5 = buffer.readstring(b, at, n6)
				at += n6
				v1 = {"Won", v5}
			end

			local v7 = buffer.readf64(b, at)
			local v8
			local t9 = buffer.readu8(b, at + 8)
			at += 9

			if t9 == 1 then
				local n11
				n11, at = readuint(b, at, len)
				local v10 = buffer.readstring(b, at, n11)
				at += n11
				v8 = v10
			end

			local v12 = buffer.readu8(b, at) == 1
			at += 1
			local n14
			n14, at = readuint(b, at, len)
			local v13 = table.create(n14)

			for i15 = 1, n14 do
				local n17
				n17, at = readuint(b, at, len)
				local v16 = buffer.readstring(b, at, n17)
				at += n17
				v13[i15] = v16
			end

			local n19
			n19, at = readuint(b, at, len)
			local v18 = table.create(n19)

			for i20 = 1, n19 do
				local n22
				n22, at = readuint(b, at, len)
				local v21 = buffer.readstring(b, at, n22)
				at += n22
				v18[i20] = v21
			end

			local n24
			n24, at = readuint(b, at, len)
			local v23 = table.create(n24)

			for i25 = 1, n24 do
				local n27
				n27, at = readuint(b, at, len)
				local v26 = buffer.readstring(b, at, n27)
				at += n27
				v23[i25] = v26
			end

			a1 = {stage = v1, ends = v7, holder = v8, flaring = v12, playing = v13, out = v18, ready = v23}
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

local input_Hands, input_Hands_actions = rivet_input("Hands", {
	{ "pass", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonX } }, "Pass" },
})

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
	return {wins = 0, coins = 0, rounds = 0, flares = 0, singed = 0}
end, {
	{"wins", "int", nil},
	{"coins", "int", nil},
	{"rounds", "int", nil},
	{"flares", "int", nil},
	{"singed", "int", nil},
}, rivet_shows[3], rivet_shows[4])

local EMBER: Color3 = Color3.fromRGB(255, 120, 40)
local PANEL: Color3 = Color3.fromRGB(26, 22, 24)
local LIGHT: Color3 = Color3.fromRGB(246, 236, 222)
local GOLD: Color3 = Color3.fromRGB(250, 205, 100)
local RED: Color3 = Color3.fromRGB(255, 96, 70)
local GREEN: Color3 = Color3.fromRGB(90, 170, 100)
local DIM: Color3 = Color3.fromRGB(150, 140, 132)

local function title(wins: number)
	return if wins >= 20 then "Phoenix" else if wins >= 8 then "Firewalker" else if wins >= 3 then "Torchbearer" else if wins >= 1 then "Kindler" else "Spark"
end

@native local function names_of(names_: {any})
	local names_len: number = #names_

	if names_len == 0 then
		return "nobody"
	end

	if names_len == 1 then
		return names_[1]
	end

	local text: string = names_[1]

	for i = 2, names_len - 1 do
		text = text .. ", " .. names_[i]
	end

	return text .. " and " .. names_[names_len]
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

local round: {any} = {stage = Stage_Waiting, ends = (rivet_clock or workspace:GetServerTimeNow()), holder = nil, flaring = false, playing = {}, out = {}, ready = {}}

local function synced_round(value: {any})
	round = value
	rivet_show(rivet_shows[2])
end

remote_synced_round.OnClientEvent:Connect(rivet_thread("remote `synced_round`", function(...)
	synced_round(rivet_unpack.synced_round(...))
end, true))

@native local function headline()
	local _4 = round.stage
	local _5 = _4[1]

	if _5 == "Waiting" then
		return "Press Play to join the next round"
	elseif _5 == "Starting" then
		return "The next round starts in " .. clock_to(round.ends, 0)
	elseif _5 == "Burning" then
		return if round.flaring then "The cinder flares!" else (round.holder or "Nobody") .. " holds the cinder"
	elseif _5 == "Flared" then
		local singed = _4[2]
		return singed .. " is singed!"
	else
		local by = _4[2]
		return by .. " is the last one standing!"
	end
end

local function me()
	return (Players.LocalPlayer or error("`Players.LocalPlayer` is nil")).DisplayName
end

local function holding()
	return round.stage == Stage_Burning and round.holder == me()
end

local function playing()
	return table.find(round.playing, me()) ~= nil
end

local function waiting()
	return table.find(round.ready, me()) ~= nil
end

local function banner_color()
	return if round.flaring then RED else if holding() then EMBER else if round.stage == Stage_Burning then GOLD else LIGHT
end

local function under_banner()
	if holding() then
		return `Pass it! Press E or the button, with someone within {12} studs`
	end

	if round.stage == Stage_Waiting or round.stage == Stage_Starting then
		return "Ready: " .. names_of(round.ready)
	end

	return "Standing: " .. names_of(round.playing)
end

local function play_text()
	return if waiting() then "Not ready" else "Play"
end

table.insert(rivet_tick_runs, @native function()
	local _6 = rivet_ticks[1]
	local _7, _8 = _6[1], _6[2]

	for _9 = #_7, 1, -1 do
		local _10 = headline()

		if _10 ~= _8[_9] then
			_8[_9] = _10
			_7[_9].Text = _10
		end
	end
end)

do
	local function _11()
		local me_ = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me_, "PlayerGui", "PlayerGui", "screen.rivet:58")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Cinder"
		screengui.ResetOnSpawn = false

		do
			local _12 = Instance.new("TextLabel")

			local function _13()
				_12.Text = `{Keeper.record.coins} coins    {Keeper.record.wins} wins    {title(Keeper.record.wins)}`
			end

			rivet_follow(_12, _13, rivet_shows[3], rivet_shows[4])
			_12.Position = UDim2.new(0, 16, 0, 16)
			_12.Size = UDim2.new(0, 380, 0, 30)
			_12.BackgroundTransparency = 1
			_12.TextColor3 = GOLD
			_12.TextStrokeTransparency = 0.4
			_12.TextScaled = true
			_12.TextXAlignment = Enum.TextXAlignment.Left
			_12.Font = Enum.Font.BuilderSansBold
			_12.Parent = screengui
		end

		local frame = Instance.new("Frame")
		frame.Position = UDim2.new(0.5, -240, 0, 12)
		frame.Size = UDim2.new(0, 480, 0, 96)
		frame.BackgroundColor3 = PANEL
		frame.BackgroundTransparency = 0.2

		do
			do
				local _14 = Instance.new("UICorner")
				_14.CornerRadius = UDim.new(0, 10)
				_14.Parent = frame
			end

			do
				local _15 = Instance.new("TextLabel")
				local _16 = rivet_tick(rivet_ticks[1], _15, nil)

				local function _17()
					local _18
					_18 = headline()
					local _19 = _16[1]

					if _19 ~= nil and _18 ~= rivet_ticks[1][2][_19] then
						rivet_ticks[1][2][_19] = _18
						_15.Text = _18
					end
				end

				rivet_follow(_15, _17, rivet_shows[2], rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[11])
				_15.Position = UDim2.new(0, 12, 0, 8)
				_15.Size = UDim2.new(1, -24, 0, 46)
				_15.BackgroundTransparency = 1

				local function _20()
					_15.TextColor3 = banner_color()
				end

				rivet_follow(_15, _20, rivet_shows[2], rivet_shows[6], rivet_shows[7], rivet_shows[11])
				_15.TextScaled = true
				_15.Font = Enum.Font.Fantasy
				_15.Parent = frame
			end

			do
				local _21 = Instance.new("TextLabel")

				local function _22()
					_21.Text = under_banner()
				end

				rivet_follow(_21, _22, rivet_shows[2], rivet_shows[7], rivet_shows[9], rivet_shows[10], rivet_shows[11], rivet_shows[12])
				_21.Position = UDim2.new(0, 12, 0, 60)
				_21.Size = UDim2.new(1, -24, 0, 24)
				_21.BackgroundTransparency = 1
				_21.TextColor3 = DIM
				_21.TextScaled = true
				_21.Parent = frame
			end
		end

		frame.Parent = screengui
		local play = Instance.new("TextButton")

		local function _23()
			play.Text = play_text()
		end

		rivet_follow(play, _23, rivet_shows[2], rivet_shows[10])

		local function _24()
			play.Visible = not playing()
		end

		rivet_follow(play, _24, rivet_shows[2], rivet_shows[9])
		play.Position = UDim2.new(0.5, -80, 0, 118)
		play.Size = UDim2.new(0, 160, 0, 44)

		local function _25()
			if waiting() then
				play.BackgroundColor3 = PANEL
			else
				play.BackgroundColor3 = GREEN
			end
		end

		rivet_follow(play, _25, rivet_shows[2], rivet_shows[10])
		play.BackgroundTransparency = 0.1
		play.TextColor3 = LIGHT
		play.TextScaled = true
		play.Font = Enum.Font.BuilderSansBold

		do
			do
				local _26 = Instance.new("UICorner")
				_26.CornerRadius = UDim.new(0, 8)
				_26.Parent = play
			end
		end

		play.Parent = screengui

		play.Activated:Connect(rivet_thread("`on` at screen.rivet:115", function()
			remote_ready:FireServer()
		end, true))

		local hand_on = Instance.new("TextButton")
		hand_on.Text = "Pass (E)"

		local function _27()
			hand_on.Visible = holding()
		end

		rivet_follow(hand_on, _27, rivet_shows[2], rivet_shows[7], rivet_shows[11])
		hand_on.Position = UDim2.new(0.5, -80, 0, 118)
		hand_on.Size = UDim2.new(0, 160, 0, 44)
		hand_on.BackgroundColor3 = EMBER
		hand_on.TextColor3 = PANEL
		hand_on.TextScaled = true
		hand_on.Font = Enum.Font.BuilderSansBold

		do
			do
				local _28 = Instance.new("UICorner")
				_28.CornerRadius = UDim.new(0, 8)
				_28.Parent = hand_on
			end
		end

		hand_on.Parent = screengui

		hand_on.Activated:Connect(rivet_thread("`on` at screen.rivet:132", function()
			remote_pass:FireServer()
		end, true))

		local frame_ = Instance.new("Frame")

		local function _29()
			frame_.Visible = #round.out > 0
		end

		rivet_follow(frame_, _29, rivet_shows[2], rivet_shows[8], rivet_shows[12])
		frame_.Position = UDim2.new(1, -236, 0, 16)
		frame_.Size = UDim2.new(0, 220, 0, 180)
		frame_.BackgroundColor3 = PANEL
		frame_.BackgroundTransparency = 0.35

		do
			do
				local _30 = Instance.new("UICorner")
				_30.CornerRadius = UDim.new(0, 8)
				_30.Parent = frame_
			end

			do
				local _31 = Instance.new("UIListLayout")
				_31.Padding = UDim.new(0, 2)
				_31.Parent = frame_
			end

			do
				local _32 = Instance.new("TextLabel")
				_32.Text = "Singed this round"
				_32.Size = UDim2.new(1, 0, 0, 24)
				_32.BackgroundTransparency = 1
				_32.TextColor3 = RED
				_32.TextScaled = true
				_32.Font = Enum.Font.Fantasy
				_32.Parent = frame_
			end

			@native local function _33()
				local function _34(name: string, _35)
					do
						local _36 = Instance.new("TextLabel")
						_36.Text = name
						_36.Size = UDim2.new(1, -12, 0, 20)
						_36.BackgroundTransparency = 1
						_36.TextColor3 = LIGHT
						_36.TextScaled = true
						_36.Parent = frame_
						rivet_made(_35, _36)
					end
				end

				for _, name: string in round.out do
					rivet_row(name, _34)
				end
			end

			rivet_rows(frame_, _33, true, "deep", 4, rivet_shows[2], rivet_shows[8])
		end

		frame_.Parent = screengui

		do
			local _37 = Instance.new("TextLabel")
			_37.Text = "Hold the cinder when it flares and you're out. Pass it to whoever is nearest. Last one standing wins."
			_37.Position = UDim2.new(0.5, -320, 1, -34)
			_37.Size = UDim2.new(0, 640, 0, 20)
			_37.BackgroundTransparency = 1
			_37.TextColor3 = LIGHT
			_37.TextStrokeTransparency = 0.6
			_37.TextScaled = true
			_37.Parent = screengui
		end

		local textlabel = Instance.new("TextLabel")
		textlabel.AutoLocalize = false
		textlabel.RichText = true

		local function _38()
			textlabel.Text = note
		end

		rivet_follow(textlabel, _38, rivet_shows[1])

		local function _39()
			textlabel.Visible = note ~= ""
		end

		rivet_follow(textlabel, _39, rivet_shows[1])
		textlabel.Position = UDim2.new(0.5, -240, 0, 172)
		textlabel.Size = UDim2.new(0, 480, 0, 36)
		textlabel.BackgroundColor3 = PANEL
		textlabel.BackgroundTransparency = 0.2
		textlabel.TextColor3 = LIGHT
		textlabel.TextScaled = true

		do
			do
				local _40 = Instance.new("UICorner")
				_40.CornerRadius = UDim.new(0, 8)
				_40.Parent = textlabel
			end
		end

		textlabel.Parent = screengui
		screengui.Parent = gui

		input_Hands_actions.pass.Pressed:Connect(rivet_thread("`on` at screen.rivet:190", function()
			if holding() then
				remote_pass:FireServer()
			end
		end, true))
	end

	_11()
end

return {
	["courtyard"] = {},
	["rules"] = {
		title = title,
		names_of = names_of,
	},
	["round"] = {
		headline = headline,
	},
}
