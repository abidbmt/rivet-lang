--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 1482 151 1492 0 1494 16 1495 17 1496 16 1498 20 1499 21 1502 22 1503 21 1504 23 1505 21 1506 24 1507 21 1509 27 1510 21 1512 31 1513 32 1514 33 1515 32 1516 34 1517 32 1518 35 1519 32 1520 31 1522 40 1523 41 1524 42 1525 41 1526 43 1527 41 1528 44 1529 41 1530 40 1532 49 1533 50 1534 51 1535 50 1536 52 1537 50 1538 53 1539 50 1540 49 1542 57 1543 58 1544 57 1546 61 1547 62 1549 64 1550 65 1553 68 1554 65 1556 72 1557 73 1559 75 1560 76 1563 79 1564 76 1566 83 1567 84 1568 85 1570 87 1571 88 1574 91 1575 88 1577 95 1578 96 1579 95 1581 99 1582 100 1583 99 1585 104 1586 105 1587 104 1589 174 1590 175 1594 176 1606 177 1619 175 1622 182 1623 183 1624 184 1625 185 1626 186 1627 187 1628 188 1629 189 1630 190 1631 191 1632 192 1634 194 1635 195 1636 196 1637 195 1638 197 1639 195 1640 198 1641 195 1642 194 1644 213 1645 214 1646 215 1649 218 1650 219 1653 223 1654 224 1655 225 1657 227 1658 228 1659 229 1663 233 1664 234 1665 236 1669 237 1671 238 1672 239 1673 240 1674 241 1675 242 1676 243 1677 237 1680 246 1682 247 1683 248 1684 249 1685 250 1686 251 1687 252 1688 246 1692 236 1693 257 1695 259 1696 260 1698 262 1699 263 1700 264 1701 265 1705 269 1706 270 1707 271 1708 272 1709 273 1710 274 1711 275 1712 276 1714 279 1716 280 1717 281 1718 282 1719 283 1720 284 1721 285 1722 286 1723 279 1725 289 1728 292 1729 293 1731 294 1732 295 1733 296 1734 297 1735 298 1736 299 1737 300 1738 293 1740 303 1741 304 1742 305 1743 306 1744 307 1745 308 1746 309 1747 312 1750 319 1751 320 1764 321 1765 320 1767 325 1768 327 1774 329 1775 330 1778 333 1779 334 1780 335 1783 338 1785 340 1786 341 1787 342 1790 345 1792 346 1794 347 1795 348 1798 326 1811 352 1812 354 1818 356 1819 357 1820 358 1823 361 1824 362 1825 363 1828 366 1830 367 1831 368 1834 369 1837 370 1839 371 1842 353 1855 376 1856 377 1857 378 1858 379 1862 383 1863 379 1865 386 1866 387 1867 388 1870 391 1871 388 1873 448 1875 457 1876 459 1882 461 1883 462 1886 465 1887 466 1888 467 1891 470 1892 471 1893 472 1896 475 1914 476 1915 477 1916 478 1919 458 1934 481 1935 482 1936 483 1937 484 1941 488 1942 484 1944 491 1945 492 1963 493 1966 497 1967 499 1973 500 1979 501 1980 502 1987 504 1991 505 1992 506 1995 509 1998 510 1999 511 2002 514 2005 515 2006 516 2009 519 2013 520 2017 521 2020 522 2023 523 2025 524 2027 525 2028 526 2031 498 2040 529 2041 531 2047 532 2048 533 2051 530 2060 537 2061 538 2062 539 2063 540 2067 544 2086 847 2087 0", {"rules.rivet", 0, "grower.rivet", 147, "look.rivet", 179, "orchard.rivet", 200, "picking.rivet", 313, "trading.rivet", 433, "screen.rivet", 610, "main.rivet", 844}, debug.info(1, "l") - 15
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
	false,
	rivet_set(), -- Grower.coins
	rivet_set(), -- Grower.pies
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

local function rivet_Tree_fruit(i: Instance): any
	local v = i:GetAttribute("fruit")

	if v == "Apple" or v == "Pear" or v == "Plum" then
		return v
	end

	return "Apple"
end

