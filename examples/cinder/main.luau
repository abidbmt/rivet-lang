--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1924 161 1935 0 1936 1 1937 2 1938 3 1939 4 1940 5 1941 6 1942 7 1943 8 1944 9 1945 10 1946 11 1947 12 1948 13 1949 16 1951 21 1952 22 1958 23 1959 24 1960 25 1961 26 1962 28 1966 29 1968 30 1969 31 1970 32 1971 33 1972 34 1973 35 1974 29 1977 38 1979 39 1980 40 1981 41 1982 42 1983 43 1984 44 1985 45 1986 38 1989 48 1991 49 1992 50 1993 51 1994 52 1995 53 1996 54 1997 55 1998 48 2001 58 2003 59 2004 60 2005 61 2006 62 2007 63 2008 64 2009 58 2012 67 2013 68 2014 69 2015 70 2016 71 2017 72 2018 73 2019 74 2020 75 2022 76 2023 77 2032 67 2034 80 2036 81 2037 82 2038 83 2039 84 2040 85 2041 86 2042 80 2046 28 2048 90 2049 91 2050 92 2052 94 2054 95 2055 96 2056 97 2057 98 2058 99 2059 100 2060 101 2061 94 2064 105 2065 106 2066 107 2068 109 2070 110 2071 111 2072 112 2073 113 2074 114 2075 115 2076 116 2077 109 2079 119 2080 120 2081 121 2082 122 2083 123 2084 124 2085 125 2087 127 2088 128 2097 119 2099 131 2101 132 2102 133 2103 134 2104 135 2105 136 2106 137 2107 138 2108 131 2111 142 2112 143 2113 144 2114 145 2115 146 2116 147 2117 148 2118 149 2119 150 2120 151 2122 153 2123 154 2131 155 2141 142 2142 158 2143 142 2145 161 2155 162 2167 165 2180 191 2181 198 2185 199 2186 198 2187 200 2188 198 2190 201 2191 198 2193 202 2194 198 2195 191 2197 208 2198 209 2199 210 2201 212 2202 213 2203 214 2204 215 2207 218 2224 219 2228 223 2231 224 2232 225 2236 229 2239 230 2240 231 2244 235 2256 236 2260 235 2262 240 2263 241 2264 240 2266 244 2267 245 2268 244 2270 259 2271 260 2274 261 2277 264 2278 265 2281 268 2283 270 2284 271 2287 274 2288 271 2290 334 2291 335 2292 334 2294 344 2295 345 2296 346 2297 347 2300 348 2303 351 2306 348 2308 356 2309 357 2310 358 2313 357 2315 362 2316 363 2317 362 2319 390 2322 393 2323 394 2327 395 2328 394 2329 396 2330 394 2331 397 2332 394 2334 398 2335 394 2337 399 2338 394 2339 393 2341 403 2342 404 2343 405 2344 406 2345 407 2346 408 2348 410 2349 411 2356 410 2358 414 2359 415 2373 414 2375 419 2376 420 2377 421 2378 422 2379 423 2381 424 2383 425 2387 429 2388 430 2390 431 2408 432 2410 433 2412 434 2415 436 2416 437 2419 438 2424 442 2429 446 2430 447 2431 448 2434 451 2437 453 2438 454 2444 459 2445 460 2446 461 2447 462 2452 467 2453 469 2454 470 2455 471 2458 474 2459 475 2477 476 2479 477 2480 478 2483 481 2484 482 2486 483 2489 468 2501 487 2502 488 2503 489 2505 491 2506 492 2507 493 2510 496 2525 497 2528 500 2529 497 2531 503 2532 504 2543 503 2545 508 2546 510 2547 511 2548 512 2551 515 2562 517 2566 519 2572 520 2573 521 2574 522 2576 523 2578 525 2582 509 2594 530 2595 531 2597 532 2599 533 2601 534 2602 536 2605 537 2608 538 2613 541 2614 542 2616 544 2617 545 2619 546 2621 547 2627 552 2628 553 2629 554 2630 555 2633 557 2634 558 2638 563 2639 564 2645 565 2647 566 2665 567 2667 568 2669 569 2671 570 2673 572 2676 573 2680 576 2682 578 2683 579 2686 580 2689 581 2694 585 2695 586 2696 587 2699 590 2702 592 2703 593 2706 594 2715 600 2716 601 2734 602 2736 603 2738 605 2739 606 2742 609 2744 610 2762 611 2765 613 2766 614 2767 615 2770 618 2771 619 2773 620 2776 623 2777 624 2782 625 2784 626 2789 629 2790 630 2805 634 2806 635 2809 639 2810 640 2811 641 2812 642 2813 643 2816 645 2817 646 2821 650 2830 651 2834 947 2835 948 2836 0", {"look.rivet", 0, "courtyard.rivet", 13, "keeper.rivet", 159, "rules.rivet", 171, "rivet/note.rivet", 318, "rivet/time.rivet", 332, "round.rivet", 364, "screen.rivet", 748, "main.rivet", 943}, debug.info(1, "l") - 16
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
		local first = table.create(3, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(3, false)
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
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 3))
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

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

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
	local items = life.items

	if items == true then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	if not items then
		if type(item) ~= "thread" then
			local a = life.a

			if not a then
				life.a = item
				return item
			end

			local b = life.b

			if not b then
				if a ~= item then
					life.b = item
				end

				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end

		items = {}
		life.items = items
		local a, b = life.a, life.b

		if a then
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end

		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end

	rivet_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end

		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end

	return item
