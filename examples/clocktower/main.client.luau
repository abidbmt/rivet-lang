--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread

do
	local map, files, shift = "1 0 1215 683 1223 15 1234 87 1235 88 1236 89 1239 92 1242 93 1243 92 1244 94 1245 92 1246 95 1247 92 1248 96 1249 92 1250 89 1252 101 1253 102 1254 103 1255 102 1257 108 1258 109 1259 110 1260 109 1262 115 1263 116 1264 117 1267 120 1268 122 1269 120 1271 130 1272 131 1273 130 1275 135 1276 136 1277 135 1279 206 1290 322 1292 324 1293 325 1296 324 1297 415 1298 416 1299 417 1300 419 1301 420 1302 421 1303 422 1304 423 1305 431 1314 547 1315 548 1316 549 1317 550 1320 551 1323 554 1326 556 1327 554 1329 565 1330 566 1331 567 1334 566 1336 571 1337 572 1338 571 1340 581 1341 582 1342 581 1344 586 1345 587 1349 588 1350 587 1352 589 1353 587 1355 590 1356 587 1357 586 1359 594 1360 595 1365 596 1366 595 1367 597 1368 595 1369 594 1371 604 1372 605 1376 606 1378 607 1386 611 1388 612 1389 613 1390 614 1391 615 1392 616 1393 617 1394 618 1407 619 1420 611 1425 624 1427 625 1428 626 1429 627 1442 628 1443 629 1444 630 1445 624 1453 605 1455 637 1456 638 1458 639 1460 640 1465 641 1478 642 1479 643 1480 644 1481 645 1482 646 1483 638 1485 649 1490 650 1492 651 1505 652 1506 653 1507 654 1508 655 1509 656 1510 657 1511 650 1515 649 1519 662 1520 663 1522 665 1523 666 1525 667 1526 668 1528 670 1529 671 1530 672 1536 665 1538 766 1539 767 1552 769 1553 770 1554 771 1558 775 1559 771 1561 778 1562 779 1566 780 1567 779 1569 781 1570 779 1572 783 1573 784 1574 783 1575 778 1577 790 1578 791 1587 792 1596 793 1597 792 1599 796 1600 797 1601 796 1603 804 1604 805 1610 807 1611 805 1613 815 1614 816 1615 815 1617 819 1618 820 1619 821 1620 822 1621 823 1622 824 1623 825 1624 826 1625 820 1626 819 1628 830 1629 831 1640 832 1648 834 1650 835 1651 836 1652 837 1653 838 1654 839 1655 840 1656 841 1657 834 1661 831 1662 834 1664 846 1666 847 1667 848 1673 850 1678 851 1679 852 1692 853 1693 854 1694 855 1695 856 1696 857 1697 858 1698 859 1699 860 1701 861 1702 862 1708 863 1716 851 1717 866 1718 867 1719 868 1720 869 1721 870 1722 871 1724 872 1725 873 1731 874 1739 875 1745 876 1755 877 1756 878 1757 879 1758 881 1759 882 1772 883 1773 884 1774 885 1775 886 1776 887 1778 888 1779 889 1786 881 1788 892 1789 893 1793 866 1794 897 1795 898 1796 899 1797 900 1798 901 1799 902 1801 903 1802 904 1808 905 1816 906 1822 907 1824 909 1826 910 1833 897 1834 914 1836 915 1842 916 1847 917 1848 918 1849 919 1850 920 1851 921 1852 922 1853 923 1855 924 1856 925 1863 914 1866 850 1872 0", {"assets.rivet", 0, "board.rivet", 5, "rules.rivet", 56, "rivet/round.rivet", 177, "round.rivet", 194, "climbers.rivet", 299, "look.rivet", 411, "tower.rivet", 423, "rivet/time.rivet", 544, "clockwork.rivet", 573, "rivet/note.rivet", 661, "keeper.rivet", 675, "screen.rivet", 756, "main.rivet", 928}, debug.info(1, "l") - 10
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
	rivet_set(), -- board
	rivet_set(), -- round
	rivet_set(), -- wound_at
	rivet_set(), -- note
	rivet_set(), -- Keeper.best
	rivet_set(), -- Keeper.coins
	rivet_set(), -- Keeper.gift
	rivet_set(), -- ClockFace.size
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

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[9]) end)
game:GetService("RunService").PreRender:Connect(function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_show, rivet_shows[10]) rivet_clock = nil if not ok then error(message, 0) end end)
rivet_watch_tag("ClockFace", "Part", "size", rivet_shows[8])

