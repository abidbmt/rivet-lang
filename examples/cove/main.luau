--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 1447 368 1456 0 1458 17 1459 18 1460 17 1462 21 1463 22 1464 23 1465 22 1466 24 1467 22 1468 25 1469 22 1470 26 1471 22 1472 27 1473 22 1474 21 1476 31 1477 32 1478 33 1479 32 1480 34 1481 32 1482 35 1483 32 1484 36 1485 32 1486 37 1487 32 1488 31 1490 42 1491 43 1492 44 1493 43 1494 45 1495 43 1496 46 1497 43 1498 47 1499 43 1500 48 1501 43 1502 42 1504 53 1505 54 1507 56 1508 57 1510 59 1511 60 1515 64 1516 60 1518 68 1519 69 1520 70 1521 69 1522 71 1523 69 1524 72 1525 69 1526 73 1527 69 1528 68 1530 77 1531 78 1532 79 1533 78 1534 80 1535 78 1536 81 1537 78 1538 82 1539 78 1540 77 1542 87 1543 88 1545 90 1546 91 1549 94 1552 91 1554 97 1555 98 1556 97 1558 164 1559 165 1560 166 1561 167 1562 168 1563 169 1564 170 1565 171 1566 172 1567 173 1568 174 1569 175 1571 177 1572 178 1573 179 1574 178 1575 180 1576 178 1577 181 1578 178 1579 182 1580 178 1581 183 1582 178 1583 177 1585 188 1587 191 1588 192 1594 193 1595 194 1596 195 1597 197 1601 198 1603 199 1604 200 1605 201 1606 202 1607 203 1608 204 1609 198 1612 207 1614 208 1615 209 1616 210 1617 211 1618 212 1619 213 1620 207 1623 216 1625 217 1626 218 1627 219 1628 220 1629 221 1630 222 1631 216 1634 225 1636 226 1637 227 1638 228 1639 229 1640 230 1641 231 1642 232 1643 233 1644 225 1647 236 1649 237 1650 238 1651 239 1652 240 1653 241 1654 242 1655 236 1659 197 1661 246 1662 247 1664 249 1666 250 1667 251 1668 252 1669 253 1670 254 1671 255 1672 256 1673 257 1674 249 1677 261 1678 262 1681 265 1682 266 1684 267 1685 268 1686 269 1687 270 1688 271 1689 272 1690 273 1691 274 1692 266 1695 278 1698 281 1699 282 1700 283 1702 285 1704 286 1705 287 1706 288 1707 289 1708 290 1709 291 1710 292 1711 293 1712 285 1714 296 1715 297 1717 298 1718 299 1719 300 1720 301 1721 302 1722 303 1723 304 1724 305 1725 297 1729 311 1730 312 1732 314 1734 315 1735 316 1736 317 1737 318 1738 319 1739 320 1740 321 1741 314 1743 324 1745 325 1746 326 1747 327 1748 328 1749 329 1750 330 1751 331 1752 324 1754 334 1755 335 1757 336 1758 337 1759 338 1760 339 1761 340 1762 341 1763 335 1766 345 1767 346 1768 347 1769 348 1770 349 1771 350 1773 352 1774 353 1778 354 1780 355 1781 356 1782 357 1783 358 1784 359 1785 360 1786 354 1790 353 1793 345 1796 390 1797 391 1801 392 1813 393 1826 391 1829 398 1830 399 1836 400 1837 401 1840 402 1843 403 1846 404 1847 406 1850 407 1854 412 1855 414 1861 416 1862 417 1863 418 1866 421 1868 423 1869 424 1870 425 1873 428 1876 429 1878 430 1881 413 1890 451 1891 452 1893 454 1894 455 1897 458 1898 459 1899 460 1901 462 1902 463 1905 466 1908 469 1909 470 1910 471 1914 475 1915 476 1916 475 1918 480 1919 481 1921 483 1922 484 1925 487 1926 484 1928 491 1929 492 1942 493 1944 495 1945 496 1948 499 1949 500 1950 501 1952 503 1953 504 1954 505 1955 506 1959 510 1962 511 1979 512 1980 513 1982 515 1983 516 1986 519 1989 522 1990 523 1991 524 1992 523 1994 527 1995 528 1998 531 1999 532 2000 533 2001 534 2002 535 2003 536 2004 537 2005 538 2006 539 2007 542 2008 543 2009 544 2010 545 2011 546 2012 547 2013 548 2014 551 2016 553 2017 554 2021 559 2022 560 2026 561 2027 562 2028 563 2029 564 2030 565 2031 566 2032 567 2034 568 2035 569 2045 561 2047 572 2049 573 2050 574 2051 575 2052 576 2053 577 2054 578 2055 572 2058 581 2060 582 2061 583 2062 584 2063 585 2064 586 2065 587 2066 588 2067 581 2071 560 2072 592 2078 594 2079 595 2080 596 2081 597 2082 598 2083 599 2084 600 2087 603 2088 604 2089 605 2093 666 2095 668 2096 669 2112 670 2115 673 2121 674 2122 675 2123 676 2124 677 2125 678 2126 679 2128 680 2129 681 2138 682 2147 674 2148 685 2149 686 2150 687 2151 688 2152 689 2153 690 2154 691 2155 692 2156 693 2157 685 2159 696 2167 673 2169 699 2170 700 2174 705 2175 706 2176 707 2182 708 2188 709 2189 710 2193 714 2194 715 2197 719 2198 720 2199 721 2200 722 2202 724 2203 725 2209 726 2215 728 2217 734 2218 735 2219 736 2226 926 2227 927 2228 928 2229 0", {"rules.rivet", 0, "look.rivet", 161, "beach.rivet", 185, "comber.rivet", 364, "treasure.rivet", 431, "detector.rivet", 652, "screen.rivet", 792, "main.rivet", 921}, debug.info(1, "l") - 10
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
	false,
	false,
	rivet_set(), -- Comber.coins
	false,
	rivet_set(), -- Comber.found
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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_kids_Chest__Base = {"BasePart", "Glow", "PointLight"}
local rivet_kids_Chest = {"Model", "Base", rivet_kids_Chest__Base, "Lid", "BasePart", "Prize", "BasePart"}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_upgrade = Instance.new("RemoteEvent")
remote_upgrade.Name = "upgrade"
remote_upgrade.Parent = rivet_remotes
local remote_unearthed = Instance.new("RemoteEvent")
remote_unearthed.Name = "unearthed"
remote_unearthed.Parent = rivet_remotes
local remote_beep = Instance.new("RemoteEvent")
remote_beep.Name = "beep"
remote_beep.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function rivet_limit(per_second: number): (Player) -> boolean
	local most = math.max(per_second, 1)
	local buckets = {}

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)

	return function(player)
		local now = os.clock()
		local bucket = buckets[player]

		if bucket == nil then
			bucket = { most, now }
			buckets[player] = bucket
		end

		local calls = math.min(most, bucket[1] + (now - bucket[2]) * per_second)
		bucket[2] = now

		if calls < 1 then
			bucket[1] = calls
			return false
		end

		bucket[1] = calls - 1
		return true
	end
