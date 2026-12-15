--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1517 115 1524 15 1525 16 1526 17 1528 19 1529 20 1530 21 1531 22 1534 25 1537 29 1538 30 1539 31 1543 39 1544 48 1546 63 1547 68 1548 69 1549 68 1550 70 1551 68 1552 63 1555 75 1556 76 1557 75 1558 77 1559 75 1560 63 1562 115 1572 116 1585 122 1586 123 1587 124 1588 125 1589 126 1591 129 1592 130 1593 131 1595 133 1597 134 1598 135 1599 136 1600 137 1601 138 1602 139 1603 140 1604 133 1607 144 1608 145 1613 146 1614 145 1616 147 1617 145 1619 148 1620 145 1622 149 1623 145 1624 144 1626 153 1627 154 1628 155 1629 156 1631 157 1632 158 1634 160 1635 161 1641 162 1644 163 1649 164 1650 165 1651 166 1652 167 1653 168 1654 162 1658 161 1661 153 1663 173 1664 174 1670 175 1674 179 1675 180 1678 179 1680 183 1681 184 1687 185 1688 187 1691 188 1692 189 1695 192 1697 194 1698 195 1699 196 1702 199 1708 205 1709 207 1710 208 1711 209 1712 210 1713 211 1714 212 1715 213 1716 216 1717 217 1718 218 1719 219 1722 223 1723 224 1725 226 1726 227 1729 229 1730 230 1732 231 1733 232 1736 235 1740 236 1741 237 1744 240 1748 242 1749 243 1750 244 1752 246 1756 250 1759 251 1761 253 1762 254 1767 258 1768 259 1774 267 1775 268 1776 269 1777 270 1780 273 1781 274 1784 275 1787 278 1788 279 1790 280 1792 282 1793 283 1796 286 1799 287 1800 288 1801 289 1802 290 1803 291 1804 292 1805 293 1807 296 1808 297 1811 300 1816 305 1817 306 1818 307 1819 308 1823 312 1840 314 1841 315 1842 316 1843 317 1847 321 1865 324 1866 325 1867 326 1871 331 1872 332 1874 334 1875 335 1876 337 1877 338 1878 339 1879 340 1880 341 1881 342 1882 343 1883 344 1884 345 1885 346 1886 349 1890 353 1891 354 1892 355 1898 357 1899 358 1903 362 1904 363 1906 364 1908 366 1909 367 1912 370 1913 371 1917 376 1918 377 1919 378 1921 379 1923 381 1924 382 1927 385 1928 386 1931 389 1932 390 1935 393 1936 394 1945 398 1946 394 1948 402 1949 403 1950 404 1953 405 1959 406 1960 407 1961 408 1965 412 1966 413 1967 414 1968 415 1969 416 1970 417 1973 429 1974 430 1977 433 1978 434 1981 0", {"rivet/note.rivet", 0, "rivet/round.rivet", 14, "main.rivet", 33}, debug.info(1, "l") - 14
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

	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
	rivet_said, rivet_stamp = {}, os.clock() * 1000 // 1 * 4096

	do
		local first = table.create(4, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(4, false)
			row = row[1]
		end

		row[1] = first
		rivet_ring = first
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		rivet_stamp = os.clock() * 1000 // 1 * 4096
	end)

	local function said(v: any, how: any): string
		if v == nil then
			return "nil"
		elseif type(how) == "table" then
			return `.{how[v + 1]}`
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "s" then
			return string.format("%q", v)
		elseif how == "a" and type(v) == "table" then
			return `at: {said(v.at)}, part: {said(v.part, "i")}`
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		elseif typeof(v) == "Vector2" then
			return `Vector2({v.X}, {v.Y})`
		end

		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end

	-- A call of remote `n` as a stop writes it, from what came with it: the
	-- player, the call's number when `numbered`, then the values.
	local function call_text(n: number, numbered: boolean, player: Player, ...: any): string
		local remote = rivet_said[n]
		local values = if numbered then table.pack(select(2, ...)) else table.pack(...)
		local first = 1

		if remote[2] then
			local read = table.pack(pcall(remote[2], table.unpack(values, 1, values.n)))

			if read[1] and read[2] then
				values, first = read, 3
			end
		end

		local out = {}

		for k = 3, #remote do
			out[k - 2] = said(values[first + k - 3], remote[k])
		end

		return `{player.Name} ({player.UserId}): {remote[1]}({table.concat(out, ", ")})`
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

				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end

				local rows, row, now = {}, rivet_ring, os.clock()

				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 4))
						local ago = now - row[3] // 4096 / 1000
						table.insert(rows, `\n    {call}, {string.format("%.1f", math.max(ago, 0))} s before`)
					end

					row = row[1]
				end

				if #rows > 0 then
					text ..= "\n  the last calls the server heard, oldest first:" .. table.concat(rows)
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

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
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
	rivet_set(), -- base_health
	rivet_set(), -- stage
	rivet_set(), -- Progress.coins
}

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_input_Placing_turret = Instance.new("RemoteEvent")
remote_input_Placing_turret.Name = "input Placing.turret"
remote_input_Placing_turret.Parent = rivet_remotes
local remote_input_Placing_wall = Instance.new("RemoteEvent")
remote_input_Placing_wall.Name = "input Placing.wall"
remote_input_Placing_wall.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function rivet_heard(actions: { any })
	local heard = { states = {}, actions = actions }

	local function event()
		local list = {}

		local e = {}

		function e.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		function e.fire(...)
			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], ...)
				end
			end
		end

		return e
	end

	local rest = { Bool = false, Aim = false, Direction1D = 0, Direction2D = Vector2.zero }

	-- Where a client says its player aimed: a finite point, and a part or
	-- nothing; the press is dropped otherwise.
	local function aimed(at, part)
		if typeof(at) ~= "Vector3" or (at.X + at.Y + at.Z) * 0 ~= 0 then
			return nil
		elseif part ~= nil and not (typeof(part) == "Instance" and part:IsA("BasePart")) then
			return nil
		end

		return { at = at, part = part }
	end

	local function fresh()
		local t = {}

		for _, a in actions do
			if a[3] == "changes" then
				t[a[1]] = rest[a[2]]
			end
		end

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh()
	end

	local calls = {}

	-- At most 60 calls a second from one player over the whole struct, and
	-- as many as an action's own limit lets through.
	local function allowed(player, limit): boolean
		local now = os.clock()

		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1
		return c[2] <= 60 and (limit == nil or limit(player))
	end

	-- A press or release goes among the last calls the server heard, which
	-- a stop names: `n` is its event's number there, `aim` where it aimed.
	local function noted(player, n, aim)
		local r = rivet_ring
		rivet_ring, r[2], r[3], r[4] = r[1], player, rivet_stamp + n, aim
	end

	for _, a in actions do
		local n, kind, hears, remote, limit, pressed, released = a[1], a[2], a[3], a[4], a[5], a[6], a[7]

		if remote == nil then
			continue
		end

		local s = { Pressed = event(), Released = event(), StateChanged = event() }

		heard[n] = s

		if hears == "presses" and kind == "Aim" then
			remote.OnServerEvent:Connect(function(player, at, part)
				local aim = aimed(at, part)

				if allowed(player, limit) and aim ~= nil then
					noted(player, pressed, aim)
					s.Pressed.fire(player, aim)
				end
			end)

			continue
		elseif hears == "presses" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, pressed)
					s.Pressed.fire(player)
				end
			end)

			continue
		elseif hears == "releases" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, released)
					s.Released.fire(player)
				end
			end)

			continue
		end

		remote.OnServerEvent:Connect(function(player, v, at, part)
			local aim = nil

			if not allowed(player) then
				return
			elseif kind == "Bool" or kind == "Aim" then
				if type(v) ~= "boolean" then
					return
				elseif kind == "Aim" and v then
					aim = aimed(at, part)

					if aim == nil then
						return
					end
				end
			elseif kind == "Direction1D" then
				if type(v) ~= "number" or not (v >= -1 and v <= 1) then
					return
				end
			elseif typeof(v) ~= "Vector2" or not (math.abs(v.X) <= 1 and math.abs(v.Y) <= 1) then
				return
			end

			local state = heard.states[player]

			if state == nil then
				state = fresh()
				heard.states[player] = state
			end

			if state[n] == v or (v == true and limit ~= nil and not limit(player)) then
				return
			end

			state[n] = v

			if kind == "Bool" or kind == "Aim" then
				if v then
					noted(player, pressed, aim)
					s.Pressed.fire(player, aim)
				else
					noted(player, released)
					s.Released.fire(player)
				end
			end

			s.StateChanged.fire(player, v)
		end)
	end

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
	end)

	return heard
