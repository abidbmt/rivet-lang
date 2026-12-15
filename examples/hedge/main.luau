--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local astar = require(script.Parent.Packages.astar)

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 1246 310 1253 0 1255 13 1256 14 1257 13 1259 17 1260 18 1261 17 1263 21 1264 22 1274 21 1276 26 1277 27 1278 26 1280 31 1281 32 1283 34 1284 35 1287 38 1288 39 1289 40 1290 41 1294 43 1295 44 1296 46 1299 47 1318 49 1321 50 1322 51 1325 54 1326 55 1328 56 1335 57 1338 58 1339 59 1341 61 1342 62 1344 64 1350 68 1351 69 1352 70 1358 74 1359 70 1361 78 1362 79 1364 81 1365 82 1366 83 1367 84 1369 86 1370 87 1371 88 1375 92 1376 93 1382 99 1383 93 1385 103 1386 104 1387 103 1389 107 1390 108 1396 107 1398 112 1399 113 1401 115 1402 116 1403 117 1409 118 1416 122 1417 118 1419 127 1420 128 1421 129 1427 131 1428 132 1434 134 1437 135 1438 137 1442 138 1445 139 1447 141 1452 146 1455 149 1456 146 1458 153 1459 154 1460 153 1462 157 1463 158 1464 157 1466 169 1467 170 1469 172 1470 173 1473 176 1474 177 1477 178 1479 180 1480 181 1481 182 1482 184 1486 185 1487 186 1488 188 1498 189 1501 190 1506 195 1507 190 1509 283 1510 284 1511 285 1512 286 1513 287 1514 288 1515 289 1516 290 1517 291 1519 310 1529 311 1542 317 1543 318 1549 320 1550 321 1551 322 1554 325 1557 327 1558 328 1561 331 1562 328 1564 334 1565 335 1571 337 1574 338 1577 341 1579 342 1582 343 1583 344 1585 346 1588 347 1592 351 1593 352 1597 359 1599 362 1600 363 1601 364 1602 366 1606 367 1608 368 1609 369 1610 370 1611 371 1612 372 1613 373 1614 367 1617 376 1619 377 1620 378 1621 379 1622 380 1623 376 1627 366 1629 384 1630 385 1631 386 1632 387 1634 389 1635 390 1640 395 1642 397 1643 398 1646 401 1647 398 1649 404 1650 405 1652 406 1653 407 1654 408 1655 409 1656 410 1657 411 1658 412 1659 405 1662 417 1663 418 1665 420 1667 421 1668 422 1669 423 1670 424 1671 425 1672 426 1673 427 1674 428 1675 420 1677 431 1678 432 1679 433 1680 434 1681 435 1682 436 1683 437 1684 438 1685 439 1686 440 1688 442 1689 443 1698 431 1700 446 1701 447 1715 448 1719 453 1720 454 1721 455 1722 456 1723 457 1724 458 1725 459 1726 460 1727 461 1728 462 1730 464 1731 465 1740 454 1742 468 1743 469 1757 471 1758 472 1761 475 1762 476 1764 478 1765 479 1766 480 1771 495 1772 496 1773 497 1775 499 1776 500 1777 501 1779 502 1784 503 1785 504 1786 505 1787 506 1789 508 1790 509 1798 511 1804 512 1806 513 1807 514 1808 515 1809 516 1810 517 1811 518 1812 519 1813 512 1817 511 1820 499 1822 524 1823 525 1824 526 1826 533 1827 534 1828 535 1831 538 1832 539 1834 541 1835 542 1836 543 1837 544 1840 547 1846 553 1847 554 1860 555 1861 556 1866 560 1867 561 1868 562 1870 564 1871 565 1877 566 1883 567 1885 569 1886 570 1887 571 1891 575 1892 571 1894 578 1895 579 1896 580 1902 581 1908 582 1909 584 1912 585 1913 586 1915 587 1920 653 1921 654 1922 0", {"rules.rivet", 0, "look.rivet", 282, "rivet/note.rivet", 291, "keeper.rivet", 305, "garden.rivet", 353, "gardener.rivet", 483, "screen.rivet", 590, "main.rivet", 648}, debug.info(1, "l") - 16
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