end

local remote_upgrade_limit = rivet_limit(2)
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

	local cases_Find = {BottleCap = 0, OldCoin = 1, SilverRing = 2, Doubloon = 3, Crown = 4}
	local names_Find = {"BottleCap", "OldCoin", "SilverRing", "Doubloon", "Crown"}

	function rivet_pack.unearthed(a1, a2)
		local out, at = buffer.create(1), 0
		local x, xn = {}, 0
		xn += 1
		x[xn] = a1
		buffer.writeu8(out, at, cases_Find[a2])
		return out, x
	end

	function rivet_pack.beep(a1)
		local at = 0
		at = int(at, a1)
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

local rivet_sending = false
local rivet_changed = {}

-- Each marked record goes to its player: only the fields that differ from
-- what that player was sent last, and the names of optional fields now nil
-- under "-nil", a key no field can have. Nothing goes when nothing differs.
local function rivet_send()
	rivet_sending = false

	for saved in rivet_changed do
		local all = saved.changed_all
		saved.changed_all = false

		for player, record in saved.saves do
			if all or saved.changed[record] then
				local last = saved.sent[record]
				local first = last == nil

				if first then
					last = {}
					saved.sent[record] = last
				end

				local out, any = {}, first

				for _, field in saved.fields do
					local name = field[1]
					local v = record[name]

					if v == nil then
						if last[name] ~= nil then
							last[name] = nil
							out["-nil"] = out["-nil"] or {}
							table.insert(out["-nil"], name)
							any = true
						end
					else
						local fits, value = rivet_encode(field[2], v)

						if fits and (first or not rivet_same(last[name], value)) then
							out[name] = value
							last[name] = value
							any = true
						end
					end
				end

				if any then
					saved.remote:FireClient(player, out)
				end
			end
		end

		table.clear(saved.changed)
	end

	table.clear(rivet_changed)
end

local function rivet_dirty(saved: any, record: any?)
	if saved.remote == nil then
		return
	end

	if record == nil then
		saved.changed_all = true
	else
		saved.changed[record] = true
	end

	rivet_changed[saved] = true

	if not rivet_sending then
		rivet_sending = true
		task.defer(rivet_send)
	end
end

local function rivet_saved(name: string, fresh: () -> any, fields: { any }, mirror: any)
	local handlers = {}

	return {
		name = name,
		fresh = fresh,
		fields = fields,
		mirror = mirror,
		changed = {},
		sent = setmetatable({}, { __mode = "k" }),
		changed_all = false,
		saves = {},
		sessions = {},
		handlers = handlers,
		loaded = {
			Connect = function(_, f)
				table.insert(handlers, f)

				return {
					Disconnect = function()
						local i = table.find(handlers, f)

						if i ~= nil then
							table.remove(handlers, i)
						end
					end,
				}
			end,
		},
	}
end