end

local input_Placing = rivet_heard({
	{ "turret", "Aim", "presses", remote_input_Placing_turret, nil, 1 },
	{ "wall", "Aim", "presses", remote_input_Placing_wall, nil, 2 },
})

rivet_said[1] = {"Placing.turret.Pressed", false, "a"}
rivet_said[2] = {"Placing.wall.Pressed", false, "a"}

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

local Progress = rivet_saved("Progress", function()
	return {coins = 40, best_wave = 0}
end, {
	{"coins", "int", nil},
	{"best_wave", "int", nil},
}, false)

@native local function count_down(seconds: number, shown)
	local ends: number = os.clock() + seconds
	local left: number = seconds

	while left > 0 do
		shown(left)
		task.wait(ends - (left - 1) - os.clock())
		left -= 1
	end

	shown(0)
end

@native local function wait_for_players(count: number)
	while #rivet_playing() < count do
		task.wait(1)
	end
end

local PATH: {any} = {Vector3.new(-48, 1, -40), Vector3.new(-48, 1, 24), Vector3.new(0, 1, 24), Vector3.new(0, 1, -24), Vector3.new(48, 1, -24), Vector3.new(48, 1, 40)}
local WAVES: {any} = {5, 8, 12, 18, 25}

local function Kind_price(self: number)
	if self == 0 then
		return 20
	else
		return 5
	end
