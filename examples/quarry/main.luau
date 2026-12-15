--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1794 421 1804 0 1806 494 1822 3 1823 13 1824 14 1825 13 1826 15 1827 13 1828 16 1829 13 1830 17 1831 13 1832 18 1833 13 1834 19 1835 13 1836 3 1839 25 1840 26 1841 25 1842 27 1843 25 1844 28 1845 25 1846 29 1847 25 1848 30 1849 25 1850 31 1851 25 1852 3 1855 36 1856 3 1858 46 1859 47 1860 48 1861 47 1862 49 1863 47 1864 50 1865 47 1866 51 1867 47 1868 52 1869 47 1870 46 1872 57 1873 58 1876 57 1878 62 1879 63 1880 62 1882 67 1883 68 1884 69 1885 70 1886 69 1887 71 1888 69 1889 72 1890 69 1891 73 1892 69 1893 68 1894 75 1895 76 1896 75 1897 77 1898 75 1899 78 1900 75 1901 79 1902 75 1903 68 1904 81 1905 82 1906 81 1907 83 1908 81 1909 84 1910 81 1911 68 1912 67 1914 90 1915 91 1921 93 1922 94 1924 96 1925 97 1929 101 1930 97 1932 105 1933 106 1935 108 1936 109 1939 112 1940 109 1942 115 1943 116 1945 118 1946 119 1949 122 1950 119 1952 126 1953 127 1954 126 1956 130 1957 131 1958 130 1960 144 1961 145 1963 147 1964 148 1967 151 1968 148 1970 193 1971 194 1972 195 1973 196 1974 197 1975 198 1976 199 1977 200 1978 201 1979 202 1980 203 1982 205 1983 206 1984 207 1985 206 1986 208 1987 206 1988 209 1989 206 1990 210 1991 206 1992 211 1993 206 1994 212 1995 206 1996 205 1998 217 1999 218 2000 217 2002 249 2003 250 2004 251 2006 252 2007 253 2010 257 2011 258 2014 262 2015 263 2017 265 2018 266 2019 267 2020 268 2021 269 2025 274 2026 275 2032 276 2033 275 2035 279 2036 280 2037 281 2038 282 2041 285 2042 286 2043 288 2047 289 2049 290 2050 291 2051 292 2052 293 2053 294 2054 295 2055 289 2058 298 2060 299 2061 300 2062 301 2063 302 2064 303 2065 304 2066 298 2069 307 2071 308 2072 309 2073 310 2074 311 2075 312 2076 313 2077 307 2081 288 2082 318 2083 319 2084 320 2086 322 2087 323 2088 324 2089 325 2092 328 2093 329 2095 331 2096 332 2099 335 2100 336 2103 339 2104 340 2107 343 2108 344 2111 347 2112 348 2114 349 2115 350 2116 351 2117 352 2118 353 2119 354 2120 355 2121 348 2124 359 2125 360 2126 361 2127 362 2128 363 2129 364 2130 365 2131 366 2132 367 2133 370 2134 360 2136 373 2137 374 2138 375 2139 377 2140 378 2141 379 2142 380 2143 381 2144 382 2145 383 2146 386 2147 387 2150 390 2151 391 2152 392 2153 393 2154 394 2155 395 2156 396 2157 397 2158 398 2159 401 2162 421 2172 422 2184 428 2197 432 2198 434 2204 436 2207 437 2208 438 2211 441 2212 443 2215 444 2216 445 2219 448 2222 449 2224 450 2227 433 2239 458 2240 459 2253 460 2254 459 2256 464 2257 465 2263 467 2264 468 2267 471 2268 472 2269 473 2272 476 2275 477 2276 478 2279 481 2283 482 2284 483 2287 486 2289 488 2290 489 2293 492 2296 493 2299 494 2300 495 2303 499 2304 500 2310 502 2311 503 2314 506 2315 507 2316 508 2319 511 2322 513 2323 514 2324 515 2327 518 2330 519 2332 521 2333 522 2334 523 2338 527 2339 528 2345 530 2346 531 2347 532 2350 535 2353 537 2354 538 2355 539 2358 542 2359 543 2362 544 2364 545 2367 555 2368 556 2374 558 2377 559 2379 560 2382 561 2384 562 2387 563 2389 561 2390 559 2393 749 2394 0", {"rules.rivet", 0, "look.rivet", 190, "quarry.rivet", 225, "rivet/note.rivet", 402, "miner.rivet", 416, "digging.rivet", 451, "screen.rivet", 575, "main.rivet", 746}, debug.info(1, "l") - 9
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
	false,
	rivet_set(), -- Miner.coins
	rivet_set(), -- Miner.mined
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