local function rivet_saved_start(kinds: { any }, products: { [number]: { any } }?)
	local Players = game:GetService("Players")
	local DataStoreService = game:GetService("DataStoreService")
	local HttpService = game:GetService("HttpService")

	-- A join waits this long for another server to let go of a player's
	-- save, then takes it; a lock no save has touched for STALE is taken at
	-- once. Each save is written every EVERY seconds, which keeps its lock.
	local WAIT, STALE, EVERY = 30, 180, 60

	-- Codes that no retry can mend: a bad request, Studio without API access,
	-- a server shutting down, bad metadata.
	local final = {
		[101] = true, [102] = true, [103] = true, [104] = true, [105] = true, [106] = true,
		[107] = true, [401] = true, [402] = true, [403] = true, [509] = true, [511] = true,
		[512] = true, [513] = true,
	}

	-- Four tries, about 1, 2 and 4 seconds apart, each with up to a second
	-- more at random so servers don't retry together.
	local function attempt(f)
		local err

		for try = 1, 4 do
			local ok, result = pcall(f)

			if ok then
				return true, result
			end

			err = result
			local text = tostring(err)
			local code = tonumber(string.match(text, "^(%d%d%d):"))

			if (code ~= nil and final[code]) or string.find(text, "403", 1, true) or string.find(text, "publish", 1, true) then
				break
			end

			if try < 4 then
				task.wait(2 ^ (try - 1) + math.random())
			end
		end

		return false, err
	end

	-- A struct a client reads as `.mine` has a RemoteEvent, by its name.
	local folder = nil

	for _, saved in kinds do
		if saved.mirror then
			if folder == nil then
				folder = Instance.new("Folder")
				folder.Name = "RivetSaved"
			end

			local remote = Instance.new("RemoteEvent")
			remote.Name = saved.name
			remote.Parent = folder
			saved.remote = remote
		end
	end

	if folder ~= nil then
		folder.Parent = game:GetService("ReplicatedStorage")
	end

	local stores = {}

	local function store(saved)
		local s = stores[saved]

		if s == nil then
			if game.PlaceId == 0 then
				error("this place is not published, so it has no data stores", 0)
			end

			s = DataStoreService:GetDataStore(saved.name)
			stores[saved] = s
		end

		return s
	end

	-- One write, with the lock checked inside the same UpdateAsync: if
	-- another server has taken the save, nothing is written and this server
	-- stops saving it. Keys the struct doesn't know are kept, so an older
	-- server never erases what a newer one added.
	local function write(saved, player, session)
		local record = session.record
		local last = session.final
		local lost, left_out = false, 0

		local ok, err = attempt(function()
			store(saved):UpdateAsync("player_" .. player.UserId, function(data, info)
				local meta = if info then info:GetMetadata() else {}

				if meta.rivet_lock ~= session.lock then
					lost = true
					return nil
				end

				lost, left_out = false, 0
				local out = if type(data) == "table" then data else {}

				for _, field in saved.fields do
					local v = record[field[1]]

					if v == nil then
						out[field[1]] = nil
					else
						local fits, value = rivet_encode(field[2], v)

						if fits then
							out[field[1]] = value
						else
							left_out += 1
						end
					end

					if field[4] ~= nil then
						out[field[4]] = nil
					end
				end

				-- The purchases given, newest last, so none is given twice.
				out.rivet_receipts = if #session.bought > 0 then table.clone(session.bought) else nil

				if last then
					meta.rivet_lock = nil
				end

				return out, { player.UserId }, meta
			end)
		end)

		session.ok = ok and not lost

		if lost then
			session.live = false
			warn(`{saved.name} for {player.Name} was taken by another server, so this one stops saving it`)
		elseif not ok then
			warn(`{saved.name} for {player.Name} was not saved: {err}`)
		else
			if last then
				session.live = false
			end

			if left_out > 0 then
				warn(`{saved.name} for {player.Name}: a value was NaN, infinite or not UTF-8, so its field keeps what was saved before`)
			end
		end
	end

	-- Saves of one player's record run one at a time, in order; a save asked
	-- for while one runs is one more write after it, of the latest record.
	local busy = 0

	local function save(saved, player, session, last)
		if not session.live then
			return
		end

		if last then
			session.final = true
		end

		if session.busy then
			session.again = true
			return
		end

		session.busy = true
		busy += 1

		repeat
			session.again = false
			write(saved, player, session)
		until not session.again or not session.live

		session.busy = false
		busy -= 1
	end

	-- A save written now, after any already running, with what the record
	-- holds now: whether it was written.
	local function save_now(saved, player, session)
		session.ok = false
		save(saved, player, session, false)

		while session.busy do
			task.wait()
		end

		return session.ok and session.live
	end

	local function load(saved, player)
		local key = "player_" .. player.UserId
		local lock = HttpService:GenerateGUID(false)
		local started = os.clock()
		local ok, err, blocked, taken, raw

		while true do
			ok, err = attempt(function()
				store(saved):UpdateAsync(key, function(data, info)
					local meta = if info then info:GetMetadata() else {}
					local held = meta.rivet_lock
					blocked, taken = false, false

					if held ~= nil and held ~= lock then
						if DateTime.now().UnixTimestampMillis - info.UpdatedTime < STALE * 1000
							and os.clock() - started < WAIT

						then
							blocked = true
							return nil
						end

						taken = true
					end

					raw = data
					meta.rivet_lock = lock
					return (if data == nil then {} else data), { player.UserId }, meta
				end)
			end)

			if not ok or not blocked or player.Parent == nil then
				break
			end

			task.wait(3)
		end

		ok = ok and not blocked

		if ok and taken then
			warn(`{saved.name} for {player.Name} was still open on another server, and is taken over`)
		end

		local record = saved.fresh()

		local session = {
			lock = lock, record = record, live = ok, busy = false, again = false, final = false,
			ok = false, receipts = {}, bought = {},
		}

		if ok then
			if type(raw) == "table" and type(raw.rivet_receipts) == "table" then
				for _, id in raw.rivet_receipts do
					if type(id) == "string" and not session.receipts[id] then
						session.receipts[id] = true
						table.insert(session.bought, id)
					end
				end
			end

			if type(raw) == "table" then
				for _, field in saved.fields do
					local v = raw[field[1]]

					if v == nil and field[4] ~= nil then
						v = raw[field[4]]
					end

					if v ~= nil then
						local fits, value = rivet_decode(field[2], v)

						if fits then
							record[field[1]] = value
						end
					end
				end
			end
		elseif player.Parent ~= nil then
			warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {err}`)
		end

		if player.Parent == nil then
			-- Left while it loaded: let go of the lock.
			save(saved, player, session, true)
			return
		end

		saved.saves[player] = record
		saved.sessions[player] = session

		if saved.mirror then
			saved.mirror(saved, record)
		end

		for _, f in saved.handlers do
			task.spawn(f, player, record)
		end

		-- Each player's first save comes at a random time in the period, so
		-- servers that start together don't all write together.
		task.wait(math.random() * EVERY)

		while session.live and not session.final do
			save(saved, player, session, false)
			task.wait(EVERY)
		end
	end

	local function join(player)
		for _, saved in kinds do
			task.spawn(load, saved, player)
		end
	end

	Players.PlayerAdded:Connect(join)

	-- A purchase of a product: given once, in the player's save, which is
	-- written before Roblox hears it was given. If anything fails, Roblox
	-- is told it is not given yet, and asks again later, on this server or
	-- the next one the player joins.
	if products ~= nil then
		local NOT_YET = Enum.ProductPurchaseDecision.NotProcessedYet

		game:GetService("MarketplaceService").ProcessReceipt = function(info)
			local product = products[info.ProductId]

			if product == nil then
				warn(`a purchase of product {info.ProductId}, which this game doesn't sell, waits`)
				return NOT_YET
			end

			local saved, give = product[1], product[3]
			local player = Players:GetPlayerByUserId(info.PlayerId)

			-- Bought outside the game, it comes as they join: wait for their save.
			local started = os.clock()

			while player ~= nil and player.Parent ~= nil and saved.sessions[player] == nil and os.clock() - started < 60 do
				task.wait(0.5)
			end

			local session = if player ~= nil then saved.sessions[player] else nil

			if session == nil or not session.live then
				return NOT_YET
			end

			local id = tostring(info.PurchaseId)

			if not session.receipts[id] then
				local given, err = pcall(give, player, saved.saves[player])

				if not given then
					task.spawn(error, err, 0)
					return NOT_YET
				end

				session.receipts[id] = true
				table.insert(session.bought, id)

				if #session.bought > 100 then
					session.receipts[table.remove(session.bought, 1)] = nil
				end
			end

			if save_now(saved, player, session) then
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end

			return NOT_YET
		end
	end

	for _, player in Players:GetPlayers() do
		join(player)
	end

	Players.PlayerRemoving:Connect(function(player)
		for _, saved in kinds do
			local session = saved.sessions[player]
			saved.saves[player] = nil
			saved.sessions[player] = nil

			if session ~= nil then
				task.spawn(save, saved, player, session, true)
			end
		end
	end)

	-- Roblox says this server will restart, for an update or for its own
	-- maintenance, usually some minutes ahead: every save is written at
	-- once, and keeps its lock, since the players are still here.
	game.ServerRestartScheduled:Connect(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, false)
			end
		end
	end)

	game:BindToClose(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, true)
			end
		end

		local started = os.clock()

		while busy > 0 and os.clock() - started < 25 do
			task.wait(0.1)
		end
	end)