local function rivet_ClockFace_size(i: Instance): any
	local v = i:GetAttribute("size")

	if type(v) == "number" and v * 0 == 0 then
		return v
	end

	return 16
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

local Step_Stone = table.freeze({"Stone"})
local Round_Waiting = table.freeze({"Waiting"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_wound = rivet_remotes:WaitForChild("wound")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_open_gift = rivet_remotes:WaitForChild("open_gift")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
local remote_synced_round = rivet_remotes:WaitForChild("synced_round")
local remote_synced_wound_at = rivet_remotes:WaitForChild("synced_wound_at")
local remote_input_Tower = rivet_remotes:WaitForChild("input Tower")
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
				local t7 = buffer.readu8(b, at)
				at += 1

				if t7 == 1 then
					local v8 = buffer.readf64(b, at)
					v6 = v8
					at += 8
				end

				local v9
				local t10 = buffer.readu8(b, at)
				at += 1

				if t10 == 1 then
					local v11 = buffer.readf64(b, at)
					v9 = v11
					at += 8
				end

				local v12
				v12, at = readint(b, at, len)
				v3 = {name = v4, started = v6, best = v9, rings = v12}
			end

			a1[i2] = v3
		end

		return a1
	end

	function rivet_unpack.synced_round(b, x)
		local len, at = buffer.len(b), 0
		local c1 = buffer.readu8(b, at)
		at += 1
		local a1

		if c1 == 0 then
			a1 = Round_Waiting
		elseif c1 == 1 then
			local v2 = buffer.readf64(b, at)
			a1 = {"Climbing", v2}
			at += 8
		else
			local v3 = buffer.readf64(b, at)
			local v4
			local t5 = buffer.readu8(b, at + 8)
			at += 9

			if t5 == 1 then
				local n7
				n7, at = readuint(b, at, len)
				local v6 = buffer.readstring(b, at, n7)
				at += n7
				v4 = v6
			end

			local v8 = buffer.readf64(b, at)
			a1 = {"Resting", v3, v4, v8}
			at += 8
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

local function rivet_input(name: string, actions: { any }, remote: RemoteEvent?)
	local context = Instance.new("InputContext")
	context.Name = name

	local out = {}

	for i, a in actions do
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

		if remote ~= nil then
			if a[2] == "Bool" then
				action.StateChanged:Connect(function(v)
					remote:FireServer(i, v == true)
				end)
			else
				local last, waiting = -1, false

				local function send()
					waiting = false
					last = os.clock()
					remote:FireServer(i, action:GetState())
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

local input_Tower, input_Tower_actions = rivet_input("Tower", {
	{ "ring", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonX } }, "Ring" },
	{ "wind", "Bool", { { KeyCode = Enum.KeyCode.Q }, { KeyCode = Enum.KeyCode.ButtonY } }, "Wind" },
}, remote_input_Tower)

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
	return {coins = 0, best = nil, gift = nil}
end, {
	{"coins", "int", nil},
	{"best", {maybe = "number"}, nil},
	{"gift", {maybe = "number"}, nil},
}, rivet_shows[5], rivet_shows[6], rivet_shows[7])

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[1])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

@native local function step_kind(n: number)
	if n <= 3 then
		return Step_Stone
	end

	local _1 = n % 6

	if _1 == 1 then
		return {"Beat", false}
	elseif _1 == 2 then
		return {"Beat", true}
	elseif _1 == 4 then
		return {"Piston", n / 12}
	else
		return Step_Stone
	end