end

local function Kind_name(self: number)
	if self == 0 then
		return "turret"
	else
		return "wall"
	end
end

Progress.loaded:Connect(rivet_thread("`on` at main.rivet:82", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _1 = Instance.new("Folder")
		_1.Name = "leaderstats"
		_1.Parent = rivet_player
		rivet_board = _1
	end

	do
		local _2 = Instance.new("IntValue")
		_2.Name = "Coins"

		local function _3()
			_2.Value = rivet_it.coins
		end

		rivet_follow(_2, _3, rivet_shows[4])
		_2.Parent = rivet_board
	end
end, true))

local enemies: {any} = {}
local buildings: {any} = {}
local grid: {any} = {}
local base_health: number = 10
local stage: {any} = {"Lobby", 15}

for i = 1, #PATH - 1 do
	local a: vector = (PATH[i] or rivet_past_end(PATH, i)) - Vector3.new(0, 0.9, 0)
	local b: vector = (PATH[i + 1] or rivet_past_end(PATH, i + 1)) - Vector3.new(0, 0.9, 0)

	do
		local _4 = Instance.new("Part")
		_4.Name = "Path"
		_4.Size = Vector3.new(6, 0.2, vector.magnitude(b - a) + 6)
		_4.CFrame = CFrame.lookAt((a + b) / 2, b)
		_4.Color = Color3.fromRGB(200, 170, 110)
		_4.Material = Enum.Material.Sand
		_4.Anchored = true
		_4.Parent = workspace
	end
end

local function sign_text()
	local _5 = stage
	local _6 = _5[1]

	if _6 == "Lobby" then
		local seconds = _5[2]
		return `Wave 1 in {seconds}`
	elseif _6 == "Fighting" then
		local wave = _5[2]
		return `Wave {wave} of {#WAVES}, base {base_health}`
	elseif _6 == "Resting" then
		local wave, seconds = _5[2], _5[3]
		return `Wave {wave + 1} in {seconds}`
	else
		local held = _5[2]
		return if held then "The base held!" else "The base fell"
	end
end

local part_ = Instance.new("Part")
part_.Name = "Base"
part_.Size = Vector3.new(10, 6, 10)
local _7 = #PATH
part_.CFrame = CFrame.new((PATH[_7] or rivet_past_end(PATH, _7)) + Vector3.new(0, 2, 0))
part_.Color = Color3.fromRGB(240, 220, 120)
part_.Anchored = true

do
	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 360, 0, 60)
	billboardgui.StudsOffset = Vector3.new(0, 7, 0)
	billboardgui.AlwaysOnTop = true

	do
		do
			local _8 = Instance.new("TextLabel")

			local function _9()
				_8.Text = sign_text()
			end

			rivet_follow(_8, _9, rivet_shows[2], rivet_shows[3])
			_8.Size = UDim2.new(1, 0, 1, 0)
			_8.BackgroundTransparency = 1
			_8.TextScaled = true
			_8.TextColor3 = Color3.fromRGB(255, 255, 255)
			_8.TextStrokeTransparency = 0
			_8.Parent = billboardgui
		end
	end

	billboardgui.Parent = part_
end

part_.Parent = workspace