end

local function rivet_loose(life: any, item: any)
	local items = life.items

	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end

local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function rivet_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
		else
			up:Disconnect()
		end
	end

	if not items then
		local a, b = life.a, life.b

		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				rivet_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
			end
		end

		return
	end

	local ending = {}

	for item, n in items do
		table.insert(ending, { n, item })
	end

	local threads = life.threads

	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end

	table.sort(ending, rivet_last_first)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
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

local rivet_syncs = {}
local rivet_sync_due = {}
local rivet_sync_going = false

local function rivet_sync_copy(v: any): any
	if type(v) ~= "table" then
		return v
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_sync_copy(x)
	end

	return out
end

local function rivet_sync_send()
	rivet_sync_going = false

	for s in rivet_sync_due do
		local v = s.get()

		if not rivet_same(v, s.sent) then
			s.sent = rivet_sync_copy(v)
			s.all(v)
		end
	end

	table.clear(rivet_sync_due)
end

local function rivet_synced(i: number)
	local s = rivet_syncs[i]

	if s == nil then
		return
	end

	rivet_sync_due[s] = true

	if not rivet_sync_going then
		rivet_sync_going = true
		task.defer(rivet_sync_send)
	end
end

local function rivet_sync(get: () -> any, all: (any) -> (), one: (Player, any) -> ())
	local s = { get = get, all = all, sent = rivet_sync_copy(get()) }
	local first = rivet_sync_copy(s.sent)

	game:GetService("Players").PlayerAdded:Connect(function(player)
		if not rivet_same(s.sent, first) then
			one(player, s.sent)
		end
	end)

	return s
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
	rivet_set(), -- Keeper.coins
	rivet_set(), -- Keeper.wins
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
local Pass_Nobody = table.freeze({"Nobody"})
local Stage_Waiting = table.freeze({"Waiting"})
local Stage_Starting = table.freeze({"Starting"})
local Stage_Burning = table.freeze({"Burning"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_ready = Instance.new("RemoteEvent")
remote_ready.Name = "ready"
remote_ready.Parent = rivet_remotes
local remote_pass = Instance.new("RemoteEvent")
remote_pass.Name = "pass"
remote_pass.Parent = rivet_remotes
local remote_synced_round = Instance.new("RemoteEvent")
remote_synced_round.Name = "synced_round"
remote_synced_round.Parent = rivet_remotes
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

local remote_ready_limit = rivet_limit(4)
local remote_pass_limit = rivet_limit(4)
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

	local cases_Stage = {Waiting = 0, Starting = 1, Burning = 2, Flared = 3, Won = 4}

	@native function rivet_pack.synced_round(a1)
		local at = 0
		local c1 = a1.stage[1]
		buffer.writeu8(out, at, cases_Stage[c1])
		at += 1

		if c1 == "Flared" then
			at = str(at, a1.stage[2])
		elseif c1 == "Won" then
			at = str(at, a1.stage[2])
		end

		if at + 8 > room then
			grow(at + 8)
		end

		buffer.writef64(out, at, a1.ends)
		at += 8

		if at + 1 > room then
			grow(at + 1)
		end

		if a1.holder == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a1.holder)
		end

		if at + 1 > room then
			grow(at + 1)
		end

		buffer.writeu8(out, at, if a1.flaring then 1 else 0)
		at += 1
		local l2 = a1.playing
		local n5 = #l2

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n5)

		for i3 = 1, n5 do
			local v4 = l2[i3]
			at = str(at, v4)
		end

		local l6 = a1.out
		local n9 = #l6

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n9)

		for i7 = 1, n9 do
			local v8 = l6[i7]
			at = str(at, v8)
		end

		local l10 = a1.ready
		local n13 = #l10

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n13)

		for i11 = 1, n13 do
			local v12 = l10[i11]
			at = str(at, v12)
		end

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