local rivet_shows = {
	false,
	false,
	rivet_set(), -- Keeper.banked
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
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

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

local function rivet_saved(name: string, fresh: () -> any, fields: { any }, mirror: any, touched: (() -> ())?)
	local handlers = {}

	return {
		name = name,
		fresh = fresh,
		fields = fields,
		mirror = mirror,
		touched = touched,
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

local function rivet_saved_start(kinds: { any }, products: { [number]: { any } }?, play: any?)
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
	-- In a test, `crash(after_writes: n)` stops this server just after its
	-- next n writes: each thread that asked for a request before then never
	-- hears back, nothing more is written, and the locks stay. Players who
	-- join again come to what is in effect a new server.
	local crash = { epoch = 0, writes = nil, sessions = setmetatable({}, { __mode = "k" }) }

	local function hang()
		while true do
			task.wait(3600)
		end
	end

	local function attempt(f, at: number)
		if at ~= crash.epoch then
			hang()
		end

		local err

		for try = 1, 4 do
			local ok, result = pcall(f)

			if at ~= crash.epoch then
				hang()
			end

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

	local trades = nil

	local function trade_store()
		if trades == nil then
			trades = DataStoreService:GetDataStore("RivetTrades")
		end

		return trades
	end

	local function wrote(_: number) end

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

				-- A trade not yet marked in RivetTrades is written as if it
				-- hadn't happened; once marked, with what it changed as it
				-- was before, which a load reads unless the trade is done.
				local trade = session.trade
				local hide = trade ~= nil and not trade.marked

				for _, field in saved.fields do
					local v = record[field[1]]

					if hide and trade.changed[field[1]] then
						out[field[1]] = trade.before[field[1]]
					elseif v == nil then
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

				out.rivet_trade = if trade ~= nil and trade.marked
					then { id = trade.id, before = trade.before, cleared = trade.cleared }
					else nil

				if last then
					meta.rivet_lock = nil
				end

				return out, { player.UserId }, meta
			end)
		end, session.epoch)

		if ok and not lost then
			wrote(session.epoch)
		end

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
			-- A trade under way ends first, so the last save holds its end.
			while session.trade ~= nil and session.live do
				task.wait()
			end

			if not session.live then
				return
			end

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
		local at = crash.epoch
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
			end, at)

			if ok and not blocked then
				wrote(at)
			end

			if not ok or not blocked or player.Parent == nil then
				break
			end

			task.wait(3)
		end

		ok = ok and not blocked

		-- A save that holds a trade: done, or still pending and undone now,
		-- so the server that started it can't finish it after this one read.
		local held = if ok and type(raw) == "table" then raw.rivet_trade else nil

		if type(held) == "table" and type(held.id) == "string" then
			local status, changed = nil, false

			ok, err = attempt(function()
				trade_store():UpdateAsync(held.id, function(old)
					status, changed = old, false

					if old == "pending" then
						status, changed = "undone", true
						return "undone"
					end

					return nil
				end)
			end, at)

			if ok and changed then
				wrote(at)
			end

			if ok and status == "undone" then
				if type(held.before) == "table" then
					for name, v in held.before do
						raw[name] = v
					end
				end

				if type(held.cleared) == "table" then
					for _, name in held.cleared do
						raw[name] = nil
					end
				end
			end
		end

		if ok and taken then
			warn(`{saved.name} for {player.Name} was still open on another server, and is taken over`)
		end

		local record = saved.fresh()

		local session = {
			lock = lock, record = record, live = ok, busy = false, again = false, final = false,
			ok = false, receipts = {}, bought = {}, trade = nil, epoch = at,
		}

		crash.sessions[session] = true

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
	return {banked = 0, jar = 0}
end, {
	{"banked", "int", nil},
	{"jar", "int", nil},
}, rivet_dirty)

local hedge, fountain, firefly, hunted, catch_near

@native local function index(x: number, y: number)
	return (y - 1) * 13 + x
end

@native local function inside(x: number, y: number)
	return x >= 1 and x <= 13 and y >= 1 and y <= 13
end

@native local function is_open(open: {any}, x: number, y: number)
	local _1 = inside(x, y)

	if _1 then
		local _2 = index(x, y)
		local _3 = open[_2]
		if _3 == nil then rivet_past_end(open, _2) end
		_1 = _3
	end

	return _1
end

@native local function next(seed: number)
	return seed * 16807 % 2147483647
end

