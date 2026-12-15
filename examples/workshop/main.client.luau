--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1342 101 1352 1 1353 2 1355 4 1356 5 1358 6 1359 7 1361 9 1362 10 1363 11 1369 4 1371 39 1372 46 1373 47 1374 46 1375 48 1376 46 1377 49 1378 46 1379 50 1380 46 1381 39 1384 56 1385 57 1386 56 1387 58 1388 56 1389 59 1390 56 1391 60 1392 56 1393 39 1396 65 1397 66 1398 65 1399 67 1400 65 1401 68 1402 65 1403 69 1404 65 1405 39 1407 80 1408 81 1410 83 1411 84 1414 87 1415 84 1417 91 1418 92 1420 94 1421 95 1424 98 1425 95 1427 112 1428 113 1429 115 1432 116 1435 119 1436 116 1438 122 1439 123 1440 122 1442 137 1443 138 1444 139 1445 140 1446 141 1447 142 1448 144 1449 145 1460 296 1461 297 1462 296 1464 300 1465 301 1466 300 1468 304 1469 305 1470 304 1472 308 1473 309 1474 308 1476 313 1477 314 1482 315 1488 317 1491 318 1496 319 1497 320 1498 321 1499 322 1500 323 1501 324 1502 325 1503 317 1506 328 1508 329 1509 330 1510 331 1511 332 1512 333 1513 334 1514 335 1515 328 1518 338 1520 339 1525 340 1526 341 1528 342 1533 343 1534 344 1535 345 1537 346 1538 347 1545 338 1547 350 1548 351 1553 314 1554 351 1556 361 1558 362 1559 363 1565 365 1568 367 1569 368 1570 369 1571 370 1572 371 1574 372 1575 373 1581 375 1584 376 1589 377 1590 378 1591 379 1592 380 1593 381 1594 382 1595 375 1598 385 1601 386 1606 387 1607 388 1608 389 1609 390 1610 391 1611 385 1614 394 1615 395 1616 396 1617 397 1619 398 1620 399 1626 401 1628 402 1633 403 1635 404 1636 405 1643 401 1646 394 1649 367 1650 410 1652 411 1657 412 1658 413 1659 414 1660 415 1661 416 1662 417 1664 418 1665 419 1672 410 1674 422 1675 423 1678 426 1683 427 1689 428 1694 429 1695 430 1696 431 1697 432 1698 433 1699 434 1700 426 1703 438 1704 439 1705 440 1706 441 1707 443 1708 444 1709 445 1711 446 1716 447 1717 448 1718 449 1720 450 1721 451 1728 443 1730 454 1731 455 1735 458 1736 459 1737 460 1738 461 1740 462 1745 463 1746 464 1747 465 1749 466 1750 467 1757 458 1759 470 1760 471 1764 474 1766 475 1771 476 1772 477 1773 478 1775 480 1782 482 1784 483 1788 486 1790 487 1795 488 1796 489 1798 490 1803 491 1804 492 1805 493 1807 494 1808 495 1815 486 1817 498 1818 499 1821 474 1822 503 1824 504 1829 505 1830 506 1831 507 1832 508 1834 509 1835 510 1841 511 1848 513 1850 514 1852 515 1854 516 1855 517 1856 518 1857 519 1858 520 1859 514 1880 515 1881 514 1897 515 1898 514 1906 524 1908 525 1910 526 1911 527 1912 528 1913 529 1914 530 1915 525 1923 503 1924 438 1925 365 1927 537 1928 538 1935 0", {"rivet/note.rivet", 0, "rivet/prelude.rivet", 14, "main.rivet", 36}, debug.info(1, "l") - 9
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

-- A set whose one function is a kept list's tells its `fast`, which the
-- compiler writes, that list's function for each field it sets again on one
-- item's row, and its rows by item: where the field is changed, that
-- function is called at once, or the row found and set there. Any other
-- function, or none, tells it no fields and no rows.
local rivet_fast: { [any]: { fields: { [string]: (any) -> () }, rows: { [any]: any } } } = setmetatable({}, { __mode = "k" }) :: any

local function rivet_one(set: any, one: ((any?, string?) -> ())?)
	set.one = one
	local tell = set.fast

	if tell ~= nil then
		local list = if one ~= nil then rivet_fast[one] else nil

		if list ~= nil then
			tell(list.fields, list.rows)
		else
			tell({}, nil)
		end
	end
end