local Keeper = rivet_saved("Keeper", function()
	return {wins = 0, coins = 0, rounds = 0, flares = 0, singed = 0}
end, {
	{"wins", "int", nil},
	{"coins", "int", nil},
	{"rounds", "int", nil},
	{"flares", "int", nil},
	{"singed", "int", nil},
}, rivet_dirty)

Keeper.remote = rivet_mirror_remote("Keeper")
local pause
local GRASS: Color3 = Color3.fromRGB(70, 92, 58)
local FLAG: Color3 = Color3.fromRGB(150, 144, 134)
local STONE: Color3 = Color3.fromRGB(120, 116, 110)
local IRON: Color3 = Color3.fromRGB(52, 50, 52)
local OAK: Color3 = Color3.fromRGB(108, 74, 50)
local EMBER: Color3 = Color3.fromRGB(255, 120, 40)
local FLAME: Color3 = Color3.fromRGB(255, 170, 70)
local PANEL: Color3 = Color3.fromRGB(26, 22, 24)
local LIGHT: Color3 = Color3.fromRGB(246, 236, 222)
local GOLD: Color3 = Color3.fromRGB(250, 205, 100)
local RED: Color3 = Color3.fromRGB(255, 96, 70)
local GREEN: Color3 = Color3.fromRGB(90, 170, 100)
local DIM: Color3 = Color3.fromRGB(150, 140, 132)
local BRAZIER: vector = Vector3.new(0, 4.5, 0)