end

@native local function step_at(n: number)
	local turn: number = math.rad(n * 25)
	return CFrame.new(math.sin(turn) * 18, n * 3.5, math.cos(turn) * 18) * CFrame.Angles(0, turn, 0)
end

local function standing(odd: boolean, since_: number)
	local first: boolean = since_ % 4 < 2
	return first ~= odd
end

local function step_look(odd: boolean, since_: number)
	if not standing(odd, since_) then
		return 0.85
	end

	local left_: number = 2 - since_ % 2
	return if left_ < 0.5 then 0.6 - left_ else 0
end

local function lift(phase: number, since_: number)
	return 3 * math.sin((since_ / 6 + phase) * 2 * math.pi)
end

local function sweep(left_: number)
	return math.rad(360 * (1 - math.clamp(left_, 0, 180) / 180))
end

local round: {any} = Round_Waiting

local function synced_round(value: {any})
	round = value
	rivet_show(rivet_shows[2])
end

remote_synced_round.OnClientEvent:Connect(rivet_thread("remote `synced_round`", function(...)
	synced_round(rivet_unpack.synced_round(...))
end, true))

local wind_ready: number = (rivet_clock or workspace:GetServerTimeNow())

local function wound(ready: number)
	wind_ready = ready
end

remote_wound.OnClientEvent:Connect(rivet_thread("remote `wound`", wound, true))
local BEAT_ODD: Color3 = Color3.fromRGB(96, 170, 230)
local BEAT_EVEN: Color3 = Color3.fromRGB(240, 128, 96)
local IRON: Color3 = Color3.fromRGB(70, 74, 84)
local FACE: Color3 = Color3.fromRGB(244, 236, 214)
local PANEL: Color3 = Color3.fromRGB(28, 26, 34)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 226)
local DIM: Color3 = Color3.fromRGB(160, 154, 146)
local GOLD: Color3 = Color3.fromRGB(255, 206, 84)
local wound_at: number = (rivet_clock or workspace:GetServerTimeNow())

local function synced_wound_at(value: number)
	wound_at = value
	rivet_show(rivet_shows[3])
end

remote_synced_wound_at.OnClientEvent:Connect(rivet_thread("remote `synced_wound_at`", synced_wound_at, true))

