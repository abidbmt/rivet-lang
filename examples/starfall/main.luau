--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 1471 155 1480 0 1481 6 1483 22 1484 23 1485 22 1487 27 1488 28 1489 29 1490 28 1492 33 1493 34 1496 33 1498 38 1499 39 1500 40 1501 39 1503 44 1504 45 1505 44 1507 48 1508 49 1509 48 1511 53 1512 54 1513 53 1515 58 1516 59 1517 60 1518 61 1519 60 1521 65 1522 66 1523 65 1525 79 1526 80 1527 79 1529 155 1539 156 1551 159 1564 174 1565 175 1571 176 1576 179 1577 180 1583 181 1585 183 1586 184 1589 187 1592 188 1595 189 1597 190 1600 194 1601 195 1602 196 1608 197 1610 198 1614 200 1615 201 1617 203 1620 206 1621 203 1623 208 1624 209 1625 210 1626 211 1627 212 1628 213 1629 214 1630 215 1631 216 1632 217 1633 218 1635 221 1636 222 1637 223 1638 224 1639 225 1640 226 1641 227 1642 228 1643 229 1644 230 1645 231 1646 232 1648 234 1649 235 1658 222 1660 238 1661 239 1665 246 1666 247 1667 248 1668 249 1669 250 1670 252 1674 253 1676 254 1677 255 1678 256 1679 257 1680 258 1681 259 1682 260 1683 253 1686 263 1688 264 1689 265 1690 266 1691 267 1692 268 1693 269 1694 270 1695 263 1698 273 1700 274 1701 275 1702 276 1703 277 1704 278 1705 279 1706 280 1707 273 1710 283 1711 284 1712 285 1713 286 1714 287 1715 288 1716 289 1717 290 1718 291 1720 292 1721 293 1730 283 1733 252 1735 297 1736 298 1737 299 1738 301 1741 308 1742 301 1744 311 1745 312 1747 313 1748 314 1749 315 1750 316 1751 317 1752 318 1753 319 1754 312 1756 322 1758 324 1760 325 1761 326 1762 327 1763 328 1764 329 1765 330 1766 331 1767 332 1768 324 1771 358 1772 359 1773 361 1774 362 1775 363 1777 372 1786 373 1787 374 1790 377 1791 378 1793 381 1794 382 1795 383 1797 385 1798 386 1799 387 1803 391 1804 392 1807 395 1808 396 1809 397 1810 398 1811 399 1812 400 1813 401 1814 402 1815 403 1816 404 1817 405 1818 406 1819 407 1820 410 1823 413 1824 414 1825 417 1827 419 1828 420 1830 421 1833 424 1834 426 1835 427 1836 428 1837 429 1838 430 1839 431 1840 432 1841 433 1842 434 1843 435 1845 437 1846 438 1854 440 1856 441 1857 442 1858 443 1859 444 1860 445 1861 446 1862 440 1866 426 1867 450 1870 454 1871 455 1872 456 1874 458 1875 459 1878 462 1879 463 1880 464 1882 466 1883 467 1889 473 1890 474 1897 475 1899 477 1900 478 1901 479 1904 482 1905 483 1906 484 1907 485 1908 486 1914 490 1915 491 1922 492 1924 494 1925 495 1931 496 1932 497 1935 501 1936 502 1938 504 1939 505 1940 506 1942 508 1943 509 1944 510 1949 515 1950 516 1951 517 1957 518 1958 519 1961 522 1963 524 1964 525 1965 526 1966 527 1968 529 1971 532 1977 534 1978 535 1981 538 1982 539 1983 540 1990 546 1991 547 1992 548 1994 550 1995 551 2008 552 2009 553 2011 555 2012 556 2017 561 2018 562 2022 564 2023 565 2025 567 2026 568 2027 569 2030 572 2031 573 2033 575 2034 576 2035 577 2038 580 2039 581 2043 688 2044 689 2045 0", {"rules.rivet", 0, "rivet/note.rivet", 136, "gatherer.rivet", 150, "look.rivet", 207, "meadow.rivet", 241, "sky.rivet", 334, "screen.rivet", 613, "main.rivet", 684}, debug.info(1, "l") - 15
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

local function rivet_entity(name: string, keys: { string }): any
	local e: any = { 0, 0, {}, {}, {}, name, keys }

	for _, k in keys do
		e[k] = {}
	end

	return e
end