@native local function pay(player, coins: number)
	local progress: {any} = Progress.saves[player]

	if progress == nil then
		return
	end

	progress.coins += coins
	rivet_show(rivet_shows[4])
end

@native local function key_of(at: vector)
	local _10 = math.floor(at.X / 4 + 0.5) * 1000 + math.floor(at.Z / 4 + 0.5)
	if _10 * 0 ~= 0 then rivet_whole("math.floor") end
	return _10
end

local function build(player, kind: number, at: vector)
	local progress: {any} = Progress.saves[player]

	if progress == nil then
		return
	end

	local cost: number = Kind_price(kind)
	local progress_coins: number = progress.coins

	if progress_coins < cost then
		remote_tell:FireClient(player, `A {rivet_rich(Kind_name(kind))} costs {cost} coins, and you have {progress_coins}`)
		return
	end

	local key: number = key_of(at)

	if grid[key] ~= nil or vector.magnitude(at) > 120 then
		remote_tell:FireClient(player, "You can't build there")
		return
	end

	local _11 = math.floor(at.X / 4 + 0.5) * 4
	if _11 * 0 ~= 0 then rivet_whole("math.floor") end
	local _12 = _11
	local _13 = math.floor(at.Z / 4 + 0.5) * 4
	if _13 * 0 ~= 0 then rivet_whole("math.floor") end
	local spot: vector = Vector3.new(_12, 0, _13)
	local height: number = if kind == 0 then 5 else 3
	local part = Instance.new("Part")
	part.Name = Kind_name(kind)
	part.Size = Vector3.new(4, height, 4)
	part.CFrame = CFrame.new(spot + Vector3.new(0, height / 2, 0))
	part.Color = if kind == 0 then Color3.fromRGB(60, 120, 230) else Color3.fromRGB(130, 130, 130)
	part.Anchored = true
	part.Parent = workspace
	local building: {any} = {kind = kind, owner = player, key = key, center = spot, part = part, health = 40, next_shot = 0}
	table.insert(buildings, building)
	grid[key] = building
	pay(player, -cost)
end

@native local function step(now: number, dt: number)
	local reach: number = 6 * dt

	for _, enemy: {any} in enemies do
		local _14 = enemy.goal

		if _14 == "Walking" then
			if enemy.next > #PATH then
				base_health -= 1
				rivet_show(rivet_shows[2])
				enemy.health = 0
				continue
			end

			local enemy_position: vector = enemy.position
			local building: {any}? = grid[key_of(enemy_position)]

			if building ~= nil then
				enemy.goal, enemy.goal_1, enemy.goal_2 = "Hitting", building, now + 1
				continue
			end

			local enemy_next: number = enemy.next
			local PATH_item: vector = PATH[enemy_next] or rivet_past_end(PATH, enemy_next)
			local offset: vector = PATH_item - enemy_position

			if vector.magnitude(offset) <= reach then
				enemy.position = PATH_item
				enemy.next = enemy_next + 1
			else
				enemy.position = enemy_position + vector.normalize(offset) * reach
			end
		elseif _14 == "Hitting" then
			local building, next_swing = enemy.goal_1, enemy.goal_2
			local building_health: number = building.health

			if building_health <= 0 then
				enemy.goal, enemy.goal_1, enemy.goal_2 = "Walking", false, false
			elseif now >= next_swing then
				building.health = building_health - 10
				enemy.goal, enemy.goal_1, enemy.goal_2 = "Hitting", building, now + 1
			end
		else
			local ends = enemy.goal_1

			if now >= ends then
				enemy.goal, enemy.goal_1, enemy.goal_2 = "Walking", false, false
			end
		end
	end
end

@native local function fire(now: number)
	for _, turret: {any} in buildings do
		if turret.kind ~= 0 or now < turret.next_shot then
			continue
		end

		for _, enemy: {any} in enemies do
			local enemy_health: number = enemy.health

			if enemy_health <= 0 or vector.magnitude(enemy.position - turret.center) > 20 then
				continue
			end

			turret.next_shot = now + 0.6
			local enemy_health_: number = enemy_health - 5
			enemy.health = enemy_health_
			enemy.goal, enemy.goal_1, enemy.goal_2 = "Stunned", now + 0.3, false

			if enemy_health_ <= 0 then
				pay(turret.owner, 2)
			end

			local enemy_position_: vector = enemy.position
			local turret_center: vector = turret.center
			local shot = Instance.new("Part")
			shot.Size = Vector3.new(0.3, 0.3, vector.magnitude(enemy_position_ - turret_center))
			shot.CFrame = CFrame.lookAt((enemy_position_ + turret_center) / 2, enemy_position_)
			shot.Color = Color3.fromRGB(255, 240, 120)
			shot.Material = Enum.Material.Neon
			shot.Anchored = true
			shot.CanCollide = false
			shot.Parent = workspace

			task.delay(0.1, rivet_thread("`after` at main.rivet:263", function()
				shot:Destroy()
			end, true))

			break
		end
	end