local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _2 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _2 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _2
		return string.format(`%s.%0{places}d`, clock(ticks // scale, 0), ticks % scale)
	end

	local _3 = math.floor(math.max(seconds, 0) + 1e-6)
	if _3 * 0 ~= 0 then rivet_whole("math.floor") end
	local whole: number = _3
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _4 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _4 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_4 / scale, places)
end

local function clock_since(start: number, places: number)
	return clock((rivet_clock or workspace:GetServerTimeNow()) - start, places)
end

local function since()
	return (rivet_clock or workspace:GetServerTimeNow()) - wound_at
end

local function face_text()
	local _5 = round
	local _6 = _5[1]

	if _6 == "Waiting" then
		return "--:--"
	elseif _6 == "Climbing" then
		local ends = _5[2]
		return clock_to(ends, 0)
	else
		local next = _5[2]
		return clock_to(next, 0)
	end
end

local function left()
	local _7 = round
	local _8 = _7[1]

	if _8 == "Climbing" then
		local ends = _7[2]
		return ends - (rivet_clock or workspace:GetServerTimeNow())
	else
		return 180
	end
end

do
	local folder = Instance.new("Folder")
	folder.Name = "Clockwork"

	do
		do
			for n = 1, 36 do
				do
					local _9 = step_kind(n)
					local _10 = _9[1]

					if _10 == "Stone" then
					elseif _10 == "Beat" then
						local odd = _9[2]

						do
							local _11 = Instance.new("Part")
							_11.Name = `Beat {n}`
							_11.Size = Vector3.new(7, 1, 6)
							_11.CFrame = step_at(n)
							_11.Color = if odd then BEAT_ODD else BEAT_EVEN
							_11.Material = Enum.Material.Neon
							_11.Anchored = true
							local _12

							local function _13()
								local _14
								_14 = step_look(odd, since())

								if _14 ~= _12 then
									_12 = _14
									_11.Transparency = _14
								end
							end

							rivet_follow(_11, _13, rivet_shows[3], rivet_shows[10])
							local _15

							local function _16()
								local _17
								_17 = standing(odd, since())

								if _17 ~= _15 then
									_15 = _17
									_11.CanCollide = _17
								end
							end

							rivet_follow(_11, _16, rivet_shows[3], rivet_shows[10])
							_11.Parent = folder
						end
					else
						local phase = _9[2]

						do
							local _18 = Instance.new("Part")
							_18.Name = `Piston {n}`
							_18.Size = Vector3.new(7, 1, 6)
							local _19

							local function _20()
								local _21
								_21 = step_at(n) + Vector3.new(0, lift(phase, since()), 0)

								if _21 ~= _19 then
									_19 = _21
									_18.CFrame = _21
								end
							end

							rivet_follow(_18, _20, rivet_shows[3], rivet_shows[10])
							_18.Color = IRON
							_18.Material = Enum.Material.DiamondPlate
							_18.Anchored = true
							_18.Parent = folder
						end
					end
				end
			end
		end
	end

	folder.Parent = workspace

	rivet_tag_signal("ClockFace", "Part", true):Connect(rivet_thread("`on` at clockwork.rivet:64", function(face)
		do
			local _22 = Instance.new("Part")
			_22.Name = "Hand"

			local function _23()
				_22.Size = Vector3.new(0.6, rivet_ClockFace_size(face) * 0.4, 0.4)
			end

			rivet_follow(_22, _23, rivet_shows[8])
			local _24

			local function _25()
				local _26
				_26 = face.CFrame * CFrame.new(0, 0, -0.7) * CFrame.Angles(0, 0, -sweep(left())) * CFrame.new(0, rivet_ClockFace_size(face) * 0.2, 0)

				if _26 ~= _24 then
					_24 = _26
					_22.CFrame = _26
				end
			end

			rivet_follow(_22, _25, rivet_shows[2], rivet_shows[8], rivet_shows[10])
			_22.Color = IRON
			_22.Material = Enum.Material.Metal
			_22.Anchored = true
			_22.CanCollide = false
			_22.Parent = face
		end

		local surfacegui = Instance.new("SurfaceGui")
		surfacegui.Name = "Time"
		surfacegui.Face = Enum.NormalId.Front

		do
			do
				local _27 = Instance.new("TextLabel")
				local _28

				local function _29()
					local _30
					_30 = face_text()

					if _30 ~= _28 then
						_28 = _30
						_27.Text = _30
					end
				end

				rivet_follow(_27, _29, rivet_shows[2], rivet_shows[10])
				_27.Position = UDim2.new(0, 0, 0.62, 0)
				_27.Size = UDim2.new(1, 0, 0.3, 0)
				_27.BackgroundTransparency = 1
				_27.TextColor3 = FACE
				_27.TextScaled = true
				_27.Font = Enum.Font.Fantasy
				_27.Parent = surfacegui
			end
		end

		surfacegui.Parent = face
	end, true))
end

local note: string = ""
local notes: number = 0

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[4])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[4])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))

@native local function mine()
	local me: string
	local it____ = Players.LocalPlayer

	if it____ ~= nil then
		me = it____.Name
	else
		me = nil
	end

	if me == nil then
		return nil
	end

	for _, row: {any} in board do
		if row.name == me then
			return row
		end
	end

	return nil
end