local function rivet_remove(e: any, h: number)
	local s = h % 16777216
	local ids = e[5]

	if ids[s] ~= h then
		return
	end

	ids[s] = false
	e[2] -= 1
	local free = e[3]
	free[#free + 1] = s

	for _, k in e[7] do
		e[k][s] = nil
	end
end

local function rivet_has(e: any, h: number): boolean
	return e[5][h % 16777216] == h
end

local function rivet_slot(e: any, h: number, ...): number
	local s = h % 16777216

	if e[5][s] == h then
		return s
	end

	error(`this {e[6]} was removed`, 2)
end

local Star = rivet_entity("Star", {"part", "at", "speed", "size"})
local Star_part, Star_at, Star_speed, Star_size = Star.part, Star.at, Star.speed, Star.size

local function rivet_add_Star(v1, v2, v3, v4)
	local free = Star[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Star[1] + 1
		Star[1] = s
	end

	Star[2] += 1
	local n = (Star[4][s] or 0) + 1
	Star[4][s] = n
	local h = s + n * 16777216
	Star[5][s] = h
	Star_part[s] = v1
	Star_at[s] = v2
	Star_speed[s] = v3
	Star_size[s] = v4
	return h
end

local Mote = rivet_entity("Mote", {"at", "speed", "age", "resting", "dim", "part"})
local Mote_at, Mote_speed, Mote_age, Mote_resting, Mote_dim, Mote_part = Mote.at, Mote.speed, Mote.age, Mote.resting, Mote.dim, Mote.part

local function rivet_add_Mote(v1, v2, v3, v4, v5, v6)
	local free = Mote[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Mote[1] + 1
		Mote[1] = s
	end

	Mote[2] += 1
	local n = (Mote[4][s] or 0) + 1
	Mote[4][s] = n
	local h = s + n * 16777216
	Mote[5][s] = h
	Mote_at[s] = v1
	Mote_speed[s] = v2
	Mote_age[s] = v3
	Mote_resting[s] = v4
	Mote_dim[s] = v5
	Mote_part[s] = v6
	return h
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

local rivet_in_players = game:GetService("Players")
local rivet_in_list = {}
local rivet_in_waits = {}

local function rivet_in_come(player: Player)
	rivet_in_waits[player] = nil

	if player.Parent == nil or table.find(rivet_in_list, player) ~= nil then
		return
	end

	table.insert(rivet_in_list, player)
end

local function rivet_in_join(player: Player)
	if rivet_in_waits[player] ~= nil then
		return
	end

	if player.Presence == Enum.PlayerPresence.Connected then
		rivet_in_come(player)
		return
	end

	local watch: any

	watch = player:GetPropertyChangedSignal("Presence"):Connect(function()
		if player.Presence == Enum.PlayerPresence.Connected then
			watch:Disconnect()
			rivet_in_come(player)
		end
	end)

	rivet_in_waits[player] = watch
end

rivet_in_players.PlayerAdded:Connect(rivet_in_join)

rivet_in_players.PlayerRemoving:Connect(function(player: Player)
	local watch = rivet_in_waits[player]

	if watch ~= nil then
		rivet_in_waits[player] = nil
		watch:Disconnect()
	end

	local i = table.find(rivet_in_list, player)

	if i ~= nil then
		table.remove(rivet_in_list, i)
	end
end)

for _, player in rivet_in_players:GetPlayers() do
	rivet_in_join(player)
end

local function rivet_playing(): { Player }
	return table.clone(rivet_in_list)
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
	rivet_set(), -- Gatherer.banked
	rivet_set(), -- Gatherer.carried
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
local remote_shaken = Instance.new("RemoteEvent")
remote_shaken.Name = "shaken"
remote_shaken.Parent = rivet_remotes
local remote_shower_now = Instance.new("RemoteEvent")
remote_shower_now.Name = "shower_now"
remote_shower_now.Parent = rivet_remotes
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

-- Each struct a client reads as `.mine` has a RemoteEvent, by its name, in
-- one Folder.
local rivet_mirrors = nil

local function rivet_mirror_remote(name: string): RemoteEvent
	if rivet_mirrors == nil then
		rivet_mirrors = Instance.new("Folder")
		rivet_mirrors.Name = "RivetSaved"
		rivet_mirrors.Parent = game:GetService("ReplicatedStorage")
	end

	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = rivet_mirrors
	return remote
end

local function rivet_saved(name: string, fresh: () -> any, fields: { any }, mirror: any, touched: (() -> ())?)
	local handlers = {}

	return {
		name = name,
		-- Its data store: its name, or the old name `@was` gives.
		store = name,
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

	-- In Studio every store is opened under the scope "studio", so a
	-- playtest never loads, locks or writes a live player's save.
	local studio = game:GetService("RunService"):IsStudio()

	local function open(name: string): DataStore
		if studio then
			return DataStoreService:GetDataStore(name, "studio")
		end

		return DataStoreService:GetDataStore(name)
	end

	local stores = {}

	local function store(saved)
		local s = stores[saved]

		if s == nil then
			if game.PlaceId == 0 then
				error("this place is not published, so it has no data stores", 0)
			end

			s = open(saved.store)
			stores[saved] = s
		end

		return s
	end

	local trades = nil

	local function trade_store()
		if trades == nil then
			trades = open("RivetTrades")
		end

		return trades
	end

	-- Studio without access to data stores says so once, not for each save
	-- of each player.
	local told = false

	local function not_loaded(saved, player, err)
		local text = tostring(err)

		if studio and (string.find(text, "403", 1, true) or string.find(text, "publish", 1, true)) then
			if not told then
				told = true

				if string.find(text, "publish", 1, true) then
					warn("This place is not published, so it has no data stores: saves start fresh and are not kept")
				else
					warn("Studio has no access to data stores (File, Experience Settings, Security), so saves start fresh and are not kept")
				end
			end

			return
		end

		warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {err}`)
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
			not_loaded(saved, player, err)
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

local Gatherer = rivet_saved("Gatherer", function()
	return {banked = 0, carried = 0, most = 0}
end, {
	{"banked", "int", nil},
	{"carried", "int", nil},
	{"most", "int", nil},
}, rivet_dirty)

Gatherer.remote = rivet_mirror_remote("Gatherer")
local tree
local WELL_AT: vector = Vector3.new(0, 0.5, -26)

local function in_shower(t: number)
	return t % 100 >= 80
end

local function stars_per_second(t: number)
	local base: number = math.min(0.5 + t / 400, 1.5)
	return if in_shower(t) then base * 4 else base
end

local function motes_of(size: number)
	local _1 = math.round(6 + size * 6)
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return _1
end

@native local function burst(i: number, n: number, up: number)
	local turn: number = i / n * math.pi * 2
	return Vector3.new(math.cos(turn) * 16, up, math.sin(turn) * 16)
end

local function bounce(speed: vector)
	return Vector3.new(speed.X * 0.6, -speed.Y * 0.35, speed.Z * 0.6)
end

local function settled(speed: vector)
	return vector.magnitude(speed) < 2
end

local function dropped(carried: number)
	return carried // 3
end

@native local function spot(a: number, b: number)
	local reach: number = math.sqrt(a) * 62
	local turn: number = b * math.pi * 2
	return Vector3.new(math.cos(turn) * reach, 0.5, math.sin(turn) * reach)
end

local function title(banked: number)
	return if banked >= 5000 then "Keeper of the Sky" else if banked >= 1500 then "Star Shepherd" else if banked >= 400 then "Dust Gatherer" else if banked >= 60 then "Night Walker" else "Stargazer"
end

local function short(n: number)
	return if n >= 10000 then `{n // 1000}k` else `{n}`
end

Gatherer.loaded:Connect(rivet_thread("`on` at gatherer.rivet:5", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _2 = Instance.new("Folder")
		_2.Name = "leaderstats"
		_2.Parent = rivet_player
		rivet_board = _2
	end

	do
		local _3 = Instance.new("IntValue")
		_3.Name = "Banked"

		local function _4()
			_3.Value = rivet_it.banked
		end

		rivet_follow(_3, _4, rivet_shows[3])
		_3.Parent = rivet_board
	end

	do
		local _5 = Instance.new("IntValue")
		_5.Name = "In hand"

		local function _6()
			_5.Value = rivet_it.carried
		end

		rivet_follow(_5, _6, rivet_shows[4])
		_5.Parent = rivet_board
	end
end, true))

@native local function gather(player)
	local gatherer: {any} = Gatherer.saves[player]

	if gatherer == nil then
		return
	end

	gatherer.carried += 1
	rivet_show(rivet_shows[4])
	rivet_dirty(Gatherer, gatherer)
end

@native local function bank(player)
	local gatherer: {any} = Gatherer.saves[player]

	if gatherer == nil then
		return
	end

	local dust: number = gatherer.carried

	if dust == 0 then
		return
	end

	gatherer.banked += dust
	rivet_show(rivet_shows[3])
	rivet_dirty(Gatherer, gatherer)
	gatherer.carried = 0
	rivet_show(rivet_shows[4])
	rivet_dirty(Gatherer, gatherer)
	gatherer.most = math.max(gatherer.most, dust)
	rivet_dirty(Gatherer, gatherer)
	remote_tell:FireClient(player, `You poured {dust} dust into the well`)
end

@native local function knock(player, from: vector)
	remote_shaken:FireClient(player, from)
	local gatherer: {any} = Gatherer.saves[player]

	if gatherer == nil then
		return 0
	end

	local gatherer_carried: number = gatherer.carried
	local lost: number = dropped(gatherer_carried)
	gatherer.carried = gatherer_carried - lost
	rivet_show(rivet_shows[4])
	rivet_dirty(Gatherer, gatherer)

	if lost > 0 then
		remote_tell:FireClient(player, `A star landed beside you: {lost} dust flew from your hands`)
	else
		remote_tell:FireClient(player, "A star landed beside you!")
	end

	return lost
end

local NIGHT: Color3 = Color3.fromRGB(70, 84, 130)
local GRASS: Color3 = Color3.fromRGB(38, 70, 52)
local EDGE: Color3 = Color3.fromRGB(28, 50, 40)
local STONE: Color3 = Color3.fromRGB(120, 124, 136)
local BARK: Color3 = Color3.fromRGB(70, 52, 40)
local LEAVES: Color3 = Color3.fromRGB(32, 60, 48)
local STAR: Color3 = Color3.fromRGB(255, 236, 170)
local MOTE: Color3 = Color3.fromRGB(170, 220, 255)
local POOL: Color3 = Color3.fromRGB(120, 180, 255)
local LIGHT: Color3 = Color3.fromRGB(236, 238, 248)
local GOLD: Color3 = Color3.fromRGB(255, 214, 120)

local function flash(at: vector, size: number)
	local part = Instance.new("Part")
	part.Name = "Flash"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(at)
	part.Color = STAR
	part.Material = Enum.Material.Neon
	part.Transparency = 0.3
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false

	do
		do
			local _7 = Instance.new("PointLight")
			_7.Color = STAR
			_7.Range = 30
			_7.Brightness = 4
			_7.Parent = part
		end
	end

	part.Parent = workspace

	task.delay(0.35, rivet_thread("`after` at look.rivet:31", function()
		part:Destroy()
	end, true))
end

@native local function build_meadow()
	Lighting.ClockTime = 0.5
	Lighting.Brightness = 1
	Lighting.OutdoorAmbient = NIGHT
	Lighting.Ambient = Color3.fromRGB(40, 46, 70)
	local meadow = Instance.new("Folder")
	meadow.Name = "Meadow"

	do
		do
			local _8 = Instance.new("Part")
			_8.Name = "Grass"
			_8.Shape = Enum.PartType.Cylinder
			_8.Size = Vector3.new(1, 132, 132)
			_8.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90))
			_8.Color = GRASS
			_8.Material = Enum.Material.Grass
			_8.Anchored = true
			_8.Parent = meadow
		end

		do
			local _9 = Instance.new("Part")
			_9.Name = "Edge"
			_9.Shape = Enum.PartType.Cylinder
			_9.Size = Vector3.new(0.8, 142, 142)
			_9.CFrame = CFrame.new(0, -0.09999999999999998, 0) * CFrame.Angles(0, 0, math.rad(90))
			_9.Color = EDGE
			_9.Material = Enum.Material.Ground
			_9.Anchored = true
			_9.Parent = meadow
		end

		do
			local _10 = Instance.new("Part")
			_10.Name = "Well"
			_10.Shape = Enum.PartType.Cylinder
			_10.Size = Vector3.new(2.4, 9, 9)
			_10.CFrame = CFrame.new(WELL_AT + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, 0, math.rad(90))
			_10.Color = STONE
			_10.Material = Enum.Material.Cobblestone
			_10.Anchored = true
			_10.Parent = meadow
		end

		local part_ = Instance.new("Part")
		part_.Name = "Pool"
		part_.Shape = Enum.PartType.Cylinder
		part_.Size = Vector3.new(0.4, 7, 7)
		part_.CFrame = CFrame.new(WELL_AT + Vector3.new(0, 2.3, 0)) * CFrame.Angles(0, 0, math.rad(90))
		part_.Color = POOL
		part_.Material = Enum.Material.Neon
		part_.Transparency = 0.2
		part_.Anchored = true

		do
			do
				local _11 = Instance.new("PointLight")
				_11.Color = POOL
				_11.Range = 22
				_11.Brightness = 2
				_11.Parent = part_
			end
		end

		part_.Parent = meadow
	end

	meadow.Parent = workspace

	for i = 0, 13 do
		local turn: number = i / 14 * math.pi * 2 + 0.2
		local reach: number = 60 + i % 3 * 3
		tree(Vector3.new(math.cos(turn) * reach, 0.5, math.sin(turn) * reach), 9 + i % 4 * 2, meadow)
	end

	return meadow
end

@native function tree(at: vector, height: number, meadow)
	do
		local _12 = Instance.new("Part")
		_12.Name = "Trunk"
		_12.Size = Vector3.new(1.6, height, 1.6)
		_12.CFrame = CFrame.new(at + Vector3.new(0, height / 2, 0))
		_12.Color = BARK
		_12.Material = Enum.Material.Wood
		_12.Anchored = true
		_12.Parent = meadow
	end

	local crown: number = height * 0.7

	do
		local _13 = Instance.new("Part")
		_13.Name = "Leaves"
		_13.Shape = Enum.PartType.Ball
		_13.Size = Vector3.new(crown, crown, crown)
		_13.CFrame = CFrame.new(at + Vector3.new(0, height, 0))
		_13.Color = LEAVES
		_13.Material = Enum.Material.Grass
		_13.Anchored = true
		_13.Parent = meadow
	end
end

local walkers: {any} = {}
local spots: {any} = {}
local clock: number = 0
local owed: number = 0
local showering: boolean = false

@native local function drift(mote, dt: number, mote_slot)
	if not mote_slot then
		mote_slot = mote % 16777216

		if Mote[5][mote_slot] ~= mote then
			mote_slot = nil
		end
	end

	if Mote_resting[mote_slot or rivet_slot(Mote, mote)] then
		return
	end

	local speed: vector = Mote_speed[mote_slot] - Vector3.new(0, 70 * dt, 0)
	local at: vector = Mote_at[mote_slot] + speed * dt

	if at.Y <= 0.95 then
		at = Vector3.new(at.X, 0.95, at.Z)
		speed = bounce(speed)

		if settled(speed) then
			Mote_resting[mote_slot] = true
			speed = Vector3.new(0, 0, 0)
		end
	end

	Mote_at[mote_slot] = at
	Mote_speed[mote_slot] = speed
end

@native local function throw(at: vector, speed: vector, sky)
	local part = Instance.new("Part")
	part.Name = "Mote"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(0.9, 0.9, 0.9)
	part.CFrame = CFrame.new(at)
	part.Color = MOTE
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = sky
	rivet_add_Mote(at, speed, 0, false, false, part)
end

local function drop_star(sky)
	local size: number = 1.4 + math.random() * 1.6
	local aim: vector = spot(math.random(), math.random())

	if #walkers > 0 and math.random() < 0.35 then
		local _14 = math.random(1, #spots)
		local near: vector = spots[_14] or rivet_past_end(spots, _14)
		aim = Vector3.new(near.X + math.random(-6, 6), 0.5, near.Z + math.random(-6, 6))
	end

	local from: vector = aim + Vector3.new(math.random(-70, 70), 170, math.random(-70, 70))
	local part = Instance.new("Part")
	part.Name = "Star"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(from)
	part.Color = STAR
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false

	do
		do
			local _15 = Instance.new("PointLight")
			_15.Color = STAR
			_15.Range = 18
			_15.Brightness = 3
			_15.Parent = part
		end

		do
			local _16 = Instance.new("ParticleEmitter")
			_16.Color = ColorSequence.new(STAR)
			_16.LightEmission = 1
			_16.Rate = 60
			_16.Lifetime = NumberRange.new(0.4, 0.8)
			_16.Speed = NumberRange.new(0)
			_16.Size = NumberSequence.new(size * 0.8, 0)
			_16.Parent = part
		end
	end

	part.Parent = sky
	rivet_add_Star(part, from, vector.normalize(aim - from) * 85, size)
end

@native local function land(at: vector, size: number, sky)
	flash(at, size * 3)
	local n: number = motes_of(size)

	for i = 1, n do
		throw(at + Vector3.new(0, 1, 0), burst(i, n, 16 + math.random() * 12), sky)
	end

	for i: number, spot_: vector in spots do
		if vector.magnitude(spot_ - at) < 9 then
			local lost: number = knock(walkers[i] or rivet_past_end(walkers, i), at)

			for j = 1, lost do
				throw(spot_, burst(j, lost, 22), sky)
			end
		end
	end
end

@native local function step_stars(dt: number, sky)
	do
		local _17, Star_part_, Star_at_, Star_speed_, Star_size_ = Star[5], Star.part, Star.at, Star.speed, Star.size

		for _18 = 1, Star[1] do
			local star = _17[_18]

			if star then
				Star_at_[_18] += Star_speed_[_18] * dt

				if Star_at_[_18].Y > 0.5 then
					Star_part_[_18].Position = Star_at_[_18]
					continue
				end

				local at: vector = Vector3.new(Star_at_[_18].X, 0.5, Star_at_[_18].Z)
				local size: number = Star_size_[_18]
				Star_part_[_18]:Destroy()
				rivet_remove(Star, star)
				land(at, size, sky)
			end
		end
	end
end

@native local function step_motes(dt: number)
	do
		local _19, Mote_at_, Mote_speed_, Mote_age_, Mote_resting_, Mote_dim_, Mote_part_ = Mote[5], Mote.at, Mote.speed, Mote.age, Mote.resting, Mote.dim, Mote.part

		for _20 = 1, Mote[1] do
			local mote = _19[_20]

			if mote then
				Mote_age_[_20] += dt

				if Mote_age_[_20] > 30 then
					local it_ = Mote_part_[_20]

					if it_ ~= nil then
						it_:Destroy()
					end

					rivet_remove(Mote, mote)
					continue
				end

				local best: number = 0
				local near: number = 11

				if Mote_age_[_20] > 0.6 then
					for i: number, spot_: vector in spots do
						local d: number = vector.magnitude(spot_ - Mote_at_[_20])

						if d < near then
							near = d
							best = i
						end
					end
				end

				if best > 0 and near < 2.6 then
					gather(walkers[best] or rivet_past_end(walkers, best))
					local it__ = Mote_part[rivet_slot(Mote, mote)]

					if it__ ~= nil then
						it__:Destroy()
					end

					rivet_remove(Mote, mote)
					continue
				end

				local moving: boolean = best > 0 or not Mote_resting_[_20]

				if best > 0 then
					Mote_speed_[_20] = vector.normalize((spots[best] or rivet_past_end(spots, best)) - Mote_at_[_20]) * 38
					Mote_at_[_20] += Mote_speed_[_20] * dt
					Mote_resting_[_20] = false
				else
					drift(mote, dt, _20)
				end

				local part = Mote_part_[_20]

				if part == nil then
					continue
				end

				if moving then
					part.Position = Mote_at_[_20]
				end

				if not Mote_dim_[_20] and Mote_age_[_20] > 22 then
					Mote_dim_[_20] = true
					part.Transparency = 0.6
				end
			end
		end
	end
end

@native local function find_walkers()
	table.clear(walkers)
	table.clear(spots)

	for _, player in rivet_playing() do
		local root
		local it___ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it___ ~= nil then
			root = rivet_child_sure(it___, "HumanoidRootPart")
		else
			root = nil
		end

		if root == nil then
			continue
		end

		table.insert(walkers, player)
		table.insert(spots, root.Position - Vector3.new(0, 1.5, 0))

		if vector.magnitude(root.Position - WELL_AT) < 8 then
			bank(player)
		end
	end
end

local function run_sky()
	local sky = Instance.new("Folder")
	sky.Name = "Sky"
	sky.Parent = workspace

	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at sky.rivet:230", @native function(dt: number)
		clock += dt

		if in_shower(clock) ~= showering then
			showering = in_shower(clock)
			remote_shower_now:FireAllClients(showering)
		end

		find_walkers()
		owed = owed + stars_per_second(clock) * dt

		while owed >= 1 do
			owed -= 1
			drop_star(sky)
		end

		step_stars(dt, sky)
		step_motes(dt)
	end, true)), sky)
end

build_meadow()
run_sky()
rivet_saved_start({Gatherer})

return {
	["rules"] = {
		in_shower = in_shower,
		stars_per_second = stars_per_second,
		motes_of = motes_of,
		burst = burst,
		bounce = bounce,
		settled = settled,
		dropped = dropped,
		spot = spot,
		title = title,
		short = short,
	},
	["gatherer"] = {
		gather = gather,
		bank = bank,
		knock = knock,
	},
	["look"] = {
		flash = flash,
	},
	["meadow"] = {
		build_meadow = build_meadow,
	},
	["sky"] = {
		drift = drift,
		run_sky = run_sky,
	},
}