-- A set with one function runs it alone, with no walk.
local function rivet_join(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		rivet_one(set, if #set.list - set.dead == 1 then show else nil)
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

			local one = nil

			if #set.list - set.dead == 1 then
				for _, f in set.list do
					if set.live[f] then
						one = f
					end
				end
			end

			rivet_one(set, one)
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

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string | { string }, size: number, patch: { [string]: (any, () -> ()) -> (any) -> () }?, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local fields = if type(copy) == "table" then copy else nil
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

		table.clear(by_item)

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

			by_item[item] = if by_item[item] == nil then r else false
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

	-- Each field's function, made from `patch` with this list's rows: one
	-- item's field changed, so its row's properties that read it are set
	-- again, and the row stays. An item with no row, or two, runs it all.
	local fast: { [string]: (any) -> () }? = nil

	if patch ~= nil then
		fast = {}

		for field, make in patch do
			fast[field] = make(by_item, all)
		end
	end

	local function run(item: any?, field: string?)
		if field ~= nil and fast ~= nil then
			local f = fast[field]

			if f ~= nil then
				f(item)
				return
			end
		end

		all()
	end

	if fast ~= nil then
		rivet_fast[run] = { fields = fast, rows = by_item }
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

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- tab
	rivet_set(), -- board
	false,
	rivet_set(), -- Workshop.gears
	rivet_set(), -- Workshop.hammer
	rivet_set(), -- Workshop.helpers
	rivet_set(), -- Workshop.made
	rivet_set(), -- the items of every [Entry]
	rivet_set(), -- the entries of every [Helper: int]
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
local remote_strike = rivet_remotes:WaitForChild("strike")
local remote_hire = rivet_remotes:WaitForChild("hire")
local remote_sharpen = rivet_remotes:WaitForChild("sharpen")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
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

	function rivet_pack.hire(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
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
				v3 = {name = v4, made = v6}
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

local input_Anvil, input_Anvil_actions = rivet_input("Anvil", {
	{ "strike", "Bool", { { KeyCode = Enum.KeyCode.F }, { KeyCode = Enum.KeyCode.ButtonX } }, nil },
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

local Workshop = rivet_mine("Workshop", function()
	return {gears = 0, made = 0, hammer = 1, helpers = {}, seen = 0}
end, {
	{"gears", "int", nil},
	{"made", "int", nil},
	{"hammer", "int", nil},
	{"helpers", {key = {cases = {"Apprentice", "Waterwheel", "Furnace", "Engine"}}, map = "int"}, nil},
	{"seen", "int", nil},
}, rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[8], rivet_shows[10])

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

local function Helper_name(self: number)
	if self == 0 then
		return "Apprentice"
	elseif self == 1 then
		return "Waterwheel"
	elseif self == 2 then
		return "Furnace"
	else
		return "Steam engine"
	end
end

@native local function Helper_gives(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 6
	elseif self == 2 then
		return 35
	else
		return 180
	end
end

local function Helper_first_price(self: number)
	if self == 0 then
		return 15
	elseif self == 1 then
		return 120
	elseif self == 2 then
		return 1000
	else
		return 7500
	end
end

@native local function price(helper: number, owned: number)
	local p: number = Helper_first_price(helper)

	for _ = 1, owned do
		p = p * 23 // 20
	end

	return p
end

@native local function hammer_price(hammer: number)
	local p: number = 25

	for _ = 2, hammer do
		p *= 3
	end

	return p
end

@native local function rate(workshop: {any})
	local sum: number = 0
	local workshop_helpers: {any} = workshop.helpers

	for helper: number = 0, 3 do
		sum = sum + (workshop_helpers[helper] or 0) * Helper_gives(helper)
	end

	return sum
end

local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end

local BRASS: Color3 = Color3.fromRGB(214, 168, 72)
local STONE: Color3 = Color3.fromRGB(70, 74, 82)
local PANEL: Color3 = Color3.fromRGB(34, 30, 28)
local GREEN: Color3 = Color3.fromRGB(70, 160, 90)
local GREY: Color3 = Color3.fromRGB(90, 90, 96)
local LIGHT: Color3 = Color3.fromRGB(245, 236, 220)
local tab: number = 0
local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[3])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

local function have(helper: number)
	return Workshop.record.helpers[helper] or 0
end

local function cost(helper: number)
	return price(helper, have(helper))
end

local function pay_color(cost_: number)
	return if Workshop.record.gears >= cost_ then GREEN else GREY
end

local function tab_color(chosen: boolean)
	return if chosen then BRASS else GREY
end

local function shop_row(helper: number)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 64)
	frame.BackgroundColor3 = PANEL
	frame.LayoutOrder = Helper_gives(helper)

	do
		local _1 = Instance.new("UICorner")
		_1.CornerRadius = UDim.new(0, 8)
		_1.Parent = frame
	end

	do
		local _2 = Instance.new("TextLabel")

		local function _3()
			_2.Text = `{Helper_name(helper)}  x{have(helper)}`
		end

		rivet_follow(_2, _3, rivet_shows[7], rivet_shows[10])
		_2.Position = UDim2.new(0, 12, 0, 6)
		_2.Size = UDim2.new(1, -128, 0, 30)
		_2.BackgroundTransparency = 1
		_2.TextColor3 = LIGHT
		_2.TextScaled = true
		_2.TextXAlignment = Enum.TextXAlignment.Left
		_2.Font = Enum.Font.BuilderSansBold
		_2.Parent = frame
	end

	do
		local _4 = Instance.new("TextLabel")
		_4.Text = `+{Helper_gives(helper)} gears a second`
		_4.Position = UDim2.new(0, 12, 0, 36)
		_4.Size = UDim2.new(1, -128, 0, 20)
		_4.BackgroundTransparency = 1
		_4.TextColor3 = BRASS
		_4.TextScaled = true
		_4.TextXAlignment = Enum.TextXAlignment.Left
		_4.Parent = frame
	end

	local buy = Instance.new("TextButton")

	local function _5()
		buy.Text = short(cost(helper))
	end

	rivet_follow(buy, _5, rivet_shows[7], rivet_shows[10])
	buy.Position = UDim2.new(1, -104, 0.5, -20)
	buy.Size = UDim2.new(0, 92, 0, 40)

	local function _6()
		buy.BackgroundColor3 = pay_color(cost(helper))
	end

	rivet_follow(buy, _6, rivet_shows[5], rivet_shows[7], rivet_shows[10])
	buy.TextColor3 = LIGHT
	buy.TextScaled = true
	buy.Font = Enum.Font.BuilderSansBold

	do
		do
			local _7 = Instance.new("UICorner")
			_7.CornerRadius = UDim.new(0, 6)
			_7.Parent = buy
		end
	end

	buy.Parent = frame

	buy.Activated:Connect(rivet_thread("`on` at main.rivet:314", function()
		local _8 = buffer.create(1)
		buffer.writeu8(_8, 0, helper)
		remote_hire:FireServer(_8)
	end, true))

	return frame
end

do
	local function _9()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "main.rivet:327")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Workshop"
		screengui.ResetOnSpawn = false
		local frame_ = Instance.new("Frame")
		frame_.Position = UDim2.new(0.5, -180, 0, 12)
		frame_.Size = UDim2.new(0, 360, 0, 104)
		frame_.BackgroundColor3 = PANEL
		frame_.BackgroundTransparency = 0.1

		do
			do
				local _10 = Instance.new("UICorner")
				_10.CornerRadius = UDim.new(0, 10)
				_10.Parent = frame_
			end

			do
				local _11 = Instance.new("TextLabel")

				local function _12()
					_11.Text = short(Workshop.record.gears) .. " gears"
				end

				rivet_follow(_11, _12, rivet_shows[5])
				_11.Position = UDim2.new(0, 12, 0, 6)
				_11.Size = UDim2.new(1, -24, 0, 44)
				_11.BackgroundTransparency = 1
				_11.TextColor3 = BRASS
				_11.TextScaled = true
				_11.Font = Enum.Font.BuilderSansBold
				_11.Parent = frame_
			end

			do
				local _13 = Instance.new("TextLabel")

				local function _14()
					_13.Text = `{short(rate(Workshop.record))} a second    hammer {Workshop.record.hammer}`
				end

				rivet_follow(_13, _14, rivet_shows[6], rivet_shows[7], rivet_shows[10])
				_13.Position = UDim2.new(0, 12, 0, 52)
				_13.Size = UDim2.new(1, -24, 0, 24)
				_13.BackgroundTransparency = 1
				_13.TextColor3 = LIGHT
				_13.TextScaled = true
				_13.Parent = frame_
			end

			local frame__ = Instance.new("Frame")
			frame__.Position = UDim2.new(0, 12, 1, -20)
			frame__.Size = UDim2.new(1, -24, 0, 10)
			frame__.BackgroundColor3 = STONE

			do
				do
					local _15 = Instance.new("UICorner")
					_15.CornerRadius = UDim.new(0, 5)
					_15.Parent = frame__
				end

				local frame___ = Instance.new("Frame")

				local function _16()
					frame___.Size = UDim2.new(math.min(Workshop.record.gears / hammer_price(Workshop.record.hammer), 1), 0, 1, 0)
				end

				rivet_follow(frame___, _16, rivet_shows[5], rivet_shows[6])
				frame___.BackgroundColor3 = BRASS

				do
					do
						local _17 = Instance.new("UICorner")
						_17.CornerRadius = UDim.new(0, 5)
						_17.Parent = frame___
					end
				end

				frame___.Parent = frame__
			end

			frame__.Parent = frame_
		end

		frame_.Parent = screengui
		local anvil = Instance.new("TextButton")

		local function _18()
			anvil.Text = `Strike  +{Workshop.record.hammer}`
		end

		rivet_follow(anvil, _18, rivet_shows[6])
		anvil.Position = UDim2.new(0.5, -110, 1, -120)
		anvil.Size = UDim2.new(0, 220, 0, 72)
		anvil.BackgroundColor3 = BRASS
		anvil.TextColor3 = PANEL
		anvil.TextScaled = true
		anvil.Font = Enum.Font.BuilderSansBold

		do
			do
				local _19 = Instance.new("UICorner")
				_19.CornerRadius = UDim.new(0, 12)
				_19.Parent = anvil
			end
		end

		anvil.Parent = screengui

		anvil.Activated:Connect(rivet_thread("`on` at main.rivet:386", function()
			remote_strike:FireServer()
		end, true))

		do
			local _20 = Instance.new("TextLabel")
			_20.AutoLocalize = false
			_20.RichText = true

			local function _21()
				_20.Text = note
			end

			rivet_follow(_20, _21, rivet_shows[1])

			local function _22()
				_20.Visible = note ~= ""
			end

			rivet_follow(_20, _22, rivet_shows[1])
			_20.Position = UDim2.new(0.5, -260, 1, -168)
			_20.Size = UDim2.new(0, 520, 0, 36)
			_20.BackgroundColor3 = PANEL
			_20.BackgroundTransparency = 0.2
			_20.TextColor3 = LIGHT
			_20.TextScaled = true
			_20.Parent = screengui
		end

		local frame____ = Instance.new("Frame")
		frame____.Position = UDim2.new(1, -336, 0.5, -210)
		frame____.Size = UDim2.new(0, 320, 0, 420)
		frame____.BackgroundTransparency = 1
		local shop_tab = Instance.new("TextButton")
		shop_tab.Text = "Shop"
		shop_tab.Size = UDim2.new(0.5, -4, 0, 36)

		local function _23()
			shop_tab.BackgroundColor3 = tab_color(tab == 0)
		end

		rivet_follow(shop_tab, _23, rivet_shows[2])
		shop_tab.TextColor3 = LIGHT
		shop_tab.TextScaled = true
		shop_tab.Font = Enum.Font.BuilderSansBold

		do
			do
				local _24 = Instance.new("UICorner")
				_24.CornerRadius = UDim.new(0, 8)
				_24.Parent = shop_tab
			end
		end

		shop_tab.Parent = frame____

		shop_tab.Activated:Connect(rivet_thread("`on` at main.rivet:418", function()
			tab = 0
			rivet_show(rivet_shows[2])
		end, true))

		local board_tab = Instance.new("TextButton")
		board_tab.Text = "Board"
		board_tab.Position = UDim2.new(0.5, 4, 0, 0)
		board_tab.Size = UDim2.new(0.5, -4, 0, 36)

		local function _25()
			board_tab.BackgroundColor3 = tab_color(tab == 1)
		end

		rivet_follow(board_tab, _25, rivet_shows[2])
		board_tab.TextColor3 = LIGHT
		board_tab.TextScaled = true
		board_tab.Font = Enum.Font.BuilderSansBold

		do
			do
				local _26 = Instance.new("UICorner")
				_26.CornerRadius = UDim.new(0, 8)
				_26.Parent = board_tab
			end
		end

		board_tab.Parent = frame____

		board_tab.Activated:Connect(rivet_thread("`on` at main.rivet:434", function()
			tab = 1
			rivet_show(rivet_shows[2])
		end, true))

		local frame_____ = Instance.new("Frame")

		local function _27()
			frame_____.Visible = tab == 0
		end

		rivet_follow(frame_____, _27, rivet_shows[2])
		frame_____.Position = UDim2.new(0, 0, 0, 44)
		frame_____.Size = UDim2.new(1, 0, 1, -44)
		frame_____.BackgroundTransparency = 1

		do
			local _28 = Instance.new("UIListLayout")
			_28.Padding = UDim.new(0, 8)
			_28.SortOrder = Enum.SortOrder.LayoutOrder
			_28.Parent = frame_____
		end

		do
			for helper: number = 0, 3 do
				shop_row(helper).Parent = frame_____
			end
		end

		local sharpen_button = Instance.new("TextButton")

		local function _29()
			sharpen_button.Text = "Sharpen the hammer: " .. short(hammer_price(Workshop.record.hammer))
		end

		rivet_follow(sharpen_button, _29, rivet_shows[6])
		sharpen_button.Size = UDim2.new(1, 0, 0, 44)
		sharpen_button.LayoutOrder = 1000

		local function _30()
			sharpen_button.BackgroundColor3 = pay_color(hammer_price(Workshop.record.hammer))
		end

		rivet_follow(sharpen_button, _30, rivet_shows[5], rivet_shows[6])
		sharpen_button.TextColor3 = LIGHT
		sharpen_button.TextScaled = true
		sharpen_button.Font = Enum.Font.BuilderSansBold

		do
			do
				local _31 = Instance.new("UICorner")
				_31.CornerRadius = UDim.new(0, 8)
				_31.Parent = sharpen_button
			end
		end

		sharpen_button.Parent = frame_____

		sharpen_button.Activated:Connect(rivet_thread("`on` at main.rivet:462", function()
			remote_sharpen:FireServer()
		end, true))

		frame_____.Parent = frame____
		local frame______ = Instance.new("Frame")

		local function _32()
			frame______.Visible = tab == 1
		end

		rivet_follow(frame______, _32, rivet_shows[2])
		frame______.Position = UDim2.new(0, 0, 0, 44)
		frame______.Size = UDim2.new(1, 0, 1, -44)
		frame______.BackgroundColor3 = PANEL
		frame______.BackgroundTransparency = 0.1

		do
			do
				local _33 = Instance.new("UICorner")
				_33.CornerRadius = UDim.new(0, 8)
				_33.Parent = frame______
			end

			do
				local _34 = Instance.new("UIListLayout")
				_34.Padding = UDim.new(0, 6)
				_34.SortOrder = Enum.SortOrder.LayoutOrder
				_34.Parent = frame______
			end

			@native local function _35()
				local function _36(entry: {any}, _37, i: number)
					do
						local _38 = Instance.new("TextLabel")
						_38.Text = `{i}.  {entry.name}    {short(entry.made)}`
						_37[7] = _38
						_38.Size = UDim2.new(1, 0, 0, 36)
						_38.LayoutOrder = i
						_38.BackgroundTransparency = 1
						_38.TextColor3 = if i == 1 then BRASS else LIGHT
						_38.TextScaled = true
						_38.Parent = frame______
						rivet_made(_37, _38)
					end
				end

				for i: number, entry: {any} in board do
					rivet_row(entry, _36, i)
				end
			end

			rivet_rows(frame______, _35, true, {"name", "made"}, 7, {
				name = function(_39, _40)
					return function(entry)
						local _41 = _39[entry]

						if _41 then
							local i: number = _41[2]
							_41[5] = entry.name
							local _42 = _41[7]

							if _42 then
								_42.Text = `{i}.  {entry.name}    {short(entry.made)}`
							end
						else
							_40()
						end
					end
				end,
				made = function(_43, _44)
					return function(entry)
						local _45 = _43[entry]

						if _45 then
							local i: number = _45[2]
							_45[6] = entry.made
							local _46 = _45[7]

							if _46 then
								_46.Text = `{i}.  {entry.name}    {short(entry.made)}`
							end
						else
							_44()
						end
					end
				end,
			}, rivet_shows[3])

			local function _47()
				if #board == 0 then
					do
						local _48 = Instance.new("TextLabel")
						_48.Text = "Nobody has made a gear yet"
						_48.Size = UDim2.new(1, 0, 0, 36)
						_48.BackgroundTransparency = 1
						_48.TextColor3 = LIGHT
						_48.TextScaled = true
						_48.Parent = frame______
					end
				end
			end

			rivet_remake(frame______, _47, rivet_shows[3], rivet_shows[9])
		end

		frame______.Parent = frame____
		frame____.Parent = screengui
		screengui.Parent = gui

		input_Anvil_actions.strike.Pressed:Connect(rivet_thread("`on` at main.rivet:501", function()
			remote_strike:FireServer()
		end, true))
	end

	_9()
end

return nil