local function rivet_Tree_ripe(i: Instance): any
	local v = i:GetAttribute("ripe")

	if type(v) == "boolean" then
		return v
	end

	return true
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
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_pick = Instance.new("RemoteEvent")
remote_pick.Name = "pick"
remote_pick.Parent = rivet_remotes
local remote_sell = Instance.new("RemoteEvent")
remote_sell.Name = "sell"
remote_sell.Parent = rivet_remotes
local remote_show_offer = Instance.new("RemoteEvent")
remote_show_offer.Name = "show_offer"
remote_show_offer.Parent = rivet_remotes
local remote_offer = Instance.new("RemoteEvent")
remote_offer.Name = "offer"
remote_offer.Parent = rivet_remotes
local remote_accept = Instance.new("RemoteEvent")
remote_accept.Name = "accept"
remote_accept.Parent = rivet_remotes
local remote_decline = Instance.new("RemoteEvent")
remote_decline.Name = "decline"
remote_decline.Parent = rivet_remotes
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

local remote_pick_limit = rivet_limit(4)
local remote_sell_limit = rivet_limit(2)
local remote_offer_limit = rivet_limit(2)
local remote_accept_limit = rivet_limit(2)
local remote_decline_limit = rivet_limit(2)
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

	local names_Fruit = {"Apple", "Pear", "Plum"}

	function rivet_unpack.offer(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if type(x) ~= "table" then
			return false
		end

		local len, at = buffer.len(b), 0
		local xn = 0
		xn += 1
		local a1 = x[xn]

		if not (typeof(a1) == "Instance" and a1:IsA("Player")) then
			return false
		end

		if at + 1 > len then
			return false
		end

		local a2 = names_Fruit[buffer.readu8(b, at) + 1]

		if a2 == nil then
			return false
		end

		at += 1
		local a3
		a3, at = readint(b, at, len)

		if a3 == nil then
			return false
		end

		local a4
		a4, at = readint(b, at, len)

		if a4 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1, a2, a3, a4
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

local Grower = rivet_saved("Grower", function()
	return {coins = 0, basket = {}, picked = 0, pies = 0, trades = 0}
end, {
	{"coins", "int", nil},
	{"basket", {key = {cases = {Apple = true, Pear = true, Plum = true}}, map = "int"}, nil},
	{"picked", "int", nil},
	{"pies", "int", nil},
	{"trades", "int", nil},
}, rivet_dirty)

local tree

local function fruits()
	return {"Apple", "Pear", "Plum"}
end

@native local function fruit_name(fruit: string, count: number)
	local one: string

	if fruit == "Apple" then
		one = "Apple"
	elseif fruit == "Pear" then
		one = "Pear"
	else
		one = "Plum"
	end

	return if count == 1 then `1 {one}` else `{count} {one}s`
end

@native local function price(fruit: string)
	if fruit == "Apple" then
		return 2
	elseif fruit == "Pear" then
		return 3
	else
		return 5
	end
end

local function crop(fruit: string)
	if fruit == "Apple" then
		return 4
	elseif fruit == "Pear" then
		return 3
	else
		return 2
	end
end

@native local function needs(fruit: string)
	if fruit == "Apple" then
		return 3
	elseif fruit == "Pear" then
		return 2
	else
		return 1
	end
end

@native local function held(basket: {any}, fruit: string)
	return basket[fruit] or 0
end

@native local function basket_count(basket: {any})
	local n: number = 0

	for _, fruit: string in fruits() do
		n = n + held(basket, fruit)
	end

	return n
end

@native local function pies_in(basket: {any})
	local pies: number = 24

	for _, fruit: string in fruits() do
		pies = math.min(pies, held(basket, fruit) // rivet_nonzero(needs(fruit), "//"))
	end

	return pies
end

@native local function sale(basket: {any})
	local pies: number = pies_in(basket)
	local coins: number = pies * 40

	for _, fruit: string in fruits() do
		coins = coins + (held(basket, fruit) - pies * needs(fruit)) * price(fruit)
	end

	return coins
end

local function room_for(basket: {any}, count: number)
	return math.max(0, math.min(count, 24 - basket_count(basket)))
end

local function fair_price(asked: number)
	return asked >= 1 and asked <= 999
end

local function title(pies: number)
	return if pies >= 50 then "Orchard keeper" else if pies >= 20 then "Master baker" else if pies >= 5 then "Baker" else if pies >= 1 then "Picker" else "Newcomer"
end

Grower.loaded:Connect(rivet_thread("`on` at grower.rivet:27", function(player, grower: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	do
		do
			local _1 = Instance.new("IntValue")
			_1.Name = "Coins"

			local function _2()
				return grower.coins
			end

			rivet_follow(_1, "Value", _2, rivet_shows[4])
			_1.Parent = folder
		end

		do
			local _3 = Instance.new("IntValue")
			_3.Name = "Pies"

			local function _4()
				return grower.pies
			end

			rivet_follow(_3, "Value", _4, rivet_shows[5])
			_3.Parent = folder
		end
	end

	folder.Parent = player
end, true))

local PANEL: Color3 = Color3.fromRGB(34, 30, 26)
local LIGHT: Color3 = Color3.fromRGB(240, 232, 214)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(110, 106, 100)
local GRASS: Color3 = Color3.fromRGB(96, 150, 70)
local PATH: Color3 = Color3.fromRGB(176, 150, 110)
local BARK: Color3 = Color3.fromRGB(96, 66, 44)
local LEAF: Color3 = Color3.fromRGB(70, 120, 60)
local WOOD: Color3 = Color3.fromRGB(150, 104, 64)
local AWNING: Color3 = Color3.fromRGB(200, 70, 60)
local OFFER: Color3 = Color3.fromRGB(120, 200, 140)

local function fruit_color(fruit: string)
	if fruit == "Apple" then
		return Color3.fromRGB(220, 50, 50)
	elseif fruit == "Pear" then
		return Color3.fromRGB(200, 210, 80)
	else
		return Color3.fromRGB(120, 60, 160)
	end
end

local function paint(tree_)
	tree_.Color = if rivet_Tree_ripe(tree_) then fruit_color(rivet_Tree_fruit(tree_)) else LEAF
	tree_.Material = if rivet_Tree_ripe(tree_) then Enum.Material.SmoothPlastic else Enum.Material.Grass
end

rivet_tag_signal("Tree", "BasePart", true):Connect(rivet_thread("`on` at orchard.rivet:18", function(tree_)
	paint(tree_)
end, true))

local function regrow(tree_)
	tree_:SetAttribute("ripe", false)
	paint(tree_)

	rivet_until(task.delay(15, rivet_thread("`after` at orchard.rivet:27", function()
		tree_:SetAttribute("ripe", true)
		paint(tree_)
	end, true)), tree_)
end

@native local function plant_orchard()
	Lighting.ClockTime = 16.5
	local orchard = Instance.new("Folder")
	orchard.Name = "Orchard"

	do
		do
			local _5 = Instance.new("Part")
			_5.Name = "Meadow"
			_5.Size = Vector3.new(120, 1, 120)
			_5.CFrame = CFrame.new(0, 0.5, 0)
			_5.Color = GRASS
			_5.Material = Enum.Material.Grass
			_5.Anchored = true
			_5.Parent = orchard
		end

		do
			local _6 = Instance.new("Part")
			_6.Name = "Path"
			_6.Size = Vector3.new(8, 1.1, 120)
			_6.CFrame = CFrame.new(0, 0.55, 0)
			_6.Color = PATH
			_6.Material = Enum.Material.Ground
			_6.Anchored = true
			_6.Parent = orchard
		end
	end

	orchard.Parent = workspace
	local rows: {any} = {"Apple", "Pear", "Plum"}

	for row = 1, 3 do
		local fruit: string = rows[row] or rivet_past_end(rows, row)

		for i = 0, 3 do
			local z: number = -40 + row * 24 + 0
			tree(Vector3.new(-18 - i * 12, 0, z), fruit, orchard)
			tree(Vector3.new(18 + i * 12, 0, z), fruit, orchard)
		end
	end

	local counter = Instance.new("Part")
	counter.Name = "Stall"
	counter.Size = Vector3.new(12, 4, 4)
	counter.CFrame = CFrame.new(0, 3, -50)
	counter.Color = WOOD
	counter.Material = Enum.Material.WoodPlanks
	counter.Anchored = true
	counter.Parent = orchard

	do
		local _7 = Instance.new("Part")
		_7.Name = "Awning"
		_7.Size = Vector3.new(14, 1, 7)
		_7.CFrame = CFrame.new(0, 10, -51)
		_7.Color = AWNING
		_7.Material = Enum.Material.Fabric
		_7.Anchored = true
		_7.Parent = orchard
	end

	rivet_tag(counter, "Stall")
end

@native function tree(at: vector, fruit: string, orchard)
	do
		local _8 = Instance.new("Part")
		_8.Name = "Trunk"
		_8.Size = Vector3.new(1.6, 8, 1.6)
		_8.CFrame = CFrame.new(at + Vector3.new(0, 5, 0))
		_8.Color = BARK
		_8.Material = Enum.Material.Wood
		_8.Anchored = true
		_8.Parent = orchard
	end

	local crown = Instance.new("Part")
	crown.Name = "Tree"
	crown.Shape = Enum.PartType.Ball
	crown.Size = Vector3.new(8, 8, 8)
	crown.CFrame = CFrame.new(at + Vector3.new(0, 11, 0))
	crown.Anchored = true
	crown.Parent = orchard
	rivet_tag(crown, "Tree", "fruit", fruit)
end

local function near(player, part)
	local root
	local it = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it ~= nil then
		root = rivet_child_sure(it, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return false
	end

	return vector.magnitude(root.Position - part.Position) <= 12 + vector.magnitude(part.Size) / 2
end

local function pick(player, tree_)
	local grower: {any} = Grower.saves[player]

	if grower == nil then
		return
	end

	if not rivet_Tree_ripe(tree_) then
		return
	end

	if not near(player, tree_) then
		remote_tell:FireClient(player, "Walk up to the tree to pick it")
		return
	end

	local count: number = room_for(grower.basket, crop(rivet_Tree_fruit(tree_)))

	if count == 0 then
		remote_tell:FireClient(player, "Your basket is full: sell at the stall")
		return
	end

	grower.basket[rivet_Tree_fruit(tree_)] = held(grower.basket, rivet_Tree_fruit(tree_)) + count
	rivet_dirty(Grower, grower)
	grower.picked += count
	rivet_dirty(Grower, grower)
	remote_tell:FireClient(player, `+{fruit_name(rivet_Tree_fruit(tree_), count)}`)
	regrow(tree_)
end

remote_pick.OnServerEvent:Connect(rivet_thread("remote `pick`", function(player, tree_)
	if not remote_pick_limit(player) then
		return
	end

	if not (typeof(tree_) == "Instance" and tree_:IsA("BasePart") and tree_:HasTag("Tree")) then
		return
	end

	rivet_heard(player, "pick", "i", tree_)
	pick(player, tree_)
end, true))

local function sell(player, stall)
	local grower: {any} = Grower.saves[player]

	if grower == nil then
		return
	end

	if not near(player, stall) then
		remote_tell:FireClient(player, "Walk up to the stall to sell")
		return
	end

	if basket_count(grower.basket) == 0 then
		remote_tell:FireClient(player, "Your basket is empty: click a ripe tree to pick it")
		return
	end

	local grower_basket: {any} = grower.basket
	local pies: number = pies_in(grower_basket)
	local coins: number = sale(grower_basket)
	grower.coins += coins
	rivet_show(rivet_shows[4])
	rivet_dirty(Grower, grower)
	grower.pies += pies
	rivet_show(rivet_shows[5])
	rivet_dirty(Grower, grower)
	grower.basket = {}
	rivet_dirty(Grower, grower)
	remote_tell:FireClient(player, if pies > 0 then `Baked {pies} pies and sold the rest: +{coins} coins` else `Sold your fruit: +{coins} coins`)
end

remote_sell.OnServerEvent:Connect(rivet_thread("remote `sell`", function(player, stall)
	if not remote_sell_limit(player) then
		return
	end

	if not (typeof(stall) == "Instance" and stall:IsA("BasePart") and stall:HasTag("Stall")) then
		return
	end

	rivet_heard(player, "sell", "i", stall)
	sell(player, stall)
end, true))

@native local function ripe_tree(fruit: string)
	for _, tree_ in rivet_tagged("Tree", "BasePart") do
		if rivet_Tree_fruit(tree_) == fruit and rivet_Tree_ripe(tree_) then
			return tree_
		end
	end

	return nil
end

@native local function the_stall()
	for _, stall in rivet_tagged("Stall", "BasePart") do
		return stall
	end

	return nil
end

local offers: {any} = {}

@native local function offer(player, buyer, fruit: string, count: number, asked: number)
	local seller: {any} = Grower.saves[player]

	if seller == nil then
		return
	end

	if buyer == player or Grower.saves[buyer] == nil then
		return
	end

	if count < 1 or held(seller.basket, fruit) < count then
		remote_tell:FireClient(player, `You have {fruit_name(fruit, held(seller.basket, fruit))} to offer`)
		return
	end

	if not fair_price(asked) then
		remote_tell:FireClient(player, "A trade asks 1 to 999 coins")
		return
	end

	do
		local _9 = offers
		local _10 = 0

		for _11 = 1, #_9 do
			local o = _9[_11]

			if o.buyer ~= buyer then
				_10 += 1
				_9[_10] = o
			end
		end

		for _11 = #_9, _10 + 1, -1 do
			_9[_11] = nil
		end
	end

	table.insert(offers, {seller = player, buyer = buyer, fruit = fruit, count = count, asked = asked})
	remote_show_offer:FireClient(buyer, `{player.Name} offers {fruit_name(fruit, count)} for {asked} coins`)
	remote_tell:FireClient(player, `You offered {buyer.Name} {fruit_name(fruit, count)} for {asked} coins`)
end

remote_offer.OnServerEvent:Connect(rivet_thread("remote `offer`", function(player, ...)
	if not remote_offer_limit(player) then
		return
	end

	local rivet_ok, buyer, fruit, count, asked = rivet_unpack.offer(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "offer", "ievv", buyer, fruit, count, asked)
	offer(player, buyer, fruit, count, asked)
end, true))

@native local function offer_to(buyer)
	for _, o: {any} in offers do
		if o.buyer == buyer then
			return o
		end
	end

	return nil
end

@native local function withdraw(o: {any})
	do
		local _12 = offers
		local _13 = 0

		for _14 = 1, #_12 do
			local other = _12[_14]

			if other.buyer ~= o.buyer then
				_13 += 1
				_12[_13] = other
			end
		end

		for _14 = #_12, _13 + 1, -1 do
			_12[_14] = nil
		end
	end

	remote_show_offer:FireClient(o.buyer, "")
end

local function accept(player)
	local buyer: {any} = Grower.saves[player]

	if buyer == nil then
		return
	end

	local o: {any} = offer_to(player)

	if o == nil then
		return
	end

	withdraw(o)
	local o_seller = o.seller
	local seller: {any} = Grower.saves[o_seller]

	if seller == nil then
		return
	end

	local o_fruit: string = o.fruit
	local o_count: number = o.count

	if held(seller.basket, o_fruit) < o_count then
		remote_tell:FireClient(player, `{o_seller.Name} no longer has {fruit_name(o_fruit, o_count)}`)
		return
	end

	local o_asked: number = o.asked

	if buyer.coins < o_asked then
		remote_tell:FireClient(player, `You need {o_asked} coins for that`)
		return
	end

	local o_count_: number = o.count

	if room_for(buyer.basket, o_count_) < o_count_ then
		remote_tell:FireClient(player, `Your basket has no room for {fruit_name(o.fruit, o_count_)}`)
		return
	end

	local seller_basket: {any} = seller.basket
	local o_fruit_: string = o.fruit
	seller_basket[o_fruit_] = held(seller_basket, o_fruit_) - o.count
	rivet_dirty(Grower, seller)
	local buyer_basket: {any} = buyer.basket
	local o_fruit__: string = o.fruit
	buyer_basket[o_fruit__] = held(buyer_basket, o_fruit__) + o.count
	rivet_dirty(Grower, buyer)
	seller.coins += o.asked
	rivet_show(rivet_shows[4])
	rivet_dirty(Grower, seller)
	buyer.coins -= o.asked
	rivet_show(rivet_shows[4])
	rivet_dirty(Grower, buyer)
	seller.trades += 1
	rivet_dirty(Grower, seller)
	buyer.trades += 1
	rivet_dirty(Grower, buyer)
	remote_tell:FireClient(o.seller, `{player.Name} paid {o.asked} coins for {fruit_name(o.fruit, o.count)}`)
	remote_tell:FireClient(player, `You bought {fruit_name(o.fruit, o.count)} for {o.asked} coins`)
end

remote_accept.OnServerEvent:Connect(rivet_thread("remote `accept`", function(player)
	if not remote_accept_limit(player) then
		return
	end

	rivet_heard(player, "accept", "")
	accept(player)
end, true))

local function decline(player)
	local o: {any} = offer_to(player)

	if o == nil then
		return
	end

	withdraw(o)
	remote_tell:FireClient(o.seller, `{player.Name} turned down your offer`)
end

remote_decline.OnServerEvent:Connect(rivet_thread("remote `decline`", function(player)
	if not remote_decline_limit(player) then
		return
	end

	rivet_heard(player, "decline", "")
	decline(player)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at trading.rivet:104", @native function(player)
	for _, o: {any} in offers do
		if o.seller == player then
			remote_show_offer:FireClient(o.buyer, "")
		end
	end

	do
		local _15 = offers
		local _16 = 0

		for _17 = 1, #_15 do
			local o = _15[_17]

			if o.seller ~= player and o.buyer ~= player then
				_16 += 1
				_15[_16] = o
			end
		end

		for _17 = #_15, _16 + 1, -1 do
			_15[_17] = nil
		end
	end
end, true))

plant_orchard()
rivet_saved_start({Grower})
return nil