end

local Comber = rivet_saved("Comber", function()
	return {coins = 0, found = 0, level = 1, finds = {}}
end, {
	{"coins", "int", nil},
	{"found", "int", nil},
	{"level", "int", nil},
	{"finds", {key = {cases = {BottleCap = true, OldCoin = true, SilverRing = true, Doubloon = true, Crown = true}}, map = "int"}, nil},
}, rivet_dirty)

local palm, stand, puff, raise

local function finds()
	return {"BottleCap", "OldCoin", "SilverRing", "Doubloon", "Crown"}
end

local function find_name(find: string)
	if find == "BottleCap" then
		return "Bottle cap"
	elseif find == "OldCoin" then
		return "Old coin"
	elseif find == "SilverRing" then
		return "Silver ring"
	elseif find == "Doubloon" then
		return "Gold doubloon"
	else
		return "Pirate crown"
	end
end

local function worth(find: string)
	if find == "BottleCap" then
		return 1
	elseif find == "OldCoin" then
		return 5
	elseif find == "SilverRing" then
		return 15
	elseif find == "Doubloon" then
		return 40
	else
		return 120
	end
end

@native local function weight(find: string)
	if find == "BottleCap" then
		return 40
	elseif find == "OldCoin" then
		return 30
	elseif find == "SilverRing" then
		return 18
	elseif find == "Doubloon" then
		return 9
	else
		return 3
	end