@native local function carve(seed: number)
	local open: {any} = {}

	for _ = 1, 169 do
		table.insert(open, false)
	end

	local roll: number = seed % 2147483646 + 1
	local stack: {any} = {{x = 7, y = 7}}
	local depth: number = 1
	local _4 = index(7, 7)
	if open[_4] == nil then rivet_past_end(open, _4) end
	open[_4] = true

	while depth > 0 do
		local at: {any} = stack[depth] or rivet_past_end(stack, depth)
		local _5 = {{x = 2, y = 0}, {x = -2, y = 0}, {x = 0, y = 2}, {x = 0, y = -2}}

		local function _6(way: {any})
			local at_x: number = at.x
			local way_x: number = way.x
			local at_y: number = at.y
			local way_y: number = way.y
			return inside(at_x + way_x, at_y + way_y) and not is_open(open, at_x + way_x, at_y + way_y)
		end

		local _7 = _6
		local _8 = {}
		local _9 = 0

		for _, _10 in _5 do
			if _7(_10) then
				_9 += 1
				_8[_9] = _10
			end
		end

		local ways: {any} = _8
		local ways_len: number = #ways

		if ways_len == 0 then
			depth -= 1
			continue
		end

		roll = next(roll)
		local _11 = roll % ways_len + 1
		local way: {any} = ways[_11] or rivet_past_end(ways, _11)
		local at_x_: number = at.x
		local way_x_: number = way.x
		local at_y_: number = at.y
		local way_y_: number = way.y
		local _12 = index(at_x_ + way_x_ // 2, at_y_ + way_y_ // 2)
		if open[_12] == nil then rivet_past_end(open, _12) end
		open[_12] = true
		local _13 = index(at_x_ + way_x_, at_y_ + way_y_)
		if open[_13] == nil then rivet_past_end(open, _13) end
		open[_13] = true
		depth += 1
		local room: {any} = {x = at_x_ + way_x_, y = at_y_ + way_y_}

		if depth > #stack then
			table.insert(stack, room)
		else
			local _14 = depth
			if stack[_14] == nil then rivet_past_end(stack, _14) end
			stack[_14] = room
		end
	end

	for x = 6, 8 do
		for y = 6, 8 do
			local _15 = index(x, y)
			if open[_15] == nil then rivet_past_end(open, _15) end
			open[_15] = true
		end
	end

	return open
end

@native local function dead_ends(open: {any})
	local ends: {any} = {}

	for y = 1, 13 do
		for x = 1, 13 do
			if x % 2 == 1 and y % 2 == 1 and is_open(open, x, y) and math.abs(x - 7) + math.abs(y - 7) > 4 then
				local ways: number = 0

				for _, way: {any} in {{x = 1, y = 0}, {x = -1, y = 0}, {x = 0, y = 1}, {x = 0, y = -1}} do
					if is_open(open, x + way.x, y + way.y) then
						ways += 1
					end
				end

				if ways == 1 then
					table.insert(ends, {x = x, y = y})
				end
			end
		end
	end

	return ends
end

@native local function spot_of(cell: {any}, height: number)
	return Vector3.new((cell.x - 7) * 8, height, (cell.y - 7) * 8)
end

local function cell_of(at: vector)
	local _16 = math.round(at.X / 8) + 7
	if _16 * 0 ~= 0 then rivet_whole("math.round") end
	local _17 = _16
	local _18 = math.round(at.Z / 8) + 7
	if _18 * 0 ~= 0 then rivet_whole("math.round") end
	return {x = _17, y = _18}
end

@native local function grid_of(open: {any})
	local grid: {any} = astar.Grid({["width"] = 13, ["height"] = 13, ["blockProbability"] = 0})

	for y = 1, 13 do
		for x = 1, 13 do
			local node: {any} = grid:getNode(x, y)

			if node == nil then
				continue
			end

			local _19 = index(x, y)
			local _20 = open[_19]
			if _20 == nil then rivet_past_end(open, _19) end
			node.walkable = _20
		end
	end

	return grid
end

@native local function route(grid: {any}, open: {any}, from: {any}, to: {any})
	local cells: {any} = {}
	local path: {any} = astar.AStar({["grid"] = grid}):findPath(from.x, from.y, to.x, to.y)

	if path == nil then
		return cells
	end

	for _, node: {any} in path do
		local _21 = math.round(node.x)
		if _21 * 0 ~= 0 then rivet_whole("math.round") end
		local _22 = _21
		local _23 = math.round(node.y)
		if _23 * 0 ~= 0 then rivet_whole("math.round") end
		local cell: {any} = {x = _22, y = _23}
		local cells_len: number = #cells

		if cells_len > 0 then
			local last: {any} = cells[cells_len]
			local last_x: number = last.x
			local cell_x: number = cell.x

			if last_x ~= cell_x and last.y ~= cell.y then
				local last_y: number = last.y

				if is_open(open, cell_x, last_y) then
					table.insert(cells, {x = cell_x, y = last_y})
				else
					table.insert(cells, {x = last_x, y = cell.y})
				end
			end
		end

		table.insert(cells, cell)
	end

	return cells
end

local function room_in_jar(carried: number)
	return math.max(0, 5 - carried)
end

local function title(banked: number)
	return if banked >= 200 then "Lamplighter" else if banked >= 60 then "Night Warden" else if banked >= 15 then "Moth Friend" else "Wanderer"
end

@native local function reached(open: {any})
	local seen: {any} = {}

	for _ = 1, 169 do
		table.insert(seen, false)
	end

	local todo: {any} = {{x = 7, y = 7}}
	local _24 = index(7, 7)
	if seen[_24] == nil then rivet_past_end(seen, _24) end
	seen[_24] = true
	local at: number = 1

	while at <= #todo do
		local cell: {any} = todo[at] or rivet_past_end(todo, at)
		at += 1
		local cell_x_: number = cell.x
		local cell_y: number = cell.y

		for _, way: {any} in {{x = 1, y = 0}, {x = -1, y = 0}, {x = 0, y = 1}, {x = 0, y = -1}} do
			local x: number = cell_x_ + way.x
			local y: number = cell_y + way.y
			local _25 = is_open(open, x, y)

			if _25 then
				local _26 = index(x, y)
				local _27 = seen[_26]
				if _27 == nil then rivet_past_end(seen, _26) end
				_25 = not _27
			end

			if _25 then
				local _28 = index(x, y)
				if seen[_28] == nil then rivet_past_end(seen, _28) end
				seen[_28] = true
				table.insert(todo, {x = x, y = y})
			end
		end
	end

	return #todo
end

local HEDGE: Color3 = Color3.fromRGB(46, 84, 50)
local LAWN: Color3 = Color3.fromRGB(70, 104, 62)
local STONE: Color3 = Color3.fromRGB(150, 146, 156)
local WATER: Color3 = Color3.fromRGB(90, 150, 200)
local FIREFLY: Color3 = Color3.fromRGB(220, 255, 120)
local LANTERN: Color3 = Color3.fromRGB(255, 120, 70)
local PANEL: Color3 = Color3.fromRGB(24, 28, 34)
local LIGHT: Color3 = Color3.fromRGB(232, 236, 226)
local GOLD: Color3 = Color3.fromRGB(246, 210, 110)

Keeper.loaded:Connect(rivet_thread("`on` at keeper.rivet:5", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _29 = Instance.new("Folder")
		_29.Name = "leaderstats"
		_29.Parent = rivet_player
		rivet_board = _29
	end

	do
		local _30 = Instance.new("IntValue")
		_30.Name = "Fireflies"

		local function _31()
			_30.Value = rivet_it.banked
		end

		rivet_follow(_30, _31, rivet_shows[3])
		_30.Parent = rivet_board
	end
end, true))

local function catch_firefly(player)
	local keeper: {any} = Keeper.saves[player]

	if keeper == nil then
		return false
	end

	if keeper.jar >= 5 then
		remote_tell:FireClient(player, "Your jar is full: bring it to the fountain")
		return false
	end

	keeper.jar += 1
	rivet_dirty(Keeper, keeper)

	if keeper.jar == 1 then
		remote_tell:FireClient(player, "The gardener has seen your light")
	end

	return true
end

local function bank(player)
	local keeper: {any} = Keeper.saves[player]

	if keeper == nil then
		return
	end

	local keeper_jar: number = keeper.jar

	if keeper_jar == 0 then
		return
	end

	local keeper_banked: number = keeper.banked
	local was: string = title(keeper_banked)
	keeper.banked = keeper_banked + keeper_jar
	rivet_show(rivet_shows[3])
	rivet_dirty(Keeper, keeper)
	remote_tell:FireClient(player, `{keeper.jar} fireflies set free at the fountain`)
	keeper.jar = 0
	rivet_dirty(Keeper, keeper)
	local keeper_banked_: number = keeper.banked

	if title(keeper_banked_) ~= was then
		remote_tell:FireClient(player, `You are now a {title(keeper_banked_)}`)
	end
end

Keeper.loaded:Connect(rivet_thread("`on` at keeper.rivet:46", function(_, keeper: {any})
	keeper.jar = 0
	rivet_dirty(Keeper, keeper)
end, true))

local GATE: {any} = {x = 7, y = 16}

@native local function build_garden(open: {any})
	Lighting.ClockTime = 18.4
	Lighting.Brightness = 1.2
	local garden = Instance.new("Folder")
	garden.Name = "Garden"

	do
		do
			local _32 = Instance.new("Part")
			_32.Name = "Lawn"
			_32.Size = Vector3.new(150, 1, 170)
			_32.CFrame = CFrame.new(0, -0.5, 10)
			_32.Color = LAWN
			_32.Material = Enum.Material.Grass
			_32.Anchored = true
			_32.Parent = garden
		end

		do
			local _33 = Instance.new("SpawnLocation")
			_33.Size = Vector3.new(8, 1, 8)
			_33.CFrame = CFrame.new(spot_of(GATE, 0.5))
			_33.Anchored = true
			_33.Neutral = true
			_33.Parent = garden
		end
	end

	garden.Parent = workspace

	for y = 0, 14 do
		for x = 0, 14 do
			local ring: boolean = x == 0 or y == 0 or x == 14 or y == 14
			local gate: boolean = x == 7 and y == 14

			if ring and not gate or not ring and not is_open(open, x, y) then
				hedge({x = x, y = y}, garden)
			end
		end
	end

	fountain(garden)

	for _, cell: {any} in dead_ends(open) do
		firefly(cell, garden)
	end

	return garden
end

@native function hedge(cell: {any}, garden)
	do
		local _34 = Instance.new("Part")
		_34.Name = "Hedge"
		_34.Size = Vector3.new(8, 9, 8)
		_34.CFrame = CFrame.new(spot_of(cell, 4.5))
		_34.Color = HEDGE
		_34.Material = Enum.Material.LeafyGrass
		_34.Anchored = true
		_34.Parent = garden
	end
end

function fountain(garden)
	local at: vector = spot_of({x = 7, y = 7}, 0)

	do
		local _35 = Instance.new("Part")
		_35.Name = "Basin"
		_35.Shape = Enum.PartType.Cylinder
		_35.Size = Vector3.new(1.6, 14, 14)
		_35.CFrame = CFrame.new(at + Vector3.new(0, 0.8, 0)) * CFrame.Angles(0, 0, math.rad(90))
		_35.Color = STONE
		_35.Material = Enum.Material.Marble
		_35.Anchored = true
		_35.Parent = garden
	end

	local water = Instance.new("Part")
	water.Name = "Fountain"
	water.Shape = Enum.PartType.Cylinder
	water.Size = Vector3.new(0.4, 12, 12)
	water.CFrame = CFrame.new(at + Vector3.new(0, 1.7, 0)) * CFrame.Angles(0, 0, math.rad(90))
	water.Color = WATER
	water.Material = Enum.Material.Glass
	water.Transparency = 0.3
	water.Anchored = true
	water.CanCollide = false

	do
		do
			local _36 = Instance.new("PointLight")
			_36.Color = WATER
			_36.Range = 16
			_36.Brightness = 1
			_36.Parent = water
		end
	end

	water.Parent = garden

	water.Touched:Connect(rivet_thread("`on` at garden.rivet:93", function(hit)
		local _38 = hit.Parent
		if _38 ~= nil and not _38:IsA("Model") then _38 = nil end
		local _37 = _38

		if _37 == nil then
			return
		end

		local player = Players:GetPlayerFromCharacter(_37)

		if player == nil then
			return
		end

		bank(player)
	end, true))
end

@native function firefly(cell: {any}, garden)
	local fly = Instance.new("Part")
	fly.Name = "Firefly"
	fly.Shape = Enum.PartType.Ball
	fly.Size = Vector3.new(1.4, 1.4, 1.4)
	fly.CFrame = CFrame.new(spot_of(cell, 3))
	fly.Color = FIREFLY
	fly.Material = Enum.Material.Neon
	fly.Anchored = true
	fly.CanCollide = false

	do
		do
			local _39 = Instance.new("PointLight")
			_39.Color = FIREFLY
			_39.Range = 12
			_39.Brightness = 2
			_39.Parent = fly
		end
	end

	fly.Parent = garden

	fly.Touched:Connect(rivet_thread("`on` at garden.rivet:115", function(hit)
		local _41 = hit.Parent
		if _41 ~= nil and not _41:IsA("Model") then _41 = nil end
		local _40 = _41

		if _40 == nil then
			return
		end

		local player = Players:GetPlayerFromCharacter(_40)

		if player == nil then
			return
		end

		if not catch_firefly(player) then
			return
		end

		fly.Transparency = 1
		fly.CanTouch = false

		task.delay(15, rivet_thread("`after` at garden.rivet:125", function()
			fly.Transparency = 0
			fly.CanTouch = true
		end, true))
	end, true))
end

local function start_gardener(open: {any}, garden)
	local grid: {any} = grid_of(open)
	local at: {any} = {x = 7, y = 8}
	local at_shows = rivet_set()
	local body = Instance.new("Part")
	body.Name = "Gardener"
	body.Size = Vector3.new(3, 7, 3)

	local function _42()
		body.CFrame = CFrame.new(spot_of(at, 3.5))
	end

	rivet_follow(body, _42, at_shows)
	body.Color = PANEL
	body.Material = Enum.Material.Fabric
	body.Anchored = true
	body.CanCollide = false

	do
		do
			local _43 = Instance.new("PointLight")
			_43.Color = LANTERN
			_43.Range = 20
			_43.Brightness = 3
			_43.Parent = body
		end

		local billboardgui = Instance.new("BillboardGui")
		billboardgui.Size = UDim2.new(0, 160, 0, 30)
		billboardgui.StudsOffset = Vector3.new(0, 5, 0)
		billboardgui.MaxDistance = 60

		do
			do
				local _44 = Instance.new("TextLabel")
				_44.Text = "The Gardener"
				_44.Size = UDim2.new(1, 0, 1, 0)
				_44.BackgroundTransparency = 1
				_44.TextColor3 = LANTERN
				_44.TextStrokeTransparency = 0.3
				_44.TextScaled = true
				_44.Font = Enum.Font.BuilderSansBold
				_44.Parent = billboardgui
			end
		end

		billboardgui.Parent = body
	end

	body.Parent = garden

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at gardener.rivet:41", @native function()
		while true do
			local way: {any} = route(grid, open, at, hunted(open, body.Position) or {x = 7, y = 8})

			if #way < 2 then
				task.wait(0.55)
				continue
			end

			local from: vector = spot_of(at, 3.5)
			local to: vector = spot_of(way[2], 3.5)

			for i = 1, 5 do
				body.CFrame = CFrame.lookAt(from:Lerp(to, i / 5), to + (to - from))
				task.wait(0.11000000000000001)
				catch_near(body.Position)
			end

			at = way[2] or rivet_past_end(way, 2)
			rivet_show(at_shows)
		end
	end)), garden))