@native local function build_courtyard()
	local it = workspace:FindFirstChild("Baseplate")

	if it ~= nil then
		it:Destroy()
	end

	Lighting.ClockTime = 18.6
	Lighting.Brightness = 1.4
	Lighting.Ambient = Color3.fromRGB(80, 66, 70)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 92, 96)
	local yard = Instance.new("Folder")
	yard.Name = "Courtyard"

	do
		do
			local _1 = Instance.new("Part")
			_1.Name = "Grass"
			_1.Size = Vector3.new(140, 2, 140)
			_1.CFrame = CFrame.new(0, -1, 0)
			_1.Color = GRASS
			_1.Material = Enum.Material.Grass
			_1.Anchored = true
			_1.Parent = yard
		end

		do
			local _2 = Instance.new("Part")
			_2.Name = "Flags"
			_2.Shape = Enum.PartType.Cylinder
			_2.Size = Vector3.new(0.4, 60, 60)
			_2.CFrame = CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90))
			_2.Color = FLAG
			_2.Material = Enum.Material.Slate
			_2.Anchored = true
			_2.Parent = yard
		end

		do
			local _3 = Instance.new("Part")
			_3.Name = "Bowl"
			_3.Shape = Enum.PartType.Cylinder
			_3.Size = Vector3.new(1.2, 4, 4)
			_3.CFrame = CFrame.new(0, 3.2, 0) * CFrame.Angles(0, 0, math.rad(90))
			_3.Color = IRON
			_3.Material = Enum.Material.Metal
			_3.Anchored = true
			_3.Parent = yard
		end

		do
			local _4 = Instance.new("Part")
			_4.Name = "Stand"
			_4.Size = Vector3.new(0.8, 2.6, 0.8)
			_4.CFrame = CFrame.new(0, 1.5, 0)
			_4.Color = IRON
			_4.Material = Enum.Material.Metal
			_4.Anchored = true
			_4.Parent = yard
		end

		local part = Instance.new("Part")
		part.Name = "Coals"
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(0.4, 3.2, 3.2)
		part.CFrame = CFrame.new(0, 3.9, 0) * CFrame.Angles(0, 0, math.rad(90))
		part.Color = EMBER
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.CanCollide = false

		do
			do
				local _5 = Instance.new("PointLight")
				_5.Color = FLAME
				_5.Brightness = 3
				_5.Range = 22
				_5.Parent = part
			end
		end

		part.Parent = yard

		do
			local _6 = Instance.new("SpawnLocation")
			_6.Size = Vector3.new(8, 1, 8)
			_6.CFrame = CFrame.new(0, 0.5, 40)
			_6.Color = OAK
			_6.Material = Enum.Material.WoodPlanks
			_6.Anchored = true
			_6.Neutral = true
			_6.Parent = yard
		end
	end

	yard.Parent = workspace

	for i = 0, 11 do
		local angle: number = math.rad(i * 30)
		local at: vector = Vector3.new(math.cos(angle) * 26, 0, math.sin(angle) * 26)

		do
			local _7 = Instance.new("Part")
			_7.Name = "Stone"
			_7.Size = Vector3.new(2.4, 7 + i % 3, 1.6)
			_7.CFrame = CFrame.new(at + Vector3.new(0, 3.5, 0)) * CFrame.Angles(0, -angle, 0)
			_7.Color = STONE
			_7.Material = Enum.Material.Rock
			_7.Anchored = true
			_7.Parent = yard
		end
	end

	for i = 0, 3 do
		local angle: number = math.rad(45 + i * 90)
		local at: vector = Vector3.new(math.cos(angle), 0, math.sin(angle)) * 34

		do
			local _8 = Instance.new("Part")
			_8.Name = "Post"
			_8.Size = Vector3.new(0.6, 9, 0.6)
			_8.CFrame = CFrame.new(at + Vector3.new(0, 4.5, 0))
			_8.Color = IRON
			_8.Material = Enum.Material.Metal
			_8.Anchored = true
			_8.Parent = yard
		end

		local part_ = Instance.new("Part")
		part_.Name = "Lamp"
		part_.Size = Vector3.new(1.4, 1.4, 1.4)
		part_.CFrame = CFrame.new(at + Vector3.new(0, 9.6, 0))
		part_.Color = FLAME
		part_.Material = Enum.Material.Neon
		part_.Anchored = true

		do
			do
				local _9 = Instance.new("PointLight")
				_9.Color = FLAME
				_9.Brightness = 2
				_9.Range = 30
				_9.Parent = part_
			end
		end

		part_.Parent = yard

		do
			local _10 = Instance.new("Part")
			_10.Name = "Bench"
			_10.Size = Vector3.new(6, 1, 2)
			_10.CFrame = CFrame.new(at * 0.86 + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, -angle + math.rad(90), 0)
			_10.Color = OAK
			_10.Material = Enum.Material.Wood
			_10.Anchored = true
			_10.Parent = yard
		end
	end

	local cinder = Instance.new("Part")
	cinder.Name = "Cinder"
	cinder.Shape = Enum.PartType.Ball
	cinder.Size = Vector3.new(1.4, 1.4, 1.4)
	cinder.CFrame = CFrame.new(BRAZIER)
	cinder.Color = EMBER
	cinder.Material = Enum.Material.Neon
	cinder.Anchored = true
	cinder.CanCollide = false
	cinder.CanQuery = false

	do
		do
			local _11 = Instance.new("PointLight")
			_11.Color = EMBER
			_11.Brightness = 4
			_11.Range = 14
			_11.Parent = cinder
		end

		do
			local _12 = Instance.new("Fire")
			_12.Heat = 6
			_12.Size = 3
			_12.Color = EMBER
			_12.SecondaryColor = FLAME
			_12.Parent = cinder
		end
	end

	cinder.Parent = yard
	return yard, cinder
end

Keeper.loaded:Connect(rivet_thread("`on` at keeper.rivet:2", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _13 = Instance.new("Folder")
		_13.Name = "leaderstats"
		_13.Parent = rivet_player
		rivet_board = _13
	end

	do
		local _14 = Instance.new("IntValue")
		_14.Name = "Wins"

		local function _15()
			_14.Value = rivet_it.wins
		end

		rivet_follow(_14, _15, rivet_shows[4])
		_14.Parent = rivet_board
	end

	do
		local _16 = Instance.new("IntValue")
		_16.Name = "Coins"

		local function _17()
			_16.Value = rivet_it.coins
		end

		rivet_follow(_16, _17, rivet_shows[3])
		_16.Parent = rivet_board
	end
end, true))