end

@native local function pick(roll: number)
	local left: number = roll

	for _, find: string in finds() do
		left = left - weight(find)

		if left <= 0 then
			return find
		end
	end

	return "BottleCap"
end

@native local function range(level: number)
	if level == 1 then
		return 22
	elseif level == 2 then
		return 32
	elseif level == 3 then
		return 44
	else
		return 60
	end
end

@native local function price(level: number)
	if level == 2 then
		return 60
	elseif level == 3 then
		return 200
	elseif level == 4 then
		return 600
	else
		return 0
	end
end

@native local function beeps(distance: number, level: number)
	local reach: number = range(level)

	if distance >= reach then
		return 0
	end

	local _1 = 1 + math.floor(7 * (1 - distance / reach))
	if _1 * 0 ~= 0 then rivet_whole("math.floor") end
	return _1
end

local function title(found: number)
	return if found >= 200 then "Pirate's bane" else if found >= 60 then "Treasure hunter" else if found >= 15 then "Shell seeker" else "Beachcomber"
end

local SAND: Color3 = Color3.fromRGB(232, 210, 160)
local WET: Color3 = Color3.fromRGB(196, 170, 120)
local SEA: Color3 = Color3.fromRGB(60, 150, 190)
local BARK: Color3 = Color3.fromRGB(110, 78, 50)
local LEAF: Color3 = Color3.fromRGB(60, 140, 70)
local WOOD: Color3 = Color3.fromRGB(150, 104, 62)
local BRASS: Color3 = Color3.fromRGB(214, 170, 70)
local PANEL: Color3 = Color3.fromRGB(30, 34, 40)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 224)
local GOLD: Color3 = Color3.fromRGB(250, 210, 100)
local FAR: Color3 = Color3.fromRGB(120, 200, 255)
local NEAR: Color3 = Color3.fromRGB(255, 90, 60)

local function find_color(find: string)
	if find == "BottleCap" then
		return Color3.fromRGB(200, 60, 60)
	elseif find == "OldCoin" then
		return Color3.fromRGB(170, 120, 70)
	elseif find == "SilverRing" then
		return Color3.fromRGB(210, 220, 230)
	elseif find == "Doubloon" then
		return GOLD
	else
		return Color3.fromRGB(255, 120, 230)
	end
end

local SPAWN: vector = Vector3.new(0, 0, -40)

@native local function build_beach()
	local it = workspace:FindFirstChild("Baseplate")

	if it ~= nil then
		it:Destroy()
	end

	Lighting.ClockTime = 15.5
	Lighting.Brightness = 2.4
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 140, 130)
	local cove = Instance.new("Folder")
	cove.Name = "Cove"

	do
		do
			local _2 = Instance.new("Part")
			_2.Name = "Sand"
			_2.Size = Vector3.new(440, 4, 150)
			_2.CFrame = CFrame.new(0, -2, -10)
			_2.Color = SAND
			_2.Material = Enum.Material.Sand
			_2.Anchored = true
			_2.Parent = cove
		end

		do
			local _3 = Instance.new("Part")
			_3.Name = "Shore"
			_3.Size = Vector3.new(440, 4, 24)
			_3.CFrame = CFrame.new(0, -2.05, 72)
			_3.Color = WET
			_3.Material = Enum.Material.Sand
			_3.Anchored = true
			_3.Parent = cove
		end

		do
			local _4 = Instance.new("Part")
			_4.Name = "Seabed"
			_4.Size = Vector3.new(440, 4, 220)
			_4.CFrame = CFrame.new(0, -8, 190)
			_4.Color = WET
			_4.Material = Enum.Material.Sand
			_4.Anchored = true
			_4.Parent = cove
		end

		do
			local _5 = Instance.new("Part")
			_5.Name = "Sea"
			_5.Size = Vector3.new(440, 6, 240)
			_5.CFrame = CFrame.new(0, -3.4, 190)
			_5.Color = SEA
			_5.Material = Enum.Material.Glass
			_5.Transparency = 0.35
			_5.Anchored = true
			_5.CanCollide = false
			_5.Parent = cove
		end

		do
			local _6 = Instance.new("SpawnLocation")
			_6.Size = Vector3.new(8, 1, 8)
			_6.CFrame = CFrame.new(SPAWN + Vector3.new(0, 0.5, 0))
			_6.Color = WOOD
			_6.Material = Enum.Material.WoodPlanks
			_6.Anchored = true
			_6.Neutral = true
			_6.Parent = cove
		end
	end

	cove.Parent = workspace

	for i = 0, 8 do
		local x: number = -200 + i * 50 + math.random(-10, 10)

		do
			local _7 = Instance.new("Part")
			_7.Name = "Dune"
			_7.Shape = Enum.PartType.Ball
			_7.Size = Vector3.new(60, 60, 60)
			_7.CFrame = CFrame.new(x, -18, -100 + math.random(-6, 6))
			_7.Color = SAND
			_7.Material = Enum.Material.Sand
			_7.Anchored = true
			_7.Parent = cove
		end
	end

	for i = 0, 9 do
		palm(Vector3.new(-190 + i * 47 + math.random(-8, 8), 0, -78 + math.random(-4, 6)), cove)
	end

	for _ = 1, 7 do
		do
			local _8 = Instance.new("Part")
			_8.Name = "Driftwood"
			_8.Shape = Enum.PartType.Cylinder
			_8.Size = Vector3.new(math.random(6, 12), 1, 1)
			_8.CFrame = CFrame.new(math.random(-180, 180), 0.4, math.random(30, 55)) * CFrame.Angles(0, math.rad(math.random(0, 180)), 0)
			_8.Color = BARK
			_8.Material = Enum.Material.Wood
			_8.Anchored = true
			_8.Parent = cove
		end
	end

	stand(cove)
