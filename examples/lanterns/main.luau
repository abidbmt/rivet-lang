--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local TextService = game:GetService("TextService")
local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1726 234 1736 0 1822 430 1826 0 1829 59 1841 12 1842 19 1843 20 1844 19 1845 21 1846 19 1847 22 1848 19 1849 23 1850 19 1851 12 1854 29 1855 30 1856 29 1857 31 1858 29 1859 32 1860 29 1861 12 1863 37 1864 44 1865 45 1866 44 1867 46 1868 44 1869 47 1870 44 1871 48 1872 44 1873 37 1875 53 1876 58 1877 59 1878 58 1879 60 1880 58 1881 53 1883 65 1884 70 1885 71 1886 70 1887 72 1888 70 1889 65 1891 78 1892 79 1894 81 1895 82 1898 85 1899 86 1902 89 1903 90 1906 93 1907 94 1910 97 1911 94 1913 101 1914 102 1915 103 1918 106 1919 107 1922 110 1923 111 1924 110 1926 114 1927 115 1928 116 1931 119 1932 116 1934 122 1935 123 1936 122 1938 136 1939 137 1940 138 1941 140 1942 138 1944 148 1945 149 1946 150 1947 151 1948 150 1950 234 1960 239 1972 242 1985 247 2007 249 2013 251 2024 253 2026 254 2028 255 2030 256 2033 258 2037 248 2039 263 2040 264 2041 265 2042 266 2043 267 2044 268 2045 269 2047 271 2048 272 2049 273 2050 272 2051 274 2052 272 2053 275 2054 272 2055 276 2056 272 2057 271 2059 284 2061 286 2062 287 2063 288 2064 290 2068 291 2070 292 2071 293 2072 294 2073 295 2074 296 2075 297 2076 291 2079 300 2081 301 2082 302 2083 303 2084 304 2085 305 2086 306 2087 307 2088 300 2091 310 2093 311 2094 312 2095 313 2096 314 2097 315 2098 316 2099 310 2103 290 2105 320 2106 321 2109 324 2110 325 2114 329 2115 330 2117 332 2119 333 2120 334 2121 335 2122 336 2123 337 2124 338 2125 332 2127 341 2128 342 2129 343 2130 344 2131 345 2132 346 2133 347 2134 348 2135 349 2137 351 2138 352 2147 341 2150 357 2151 358 2152 359 2153 360 2154 361 2155 362 2156 363 2157 364 2158 365 2159 366 2161 368 2162 369 2171 358 2172 372 2174 374 2175 375 2181 377 2182 378 2185 381 2186 382 2188 383 2190 385 2191 386 2192 387 2197 427 2199 436 2200 437 2207 438 2210 437 2212 441 2213 442 2216 441 2218 445 2219 446 2223 447 2226 448 2230 452 2231 454 2237 455 2243 456 2244 458 2249 459 2250 458 2252 461 2253 462 2254 461 2257 466 2258 467 2260 469 2265 471 2266 472 2269 475 2278 476 2279 477 2282 478 2285 481 2286 482 2287 483 2289 484 2293 453 2309 489 2310 490 2323 491 2324 493 2325 494 2326 495 2327 496 2328 497 2329 498 2330 499 2331 500 2332 501 2334 503 2335 504 2341 505 2343 506 2344 507 2345 508 2346 509 2347 510 2348 511 2349 505 2352 514 2354 515 2355 516 2356 517 2357 518 2358 519 2359 520 2360 514 2364 504 2367 493 2368 525 2373 527 2374 537 2378 539 2379 540 2382 543 2384 545 2385 546 2387 547 2407 553 2408 554 2420 556 2421 557 2423 558 2425 560 2428 561 2432 564 2433 566 2436 567 2439 568 2443 571 2447 576 2448 577 2450 579 2451 580 2452 581 2454 583 2455 584 2458 587 2459 588 2463 592 2482 731 2483 0", {"rules.rivet", 0, "rivet/note.rivet", 215, "keeper.rivet", 229, "look.rivet", 260, "meadow.rivet", 278, "lanterns.rivet", 407, "screen.rivet", 593, "main.rivet", 728}, debug.info(1, "l") - 12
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

	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`).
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
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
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

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives

local function rivet_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function rivet_tie<T>(item: T, life: any): T
	if not life.live then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	rivet_tied += 1

	if type(item) == "thread" then
		life.threads[item] = rivet_tied
	else
		life.items[item] = rivet_tied
	end

	return item
end

local function rivet_life_end(life: any)
	if not life.live then
		return
	end

	life.live = false

	if life.watch ~= nil then
		life.watch:Disconnect()
	end

	if life.within ~= nil then
		life.within.items[life] = nil
	end

	local ending = {}

	for item, n in life.items do
		table.insert(ending, { n, item })
	end

	for thread, n in life.threads do
		table.insert(ending, { n, thread })
	end

	table.sort(ending, function(a, b)
		return a[1] > b[1]
	end)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			life.items[f] = nil
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ live = true, items = {}, threads = setmetatable({}, { __mode = "k" }) }, rivet_lives)

	if getmetatable(within) == rivet_lives then
		life.within = within
		rivet_tie(life, within)
	elseif within ~= nil then
		life.watch = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
end

local rivet_zone_players = game:GetService("Players")
local rivet_zones = {}
local rivet_zone_beat = nil

local function rivet_body(player: any): (CFrame?, vector, number)
	local body = player.Character

	if body == nil or player.Presence ~= Enum.PlayerPresence.Connected then
		return nil, vector.zero, 0
	end

	local root = body:FindFirstChild("HumanoidRootPart")
	local humanoid = body:FindFirstChildOfClass("Humanoid")

	if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
		return nil, vector.zero, 0
	end

	local size: vector = root.Size
	local legs: number = humanoid.HipHeight

	if legs <= 0 then
		legs = 2
	end

	local down = size.y / 2 + legs + 0.5
	local up = size.y / 2 + 1.5
	local half = vector.create(size.x / 2, (up + down) / 2, size.z / 2)
	return root.CFrame * CFrame.new(0, (up - down) / 2, 0), half, vector.magnitude(half)
end

local function rivet_overlaps(a: CFrame, ha: vector, b: CFrame, hb: vector): boolean
	local a0, a1, a2 = a.RightVector, a.UpVector, a.LookVector
	local b0, b1, b2 = b.RightVector, b.UpVector, b.LookVector
	local e = 0.00001
	local r00, r01, r02 = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10, r11, r12 = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20, r21, r22 = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00, q01, q02 = math.abs(r00) + e, math.abs(r01) + e, math.abs(r02) + e
	local q10, q11, q12 = math.abs(r10) + e, math.abs(r11) + e, math.abs(r12) + e
	local q20, q21, q22 = math.abs(r20) + e, math.abs(r21) + e, math.abs(r22) + e
	local d = b.Position - a.Position
	local t0, t1, t2 = vector.dot(d, a0), vector.dot(d, a1), vector.dot(d, a2)
	local x0, x1, x2 = ha.x, ha.y, ha.z
	local y0, y1, y2 = hb.x, hb.y, hb.z
	if math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 then return false end
	if math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 then return false end
	if math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 then return false end
	if math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 then return false end
	if math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 then return false end
	if math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 then return false end
	if math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 then return false end
	if math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 then return false end
	if math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 then return false end
	if math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 then return false end
	if math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 then return false end
	if math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 then return false end
	if math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 then return false end
	if math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 then return false end
	if math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20 then return false end
	return true
end

local function rivet_holds(part: BasePart, cf: CFrame, half: vector, reach: number): boolean
	local pcf = part.CFrame
	local phalf: vector = part.Size / 2

	if vector.magnitude(pcf.Position - cf.Position) > reach + vector.magnitude(phalf) then
		return false
	end

	return rivet_overlaps(pcf, phalf, cf, half)
end

local function rivet_inside(part: BasePart): { Player }
	local out = {}

	if not part:IsDescendantOf(workspace) then
		return out
	end

	for _, player in rivet_zone_players:GetPlayers() do
		local cf, half, reach = rivet_body(player)

		if cf ~= nil and rivet_holds(part, cf, half, reach) then
			table.insert(out, player)
		end
	end

	return out
end

local function rivet_zone_step()
	local bodies = {}

	for _, player in rivet_zone_players:GetPlayers() do
		local cf, half, reach = rivet_body(player)

		if cf ~= nil then
			table.insert(bodies, { player, cf, half, reach })
		end
	end

	for part, zone in rivet_zones do
		local now = {}

		if part:IsDescendantOf(workspace) then
			for _, b in bodies do
				if rivet_holds(part, b[2], b[3], b[4]) then
					now[b[1]] = true
				end
			end
		end

		for _, h in table.clone(zone.heard) do
			if h.live then
				for player, stay in h.inside do
					if not now[player] then
						h.inside[player] = nil
						rivet_life_end(stay)
					end
				end

				for _, b in bodies do
					local player = b[1]

					if now[player] and h.inside[player] == nil and h.live and part.Parent ~= nil then
						local stay = rivet_life(part)
						h.inside[player] = stay
						task.spawn(h.f, player, stay)
					end
				end
			end
		end
	end
end

local function rivet_zone_drop(part: BasePart, h: any)
	local zone = rivet_zones[part]

	if not h.live then
		return
	end

	h.live = false

	for player, stay in h.inside do
		h.inside[player] = nil
		rivet_life_end(stay)
	end

	if zone ~= nil then
		local i = table.find(zone.heard, h)

		if i ~= nil then
			table.remove(zone.heard, i)
		end

		if #zone.heard == 0 then
			rivet_zones[part] = nil
			zone.gone:Disconnect()

			if next(rivet_zones) == nil and rivet_zone_beat ~= nil then
				rivet_zone_beat:Disconnect()
				rivet_zone_beat = nil
			end
		end
	end
end

local function rivet_entered(part: BasePart): any
	return {
		Connect = function(_, f)
			local h = { f = f, inside = {}, live = true }
			local zone = rivet_zones[part]

			if zone == nil then
				zone = { heard = {} }

				zone.gone = part.Destroying:Connect(function()
					for _, x in table.clone(zone.heard) do
						rivet_zone_drop(part, x)
					end
				end)

				rivet_zones[part] = zone
			end

			table.insert(zone.heard, h)

			if rivet_zone_beat == nil then
				rivet_zone_beat = game:GetService("RunService").Heartbeat:Connect(rivet_zone_step)
			end

			return {
				Disconnect = function()
					rivet_zone_drop(part, h)
				end,
			}
		end,
	}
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
local rivet_readuint, rivet_readint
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

	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.pick_hue(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 3 then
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
	return {sparks = 20, hues = {[0] = true}, hue = 0, lit = 0, released = 0}
end, {
	{"sparks", "int", nil},
	{"hues", {key = {cases = {"Gold", "Rose", "Jade", "Sky"}}, map = "bool"}, nil},
	{"hue", {cases = {"Gold", "Rose", "Jade", "Sky"}}, nil},
	{"lit", "int", nil},
	{"released", "int", nil},
}, rivet_dirty)

local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string })
	local handlers = {}
	local kind = { of = {}, fresh = fresh, keys = keys }

	kind.added = {
		Connect = function(_, f)
			table.insert(handlers, f)

			for _, p in rivet_joined do
				local x = kind.of[p]

				if x ~= nil then
					task.spawn(f, p, x)
				end
			end

			return {
				Disconnect = function()
					local i = table.find(handlers, f)

					if i ~= nil then
						table.remove(handlers, i)
					end
				end,
			}
		end,
	}

	kind.handlers = handlers
	table.insert(rivet_per_players, kind)
	return kind
end

local function rivet_join(p: Player)
	if table.find(rivet_joined, p) ~= nil then
		return
	end

	table.insert(rivet_joined, p)

	for _, kind in rivet_per_players do
		local x = kind.fresh()
		kind.of[p] = x

		for _, f in kind.handlers do
			task.spawn(f, p, x)
		end
	end
end

local function rivet_per_player_start()
	local Players = game:GetService("Players")
	Players.PlayerAdded:Connect(rivet_join)

	Players.PlayerRemoving:Connect(function(p)
		task.defer(function()
			local i = table.find(rivet_joined, p)

			if i ~= nil then
				table.remove(rivet_joined, i)
			end

			for _, kind in rivet_per_players do
				kind.of[p] = nil
			end
		end)
	end)

	for _, p in Players:GetPlayers() do
		rivet_join(p)
	end
end

local function rivet_reset(kind: any)
	for _, x in kind.of do
		local fresh = kind.fresh()

		for _, k in kind.keys do
			x[k] = fresh[k]
		end
	end
end

local Wisher = rivet_per_player(function()
	return {region = "", last_release = -100}
end, { "region", "last_release" })

rivet_per_player_start()
local lamp, spark, launch, light

local function rivet_show_Hue(value: number)
	if value == 0 then
		return "Gold"
	elseif value == 1 then
		return "Rose"
	elseif value == 2 then
		return "Jade"
	else
		return "Sky"
	end
end

local function Hue_price(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 20
	elseif self == 2 then
		return 40
	else
		return 80
	end
end

local function Hue_needs(self: number)
	if self == 0 or self == 1 then
		return 0
	elseif self == 2 then
		return 2
	else
		return 5
	end
end

local function WishError_why(self: number)
	if self == 0 then
		return "Write a wish first"
	elseif self == 1 then
		return `A wish fits in {60} letters`
	elseif self == 2 then
		return `A lantern costs {10} sparks: gather them in the meadow`
	else
		return "Your last lantern is still lifting off"
	end
end

local function BuyError_why(self: number, hue: number)
	if self == 0 then
		return `{rivet_show_Hue(hue)} lanterns open after {Hue_needs(hue)} lanterns`
	else
		return `{rivet_show_Hue(hue)} lanterns cost {Hue_price(hue)} sparks`
	end
end

local function LightError_why(self: number)
	if self == 0 then
		return "That one is yours: the others light it"
	else
		return "You lit that one already"
	end
end

local function check_wish(text: string, sparks: number, since_last: number)
	local wish: string = string.match(text, "^%s*(.-)%s*$")

	if wish == "" then
		return {rivet_err, 0}
	end

	if string.len(wish) > 60 then
		return {rivet_err, 1}
	end

	if sparks < 10 then
		return {rivet_err, 2}
	end

	if since_last < 5 then
		return {rivet_err, 3}
	end

	return wish
end

local function buy_hue(hue: number, owned: boolean, sparks: number, released: number)
	if owned then
		return 0
	end

	if released < Hue_needs(hue) then
		return {rivet_err, 0}
	end

	local price: number = Hue_price(hue)
	return if sparks < price then {rivet_err, 1} else price
end

local function may_light(owner: number, by: number, already: boolean)
	if owner == by then
		return {rivet_err, 0}
	end

	return if already then {rivet_err, 1} else nil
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

Keeper.loaded:Connect(rivet_thread("`on` at keeper.rivet:5", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _1 = Instance.new("Folder")
		_1.Name = "leaderstats"
		_1.Parent = rivet_player
		rivet_board = _1
	end

	do
		local _2 = Instance.new("IntValue")
		_2.Name = "Lit"

		local function _3()
			_2.Value = rivet_it.lit
		end

		rivet_follow(_2, _3, rivet_shows[4])
		_2.Parent = rivet_board
	end

	do
		local _4 = Instance.new("IntValue")
		_4.Name = "Lanterns"

		local function _5()
			_4.Value = rivet_it.released
		end

		rivet_follow(_4, _5, rivet_shows[5])
		_4.Parent = rivet_board
	end
end, true))

local function pick_hue(player, rivet_b)
	if not remote_pick_hue_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local hue = buffer.readu8(rivet_b, rivet_at)

	if hue > 3 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local keeper: {any} = Keeper.saves[player]

	if keeper == nil then
		return
	end

	local keeper_sparks: number = keeper.sparks
	local _6 = keeper.hues[hue]

	if _6 == nil then
		_6 = false
	end

	local _7 = buy_hue(hue, _6, keeper_sparks, keeper.released)

	if type(_7) ~= "table" then
		local price = _7
		keeper.sparks = keeper_sparks - price
		rivet_dirty(Keeper, keeper)
		keeper.hues[hue] = true
		rivet_dirty(Keeper, keeper)
		keeper.hue = hue
		rivet_dirty(Keeper, keeper)
		remote_tell:FireClient(player, if price > 0 then `{rivet_show_Hue(hue)} lanterns are yours` else `Your next lantern is {rivet_show_Hue(hue)}`)
	else
		local e = _7[2]
		remote_tell:FireClient(player, BuyError_why(e, hue))
	end
end

remote_pick_hue.OnServerEvent:Connect(rivet_thread("remote `pick_hue`", pick_hue, true, nil, 1))
rivet_said[1] = {"pick_hue", rivet_unpack.pick_hue, {"Gold", "Rose", "Jade", "Sky"}}
local PANEL: Color3 = Color3.fromRGB(24, 26, 44)
local GOLD: Color3 = Color3.fromRGB(255, 196, 92)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 226)
local GREY: Color3 = Color3.fromRGB(86, 88, 104)
local GRASS: Color3 = Color3.fromRGB(34, 62, 44)
local WATER: Color3 = Color3.fromRGB(28, 52, 92)
local WOOD: Color3 = Color3.fromRGB(96, 70, 48)

local function hue_color(hue: number)
	if hue == 0 then
		return Color3.fromRGB(255, 176, 64)
	elseif hue == 1 then
		return Color3.fromRGB(255, 110, 140)
	elseif hue == 2 then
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
			local _8 = Instance.new("Part")
			_8.Name = "Grass"
			_8.Size = Vector3.new(180, 0.4, 160)
			_8.CFrame = CFrame.new(0, 0.2, 10)
			_8.Color = GRASS
			_8.Material = Enum.Material.Grass
			_8.Anchored = true
			_8.Parent = meadow
		end

		do
			local _9 = Instance.new("Part")
			_9.Name = "Lake"
			_9.Size = Vector3.new(80, 0.4, 56)
			_9.CFrame = CFrame.new(0, 0.3, -50)
			_9.Color = WATER
			_9.Material = Enum.Material.Glass
			_9.Transparency = 0.25
			_9.Anchored = true
			_9.Parent = meadow
		end

		do
			local _10 = Instance.new("Part")
			_10.Name = "Dock"
			_10.Size = Vector3.new(8, 0.6, 26)
			_10.CFrame = CFrame.new(0, 0.8, -24)
			_10.Color = WOOD
			_10.Material = Enum.Material.WoodPlanks
			_10.Anchored = true
			_10.Parent = meadow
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
		local _11 = Instance.new("Part")
		_11.Name = "Post"
		_11.Size = Vector3.new(0.6, 9, 0.6)
		_11.CFrame = CFrame.new(at + Vector3.new(0, 4.5, 0))
		_11.Color = WOOD
		_11.Anchored = true
		_11.Parent = meadow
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
			local _12 = Instance.new("PointLight")
			_12.Color = GOLD
			_12.Range = 18
			_12.Brightness = 1.5
			_12.Parent = part_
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
			local _13 = Instance.new("PointLight")
			_13.Color = GOLD
			_13.Range = 6
			_13.Brightness = 2
			_13.Parent = mote
		end
	end

	mote.Parent = meadow
	local lit: boolean = true

	rivet_entered(mote):Connect(rivet_thread("`on` at meadow.rivet:96", function(player)
		local keeper: {any} = Keeper.saves[player]

		if keeper == nil then
			return
		end

		if not lit then
			return
		end

		lit = false
		keeper.sparks += 1
		rivet_dirty(Keeper, keeper)
		mote.Transparency = 1

		task.delay(8, rivet_thread("`after` at meadow.rivet:107", function()
			lit = true
			mote.Transparency = 0
		end, true))
	end, true))
end

local sky: {any} = {}

local function shown_wish(player, wish: string)
	local _14, filtered = pcall(TextService.FilterStringAsync, TextService, wish, player.UserId)
	if not _14 then return {rivet_err, tostring(filtered)} end

	if filtered == nil then
		return {rivet_err, "no filter result"}
	end

	local _16, _15 = pcall(filtered.GetNonChatStringForBroadcastAsync, filtered)
	if not _16 then return {rivet_err, tostring(_15)} end
	return _15
end

local function region_of(player)
	local _18, _17 = pcall(LocalizationService.GetCountryRegionForPlayerAsync, LocalizationService, player)
	if not _18 then return {rivet_err, tostring(_17)} end
	return _17
end

Wisher.added:Connect(rivet_thread("`on` at lanterns.rivet:38", function(player, wisher: {any})
	local _19 = region_of(player)

	if type(_19) ~= "table" then
		local region = _19
		wisher.region = region
	else
		local problem = _19[2]
		print(`No region for {player.Name}: {problem}`)
	end
end))

local function release(player, text: string)
	local keeper: {any} = Keeper.saves[player]

	if keeper == nil then
		return
	end

	local wisher: {any} = Wisher.of[player]

	if wisher == nil then
		return
	end

	local since: number = os.clock() - wisher.last_release
	local _20
	local _21 = check_wish(text, keeper.sparks, since)

	if type(_21) ~= "table" then
		local wish = _21
		_20 = wish
	else
		local e = _21[2]
		remote_tell:FireClient(player, WishError_why(e))
		return
	end

	local wish: string = _20
	wisher.last_release = os.clock()
	keeper.sparks -= 10
	rivet_dirty(Keeper, keeper)
	local _22 = shown_wish(player, wish)

	if type(_22) ~= "table" then
		local shown = _22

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
		local problem = _22[2]
		print(`TextService could not read a wish: {problem}`)
		wisher.last_release = -100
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

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 2, text
	release(player, text)
end, nil, nil, 2))

rivet_said[2] = {"release", false, "s"}

@native function launch(owner, wish: string, hue: number, from: vector)
	local region: string
	local it__: {any}? = Wisher.of[owner]

	if it__ ~= nil then
		region = it__.region
	else
		region = nil
	end

	if region == nil then
		region = ""
	end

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
				local _23 = Instance.new("TextLabel")
				_23.Text = wish
				_23.Size = UDim2.new(1, 0, 0.65, 0)
				_23.BackgroundTransparency = 1
				_23.TextColor3 = LIGHT
				_23.TextScaled = true
				_23.Font = Enum.Font.BuilderSansBold
				_23.Parent = billboardgui
			end

			do
				local _24 = Instance.new("TextLabel")
				_24.Text = signed
				_24.Position = UDim2.new(0, 0, 0.65, 0)
				_24.Size = UDim2.new(1, 0, 0.35, 0)
				_24.BackgroundTransparency = 1
				_24.TextColor3 = hue_color(hue)
				_24.TextScaled = true
				_24.Parent = billboardgui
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

	detector.MouseClick:Connect(rivet_thread("`on` at lanterns.rivet:132", function(by)
		light(lantern, by)
	end, true))

	table.insert(sky, lantern)

	if #sky > 40 then
		sky[1].part:Destroy()

		do
			local _25 = sky
			local _26 = 0

			for _27 = 1, #_25 do
				local l = _25[_27]

				if l.part.Parent ~= nil then
					_26 += 1
					_25[_26] = l
				end
			end

			for _27 = #_25, _26 + 1, -1 do
				_25[_27] = nil
			end
		end
	end
end

function light(lantern: {any}, by)
	local lantern_lit_by: {any} = lantern.lit_by
	local _28 = lantern.owner.UserId
	local _29 = by.UserId
	local _30 = lantern_lit_by[by.UserId]

	if _30 == nil then
		_30 = false
	end

	local _31 = may_light(_28, _29, _30)

	if type(_31) ~= "table" then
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
		local e = _31[2]
		remote_tell:FireClient(by, LightError_why(e))
	end
end

RunService.Heartbeat:Connect(rivet_thread("`on` at lanterns.rivet:169", @native function()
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
		local _32 = sky
		local _33 = 0

		for _34 = 1, #_32 do
			local l = _32[_34]

			if now - l.born <= 70 then
				_33 += 1
				_32[_33] = l
			end
		end

		for _34 = #_32, _33 + 1, -1 do
			_32[_34] = nil
		end
	end
end, true))

build_meadow()
rivet_saved_start({Keeper})

return {
	["rules"] = {
		check_wish = check_wish,
		buy_hue = buy_hue,
		may_light = may_light,
		glow_title = glow_title,
		drift = drift,
		spark_spot = spark_spot,
		Hue = {
			Gold = 0,
			Rose = 1,
			Jade = 2,
			Sky = 3,
			price = Hue_price,
			needs = Hue_needs,
		},
		WishError = {
			Empty = 0,
			TooLong = 1,
			TooPoor = 2,
			TooSoon = 3,
			why = WishError_why,
		},
		BuyError = {
			Locked = 0,
			TooPoor = 1,
			why = BuyError_why,
		},
		LightError = {
			Own = 0,
			Already = 1,
			why = LightError_why,
		},
	},
	["look"] = {
		hue_color = hue_color,
	},
	["meadow"] = {
		build_meadow = build_meadow,
	},
}