end

@native local function clear()
	for _, enemy: {any} in enemies do
		if enemy.health <= 0 then
			enemy.part:Destroy()
		end
	end

	do
		local _15 = 0

		for _16 = 1, #enemies do
			local enemy = enemies[_16]

			if enemy.health > 0 then
				_15 += 1
				enemies[_15] = enemy
			end
		end

		for _16 = #enemies, _15 + 1, -1 do
			enemies[_16] = nil
		end
	end

	for _, building: {any} in buildings do
		if building.health <= 0 then
			building.part:Destroy()
			grid[building.key] = nil
		end
	end

	do
		local _17 = 0

		for _18 = 1, #buildings do
			local building = buildings[_18]

			if building.health > 0 then
				_17 += 1
				buildings[_17] = building
			end
		end

		for _18 = #buildings, _17 + 1, -1 do
			buildings[_18] = nil
		end
	end
end

@native local function draw()
	for _, enemy: {any} in enemies do
		enemy.part.CFrame = CFrame.new(enemy.position)
	end
end

@native local function spawn_wave(wave: number)
	local back: vector = vector.normalize(PATH[1] - PATH[2])

	for i = 1, WAVES[wave] or rivet_past_end(WAVES, wave) do
		local position: vector = PATH[1] + back * (i * 4)
		local part = Instance.new("Part")
		part.Name = "Enemy"
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(2, 2, 2)
		part.Color = Color3.fromRGB(220, 50, 50)
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.CanCollide = false
		part.CFrame = CFrame.new(position)
		part.Parent = workspace
		table.insert(enemies, {part = part, position = position, next = 1, health = 20, goal = "Walking", goal_1 = false, goal_2 = false})
	end
end

@native local function end_round(held: number)
	for _, player in rivet_playing() do
		local progress: {any} = Progress.saves[player]

		if progress == nil then
			continue
		end

		if held > progress.best_wave then
			progress.best_wave = held
		end
	end

	local won: boolean = held == #WAVES
	stage = {"Over", won}
	rivet_show(rivet_shows[3])
	remote_tell:FireAllClients(if won then "The base held!" else `The base fell after {held} waves`)

	for _, enemy: {any} in enemies do
		enemy.health = 0
	end

	for _, building: {any} in buildings do
		building.health = 0
	end
end

@native local function play_waves()
	for wave = 1, #WAVES do
		stage = {"Fighting", wave}
		rivet_show(rivet_shows[3])
		spawn_wave(wave)

		while #enemies > 0 and base_health > 0 do
			task.wait(0.25)
		end

		if base_health <= 0 then
			return wave - 1
		end

		for _, player in rivet_playing() do
			pay(player, 10)
		end

		if wave < #WAVES then
			local function _19(seconds: number)
				stage = {"Resting", wave, seconds}
				rivet_show(rivet_shows[3])
			end

			count_down(6, _19)
		end
	end

	return #WAVES
end

task.spawn(rivet_thread("`spawn` at main.rivet:369", @native function()
	while true do
		base_health = 10
		rivet_show(rivet_shows[2])

		local function _20(seconds: number)
			stage = {"Lobby", seconds}
			rivet_show(rivet_shows[3])
		end

		count_down(15, _20)
		local held: number = play_waves()
		end_round(held)
		task.wait(10)
	end
end))

RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:379", @native function(dt: number)
	local now: number = os.clock()
	step(now, dt)
	fire(now)
	clear()
	draw()
end, true))

input_Placing.turret.Pressed:Connect(rivet_thread("`on` at main.rivet:396", function(player, aim: {any})
	build(player, 0, aim.at)
end, true, nil, 1))

input_Placing.wall.Pressed:Connect(rivet_thread("`on` at main.rivet:400", function(player, aim: {any})
	build(player, 1, aim.at)
end, true, nil, 2))

rivet_saved_start({Progress})
return nil