local function Pass_text(self: {any})
	local _18 = self[1]

	if _18 == "To" then
		local name = self[2]
		return "To " .. name
	elseif _18 == "Nobody" then
		return "Nobody else is in the ring"
	elseif _18 == "TooFar" then
		local name, studs = self[2], self[3]
		return `Nobody within {12} studs: {name} is {studs} away`
	else
		local name = self[2]
		return "Only " .. name .. " is in reach, and " .. name .. " just handed it to you"
	end
end

@native local function pass_to(near: {any}, gave: string?)
	local best: {any}? = nil
	local back: {any}? = nil

	for _, n: {any} in near do
		if n.name == gave then
			back = n
			continue
		end

		local _19 = n.studs
		local _21
		local it_: {any}? = best

		if it_ ~= nil then
			_21 = it_.studs
		else
			_21 = nil
		end

		local _20 = _21

		if _20 == nil then
			_20 = math.huge
		end

		if _19 < _20 then
			best = n
		end
	end

	local b: {any}? = best

	if b ~= nil then
		if b.studs <= 12 then
			return {"To", b.name}
		end
	end

	local g: {any}? = back

	if g ~= nil then
		if g.studs <= 12 then
			return {"OnlyBack", g.name}
		end
	end

	local nearest: {any} = best

	if nearest == nil then
		local _22 = back

		if _22 == nil then
			return Pass_Nobody
		end

		nearest = _22
	end

	local _23 = nearest.name
	local _24 = math.round(nearest.studs)
	if _24 * 0 ~= 0 then rivet_whole("math.round") end
	return {"TooFar", _23, _24}
end

@native local function fuse_for(roll: number)
	return 8 + roll % 7
end

local function title(wins: number)
	return if wins >= 20 then "Phoenix" else if wins >= 8 then "Firewalker" else if wins >= 3 then "Torchbearer" else if wins >= 1 then "Kindler" else "Spark"
end

@native local function names_of(names_: {any})
	local names_len: number = #names_

	if names_len == 0 then
		return "nobody"
	end

	if names_len == 1 then
		return names_[1]
	end

	local text: string = names_[1]

	for i = 2, names_len - 1 do
		text = text .. ", " .. names_[i]
	end

	return text .. " and " .. names_[names_len]
end

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _25 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _25 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _25
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _26 = math.floor(math.max(seconds, 0) + 1e-6)
	if _26 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_26)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _27 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _27 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_27 / scale, places)
end

local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

local round: {any} = {stage = Stage_Waiting, ends = workspace:GetServerTimeNow(), holder = nil, flaring = false, playing = {}, out = {}, ready = {}}
rivet_syncs[1] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)

@native local function headline()
	local _28 = round.stage
	local _29 = _28[1]

	if _29 == "Waiting" then
		return "Press Play to join the next round"
	elseif _29 == "Starting" then
		return "The next round starts in " .. clock_to(round.ends, 0)
	elseif _29 == "Burning" then
		return if round.flaring then "The cinder flares!" else (round.holder or "Nobody") .. " holds the cinder"
	elseif _29 == "Flared" then
		local singed = _28[2]
		return singed .. " is singed!"
	else
		local by = _28[2]
		return by .. " is the last one standing!"
	end
end

local players: {any} = {}
local ready_players: {any} = {}
local holder = nil
local gave = nil
local fuse: number = 0
local pausing = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

