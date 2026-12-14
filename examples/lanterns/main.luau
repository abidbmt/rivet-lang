--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 1355 228 1365 0 1367 37 1368 38 1370 40 1371 41 1374 44 1375 45 1378 48 1379 49 1382 52 1383 53 1386 56 1387 53 1389 59 1390 60 1391 61 1392 60 1393 62 1394 60 1395 63 1396 60 1397 64 1398 60 1399 59 1401 68 1402 69 1403 70 1404 69 1405 71 1406 69 1407 72 1408 69 1409 73 1410 69 1411 68 1413 77 1414 78 1415 79 1416 78 1417 80 1418 78 1419 81 1420 78 1421 82 1422 78 1423 77 1425 87 1426 88 1427 89 1428 88 1429 90 1430 88 1431 91 1432 88 1433 87 1435 96 1436 97 1437 98 1440 101 1441 102 1444 105 1445 106 1446 105 1448 109 1449 110 1450 111 1451 110 1452 112 1453 110 1454 109 1456 116 1457 117 1458 118 1461 121 1462 118 1464 124 1465 125 1466 126 1467 125 1468 127 1469 125 1470 124 1472 131 1473 132 1474 131 1476 145 1477 146 1478 147 1479 149 1480 147 1482 157 1483 158 1484 159 1485 160 1486 159 1488 252 1489 254 1495 256 1506 258 1508 259 1510 260 1512 261 1515 263 1519 253 1534 267 1535 268 1539 269 1551 270 1564 268 1567 275 1568 276 1569 277 1570 278 1571 279 1572 280 1573 281 1574 282 1576 284 1577 285 1578 286 1579 285 1580 287 1581 285 1582 288 1583 285 1584 289 1585 285 1586 284 1588 297 1590 299 1591 300 1592 301 1593 303 1597 304 1599 305 1600 306 1601 307 1602 308 1603 309 1604 310 1605 304 1608 313 1610 314 1611 315 1612 316 1613 317 1614 318 1615 319 1616 320 1617 313 1620 323 1622 324 1623 325 1624 326 1625 327 1626 328 1627 329 1628 323 1632 303 1634 333 1635 334 1638 337 1639 338 1643 342 1644 343 1646 345 1648 346 1649 347 1650 348 1651 349 1652 350 1653 351 1654 345 1656 354 1657 355 1658 356 1659 357 1660 358 1661 359 1662 360 1663 361 1664 362 1666 364 1667 365 1676 354 1679 370 1680 371 1681 372 1682 373 1683 374 1684 375 1685 376 1686 377 1687 378 1688 379 1690 381 1691 382 1700 371 1702 385 1703 386 1717 387 1723 388 1725 389 1726 390 1728 392 1729 393 1730 394 1735 416 1736 417 1737 418 1739 421 1740 422 1747 423 1750 422 1752 426 1753 427 1756 426 1758 430 1759 431 1763 432 1766 433 1770 437 1771 438 1772 439 1775 442 1776 444 1782 445 1783 447 1788 448 1789 447 1791 450 1792 451 1793 450 1796 455 1797 456 1799 458 1804 460 1805 461 1808 464 1817 465 1818 466 1821 467 1824 470 1825 471 1826 472 1828 473 1832 443 1845 478 1846 479 1847 480 1848 482 1849 483 1850 484 1851 485 1852 486 1853 487 1854 488 1855 489 1856 490 1858 492 1859 493 1865 494 1867 495 1868 496 1869 497 1870 498 1871 499 1872 500 1873 494 1876 503 1878 504 1879 505 1880 506 1881 507 1882 508 1883 509 1884 503 1888 493 1891 482 1892 514 1897 516 1898 526 1902 528 1903 529 1906 532 1908 534 1909 535 1911 536 1931 542 1932 543 1944 545 1945 546 1947 547 1949 549 1952 550 1956 553 1957 555 1960 556 1963 557 1967 560 1971 565 1972 566 1974 568 1975 569 1976 570 1978 572 1979 573 1982 576 1983 577 1987 581 2006 719 2007 0", {"rules.rivet", 0, "keeper.rivet", 224, "look.rivet", 272, "meadow.rivet", 291, "lanterns.rivet", 397, "screen.rivet", 582, "main.rivet", 716}, debug.info(1, "l") - 18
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

local rivet_err = table.freeze({})

local function rivet_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == rivet_err

	if err ~= (type(b) == "table" and b[1] == rivet_err) then
		return false
	end

	if err then
		return a[2] == b[2]
	end

	return a == b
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
	rivet_set(), -- Keeper.lit
	rivet_set(), -- Keeper.released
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