end

@native function palm(at: vector, cove)
	local lean: number = math.rad(math.random(-12, 12))
	local top: vector = at + Vector3.new(math.sin(lean) * -14, 18, 0)

	do
		local _9 = Instance.new("Part")
		_9.Name = "Trunk"
		_9.Shape = Enum.PartType.Cylinder
		_9.Size = Vector3.new(19, 1.6, 1.6)
		_9.CFrame = CFrame.new(at + Vector3.new(math.sin(lean) * -7, 9, 0)) * CFrame.Angles(0, 0, math.rad(90) + lean)
		_9.Color = BARK
		_9.Material = Enum.Material.Wood
		_9.Anchored = true
		_9.Parent = cove
	end

	for k = 0, 4 do
		do
			local _10 = Instance.new("Part")
			_10.Name = "Frond"
			_10.Size = Vector3.new(1, 0.3, 9)
			_10.CFrame = CFrame.new(top) * CFrame.Angles(0, math.rad(k * 72), 0) * CFrame.new(0, -1, 4) * CFrame.Angles(math.rad(-20), 0, 0)
			_10.Color = LEAF
			_10.Material = Enum.Material.Grass
			_10.Anchored = true
			_10.CanCollide = false
			_10.Parent = cove
		end
	end
end

@native function stand(cove)
	local at: vector = Vector3.new(14, 0, -48)

	do
		local _11 = Instance.new("Part")
		_11.Name = "Counter"
		_11.Size = Vector3.new(10, 3.5, 3)
		_11.CFrame = CFrame.new(at + Vector3.new(0, 1.75, 0))
		_11.Color = WOOD
		_11.Material = Enum.Material.WoodPlanks
		_11.Anchored = true
		_11.Parent = cove
	end

	do
		local _12 = Instance.new("Part")
		_12.Name = "Awning"
		_12.Size = Vector3.new(12, 0.4, 6)
		_12.CFrame = CFrame.new(at + Vector3.new(0, 7.5, -1))
		_12.Color = Color3.fromRGB(220, 80, 70)
		_12.Material = Enum.Material.Fabric
		_12.Anchored = true
		_12.Parent = cove
	end

	for _, x: number in {-5.5, 5.5} do
		do
			local _13 = Instance.new("Part")
			_13.Name = "Post"
			_13.Size = Vector3.new(0.6, 7.5, 0.6)
			_13.CFrame = CFrame.new(at + Vector3.new(x, 3.75, -3.5))
			_13.Color = WOOD
			_13.Anchored = true
			_13.Parent = cove
		end
	end

	local part = Instance.new("Part")
	part.Name = "Sign"
	part.Size = Vector3.new(8, 2, 0.4)
	part.CFrame = CFrame.new(at + Vector3.new(0, 5.6, 1.6))
	part.Color = WOOD
	part.Anchored = true

	do
		local surfacegui = Instance.new("SurfaceGui")
		surfacegui.Face = Enum.NormalId.Back

		do
			do
				local _14 = Instance.new("TextLabel")
				_14.Text = "DETECTORS"
				_14.Size = UDim2.new(1, 0, 1, 0)
				_14.BackgroundTransparency = 1
				_14.TextColor3 = LIGHT
				_14.TextScaled = true
				_14.Font = Enum.Font.BuilderSansBold
				_14.Parent = surfacegui
			end
		end

		surfacegui.Parent = part
	end

	part.Parent = cove
end

