--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1294 256 1304 178 1305 179 1307 181 1308 182 1310 183 1311 184 1313 186 1314 187 1315 188 1321 181 1323 194 1324 201 1325 202 1326 201 1327 203 1328 201 1329 204 1330 201 1331 205 1332 201 1333 194 1336 211 1337 212 1338 211 1339 213 1340 211 1341 214 1342 211 1343 215 1344 211 1345 194 1348 220 1349 221 1350 220 1351 222 1352 220 1353 223 1354 220 1355 224 1356 220 1357 194 1359 235 1360 236 1362 238 1363 239 1366 242 1367 239 1369 246 1370 247 1372 249 1373 250 1376 253 1377 250 1379 267 1380 268 1381 270 1384 271 1387 274 1388 271 1390 277 1391 278 1392 277 1394 292 1395 293 1396 294 1397 295 1398 296 1399 297 1400 299 1401 300 1412 451 1413 452 1414 451 1416 455 1417 456 1418 455 1420 459 1421 460 1422 459 1424 463 1425 464 1426 463 1428 468 1429 469 1434 470 1440 472 1443 473 1448 474 1449 475 1450 476 1451 477 1452 478 1453 479 1454 480 1455 472 1458 483 1460 484 1461 485 1462 486 1463 487 1464 488 1465 489 1466 490 1467 483 1470 493 1472 494 1477 495 1478 496 1480 497 1485 498 1486 499 1487 500 1489 501 1490 502 1497 493 1499 505 1500 506 1505 469 1506 506 1508 516 1510 517 1511 518 1517 520 1520 522 1521 523 1522 524 1523 525 1524 526 1526 527 1527 528 1533 530 1536 531 1541 532 1542 533 1543 534 1544 535 1545 536 1546 537 1547 530 1550 540 1553 541 1558 542 1559 543 1560 544 1561 545 1562 546 1563 540 1566 549 1567 550 1568 551 1569 552 1571 553 1572 554 1578 556 1580 557 1585 558 1587 559 1588 560 1595 556 1598 549 1601 522 1602 565 1604 566 1609 567 1610 568 1611 569 1612 570 1613 571 1614 572 1616 573 1617 574 1624 565 1626 577 1627 578 1630 581 1635 582 1641 583 1646 584 1647 585 1648 586 1649 587 1650 588 1651 589 1652 581 1655 593 1656 594 1657 595 1658 596 1659 598 1660 599 1661 600 1663 601 1668 602 1669 603 1670 604 1672 605 1673 606 1680 598 1682 609 1683 610 1687 613 1688 614 1689 615 1690 616 1692 617 1697 618 1698 619 1699 620 1701 621 1702 622 1709 613 1711 625 1712 626 1716 629 1718 630 1723 631 1724 632 1725 633 1727 635 1734 637 1736 638 1740 641 1742 642 1747 643 1748 644 1750 645 1755 646 1756 647 1757 648 1759 649 1760 650 1767 641 1769 653 1770 654 1773 629 1774 658 1776 659 1781 660 1782 661 1783 662 1784 663 1786 664 1787 665 1793 666 1800 668 1802 669 1805 670 1812 671 1813 672 1814 673 1815 674 1816 675 1817 669 1829 679 1831 680 1833 681 1834 682 1835 683 1836 684 1837 685 1838 680 1846 658 1847 593 1848 520 1850 692 1851 693 1858 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rivet/note.rivet", 177, "main.rivet", 191}, debug.info(1, "l") - 9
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

						local function _39(entry: {any})
							_38.Text = `{i}.  {entry.name}    {short(entry.made)}`
						end

						_39(entry)
						rivet_field(_37, _39, "made")
						rivet_field(_37, _39, "name")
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

			rivet_rows(frame______, _35, true, "flat", { name = true, made = true }, rivet_shows[3])

			local function _40()
				if #board == 0 then
					do
						local _41 = Instance.new("TextLabel")
						_41.Text = "Nobody has made a gear yet"
						_41.Size = UDim2.new(1, 0, 0, 36)
						_41.BackgroundTransparency = 1
						_41.TextColor3 = LIGHT
						_41.TextScaled = true
						_41.Parent = frame______
					end
				end
			end

			rivet_remake(frame______, _40, rivet_shows[3], rivet_shows[9])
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