local function names(list: {any})
	local _30 = table.create(#list)

	for _31, p in list do
		_30[_31] = p.DisplayName
	end

	return _30
end

@native local function root_of(player)
	local it___
	local it__ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it__ ~= nil then
		it___ = rivet_child_sure(it__, "HumanoidRootPart")
	else
		it___ = nil
	end

	if it___ ~= nil then
		return it___.Position
	else
		return nil
	end
end

local function light(player, seconds: number)
	holder = player
	gave = nil
	fuse = seconds
	round.holder = player.DisplayName
	rivet_synced(1)
	round.flaring = false
	rivet_synced(1)
	round.stage = Stage_Burning
	rivet_synced(1)
end

@native local function begin(list: {any})
	players = table.clone(list)

	do
		local _32 = ready_players
		local _33 = 0

		for _34 = 1, #_32 do
			local p = _32[_34]

			if not (table.find(players, p) ~= nil) then
				_33 += 1
				_32[_33] = p
			end
		end

		for _34 = #_32, _33 + 1, -1 do
			_32[_34] = nil
		end
	end

	round.playing = names(players)
	rivet_synced(1)
	round.out = {}
	rivet_synced(1)
	round.ready = names(ready_players)
	rivet_synced(1)

	for _, p in players do
		local keeper: {any}? = Keeper.saves[p]

		if keeper ~= nil then
			keeper.rounds += 1
			rivet_dirty(Keeper, keeper)
		end
	end

	local _35 = players
	local _36 = math.random(1, #players)
	light(_35[_36] or rivet_past_end(_35, _36), math.random(8, 14))
end

local function maybe_start()
	if round.stage ~= Stage_Waiting or #ready_players < 2 then
		return
	end

	round.stage = Stage_Starting
	rivet_synced(1)

	local function _37()
		begin(ready_players)
	end

	pause(5, _37)
end

local function maybe_stop()
	if round.stage == Stage_Starting and #ready_players < 2 then
		rivet_life_end(pausing)
		round.stage = Stage_Waiting
		rivet_synced(1)
	end
end

@native local function ready(player)
	if table.find(players, player) ~= nil then
		remote_tell:FireClient(player, "You're in this round")
		return
	end

	if table.find(ready_players, player) ~= nil then
		do
			local _38 = ready_players
			local _39 = 0

			for _40 = 1, #_38 do
				local p = _38[_40]

				if p ~= player then
					_39 += 1
					_38[_39] = p
				end
			end

			for _40 = #_38, _39 + 1, -1 do
				_38[_40] = nil
			end
		end

		round.ready = names(ready_players)
		rivet_synced(1)
		maybe_stop()
		return
	end

	table.insert(ready_players, player)
	round.ready = names(ready_players)
	rivet_synced(1)
	maybe_start()
end

remote_ready.OnServerEvent:Connect(rivet_thread("remote `ready`", function(player)
	if not remote_ready_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 1
	ready(player)
end, true, nil, 1))

rivet_said[1] = {"ready", false}

@native local function others(player)
	local from: vector? = root_of(player)
	local near: {any} = {}

	for _, p in players do
		if p == player then
			continue
		end

		local studs: number
		local a: vector? = from

		if a ~= nil then
			local b: vector? = root_of(p)

			if b ~= nil then
				studs = vector.magnitude(b - a)
			else
				studs = 1000000
			end
		else
			studs = 1000000
		end

		table.insert(near, {name = p.DisplayName, studs = studs})
	end

	return near
end

local function player_named(name: string)
	local _41 = players
	local _42 = nil

	for _, p in _41 do
		if p.DisplayName == name then
			_42 = p
			break
		end
	end

	return _42
end

local function pass(player)
	if round.stage ~= Stage_Burning or holder ~= player then
		remote_tell:FireClient(player, "Only the one holding the cinder can pass it")
		return
	end

	local _43 = others(player)
	local _44
	local it____ = gave

	if it____ ~= nil then
		_44 = it____.DisplayName
	else
		_44 = nil
	end

	local to: {any} = pass_to(_43, _44)
	local _45 = to[1]

	if _45 == "To" then
		local name = to[2]
		local next = player_named(name)

		if next == nil then
			return
		end

		holder = next
		gave = player
		round.holder = name
		rivet_synced(1)
		remote_tell:FireClient(next, `{rivet_rich(player.DisplayName)} passed you the cinder!`)
	else
		remote_tell:FireClient(player, rivet_rich(Pass_text(to)))
	end
end

remote_pass.OnServerEvent:Connect(rivet_thread("remote `pass`", function(player)
	if not remote_pass_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 2
	pass(player)
end, true, nil, 2))

rivet_said[2] = {"pass", false}

local function win(player)
	round.stage = {"Won", player.DisplayName}
	rivet_synced(1)
	round.holder = nil
	rivet_synced(1)
	round.flaring = false
	rivet_synced(1)
	holder = nil
	local keeper: {any}? = Keeper.saves[player]

	if keeper ~= nil then
		keeper.coins += 30
		rivet_show(rivet_shows[3])
		rivet_dirty(Keeper, keeper)
		keeper.wins += 1
		rivet_show(rivet_shows[4])
		rivet_dirty(Keeper, keeper)
	end

	remote_tell:FireAllClients(rivet_rich(headline()))
	players = {}

	local function _46()
		round.stage = Stage_Waiting
		rivet_synced(1)
		round.playing = {}
		rivet_synced(1)
		maybe_start()
	end

	pause(6, _46)
end

function pause(seconds: number, then_)
	rivet_life_end(pausing)
	pausing = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	round.ends = workspace:GetServerTimeNow() + seconds
	rivet_synced(1)

	rivet_tie(task.delay(seconds, rivet_thread("`after` at round.rivet:193", function()
		then_()
	end, true)), pausing)
end

@native local function flare()
	local singed = holder

	if singed == nil then
		return
	end

	holder = nil

	do
		local _47 = players
		local _48 = 0

		for _49 = 1, #_47 do
			local p = _47[_49]

			if p ~= singed then
				_48 += 1
				_47[_48] = p
			end
		end

		for _49 = #_47, _48 + 1, -1 do
			_47[_49] = nil
		end
	end

	round.playing = names(players)
	rivet_synced(1)
	table.insert(round.out, singed.DisplayName)
	rivet_synced(1)
	round.holder = nil
	rivet_synced(1)
	round.flaring = false
	rivet_synced(1)
	local keeper: {any}? = Keeper.saves[singed]

	if keeper ~= nil then
		keeper.singed += 1
		rivet_dirty(Keeper, keeper)
	end

	remote_tell:FireClient(singed, "The cinder flared in your hands!")

	for _, p in players do
		local keeper: {any}? = Keeper.saves[p]

		if keeper ~= nil then
			keeper.coins += 5
			rivet_show(rivet_shows[3])
			rivet_dirty(Keeper, keeper)
			keeper.flares += 1
			rivet_dirty(Keeper, keeper)
		end
	end

	if #players == 1 then
		win(players[1])
		return
	end

	round.stage = {"Flared", singed.DisplayName}
	rivet_synced(1)

	local function _50()
		local players_len: number = #players

		if players_len >= 2 then
			local _51 = players
			local _52 = math.random(1, players_len)
			light(_51[_52] or rivet_past_end(_51, _52), math.random(8, 14))
		end
	end

	pause(3, _50)
end

@native local function leaving(player)
	do
		local _53 = ready_players
		local _54 = 0

		for _55 = 1, #_53 do
			local p = _53[_55]

			if p ~= player then
				_54 += 1
				_53[_54] = p
			end
		end

		for _55 = #_53, _54 + 1, -1 do
			_53[_55] = nil
		end
	end

	round.ready = names(ready_players)
	rivet_synced(1)
	maybe_stop()

	if not (table.find(players, player) ~= nil) then
		return
	end

	local near: {any} = others(player)

	do
		local _56 = players
		local _57 = 0

		for _58 = 1, #_56 do
			local p = _56[_58]

			if p ~= player then
				_57 += 1
				_56[_57] = p
			end
		end

		for _58 = #_56, _57 + 1, -1 do
			_56[_58] = nil
		end
	end

	round.playing = names(players)
	rivet_synced(1)

	if #players == 1 then
		win(players[1])
		return
	end

	if #players == 0 then
		round.stage = Stage_Waiting
		rivet_synced(1)
		return
	end

	if holder == player then
		local _59 = pass_to(near, nil)
		local _60 = _59[1]

		if _60 == "To" then
			local name = _59[2]
			holder = player_named(name)
		else
			local _61 = players
			local _62 = math.random(1, #players)
			holder = _61[_62] or rivet_past_end(_61, _62)
		end

		gave = nil
		local _63 = round
		local _64
		local it_____ = holder

		if it_____ ~= nil then
			_64 = it_____.DisplayName
		else
			_64 = nil
		end

		_63.holder = _64
		rivet_synced(1)
	end
end

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:270", function(player)
	leaving(player)
end, true))

local function burn(cinder)
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at round.rivet:276", @native function(dt: number)
		if round.stage == Stage_Burning then
			fuse -= dt
			round.flaring = fuse <= 3
			rivet_synced(1)

			if fuse <= 0 then
				flare()
			end
		end

		local over: vector?
		local h = holder

		if h ~= nil then
			over = root_of(h)
		else
			over = nil
		end

		cinder.Position = if over ~= nil then over + Vector3.new(0, 4, 0) else BRAZIER
	end, true)), cinder)
end

local _, cinder = build_courtyard()
burn(cinder)
rivet_saved_start({Keeper})

return {
	["courtyard"] = {
		build_courtyard = build_courtyard,
	},
	["rules"] = {
		pass_to = pass_to,
		fuse_for = fuse_for,
		title = title,
		names_of = names_of,
		Pass = {
			text = Pass_text,
		},
	},
	["round"] = {
		headline = headline,
		light = light,
		begin = begin,
		burn = burn,
	},
}