local function rivet_child(x: Instance, name: string, class: string): Instance?
	local c = x:FindFirstChild(name)

	if c ~= nil and c:IsA(class) then
		return c
	end

	return nil
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_pick_hue = Instance.new("RemoteEvent")
remote_pick_hue.Name = "pick_hue"
remote_pick_hue.Parent = rivet_remotes
local remote_release = Instance.new("RemoteEvent")
remote_release.Name = "release"
remote_release.Parent = rivet_remotes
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

local remote_pick_hue_limit = rivet_limit(4)
local remote_release_limit = rivet_limit(2)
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

	function rivet_unpack.pick_hue(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = names_Hue[buffer.readu8(b, at) + 1]

		if a1 == nil then
			return false
		end

		return true, a1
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

local Keeper = rivet_saved("Keeper", function()
	return {sparks = 20, hues = {["Gold"] = true}, hue = "Gold", released = 0, lit = 0}
end, {
	{"sparks", "int", nil},
	{"hues", {key = {cases = {Gold = true, Rose = true, Jade = true, Sky = true}}, map = "bool"}, nil},
	{"hue", {cases = {Gold = true, Rose = true, Jade = true, Sky = true}}, nil},
	{"released", "int", nil},
	{"lit", "int", nil},
}, rivet_dirty)

local lamp, spark, launch, light

local function check_wish(text: string, sparks: number, since_last: number)
	local wish: string = string.match(text, "^%s*(.-)%s*$")

	if wish == "" then
		return {rivet_err, "Empty"}
	end

	if string.len(wish) > 60 then
		return {rivet_err, "TooLong"}
	end

	if sparks < 10 then
		return {rivet_err, "TooPoor"}
	end

	if since_last < 5 then
		return {rivet_err, "TooSoon"}
	end

	return wish
end

local function why(e: string)
	if e == "Empty" then
		return "Write a wish first"
	elseif e == "TooLong" then
		return `A wish fits in {60} letters`
	elseif e == "TooPoor" then
		return `A lantern costs {10} sparks: gather them in the meadow`
	else
		return "Your last lantern is still lifting off"
	end
end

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

local function buy_hue(hue: string, owned: boolean, sparks: number, released: number)
	if owned then
		return 0
	end

	if released < hue_needs(hue) then
		return {rivet_err, "Locked"}
	end

	local price: number = hue_price(hue)
	return if sparks < price then {rivet_err, "TooPoor"} else price
end

local function buy_why(e: string, hue: string)
	if e == "Locked" then
		return `{hue_name(hue)} lanterns open after {hue_needs(hue)} lanterns`
	else
		return `{hue_name(hue)} lanterns cost {hue_price(hue)} sparks`
	end
end

local function may_light(owner: number, by: number, already: boolean)
	if owner == by then
		return {rivet_err, "Own"}
	end

	return if already then {rivet_err, "Already"} else nil
end

local function light_why(e: string)
	if e == "Own" then
		return "That one is yours: the others light it"
	else
		return "You lit that one already"
	end
end

local function glow_title(lit: number)
	return if lit < 3 then "Ember" else if lit < 10 then "Glow" else if lit < 30 then "Beacon" else "Star"
end

@native local function drift(from: vector, age: number, seed: number)
	local reach: number = math.min(age * 0.6, 8)
	local turn: number = age * 0.5 + seed
	return Vector3.new(from.X + math.cos(turn) * reach, from.Y + 4 + age * 3, from.Z + math.sin(turn) * reach - age * 0.8)
end

@native local function spark_spot(i: number)
	local turn: number = i * 2.39996
	local reach: number = 18 + i * 37 % 42
	return Vector3.new(math.cos(turn) * reach, 2.5, 20 + math.sin(turn) * reach * 0.5)
end

local function pick_hue(player, hue: string)
	local keeper: {any} = Keeper.saves[player]

	if keeper == nil then
		return
	end

	local keeper_sparks: number = keeper.sparks
	local _1 = keeper.hues[hue]

	if _1 == nil then
		_1 = false
	end

	local _2 = buy_hue(hue, _1, keeper_sparks, keeper.released)

	if type(_2) ~= "table" then
		local price = _2
		keeper.sparks = keeper_sparks - price
		rivet_dirty(Keeper, keeper)
		keeper.hues[hue] = true
		rivet_dirty(Keeper, keeper)
		keeper.hue = hue
		rivet_dirty(Keeper, keeper)
		remote_tell:FireClient(player, if price > 0 then `{hue_name(hue)} lanterns are yours` else `Your next lantern is {hue_name(hue)}`)
	else
		local e = _2[2]
		remote_tell:FireClient(player, buy_why(e, hue))
	end
end

remote_pick_hue.OnServerEvent:Connect(rivet_thread("remote `pick_hue`", function(player, ...)
	if not remote_pick_hue_limit(player) then
		return
	end

	local rivet_ok, hue = rivet_unpack.pick_hue(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "pick_hue", "e", hue)
	pick_hue(player, hue)
end, true))

Keeper.loaded:Connect(rivet_thread("`on` at keeper.rivet:43", function(player, keeper: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	do
		do
			local _3 = Instance.new("IntValue")
			_3.Name = "Lit"

			local function _4()
				return keeper.lit
			end

			rivet_follow(_3, "Value", _4, rivet_shows[4])
			_3.Parent = folder
		end

		do
			local _5 = Instance.new("IntValue")
			_5.Name = "Lanterns"

			local function _6()
				return keeper.released
			end

			rivet_follow(_5, "Value", _6, rivet_shows[5])
			_5.Parent = folder
		end
	end

	folder.Parent = player
end, true))

local NIGHT: Color3 = Color3.fromRGB(16, 20, 38)
local PANEL: Color3 = Color3.fromRGB(24, 26, 44)
local GOLD: Color3 = Color3.fromRGB(255, 196, 92)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 226)
local GREY: Color3 = Color3.fromRGB(86, 88, 104)
local GRASS: Color3 = Color3.fromRGB(34, 62, 44)
local WATER: Color3 = Color3.fromRGB(28, 52, 92)
local WOOD: Color3 = Color3.fromRGB(96, 70, 48)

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

local DOCK: vector = Vector3.new(0, 1.2, -24)

@native local function build_meadow()
	Lighting.ClockTime = 20.5
	Lighting.Brightness = 1
	local meadow = Instance.new("Folder")
	meadow.Name = "Meadow"

	do
		do
			local _7 = Instance.new("Part")
			_7.Name = "Grass"
			_7.Size = Vector3.new(180, 0.4, 160)
			_7.CFrame = CFrame.new(0, 0.2, 10)
			_7.Color = GRASS
			_7.Material = Enum.Material.Grass
			_7.Anchored = true
			_7.Parent = meadow
		end

		do
			local _8 = Instance.new("Part")
			_8.Name = "Lake"
			_8.Size = Vector3.new(80, 0.4, 56)
			_8.CFrame = CFrame.new(0, 0.3, -50)
			_8.Color = WATER
			_8.Material = Enum.Material.Glass
			_8.Transparency = 0.25
			_8.Anchored = true
			_8.Parent = meadow
		end

		do
			local _9 = Instance.new("Part")
			_9.Name = "Dock"
			_9.Size = Vector3.new(8, 0.6, 26)
			_9.CFrame = CFrame.new(0, 0.8, -24)
			_9.Color = WOOD
			_9.Material = Enum.Material.WoodPlanks
			_9.Anchored = true
			_9.Parent = meadow
		end
	end

	meadow.Parent = workspace

	for i = 1, 8 do
		lamp(i * 0.785398, meadow)
	end

	for i = 1, 24 do
		spark(spark_spot(i), meadow)
	end
end

@native function lamp(turn: number, meadow)
	local at: vector = Vector3.new(math.cos(turn) * 62, 0, 20 + math.sin(turn) * 40)

	do
		local _10 = Instance.new("Part")
		_10.Name = "Post"
		_10.Size = Vector3.new(0.6, 9, 0.6)
		_10.CFrame = CFrame.new(at + Vector3.new(0, 4.5, 0))
		_10.Color = WOOD
		_10.Anchored = true
		_10.Parent = meadow
	end

	local part_ = Instance.new("Part")
	part_.Name = "Lamp"
	part_.Shape = Enum.PartType.Ball
	part_.Size = Vector3.new(1.8, 1.8, 1.8)
	part_.CFrame = CFrame.new(at + Vector3.new(0, 9.4, 0))
	part_.Color = GOLD
	part_.Material = Enum.Material.Neon
	part_.Anchored = true
	part_.CanCollide = false

	do
		do
			local _11 = Instance.new("PointLight")
			_11.Color = GOLD
			_11.Range = 18
			_11.Brightness = 1.5
			_11.Parent = part_
		end
	end

	part_.Parent = meadow
end

@native function spark(at: vector, meadow)
	local mote = Instance.new("Part")
	mote.Name = "Spark"
	mote.Shape = Enum.PartType.Ball
	mote.Size = Vector3.new(1.2, 1.2, 1.2)
	mote.CFrame = CFrame.new(at)
	mote.Color = GOLD
	mote.Material = Enum.Material.Neon
	mote.Anchored = true
	mote.CanCollide = false

	do
		do
			local _12 = Instance.new("PointLight")
			_12.Color = GOLD
			_12.Range = 6
			_12.Brightness = 2
			_12.Parent = mote
		end
	end

	mote.Parent = meadow

	mote.Touched:Connect(rivet_thread("`on` at meadow.rivet:94", function(hit)
		local _14 = hit.Parent
		if _14 ~= nil and not _14:IsA("Model") then _14 = nil end
		local _13 = _14

		if _13 == nil then
			return
		end

		local player = Players:GetPlayerFromCharacter(_13)

		if player == nil then
			return
		end

		local keeper: {any} = Keeper.saves[player]

		if keeper == nil then
			return
		end

		keeper.sparks += 1
		rivet_dirty(Keeper, keeper)
		mote.Transparency = 1
		mote.CanTouch = false

		task.delay(8, rivet_thread("`after` at meadow.rivet:101", function()
			mote.Transparency = 0
			mote.CanTouch = true
		end, true))
	end, true))
end

local sky: {any} = {}
local last_release: {any} = {}
local regions: {any} = {}

local function shown_wish(player, wish: string)
	local _15, filtered = pcall(TextService.FilterStringAsync, TextService, wish, player.UserId)
	if not _15 then return {rivet_err, tostring(filtered)} end

	if filtered == nil then
		return {rivet_err, "no filter result"}
	end

	local _17, _16 = pcall(filtered.GetNonChatStringForBroadcastAsync, filtered)
	if not _17 then return {rivet_err, tostring(_16)} end
	return _16
end

local function region_of(player)
	local _19, _18 = pcall(LocalizationService.GetCountryRegionForPlayerAsync, LocalizationService, player)
	if not _19 then return {rivet_err, tostring(_18)} end
	return _18
end

Players.PlayerAdded:Connect(rivet_thread("`on` at lanterns.rivet:33", function(player)
	local _20 = region_of(player)

	if type(_20) ~= "table" then
		local region = _20
		regions[player] = region
	else
		local problem = _20[2]
		print(`No region for {player.Name}: {problem}`)
	end
end))

Players.PlayerRemoving:Connect(rivet_thread("`on` at lanterns.rivet:40", function(player)
	regions[player] = nil
	last_release[player] = nil
end, true))

local function release(player, text: string)
	local keeper: {any} = Keeper.saves[player]

	if keeper == nil then
		return
	end

	local since: number = os.clock() - (last_release[player] or -100)
	local _21
	local _22 = check_wish(text, keeper.sparks, since)

	if type(_22) ~= "table" then
		local wish = _22
		_21 = wish
	else
		local e = _22[2]
		remote_tell:FireClient(player, why(e))
		return
	end

	local wish: string = _21
	last_release[player] = os.clock()
	keeper.sparks -= 10
	rivet_dirty(Keeper, keeper)
	local _23 = shown_wish(player, wish)

	if type(_23) ~= "table" then
		local shown = _23

		if player.Parent == nil then
			return
		end

		local head
		local it = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it ~= nil then
			head = rivet_child(it, "Head", "BasePart")
		else
			head = nil
		end

		launch(player, shown, keeper.hue, (if head ~= nil then head.Position else nil) or DOCK)
		keeper.released += 1
		rivet_show(rivet_shows[5])
		rivet_dirty(Keeper, keeper)
		remote_tell:FireClient(player, "Your lantern is up. Others can click it to light it")
	else
		local problem = _23[2]
		print(`TextService could not read a wish: {problem}`)
		last_release[player] = nil
		keeper.sparks += 10
		rivet_dirty(Keeper, keeper)
		remote_tell:FireClient(player, "The wind took that wish before it could be read. Your sparks are back")
	end
end

remote_release.OnServerEvent:Connect(rivet_thread("remote `release`", function(player, text)
	if not remote_release_limit(player) then
		return
	end

	if not (type(text) == "string" and #text <= 800 and (utf8.len(text) or 201) <= 200) then
		return
	end

	rivet_heard(player, "release", "s", text)
	release(player, text)
end))

@native function launch(owner, wish: string, hue: string, from: vector)
	local region: string = regions[owner] or ""
	local signed: string = if region == "" then owner.DisplayName else `{owner.DisplayName}, {region}`
	local part = Instance.new("Part")
	part.Name = "Lantern"
	part.Size = Vector3.new(2, 2.6, 2)
	part.CFrame = CFrame.new(from + Vector3.new(0, 4, 0))
	part.Color = hue_color(hue)
	part.Material = Enum.Material.Neon
	part.Transparency = 0.15
	part.Anchored = true
	part.CanCollide = false

	do
		local billboardgui = Instance.new("BillboardGui")
		billboardgui.Size = UDim2.new(0, 220, 0, 60)
		billboardgui.StudsOffset = Vector3.new(0, 3, 0)
		billboardgui.MaxDistance = 140

		do
			do
				local _24 = Instance.new("TextLabel")
				_24.Text = wish
				_24.Size = UDim2.new(1, 0, 0.65, 0)
				_24.BackgroundTransparency = 1
				_24.TextColor3 = LIGHT
				_24.TextScaled = true
				_24.Font = Enum.Font.BuilderSansBold
				_24.Parent = billboardgui
			end

			do
				local _25 = Instance.new("TextLabel")
				_25.Text = signed
				_25.Position = UDim2.new(0, 0, 0.65, 0)
				_25.Size = UDim2.new(1, 0, 0.35, 0)
				_25.BackgroundTransparency = 1
				_25.TextColor3 = hue_color(hue)
				_25.TextScaled = true
				_25.Parent = billboardgui
			end
		end

		billboardgui.Parent = part
	end

	part.Parent = workspace
	local glow = Instance.new("PointLight")
	glow.Color = hue_color(hue)
	glow.Range = 14
	glow.Brightness = 1
	glow.Parent = part
	local lantern: {any} = {part = part, glow = glow, owner = owner, from = from, born = os.clock(), seed = #sky, lit_by = {}}
	local detector = Instance.new("ClickDetector")
	detector.MaxActivationDistance = 300
	detector.Parent = part

	detector.MouseClick:Connect(rivet_thread("`on` at lanterns.rivet:131", function(by)
		light(lantern, by)
	end, true))

	table.insert(sky, lantern)

	if #sky > 40 then
		(sky[1] or rivet_past_end(sky, 1)).part:Destroy()

		do
			local _26 = sky
			local _27 = 0

			for _28 = 1, #_26 do
				local l = _26[_28]

				if l.part.Parent ~= nil then
					_27 += 1
					_26[_27] = l
				end
			end

			for _28 = #_26, _27 + 1, -1 do
				_26[_28] = nil
			end
		end
	end
end

function light(lantern: {any}, by)
	local lantern_lit_by: {any} = lantern.lit_by
	local _29 = lantern.owner.UserId
	local _30 = by.UserId
	local _31 = lantern_lit_by[by.UserId]

	if _31 == nil then
		_31 = false
	end

	local _32 = may_light(_29, _30, _31)

	if type(_32) ~= "table" then
		lantern_lit_by[by.UserId] = true
		local lantern_glow = lantern.glow
		lantern_glow.Brightness += 0.6
		local lantern_glow_ = lantern.glow
		lantern_glow_.Range += 2
		local giver: {any}? = Keeper.saves[by]

		if giver ~= nil then
			giver.sparks += 2
			rivet_dirty(Keeper, giver)
		end

		remote_tell:FireClient(by, `You lit {lantern.owner.DisplayName}'s lantern: +{2} sparks`)
		local owner: {any}? = Keeper.saves[lantern.owner]

		if owner ~= nil then
			owner.lit += 1
			rivet_show(rivet_shows[4])
			rivet_dirty(Keeper, owner)
			remote_tell:FireClient(lantern.owner, `{by.DisplayName} lit your lantern`)
		end
	else
		local e = _32[2]
		remote_tell:FireClient(by, light_why(e))
	end
end

RunService.Heartbeat:Connect(rivet_thread("`on` at lanterns.rivet:168", @native function(dt: number)
	local now: number = os.clock()

	for _, lantern: {any} in sky do
		local age: number = now - lantern.born
		lantern.part.CFrame = CFrame.new(drift(lantern.from, age, lantern.seed))

		if age > 60 then
			lantern.part.Transparency = 0.15 + (age - 70 + 10) / 12
		end

		if age > 70 then
			lantern.part:Destroy()
		end
	end

	do
		local _33 = sky
		local _34 = 0

		for _35 = 1, #_33 do
			local l = _33[_35]

			if now - l.born <= 70 then
				_34 += 1
				_33[_34] = l
			end
		end

		for _35 = #_33, _34 + 1, -1 do
			_33[_35] = nil
		end
	end
end, true))

build_meadow()
rivet_saved_start({Keeper})
return nil