local function round_text()
	local _31 = round
	local _32 = _31[1]

	if _32 == "Waiting" then
		return "Waiting for a climber"
	elseif _32 == "Climbing" then
		local ends = _31[2]
		return `Ring the bell at the top: {clock_to(ends, 0)} left`
	else
		local next, winner, took = _31[2], _31[3], _31[4]
		local who: string = if winner ~= nil then `{winner} rang fastest, in {clock(took, 2)}` else "Nobody rang the bell"
		return `{who}. Next climb in {clock_to(next, 0)}`
	end
end

local function climb_text(row: {any})
	local running: string
	local started: number? = row.started

	if started ~= nil then
		running = clock_since(started, 1)
	else
		running = "-"
	end

	local best: string
	local took: number? = row.best

	if took ~= nil then
		best = clock(took, 2)
	else
		best = "-"
	end

	return `{row.name}   {running}   best {best}`
end

local function wind_text()
	return if (rivet_clock or workspace:GetServerTimeNow()) < wind_ready then `Wind again in {clock_to(wind_ready, 0)}` else "Wind up: jump higher for three seconds"
end

local function gift_text()
	local next: number = Keeper.record.gift

	if next == nil then
		return `Open your gift of {50} coins`
	end

	return if (rivet_clock or workspace:GetServerTimeNow()) < next then `Next gift in {clock_to(next, 0)}` else `Open your gift of {50} coins`
end

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function label(text: string, colour: Color3, high: number)
	local _33 = Instance.new("TextLabel")
	_33.Text = text
	_33.Size = UDim2.new(1, 0, 0, high)
	_33.BackgroundTransparency = 1
	_33.TextColor3 = colour
	_33.TextScaled = true
	_33.TextXAlignment = Enum.TextXAlignment.Left
	return _33
end

local function hint(action, text: string)
	local frame = Instance.new("Frame")

	local function _34()
		frame.Visible = not by_touch()
	end

	rivet_follow(frame, _34, rivet_shows[9])
	frame.Size = UDim2.new(1, 0, 0, 22)
	frame.BackgroundTransparency = 1

	do
		do
			local _35 = Instance.new("InputActionLabel")
			_35.InputAction = action
			_35.Size = UDim2.new(0, 22, 0, 22)
			_35.TextColor3 = LIGHT
			_35.Parent = frame
		end

		do
			local _36 = Instance.new("TextLabel")
			_36.Text = text
			_36.Position = UDim2.new(0, 28, 0, 0)
			_36.Size = UDim2.new(1, -28, 1, 0)
			_36.BackgroundTransparency = 1
			_36.TextColor3 = DIM
			_36.TextScaled = true
			_36.TextXAlignment = Enum.TextXAlignment.Left
			_36.Parent = frame
		end
	end

	return frame
end