Comber.loaded:Connect(rivet_thread("`on` at comber.rivet:26", function(player, comber: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	do
		do
			local _15 = Instance.new("IntValue")
			_15.Name = "Coins"

			local function _16()
				return comber.coins
			end

			rivet_follow(_15, "Value", _16, rivet_shows[3])
			_15.Parent = folder
		end

		do
			local _17 = Instance.new("IntValue")
			_17.Name = "Found"

			local function _18()
				return comber.found
			end

			rivet_follow(_17, "Value", _18, rivet_shows[5])
			_17.Parent = folder
		end
	end

	folder.Parent = player
end, true))

local function keep(player, find: string)
	local comber: {any} = Comber.saves[player]

	if comber == nil then
		return
	end

	local was: string = title(comber.found)
	comber.coins += worth(find)
	rivet_show(rivet_shows[3])
	rivet_dirty(Comber, comber)
	comber.found += 1
	rivet_show(rivet_shows[5])
	rivet_dirty(Comber, comber)
	local comber_finds: {any} = comber.finds
	comber_finds[find] = (comber_finds[find] or 0) + 1
	rivet_dirty(Comber, comber)
	remote_tell:FireClient(player, `{find_name(find)}! +{worth(find)} coins`)
	local comber_found: number = comber.found

	if title(comber_found) ~= was then
		remote_tell:FireClient(player, `You are now a {title(comber_found)}`)
	end
end

local function upgrade(player)
	local comber: {any} = Comber.saves[player]

	if comber == nil then
		return
	end

	if comber.level >= 4 then
		remote_tell:FireClient(player, "That is the best detector on the coast")
		return
	end

	local cost: number = price(comber.level + 1)

	if comber.coins < cost then
		remote_tell:FireClient(player, `The next detector costs {cost} coins`)
		return
	end

	comber.coins -= cost
	rivet_show(rivet_shows[3])
	rivet_dirty(Comber, comber)
	comber.level += 1
	rivet_dirty(Comber, comber)
	remote_tell:FireClient(player, `Detector {comber.level}: it hears treasure further off`)
end

remote_upgrade.OnServerEvent:Connect(rivet_thread("remote `upgrade`", function(player)
	if not remote_upgrade_limit(player) then
		return
	end

	rivet_heard(player, "upgrade", "")
	upgrade(player)
end, true))

local buried: {any} = {}
local last_dig: {any} = {}

local function bury(at: vector, find: string)
	table.insert(buried, {at = at, find = find})
end

@native local function bury_somewhere()
	local x: number = math.random(-190, 190)
	local z: number = math.random(-70, 50)

	if z < -30 and math.abs(x) < 24 then
		x += 50
	end

	bury(Vector3.new(x, 0, z), pick(math.random(1, 100)))
end

@native local function bury_all()
	for _ = 1, 14 do
		bury_somewhere()
	end
end

@native local function flat(a: vector, b: vector)
	return vector.magnitude(Vector3.new(a.X - b.X, 0, a.Z - b.Z))
end

@native local function nearest(at: vector)
	local best: number = 1000

	for _, spot: {any} in buried do
		best = math.min(best, flat(spot.at, at))
	end

	return best
end

@native local function dig(player)
	local root
	local it_ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it_ ~= nil then
		root = rivet_child_sure(it_, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return nil
	end

	local now: number = os.clock()

	if now - (last_dig[player] or -10) < 0.8 then
		return nil
	end

	last_dig[player] = now
	local here: vector = root.Position
	local hit: {any}? = nil

	for _, spot: {any} in buried do
		if flat(spot.at, here) <= 6 then
			hit = spot
			break
		end
	end

	local spot: {any}? = hit

	if spot ~= nil then
		do
			local _19 = 0

			for _20 = 1, #buried do
				local b = buried[_20]

				if b ~= spot then
					_19 += 1
					buried[_19] = b
				end
			end

			for _20 = #buried, _19 + 1, -1 do
				buried[_20] = nil
			end
		end

		keep(player, spot.find)
		raise(spot.at, spot.find)

		task.delay(10, rivet_thread("`after` at treasure.rivet:84", function()
			bury_somewhere()
		end, true))

		return spot.find
	end

	puff(here)
	remote_tell:FireClient(player, "Only sand here")
	return nil
end

Players.PlayerRemoving:Connect(rivet_thread("`on` at treasure.rivet:96", function(player)
	last_dig[player] = nil
end, true))

function puff(at: vector)
	local dust = Instance.new("Part")
	dust.Name = "Puff"
	dust.Size = Vector3.new(1, 1, 1)
	dust.CFrame = CFrame.new(at.X, 0.2, at.Z)
	dust.Transparency = 1
	dust.Anchored = true
	dust.CanCollide = false
	dust.Parent = workspace
	local burst = Instance.new("ParticleEmitter")
	burst.Color = ColorSequence.new(SAND)
	burst.Rate = 0
	burst.Speed = NumberRange.new(6, 10)
	burst.Lifetime = NumberRange.new(0.4, 0.8)
	burst.SpreadAngle = Vector2.new(60, 60)
	burst.Parent = dust
	burst:Emit(24)

	task.delay(1.5, rivet_thread("`after` at treasure.rivet:122", function()
		dust:Destroy()
	end, true))
end

function raise(at: vector, find: string)
	local model = Instance.new("Model")
	model.Name = "Chest"

	do
		local part_ = Instance.new("Part")
		part_.Name = "Base"
		part_.Size = Vector3.new(3, 1.6, 2)
		part_.Color = WOOD
		part_.Material = Enum.Material.WoodPlanks
		part_.Anchored = true
		part_.CanCollide = false

		do
			do
				local _21 = Instance.new("PointLight")
				_21.Name = "Glow"
				_21.Color = find_color(find)
				_21.Range = 10
				_21.Brightness = 0
				_21.Parent = part_
			end
		end

		part_.Parent = model

		do
			local _22 = Instance.new("Part")
			_22.Name = "Lid"
			_22.Size = Vector3.new(3, 0.6, 2)
			_22.Color = BRASS
			_22.Material = Enum.Material.Metal
			_22.Anchored = true
			_22.CanCollide = false
			_22.Parent = model
		end

		do
			local _23 = Instance.new("Part")
			_23.Name = "Prize"
			_23.Shape = Enum.PartType.Ball
			_23.Size = Vector3.new(0.9, 0.9, 0.9)
			_23.Color = find_color(find)
			_23.Material = Enum.Material.Neon
			_23.Anchored = true
			_23.CanCollide = false
			_23.Parent = model
		end
	end

	model.Parent = workspace
	local chest = rivet_as_kids(model, rivet_kids_Chest, false)

	if chest == nil then
		return
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at treasure.rivet:163", @native function()
		for step = 0, 16 do
			local base: CFrame = CFrame.new(at.X, -1.6 + step * 0.15, at.Z)
			rivet_child_sure(chest, "Base").CFrame = base
			rivet_child_sure(chest, "Lid").CFrame = base * CFrame.new(0, 1.1, 0)
			rivet_child_sure(chest, "Prize").CFrame = base * CFrame.new(0, 0.4, 0)
			task.wait(0.04)
		end

		remote_unearthed:FireAllClients(rivet_pack.unearthed(chest, find))
		task.wait(7)
		chest:Destroy()
	end)), chest))