local rivet_names_Ore = {"Stone", "Copper", "Iron", "Silver", "Gold", "Crystal"}

local function rivet_Rock_ore(i: Instance): any
	local v = i:GetAttribute("ore")
	local c = if type(v) == "string" then table.find(rivet_names_Ore, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Rock_hits(i: Instance): any
	local v = i:GetAttribute("hits")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 3
end

local function rivet_Rock_zone(i: Instance): any
	local v = i:GetAttribute("zone")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1
end

local function rivet_Rock_behind(i: Instance): any
	local v = i:GetAttribute("behind")

	if typeof(v) == "InstanceHandle" then
		v = v:Get()

		if v ~= nil and v.Parent ~= nil and v:IsA("BasePart") and v:HasTag("Gate") then
			return v
		end
	end

	return nil
end

local function rivet_Gate_label(i: Instance): any
	local v = i:GetAttribute("label")

	if type(v) == "string" then
		return v
	end

	return "Gate"
end

local function rivet_Gate_cost(i: Instance): any
	local v = i:GetAttribute("cost")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 300
end

local function rivet_Gate_paid(i: Instance): any
	local v = i:GetAttribute("paid")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Cart_rate(i: Instance): any
	local v = i:GetAttribute("rate")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 100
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
local remote_buy_pick = Instance.new("RemoteEvent")
remote_buy_pick.Name = "buy_pick"
remote_buy_pick.Parent = rivet_remotes
local remote_opened = Instance.new("RemoteEvent")
remote_opened.Name = "opened"
remote_opened.Parent = rivet_remotes
local remote_input_Pick_swing = Instance.new("RemoteEvent")
remote_input_Pick_swing.Name = "input Pick.swing"
remote_input_Pick_swing.Parent = rivet_remotes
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

local remote_buy_pick_limit = rivet_limit(2)
local remote_input_Pick_swing_limit = rivet_limit(6)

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

local input_Pick = rivet_heard({
	{ "swing", "Aim", "presses", remote_input_Pick_swing, remote_input_Pick_swing_limit, 2 },
})

rivet_said[2] = {"Pick.swing.Pressed", false, "a"}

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

local Miner = rivet_saved("Miner", function()
	return {coins = 0, pick = 1, bag = {}, mined = 0}
end, {
	{"coins", "int", nil},
	{"pick", "int", nil},
	{"bag", {key = {cases = {"Stone", "Copper", "Iron", "Silver", "Gold", "Crystal"}}, map = "int"}, nil},
	{"mined", "int", nil},
}, rivet_dirty)

Miner.remote = rivet_mirror_remote("Miner")
local total, wall, gate, rock, cart

local function rivet_show_Ore(value: number)
	if value == 0 then
		return "Stone"
	elseif value == 1 then
		return "Copper"
	elseif value == 2 then
		return "Iron"
	elseif value == 3 then
		return "Silver"
	elseif value == 4 then
		return "Gold"
	else
		return "Crystal"
	end
end

@native local function Ore_worth(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 3
	elseif self == 2 then
		return 7
	elseif self == 3 then
		return 15
	elseif self == 4 then
		return 32
	else
		return 80
	end
end

local function Ore_toughness(self: number)
	if self == 0 then
		return 3
	elseif self == 1 then
		return 5
	elseif self == 2 then
		return 8
	elseif self == 3 then
		return 12
	elseif self == 4 then
		return 18
	else
		return 30
	end
end

local function Ore_all()
	return {0, 1, 2, 3, 4, 5}
end

local function power(pick: number)
	if pick == 1 then
		return 1
	elseif pick == 2 then
		return 2
	elseif pick == 3 then
		return 3
	elseif pick == 4 then
		return 5
	else
		return 8
	end
end

local function pick_price(pick: number)
	local _1 = math.round(40 * 3 ^ (pick - 1))
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return _1
end

local function bag_size(pick: number)
	return 10 + pick * 10
end

@native local function chance(zone: number, ore: number)
	if zone == 1 then
		if ore == 0 then
			return 60
		elseif ore == 1 then
			return 30
		elseif ore == 2 then
			return 10
		else
			return 0
		end
	elseif zone == 2 then
		if ore == 2 then
			return 50
		elseif ore == 3 then
			return 35
		elseif ore == 4 then
			return 15
		else
			return 0
		end
	else
		if ore == 4 then
			return 70
		elseif ore == 5 then
			return 30
		else
			return 0
		end
	end
end

@native local function grow(zone: number, roll: number)
	local function _2(o: number)
		return chance(zone, o)
	end

	local left: number = roll * total(Ore_all(), _2)

	for _, ore: number in Ore_all() do
		left = left - chance(zone, ore)

		if left < 0 then
			return ore
		end
	end

	return 0
end

@native local function sale(bag: {any}, rate: number)
	local coins: number = 0

	for _, ore: number in Ore_all() do
		coins = coins + (bag[ore] or 0) * Ore_worth(ore)
	end

	return coins * rate // 100
end

@native local function bag_count(bag: {any})
	local n: number = 0

	for _, ore: number in Ore_all() do
		n = n + (bag[ore] or 0)
	end

	return n
end

local function toll(coins: number, left: number)
	return math.max(0, math.min(25, coins, left))
end

local function title(mined: number)
	return if mined >= 1000 then "Deepwright" else if mined >= 300 then "Delver" else if mined >= 100 then "Prospector" else if mined >= 25 then "Miner" else "Digger"
end

@native function total(items: {any}, score)
	local sum: number = 0

	for _, item in items do
		sum = sum + score(item)
	end

	return sum
end

local PANEL: Color3 = Color3.fromRGB(28, 26, 32)
local LIGHT: Color3 = Color3.fromRGB(236, 230, 220)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(96, 98, 108)
local DUST: Color3 = Color3.fromRGB(150, 136, 118)
local SLATE: Color3 = Color3.fromRGB(74, 76, 86)
local DEEP: Color3 = Color3.fromRGB(52, 40, 70)
local CLIFF: Color3 = Color3.fromRGB(110, 96, 84)
local IRON_GATE: Color3 = Color3.fromRGB(120, 70, 50)
local OPEN: Color3 = Color3.fromRGB(120, 220, 140)
local WOOD: Color3 = Color3.fromRGB(110, 80, 54)

local function ore_color(ore: number)
	if ore == 0 then
		return Color3.fromRGB(140, 136, 130)
	elseif ore == 1 then
		return Color3.fromRGB(200, 110, 60)
	elseif ore == 2 then
		return Color3.fromRGB(170, 150, 140)
	elseif ore == 3 then
		return Color3.fromRGB(210, 220, 235)
	elseif ore == 4 then
		return Color3.fromRGB(250, 200, 60)
	else
		return Color3.fromRGB(150, 110, 255)
	end
end

local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end

local function paint(rock_)
	rock_.Color = ore_color(rivet_Rock_ore(rock_))
	local rock_ore: number = rivet_Rock_ore(rock_)
	rock_.Material = if rock_ore == 5 then Enum.Material.Neon else if rock_ore == 0 then Enum.Material.Slate else Enum.Material.Pebble
	rock_.Transparency = if rivet_Rock_hits(rock_) > 0 then 0 else 0.8
	rock_.CanCollide = rivet_Rock_hits(rock_) > 0
end

rivet_tag_signal("Rock", "BasePart", true):Connect(rivet_thread("`on` at quarry.rivet:32", function(rock_)
	paint(rock_)
end, true))

local function regrow(rock_)
	paint(rock_)

	rivet_until(task.delay(12, rivet_thread("`after` at quarry.rivet:40", function()
		local ore: number = grow(rivet_Rock_zone(rock_), math.random())
		rock_:SetAttribute("ore", rivet_names_Ore[ore + 1])
		rock_:SetAttribute("hits", Ore_toughness(ore))
		paint(rock_)
	end, true)), rock_)
end

local function shut_by(rock_)
	local gate_ = rivet_Rock_behind(rock_)

	if gate_ == nil then
		return nil
	end

	return if rivet_Gate_paid(gate_) < rivet_Gate_cost(gate_) then gate_ else nil
end

local function swing_open(gate_)
	gate_.Color = OPEN
	gate_.Transparency = 0.7
	gate_.CanCollide = false
end

@native local function build_quarry()
	Lighting.ClockTime = 15.5
	local quarry = Instance.new("Folder")
	quarry.Name = "Quarry"

	do
		do
			local _3 = Instance.new("Part")
			_3.Name = "Pit"
			_3.Size = Vector3.new(88, 1, 70)
			_3.CFrame = CFrame.new(0, 0.5, -15)
			_3.Color = DUST
			_3.Material = Enum.Material.Ground
			_3.Anchored = true
			_3.Parent = quarry
		end

		do
			local _4 = Instance.new("Part")
			_4.Name = "Deep"
			_4.Size = Vector3.new(88, 1, 48)
			_4.CFrame = CFrame.new(0, 0.5, 46)
			_4.Color = SLATE
			_4.Material = Enum.Material.Slate
			_4.Anchored = true
			_4.Parent = quarry
		end

		do
			local _5 = Instance.new("Part")
			_5.Name = "Heart"
			_5.Size = Vector3.new(88, 1, 40)
			_5.CFrame = CFrame.new(0, 0.5, 90)
			_5.Color = DEEP
			_5.Material = Enum.Material.Basalt
			_5.Anchored = true
			_5.Parent = quarry
		end
	end

	quarry.Parent = workspace
	wall(Vector3.new(-44, 0, 67), Vector3.new(4, 24, 90), quarry)
	wall(Vector3.new(44, 0, 67), Vector3.new(4, 24, 90), quarry)
	wall(Vector3.new(0, 0, 112), Vector3.new(92, 24, 4), quarry)

	for _, z: number in {22, 70} do
		wall(Vector3.new(-25, 0, z), Vector3.new(38, 24, 4), quarry)
		wall(Vector3.new(25, 0, z), Vector3.new(38, 24, 4), quarry)
		wall(Vector3.new(0, 16, z), Vector3.new(12, 8, 4), quarry)
	end

	local iron = gate(Vector3.new(0, 6, 22), "Iron Gate", 300, quarry)
	local crystal = gate(Vector3.new(0, 6, 70), "Crystal Gate", 1500, quarry)

	for i = 0, 14 do
		rock(Vector3.new(-36 + i % 5 * 18, 0, -42 + i // 5 * 22), 1, nil, quarry)
	end

	for i = 0, 7 do
		rock(Vector3.new(-33 + i % 4 * 22, 0, 34 + i // 4 * 22), 2, iron, quarry)
	end

	for i = 0, 4 do
		rock(Vector3.new(-32 + i * 14, 0, 92), 3, crystal, quarry)
	end

	cart(Vector3.new(-30, 0, 8), 100, quarry)
	cart(Vector3.new(30, 0, 100), 150, quarry)
end

@native function wall(at: vector, size: vector, quarry)
	do
		local _6 = Instance.new("Part")
		_6.Name = "Cliff"
		_6.Size = size
		_6.CFrame = CFrame.new(at + Vector3.new(0, size.Y / 2, 0))
		_6.Color = CLIFF
		_6.Material = Enum.Material.Rock
		_6.Anchored = true
		_6.Parent = quarry
	end
end

function gate(at: vector, label: string, cost: number, quarry)
	local part = Instance.new("Part")
	part.Name = label
	part.Size = Vector3.new(12, 12, 2)
	part.CFrame = CFrame.new(at)
	part.Color = IRON_GATE
	part.Material = Enum.Material.DiamondPlate
	part.Anchored = true
	part.Parent = quarry
	return rivet_tag(part, "Gate", "label", label, "cost", cost)
end

@native function rock(at: vector, zone: number, behind, quarry)
	local spot: vector = at + Vector3.new(math.random(-4, 4), 2, math.random(-4, 4))
	local size: number = 3.5 + zone * 0.8
	local part = Instance.new("Part")
	part.Name = "Rock"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(spot)
	part.Anchored = true
	part.Parent = quarry
	local ore: number = grow(zone, math.random())
	rivet_tag(part, "Rock", "ore", rivet_names_Ore[ore + 1], "hits", Ore_toughness(ore), "zone", zone, "behind", behind)
end

function cart(at: vector, rate: number, quarry)
	local part = Instance.new("Part")
	part.Name = "Cart"
	part.Size = Vector3.new(6, 4, 4)
	part.CFrame = CFrame.new(at + Vector3.new(0, 3, 0))
	part.Color = WOOD
	part.Material = Enum.Material.WoodPlanks
	part.Anchored = true
	part.Parent = quarry
	rivet_tag(part, "Cart", "rate", rate)
end

Miner.loaded:Connect(rivet_thread("`on` at miner.rivet:5", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _7 = Instance.new("Folder")
		_7.Name = "leaderstats"
		_7.Parent = rivet_player
		rivet_board = _7
	end

	do
		local _8 = Instance.new("IntValue")
		_8.Name = "Coins"

		local function _9()
			_8.Value = rivet_it.coins
		end

		rivet_follow(_8, _9, rivet_shows[4])
		_8.Parent = rivet_board
	end

	do
		local _10 = Instance.new("IntValue")
		_10.Name = "Ore"

		local function _11()
			_10.Value = rivet_it.mined
		end

		rivet_follow(_10, _11, rivet_shows[5])
		_10.Parent = rivet_board
	end
end, true))

local function buy_pick(player)
	local miner: {any} = Miner.saves[player]

	if miner == nil then
		return
	end

	local miner_pick: number = miner.pick

	if miner_pick >= 5 then
		remote_tell:FireClient(player, "Your pick is the best in the quarry")
		return
	end

	local price: number = pick_price(miner_pick)
	local miner_coins: number = miner.coins

	if miner_coins < price then
		remote_tell:FireClient(player, `The next pick costs {price} coins`)
		return
	end

	miner.coins = miner_coins - price
	rivet_show(rivet_shows[4])
	rivet_dirty(Miner, miner)
	miner.pick += 1
	rivet_dirty(Miner, miner)
	remote_tell:FireClient(player, "A new pick: every strike hits harder, and your bag holds more")
end

remote_buy_pick.OnServerEvent:Connect(rivet_thread("remote `buy_pick`", function(player)
	if not remote_buy_pick_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 1
	buy_pick(player)
end, true, nil, 1))

rivet_said[1] = {"buy_pick", false}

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

	return vector.magnitude(root.Position - part.Position) <= 14 + vector.magnitude(part.Size) / 2
end

local function strike(player, rock_)
	local miner: {any} = Miner.saves[player]

	if miner == nil then
		return
	end

	if rivet_Rock_hits(rock_) <= 0 then
		return
	end

	if not near(player, rock_) then
		remote_tell:FireClient(player, "Walk up to the rock to mine it")
		return
	end

	local gate_ = shut_by(rock_)

	if gate_ ~= nil then
		remote_tell:FireClient(player, `That rock is past the {rivet_rich(rivet_Gate_label(gate_))}`)
		return
	end

	local miner_bag: {any} = miner.bag
	local miner_pick_: number = miner.pick

	if bag_count(miner_bag) >= bag_size(miner_pick_) then
		remote_tell:FireClient(player, "Your bag is full: sell your ore at a cart")
		return
	end

	rock_:SetAttribute("hits", math.max(0, rivet_Rock_hits(rock_) - power(miner_pick_)))

	if rivet_Rock_hits(rock_) > 0 then
		return
	end

	local rock_ore_: number = rivet_Rock_ore(rock_)
	miner_bag[rock_ore_] = (miner_bag[rock_ore_] or 0) + 1
	rivet_dirty(Miner, miner)
	miner.mined += 1
	rivet_show(rivet_shows[5])
	rivet_dirty(Miner, miner)
	remote_tell:FireClient(player, `+1 {rivet_rich(rivet_show_Ore(rivet_Rock_ore(rock_)))}`)
	regrow(rock_)
end

local function pay(player, gate_)
	local miner: {any} = Miner.saves[player]

	if miner == nil then
		return
	end

	if rivet_Gate_paid(gate_) >= rivet_Gate_cost(gate_) then
		return
	end

	if not near(player, gate_) then
		remote_tell:FireClient(player, "Walk up to the gate to pay toward it")
		return
	end

	local miner_coins_: number = miner.coins
	local give: number = toll(miner_coins_, rivet_Gate_cost(gate_) - rivet_Gate_paid(gate_))

	if give == 0 then
		remote_tell:FireClient(player, "You have no coins: sell your ore at a cart")
		return
	end

	miner.coins = miner_coins_ - give
	rivet_show(rivet_shows[4])
	rivet_dirty(Miner, miner)
	gate_:SetAttribute("paid", rivet_Gate_paid(gate_) + give)

	if rivet_Gate_paid(gate_) >= rivet_Gate_cost(gate_) then
		swing_open(gate_)
		remote_opened:FireAllClients(player.Name, rivet_Gate_label(gate_))
	end
end

local function sell(player, cart_)
	local miner: {any} = Miner.saves[player]

	if miner == nil then
		return
	end

	if not near(player, cart_) then
		remote_tell:FireClient(player, "Walk up to the cart to sell")
		return
	end

	local miner_bag_: {any} = miner.bag
	local count: number = bag_count(miner_bag_)

	if count == 0 then
		remote_tell:FireClient(player, "Your bag is empty: click a rock to mine it")
		return
	end

	local coins: number = sale(miner_bag_, rivet_Cart_rate(cart_))
	miner.coins += coins
	rivet_show(rivet_shows[4])
	rivet_dirty(Miner, miner)
	miner.bag = {}
	rivet_dirty(Miner, miner)
	remote_tell:FireClient(player, `Sold {count} ore for {coins} coins`)
end

input_Pick.swing.Pressed:Connect(rivet_thread("`on` at digging.rivet:104", function(player, aim: {any})
	local target = aim.part

	if target == nil then
		return
	end

	local rock_ = rivet_as_tag(target, "Rock", "BasePart")

	if rock_ ~= nil then
		strike(player, rock_)
	else
		local gate_ = rivet_as_tag(target, "Gate", "BasePart")

		if gate_ ~= nil then
			pay(player, gate_)
		else
			local cart_ = rivet_as_tag(target, "Cart", "BasePart")

			if cart_ ~= nil then
				sell(player, cart_)
			end
		end
	end
end, true, nil, 2))

build_quarry()
rivet_saved_start({Miner})

return {
	["rules"] = {
		power = power,
		pick_price = pick_price,
		bag_size = bag_size,
		chance = chance,
		grow = grow,
		sale = sale,
		bag_count = bag_count,
		toll = toll,
		title = title,
		Ore = {
			Stone = 0,
			Copper = 1,
			Iron = 2,
			Silver = 3,
			Gold = 4,
			Crystal = 5,
			worth = Ore_worth,
			toughness = Ore_toughness,
			all = Ore_all,
		},
	},
	["look"] = {
		ore_color = ore_color,
		short = short,
	},
	["quarry"] = {
		paint = paint,
		regrow = regrow,
		shut_by = shut_by,
		swing_open = swing_open,
		build_quarry = build_quarry,
	},
}