do
	local function _37()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:92")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Clocktower"
		screengui.ResetOnSpawn = false

		do
			local textlabel = Instance.new("TextLabel")
			local _38

			local function _39()
				local _40
				_40 = round_text()

				if _40 ~= _38 then
					_38 = _40
					textlabel.Text = _40
				end
			end

			rivet_follow(textlabel, _39, rivet_shows[2], rivet_shows[10])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 10)
			textlabel.Size = UDim2.new(0, 520, 0, 40)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.25
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold

			do
				do
					local _41 = Instance.new("UICorner")
					_41.CornerRadius = UDim.new(0, 10)
					_41.Parent = textlabel
				end

				do
					local _42 = Instance.new("UIPadding")
					_42.PaddingLeft = UDim.new(0, 12)
					_42.PaddingRight = UDim.new(0, 12)
					_42.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
			local frame_ = Instance.new("Frame")
			frame_.AnchorPoint = Vector2.new(0, 1)
			frame_.Position = UDim2.new(0, 16, 1, -16)
			frame_.Size = UDim2.new(0, 320, 0, 168)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.35

			do
				do
					local _43 = Instance.new("UICorner")
					_43.CornerRadius = UDim.new(0, 10)
					_43.Parent = frame_
				end

				do
					local _44 = Instance.new("UIPadding")
					_44.PaddingTop = UDim.new(0, 8)
					_44.PaddingLeft = UDim.new(0, 12)
					_44.PaddingRight = UDim.new(0, 12)
					_44.Parent = frame_
				end

				do
					local _45 = Instance.new("UIListLayout")
					_45.Padding = UDim.new(0, 4)
					_45.Parent = frame_
				end

				local _46
				local row: {any}? = mine()

				if row ~= nil then
					_46 = climb_text(row)
				else
					_46 = ""
				end

				label(_46, GOLD, 30).Parent = frame_
				label(wind_text(), LIGHT, 22).Parent = frame_
				hint(input_Tower_actions.wind, "Wind up").Parent = frame_
				hint(input_Tower_actions.ring, "Ring the bell, at the top").Parent = frame_
				local gift = Instance.new("TextButton")
				local _47

				local function _48()
					local _49
					_49 = gift_text()

					if _49 ~= _47 then
						_47 = _49
						gift.Text = _49
					end
				end

				rivet_follow(gift, _48, rivet_shows[7], rivet_shows[10])
				gift.Size = UDim2.new(1, 0, 0, 28)
				gift.BackgroundColor3 = GOLD
				gift.TextColor3 = PANEL
				gift.TextScaled = true
				gift.AutoButtonColor = true

				do
					do
						local _50 = Instance.new("UICorner")
						_50.CornerRadius = UDim.new(0, 8)
						_50.Parent = gift
					end
				end

				gift.Parent = frame_

				gift.Activated:Connect(rivet_thread("`on` at screen.rivet:136", function()
					remote_open_gift:FireServer()
				end, true))
			end

			frame_.Parent = screengui
			local frame__ = Instance.new("Frame")
			frame__.AnchorPoint = Vector2.new(1, 0)
			frame__.Position = UDim2.new(1, -16, 0, 10)
			frame__.Size = UDim2.new(0, 260, 0, 240)
			frame__.BackgroundColor3 = PANEL
			frame__.BackgroundTransparency = 0.35

			do
				do
					local _51 = Instance.new("UICorner")
					_51.CornerRadius = UDim.new(0, 10)
					_51.Parent = frame__
				end

				do
					local _52 = Instance.new("UIPadding")
					_52.PaddingTop = UDim.new(0, 8)
					_52.PaddingLeft = UDim.new(0, 12)
					_52.PaddingRight = UDim.new(0, 12)
					_52.Parent = frame__
				end

				do
					local _53 = Instance.new("UIListLayout")
					_53.Padding = UDim.new(0, 4)
					_53.Parent = frame__
				end

				label("Climbers", DIM, 24).Parent = frame__

				@native local function _54()
					for _, row: {any} in board do
						label(climb_text(row), LIGHT, 22).Parent = frame__
					end
				end

				rivet_remake(frame__, _54, rivet_shows[1])
			end

			frame__.Parent = screengui
			local textlabel_ = Instance.new("TextLabel")

			local function _55()
				textlabel_.Text = note
			end

			rivet_follow(textlabel_, _55, rivet_shows[4])

			local function _56()
				textlabel_.Visible = note ~= ""
			end

			rivet_follow(textlabel_, _56, rivet_shows[4])
			textlabel_.AnchorPoint = Vector2.new(0.5, 0)
			textlabel_.Position = UDim2.new(0.5, 0, 0, 58)
			textlabel_.Size = UDim2.new(0, 340, 0, 30)
			textlabel_.BackgroundColor3 = PANEL
			textlabel_.BackgroundTransparency = 0.3
			textlabel_.TextColor3 = GOLD
			textlabel_.TextScaled = true

			do
				do
					local _57 = Instance.new("UICorner")
					_57.CornerRadius = UDim.new(0, 8)
					_57.Parent = textlabel_
				end
			end

			textlabel_.Parent = screengui
		end

		screengui.Parent = gui
	end

	_37()
end

return nil