end

local heard: {any} = {}

local function make_detector(player, pack)
	local _24 = pack:FindFirstChild("Detector") ~= nil

	if not _24 then
		local _25
		local it__ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it__ ~= nil then
			_25 = it__:FindFirstChild("Detector")
		else
			_25 = nil
		end

		_24 = _25 ~= nil
	end

	if _24 then
		return
	end

	local tool = Instance.new("Tool")
	tool.Name = "Detector"
	tool.ToolTip = "Click to dig"
	tool.CanBeDropped = false

	do
		local handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Size = Vector3.new(0.3, 0.3, 4)
		handle.Color = BRASS
		handle.Material = Enum.Material.Metal
		handle.CanCollide = false

		do
			do
				local _26 = Instance.new("PointLight")
				_26.Name = "Lamp"
				_26.Color = FAR
				_26.Range = 6
				_26.Brightness = 0
				_26.Parent = handle
			end

			do
				local _27 = Instance.new("Sound")
				_27.Name = "Beep"
				_27.SoundId = "rbxasset://sounds/electronicpingshort.wav"
				_27.Volume = 0.35
				_27.Parent = handle
			end
		end

		handle.Parent = tool
		local coil = Instance.new("Part")
		coil.Name = "Coil"
		coil.Shape = Enum.PartType.Cylinder
		coil.Size = Vector3.new(0.2, 1.8, 1.8)
		coil.CFrame = CFrame.new(0, -0.3, -2.2) * CFrame.Angles(0, 0, math.rad(90))
		coil.Color = Color3.fromRGB(40, 40, 46)
		coil.Material = Enum.Material.Metal
		coil.CanCollide = false
		coil.Massless = true
		coil.Parent = tool

		do
			local _28 = Instance.new("WeldConstraint")
			_28.Part0 = handle
			_28.Part1 = coil
			_28.Parent = tool
		end
	end

	tool.Parent = pack

	rivet_until(tool.Activated:Connect(rivet_thread("`on` at detector.rivet:47", function()
		local _: string? = dig(player)
	end, true)), tool)
end

Players.PlayerAdded:Connect(rivet_thread("`on` at detector.rivet:53", function(player)
	player.CharacterAdded:Connect(rivet_thread("`on` at detector.rivet:54", function(body)
		local character = rivet_wait_kids(body, nil, rivet_kids_Character, "detector.rivet:55")

		if character == nil then
			return
		end

		local pack = rivet_wait_kids(player, "Backpack", "Backpack", "detector.rivet:56")

		if pack == nil then
			return
		end

		make_detector(player, pack)
		rivet_child_sure(character, "Humanoid").WalkSpeed = 18
	end))
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at detector.rivet:62", function(player)
	heard[player] = nil
end, true))

local function listen()
	task.spawn(rivet_thread("`spawn` at detector.rivet:68", @native function()
		while true do
			task.wait(0.2)

			for _, player in Players:GetPlayers() do
				local comber: {any} = Comber.saves[player]

				if comber == nil then
					continue
				end

				local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

				if character == nil then
					continue
				end

				local now: number = if character:FindFirstChild("Detector") ~= nil then beeps(nearest(rivet_child_sure(character, "HumanoidRootPart").Position), comber.level) else 0

				if now ~= (heard[player] or 0) then
					heard[player] = now
					remote_beep:FireClient(player, rivet_pack.beep(now))
				end
			end
		end
	end))
end

build_beach()
bury_all()
listen()
rivet_saved_start({Comber})
return nil