end

@native local function cell_of_player(player, open: {any})
	local root
	local it = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it ~= nil then
		root = rivet_child_sure(it, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return nil
	end

	local cell: {any} = cell_of(root.Position)
	local cell_x__: number = cell.x
	local cell_y_: number = cell.y
	return if inside(cell_x__, cell_y_) and is_open(open, cell_x__, cell_y_) then cell else nil
end

@native function hunted(open: {any}, from: vector)
	local best: {any}? = nil
	local near: number = 0

	for _, player in Players:GetPlayers() do
		local keeper: {any} = Keeper.saves[player]

		if keeper == nil then
			continue
		end

		local cell: {any} = cell_of_player(player, open)

		if cell == nil then
			continue
		end

		local far: number = vector.magnitude(spot_of(cell, from.Y) - from)

		if keeper.jar > 0 and (best == nil or far < near) then
			best = cell
			near = far
		end
	end

	return best
end

@native function catch_near(at: vector)
	for _, player in Players:GetPlayers() do
		local keeper: {any} = Keeper.saves[player]

		if keeper == nil then
			continue
		end

		local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if character == nil then
			continue
		end

		local root = rivet_child_sure(character, "HumanoidRootPart")
		local keeper_jar_: number = keeper.jar

		if keeper_jar_ > 0 and vector.magnitude(root.Position - at) < 5 then
			remote_tell:FireClient(player, `The gardener caught you: your {keeper_jar_} fireflies flew off`)
			keeper.jar = 0
			rivet_dirty(Keeper, keeper)
			character:PivotTo(CFrame.new(spot_of(GATE, 4)))
		end
	end
end

local open: {any} = carve(os.time())
start_gardener(open, build_garden(open))
rivet_saved_start({Keeper})
return nil
