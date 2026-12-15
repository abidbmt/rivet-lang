--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1944 394 1954 0 2040 406 2048 0 2051 3 2052 4 2054 6 2055 7 2058 10 2060 12 2061 13 2063 15 2064 16 2068 20 2071 21 2074 24 2075 21 2077 30 2078 38 2079 39 2080 38 2081 40 2082 38 2083 41 2084 38 2085 42 2086 38 2087 43 2088 38 2089 30 2092 48 2093 49 2094 48 2095 50 2096 48 2097 51 2098 48 2099 52 2100 48 2101 53 2102 48 2103 30 2106 59 2107 60 2108 59 2109 61 2110 59 2111 62 2112 59 2113 63 2114 59 2115 64 2116 59 2117 30 2120 69 2121 30 2123 79 2124 80 2125 81 2126 80 2127 82 2128 80 2129 83 2130 80 2131 84 2132 80 2133 79 2135 88 2136 89 2137 90 2138 89 2139 91 2140 89 2141 92 2142 89 2143 93 2144 89 2145 88 2147 98 2148 99 2150 101 2151 102 2154 105 2157 102 2159 108 2160 109 2161 108 2163 175 2164 176 2165 177 2166 178 2167 179 2168 180 2169 181 2170 182 2171 183 2172 184 2173 185 2174 186 2176 188 2177 189 2178 190 2179 189 2180 191 2181 189 2182 192 2183 189 2184 193 2185 189 2186 194 2187 189 2188 188 2190 199 2192 202 2193 203 2199 204 2200 205 2201 206 2202 208 2206 209 2208 210 2209 211 2210 212 2211 213 2212 214 2213 215 2214 209 2217 218 2219 219 2220 220 2221 221 2222 222 2223 223 2224 224 2225 218 2228 227 2230 228 2231 229 2232 230 2233 231 2234 232 2235 233 2236 227 2239 236 2241 237 2242 238 2243 239 2244 240 2245 241 2246 242 2247 243 2248 244 2249 236 2252 247 2254 248 2255 249 2256 250 2257 251 2258 252 2259 253 2260 247 2264 208 2266 257 2267 258 2269 260 2271 261 2272 262 2273 263 2274 264 2275 265 2276 266 2277 267 2278 268 2279 260 2282 272 2283 273 2286 276 2287 277 2289 278 2290 279 2291 280 2292 281 2293 282 2294 283 2295 284 2296 285 2297 277 2300 289 2303 292 2304 293 2305 294 2307 296 2309 297 2310 298 2311 299 2312 300 2313 301 2314 302 2315 303 2316 304 2317 296 2319 307 2320 308 2322 309 2323 310 2324 311 2325 312 2326 313 2327 314 2328 315 2329 316 2330 308 2334 322 2335 323 2337 325 2339 326 2340 327 2341 328 2342 329 2343 330 2344 331 2345 332 2346 325 2348 335 2350 336 2351 337 2352 338 2353 339 2354 340 2355 341 2356 342 2357 335 2359 345 2360 346 2362 347 2363 348 2364 349 2365 350 2366 351 2367 352 2368 346 2371 356 2372 357 2373 358 2374 359 2375 360 2376 361 2378 363 2379 364 2383 365 2385 366 2386 367 2387 368 2388 369 2389 370 2390 371 2391 365 2395 364 2398 356 2401 394 2411 395 2423 398 2436 412 2437 413 2443 414 2444 415 2447 416 2450 417 2453 418 2454 420 2457 421 2461 426 2462 428 2468 430 2469 431 2470 432 2473 435 2475 437 2476 438 2477 439 2480 442 2483 443 2485 444 2488 427 2499 467 2501 469 2502 470 2505 473 2506 474 2507 475 2509 477 2510 478 2513 481 2520 484 2521 485 2522 486 2526 490 2527 491 2528 490 2530 495 2531 496 2533 498 2534 499 2537 502 2538 499 2540 506 2541 507 2554 508 2560 509 2562 511 2563 512 2566 515 2567 516 2568 517 2570 519 2571 520 2572 521 2573 522 2577 526 2580 527 2597 528 2598 529 2600 531 2601 532 2604 535 2607 538 2608 539 2609 540 2610 539 2612 543 2613 544 2614 545 2615 546 2616 547 2617 548 2618 549 2619 550 2620 551 2621 554 2622 555 2623 556 2624 557 2625 558 2626 559 2627 560 2628 563 2630 565 2631 566 2635 571 2636 572 2640 573 2641 574 2642 575 2643 576 2644 577 2645 578 2646 579 2648 580 2649 581 2659 573 2661 584 2663 585 2664 586 2665 587 2666 588 2667 589 2668 590 2669 584 2672 593 2674 594 2675 595 2676 596 2677 597 2678 598 2679 599 2680 600 2681 593 2685 572 2686 604 2692 606 2693 607 2694 608 2695 609 2696 610 2697 611 2698 612 2701 615 2702 616 2703 617 2707 679 2708 680 2709 681 2712 684 2713 685 2714 686 2716 688 2717 689 2718 690 2719 691 2724 712 2725 713 2741 714 2744 717 2748 718 2749 719 2750 720 2751 721 2752 722 2753 723 2755 724 2756 725 2766 718 2767 728 2768 729 2769 730 2770 731 2771 732 2772 733 2773 734 2774 735 2775 736 2776 728 2778 739 2785 717 2787 742 2788 743 2792 748 2793 749 2794 750 2800 751 2806 752 2807 753 2811 758 2812 759 2813 760 2819 761 2825 762 2831 764 2832 770 2838 951 2839 952 2840 0", {"rivet/random.rivet", 0, "rules.rivet", 25, "look.rivet", 172, "beach.rivet", 196, "rivet/note.rivet", 375, "comber.rivet", 389, "treasure.rivet", 445, "rivet/prelude.rivet", 672, "detector.rivet", 694, "screen.rivet", 820, "main.rivet", 947}, debug.info(1, "l") - 10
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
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
	rivet_set(), -- Comber.coins
	false,
	rivet_set(), -- Comber.found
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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_kids_Chest__Base = {"BasePart", "Glow", "PointLight"}
local rivet_kids_Chest = {"Model", "Base", rivet_kids_Chest__Base, "Lid", "BasePart", "Prize", "BasePart"}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_upgrade = Instance.new("RemoteEvent")
remote_upgrade.Name = "upgrade"
remote_upgrade.Parent = rivet_remotes
local remote_unearthed = Instance.new("RemoteEvent")
remote_unearthed.Name = "unearthed"
remote_unearthed.Parent = rivet_remotes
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

local remote_upgrade_limit = rivet_limit(2)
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

	function rivet_pack.unearthed(a1, a2)
		local out, at = buffer.create(1), 0
		local x, xn = {}, 0
		xn += 1
		x[xn] = a1
		buffer.writeu8(out, at, a2)
		return out, x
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

local function rivet_mirror_kind(kind: any, name: string, fields: { any })
	kind.fields = fields
	kind.saves = kind.of
	kind.changed = {}
	kind.sent = setmetatable({}, { __mode = "k" })
	kind.changed_all = false
	kind.remote = rivet_mirror_remote(name)

	kind.added:Connect(function(_, record)
		rivet_dirty(kind, record)
	end)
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

local Comber = rivet_saved("Comber", function()
	return {coins = 0, found = 0, level = 1, finds = {}}
end, {
	{"coins", "int", nil},
	{"found", "int", nil},
	{"level", "int", nil},
	{"finds", {key = {cases = {"BottleCap", "OldCoin", "SilverRing", "Doubloon", "Crown"}}, map = "int"}, nil},
}, rivet_dirty)

Comber.remote = rivet_mirror_remote("Comber")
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

local Digger = rivet_per_player(function()
	return {heard = 0, last_dig = -10}
end, { "heard", "last_dig" })

rivet_mirror_kind(Digger, "Digger", {
	{"heard", "int", nil},
})

rivet_per_player_start()
local palm, stand, puff, raise

@native local function pick(items: {any}, chance, roll: number)
	local all: number = 0

	for _, item in items do
		all = all + chance(item)
	end

	local left: number = roll * all

	for _, item in items do
		left = left - chance(item)

		if left < 0 then
			return item
		end
	end

	local items_len: number = #items

	if items_len == 0 then
		return nil
	end

	return items[items_len]
end

local function Find_name(self: number)
	if self == 0 then
		return "Bottle cap"
	elseif self == 1 then
		return "Old coin"
	elseif self == 2 then
		return "Silver ring"
	elseif self == 3 then
		return "Gold doubloon"
	else
		return "Pirate crown"
	end
end

local function Find_worth(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 5
	elseif self == 2 then
		return 15
	elseif self == 3 then
		return 40
	else
		return 120
	end
end

@native local function Find_weight(self: number)
	if self == 0 then
		return 40
	elseif self == 1 then
		return 30
	elseif self == 2 then
		return 18
	elseif self == 3 then
		return 9
	else
		return 3
	end
end

local function Find_all()
	return {0, 1, 2, 3, 4}
end

@native local function range(level: number)
	if level == 1 then
		return 22
	elseif level == 2 then
		return 32
	elseif level == 3 then
		return 44
	else
		return 60
	end
end

@native local function price(level: number)
	if level == 2 then
		return 60
	elseif level == 3 then
		return 200
	elseif level == 4 then
		return 600
	else
		return 0
	end
end

@native local function beeps(distance: number, level: number)
	local reach: number = range(level)

	if distance >= reach then
		return 0
	end

	local _1 = 1 + math.floor(7 * (1 - distance / reach))
	if _1 * 0 ~= 0 then rivet_whole("math.floor") end
	return _1
end

local function title(found: number)
	return if found >= 200 then "Pirate's bane" else if found >= 60 then "Treasure hunter" else if found >= 15 then "Shell seeker" else "Beachcomber"
end

local SAND: Color3 = Color3.fromRGB(232, 210, 160)
local WET: Color3 = Color3.fromRGB(196, 170, 120)
local SEA: Color3 = Color3.fromRGB(60, 150, 190)
local BARK: Color3 = Color3.fromRGB(110, 78, 50)
local LEAF: Color3 = Color3.fromRGB(60, 140, 70)
local WOOD: Color3 = Color3.fromRGB(150, 104, 62)
local BRASS: Color3 = Color3.fromRGB(214, 170, 70)
local PANEL: Color3 = Color3.fromRGB(30, 34, 40)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 224)
local GOLD: Color3 = Color3.fromRGB(250, 210, 100)
local FAR: Color3 = Color3.fromRGB(120, 200, 255)
local NEAR: Color3 = Color3.fromRGB(255, 90, 60)

local function find_color(find: number)
	if find == 0 then
		return Color3.fromRGB(200, 60, 60)
	elseif find == 1 then
		return Color3.fromRGB(170, 120, 70)
	elseif find == 2 then
		return Color3.fromRGB(210, 220, 230)
	elseif find == 3 then
		return GOLD
	else
		return Color3.fromRGB(255, 120, 230)
	end
end

local SPAWN: vector = Vector3.new(0, 0, -40)

@native local function build_beach()
	local it = workspace:FindFirstChild("Baseplate")

	if it ~= nil then
		it:Destroy()
	end

	Lighting.ClockTime = 15.5
	Lighting.Brightness = 2.4
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 140, 130)
	local cove = Instance.new("Folder")
	cove.Name = "Cove"

	do
		do
			local _2 = Instance.new("Part")
			_2.Name = "Sand"
			_2.Size = Vector3.new(440, 4, 150)
			_2.CFrame = CFrame.new(0, -2, -10)
			_2.Color = SAND
			_2.Material = Enum.Material.Sand
			_2.Anchored = true
			_2.Parent = cove
		end

		do
			local _3 = Instance.new("Part")
			_3.Name = "Shore"
			_3.Size = Vector3.new(440, 4, 24)
			_3.CFrame = CFrame.new(0, -2.05, 72)
			_3.Color = WET
			_3.Material = Enum.Material.Sand
			_3.Anchored = true
			_3.Parent = cove
		end

		do
			local _4 = Instance.new("Part")
			_4.Name = "Seabed"
			_4.Size = Vector3.new(440, 4, 220)
			_4.CFrame = CFrame.new(0, -8, 190)
			_4.Color = WET
			_4.Material = Enum.Material.Sand
			_4.Anchored = true
			_4.Parent = cove
		end

		do
			local _5 = Instance.new("Part")
			_5.Name = "Sea"
			_5.Size = Vector3.new(440, 6, 240)
			_5.CFrame = CFrame.new(0, -3.4, 190)
			_5.Color = SEA
			_5.Material = Enum.Material.Glass
			_5.Transparency = 0.35
			_5.Anchored = true
			_5.CanCollide = false
			_5.Parent = cove
		end

		do
			local _6 = Instance.new("SpawnLocation")
			_6.Size = Vector3.new(8, 1, 8)
			_6.CFrame = CFrame.new(SPAWN + Vector3.new(0, 0.5, 0))
			_6.Color = WOOD
			_6.Material = Enum.Material.WoodPlanks
			_6.Anchored = true
			_6.Neutral = true
			_6.Parent = cove
		end
	end

	cove.Parent = workspace

	for i = 0, 8 do
		local x: number = -200 + i * 50 + math.random(-10, 10)

		do
			local _7 = Instance.new("Part")
			_7.Name = "Dune"
			_7.Shape = Enum.PartType.Ball
			_7.Size = Vector3.new(60, 60, 60)
			_7.CFrame = CFrame.new(x, -18, -100 + math.random(-6, 6))
			_7.Color = SAND
			_7.Material = Enum.Material.Sand
			_7.Anchored = true
			_7.Parent = cove
		end
	end

	for i = 0, 9 do
		palm(Vector3.new(-190 + i * 47 + math.random(-8, 8), 0, -78 + math.random(-4, 6)), cove)
	end

	for _ = 1, 7 do
		do
			local _8 = Instance.new("Part")
			_8.Name = "Driftwood"
			_8.Shape = Enum.PartType.Cylinder
			_8.Size = Vector3.new(math.random(6, 12), 1, 1)
			_8.CFrame = CFrame.new(math.random(-180, 180), 0.4, math.random(30, 55)) * CFrame.Angles(0, math.rad(math.random(0, 180)), 0)
			_8.Color = BARK
			_8.Material = Enum.Material.Wood
			_8.Anchored = true
			_8.Parent = cove
		end
	end

	stand(cove)
end

@native function palm(at: vector, cove)
	local lean: number = math.rad(math.random(-12, 12))
	local top: vector = at + Vector3.new(math.sin(lean) * -14, 18, 0)

	do
		local _9 = Instance.new("Part")
		_9.Name = "Trunk"
		_9.Shape = Enum.PartType.Cylinder
		_9.Size = Vector3.new(19, 1.6, 1.6)
		_9.CFrame = CFrame.new(at + Vector3.new(math.sin(lean) * -7, 9, 0)) * CFrame.Angles(0, 0, math.rad(90) + lean)
		_9.Color = BARK
		_9.Material = Enum.Material.Wood
		_9.Anchored = true
		_9.Parent = cove
	end

	for k = 0, 4 do
		do
			local _10 = Instance.new("Part")
			_10.Name = "Frond"
			_10.Size = Vector3.new(1, 0.3, 9)
			_10.CFrame = CFrame.new(top) * CFrame.Angles(0, math.rad(k * 72), 0) * CFrame.new(0, -1, 4) * CFrame.Angles(math.rad(-20), 0, 0)
			_10.Color = LEAF
			_10.Material = Enum.Material.Grass
			_10.Anchored = true
			_10.CanCollide = false
			_10.Parent = cove
		end
	end
end

@native function stand(cove)
	local at: vector = Vector3.new(14, 0, -48)

	do
		local _11 = Instance.new("Part")
		_11.Name = "Counter"
		_11.Size = Vector3.new(10, 3.5, 3)
		_11.CFrame = CFrame.new(at + Vector3.new(0, 1.75, 0))
		_11.Color = WOOD
		_11.Material = Enum.Material.WoodPlanks
		_11.Anchored = true
		_11.Parent = cove
	end

	do
		local _12 = Instance.new("Part")
		_12.Name = "Awning"
		_12.Size = Vector3.new(12, 0.4, 6)
		_12.CFrame = CFrame.new(at + Vector3.new(0, 7.5, -1))
		_12.Color = Color3.fromRGB(220, 80, 70)
		_12.Material = Enum.Material.Fabric
		_12.Anchored = true
		_12.Parent = cove
	end

	for _, x: number in {-5.5, 5.5} do
		do
			local _13 = Instance.new("Part")
			_13.Name = "Post"
			_13.Size = Vector3.new(0.6, 7.5, 0.6)
			_13.CFrame = CFrame.new(at + Vector3.new(x, 3.75, -3.5))
			_13.Color = WOOD
			_13.Anchored = true
			_13.Parent = cove
		end
	end

	local part = Instance.new("Part")
	part.Name = "Sign"
	part.Size = Vector3.new(8, 2, 0.4)
	part.CFrame = CFrame.new(at + Vector3.new(0, 5.6, 1.6))
	part.Color = WOOD
	part.Anchored = true

	do
		local surfacegui = Instance.new("SurfaceGui")
		surfacegui.Face = Enum.NormalId.Back

		do
			do
				local _14 = Instance.new("TextLabel")
				_14.Text = "DETECTORS"
				_14.Size = UDim2.new(1, 0, 1, 0)
				_14.BackgroundTransparency = 1
				_14.TextColor3 = LIGHT
				_14.TextScaled = true
				_14.Font = Enum.Font.BuilderSansBold
				_14.Parent = surfacegui
			end
		end

		surfacegui.Parent = part
	end

	part.Parent = cove
end

Comber.loaded:Connect(rivet_thread("`on` at comber.rivet:5", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _15 = Instance.new("Folder")
		_15.Name = "leaderstats"
		_15.Parent = rivet_player
		rivet_board = _15
	end

	do
		local _16 = Instance.new("IntValue")
		_16.Name = "Coins"

		local function _17()
			_16.Value = rivet_it.coins
		end

		rivet_follow(_16, _17, rivet_shows[2])
		_16.Parent = rivet_board
	end

	do
		local _18 = Instance.new("IntValue")
		_18.Name = "Found"

		local function _19()
			_18.Value = rivet_it.found
		end

		rivet_follow(_18, _19, rivet_shows[4])
		_18.Parent = rivet_board
	end
end, true))

local function keep(player, find: number)
	local comber: {any} = Comber.saves[player]

	if comber == nil then
		return
	end

	local was: string = title(comber.found)
	comber.coins += Find_worth(find)
	rivet_show(rivet_shows[2])
	rivet_dirty(Comber, comber)
	comber.found += 1
	rivet_show(rivet_shows[4])
	rivet_dirty(Comber, comber)
	local comber_finds: {any} = comber.finds
	comber_finds[find] = (comber_finds[find] or 0) + 1
	rivet_dirty(Comber, comber)
	remote_tell:FireClient(player, `{rivet_rich(Find_name(find))}! +{Find_worth(find)} coins`)
	local comber_found: number = comber.found

	if title(comber_found) ~= was then
		remote_tell:FireClient(player, `You are now a {rivet_rich(title(comber_found))}`)
	end
end

local function upgrade(player)
	local comber: {any} = Comber.saves[player]

	if comber == nil then
		return
	end

	if comber.level >= 4 then
		remote_tell:FireClient(player, "That is the best detector on the coast")
		return
	end

	local cost: number = price(comber.level + 1)

	if comber.coins < cost then
		remote_tell:FireClient(player, `The next detector costs {cost} coins`)
		return
	end

	comber.coins -= cost
	rivet_show(rivet_shows[2])
	rivet_dirty(Comber, comber)
	comber.level += 1
	rivet_dirty(Comber, comber)
	remote_tell:FireClient(player, `Detector {comber.level}: it hears treasure further off`)
end

remote_upgrade.OnServerEvent:Connect(rivet_thread("remote `upgrade`", function(player)
	if not remote_upgrade_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 1
	upgrade(player)
end, true, nil, 1))

rivet_said[1] = {"upgrade", false}
local buried: {any} = {}

local function bury(at: vector, find: number)
	table.insert(buried, {at = at, find = find})
end

@native local function bury_somewhere()
	local x: number = math.random(-190, 190)
	local z: number = math.random(-70, 50)

	if z < -30 and math.abs(x) < 24 then
		x += 50
	end

	local function _20(find: number)
		return Find_weight(find)
	end

	bury(Vector3.new(x, 0, z), pick(Find_all(), _20, math.random()) or 0)
end

@native local function bury_all()
	for _ = 1, 14 do
		bury_somewhere()
	end
end

@native local function flat(a: vector, b: vector)
	return vector.magnitude(Vector3.new(a.X - b.X, 0, a.Z - b.Z))
end

@native local function nearest(at: vector)
	local best: number = 1000

	for _, spot: {any} in buried do
		best = math.min(best, flat(spot.at, at))
	end

	return best
end

@native local function dig(player)
	local root
	local it_ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it_ ~= nil then
		root = rivet_child_sure(it_, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return nil
	end

	local digger: {any} = Digger.of[player]

	if digger == nil then
		return nil
	end

	local now: number = os.clock()

	if now - digger.last_dig < 0.8 then
		return nil
	end

	digger.last_dig = now
	local here: vector = root.Position
	local hit: {any}? = nil

	for _, spot: {any} in buried do
		if flat(spot.at, here) <= 6 then
			hit = spot
			break
		end
	end

	local spot: {any}? = hit

	if spot ~= nil then
		do
			local _21 = 0

			for _22 = 1, #buried do
				local b = buried[_22]

				if b ~= spot then
					_21 += 1
					buried[_21] = b
				end
			end

			for _22 = #buried, _21 + 1, -1 do
				buried[_22] = nil
			end
		end

		keep(player, spot.find)
		raise(spot.at, spot.find)

		task.delay(10, rivet_thread("`after` at treasure.rivet:86", function()
			bury_somewhere()
		end, true))

		return spot.find
	end

	puff(here)
	remote_tell:FireClient(player, "Only sand here")
	return nil
end

function puff(at: vector)
	local dust = Instance.new("Part")
	dust.Name = "Puff"
	dust.Size = Vector3.new(1, 1, 1)
	dust.CFrame = CFrame.new(at.X, 0.2, at.Z)
	dust.Transparency = 1
	dust.Anchored = true
	dust.CanCollide = false
	dust.Parent = workspace
	local burst = Instance.new("ParticleEmitter")
	burst.Color = ColorSequence.new(SAND)
	burst.Rate = 0
	burst.Speed = NumberRange.new(6, 10)
	burst.Lifetime = NumberRange.new(0.4, 0.8)
	burst.SpreadAngle = Vector2.new(60, 60)
	burst.Parent = dust
	burst:Emit(24)

	task.delay(1.5, rivet_thread("`after` at treasure.rivet:120", function()
		dust:Destroy()
	end, true))
end

function raise(at: vector, find: number)
	local model = Instance.new("Model")
	model.Name = "Chest"

	do
		local part_ = Instance.new("Part")
		part_.Name = "Base"
		part_.Size = Vector3.new(3, 1.6, 2)
		part_.Color = WOOD
		part_.Material = Enum.Material.WoodPlanks
		part_.Anchored = true
		part_.CanCollide = false

		do
			do
				local _23 = Instance.new("PointLight")
				_23.Name = "Glow"
				_23.Color = find_color(find)
				_23.Range = 10
				_23.Brightness = 0
				_23.Parent = part_
			end
		end

		part_.Parent = model

		do
			local _24 = Instance.new("Part")
			_24.Name = "Lid"
			_24.Size = Vector3.new(3, 0.6, 2)
			_24.Color = BRASS
			_24.Material = Enum.Material.Metal
			_24.Anchored = true
			_24.CanCollide = false
			_24.Parent = model
		end

		do
			local _25 = Instance.new("Part")
			_25.Name = "Prize"
			_25.Shape = Enum.PartType.Ball
			_25.Size = Vector3.new(0.9, 0.9, 0.9)
			_25.Color = find_color(find)
			_25.Material = Enum.Material.Neon
			_25.Anchored = true
			_25.CanCollide = false
			_25.Parent = model
		end
	end

	model.Parent = workspace
	local chest = rivet_as_kids(model, rivet_kids_Chest, false)

	if chest == nil then
		return
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at treasure.rivet:161", @native function()
		for step = 0, 16 do
			local base: CFrame = CFrame.new(at.X, -1.6 + step * 0.15, at.Z)
			rivet_child_sure(chest, "Base").CFrame = base
			rivet_child_sure(chest, "Lid").CFrame = base * CFrame.new(0, 1.1, 0)
			rivet_child_sure(chest, "Prize").CFrame = base * CFrame.new(0, 0.4, 0)
			task.wait(0.04)
		end

		remote_unearthed:FireAllClients(rivet_pack.unearthed(chest, find))
		task.wait(7)
		chest:Destroy()
	end)), chest))
end

local function every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:12", @native function()
		local start: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end)), life))
end

local function make_detector(player, pack)
	local _26 = pack:FindFirstChild("Detector") ~= nil

	if not _26 then
		local _27
		local it__ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it__ ~= nil then
			_27 = it__:FindFirstChild("Detector")
		else
			_27 = nil
		end

		_26 = _27 ~= nil
	end

	if _26 then
		return
	end

	local tool = Instance.new("Tool")
	tool.Name = "Detector"
	tool.ToolTip = "Click to dig"
	tool.CanBeDropped = false
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.3, 0.3, 4)
	handle.Color = BRASS
	handle.Material = Enum.Material.Metal
	handle.CanCollide = false

	do
		do
			local _28 = Instance.new("PointLight")
			_28.Name = "Lamp"
			_28.Color = FAR
			_28.Range = 6
			_28.Brightness = 0
			_28.Parent = handle
		end
	end

	handle.Parent = tool
	local coil = Instance.new("Part")
	coil.Name = "Coil"
	coil.Shape = Enum.PartType.Cylinder
	coil.Size = Vector3.new(0.2, 1.8, 1.8)
	coil.CFrame = CFrame.new(0, -0.3, -2.2) * CFrame.Angles(0, 0, math.rad(90))
	coil.Color = Color3.fromRGB(40, 40, 46)
	coil.Material = Enum.Material.Metal
	coil.CanCollide = false
	coil.Massless = true
	coil.Parent = tool

	do
		local _29 = Instance.new("WeldConstraint")
		_29.Part0 = handle
		_29.Part1 = coil
		_29.Parent = tool
	end

	tool.Parent = pack

	rivet_until(tool.Activated:Connect(rivet_thread("`on` at detector.rivet:48", function()
		local _: number? = dig(player)
	end, true)), tool)
end

Players.PlayerAdded:Connect(rivet_thread("`on` at detector.rivet:54", function(player)
	player.CharacterAdded:Connect(rivet_thread("`on` at detector.rivet:55", function(body)
		local character = rivet_wait_kids(body, nil, rivet_kids_Character, "detector.rivet:56")

		if character == nil then
			return
		end

		local pack = rivet_wait_kids(player, "Backpack", "Backpack", "detector.rivet:57")

		if pack == nil then
			return
		end

		make_detector(player, pack)
		rivet_child_sure(character, "Humanoid").WalkSpeed = 18
	end))
end, true))

local _30 = rivet_thread("`every` at detector.rivet:64", @native function()
	for _, player in rivet_playing() do
		local comber: {any} = Comber.saves[player]

		if comber == nil then
			continue
		end

		local digger: {any} = Digger.of[player]

		if digger == nil then
			continue
		end

		local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if character == nil then
			continue
		end

		local now: number = if character:FindFirstChild("Detector") ~= nil then beeps(nearest(rivet_child_sure(character, "HumanoidRootPart").Position), comber.level) else 0
		digger.heard = now
		rivet_dirty(Digger, digger)
	end
end, true)

every(0.2, _30, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
build_beach()
bury_all()
rivet_saved_start({Comber})

return {
	["rules"] = {
		range = range,
		price = price,
		beeps = beeps,
		title = title,
		Find = {
			BottleCap = 0,
			OldCoin = 1,
			SilverRing = 2,
			Doubloon = 3,
			Crown = 4,
			name = Find_name,
			worth = Find_worth,
			weight = Find_weight,
			all = Find_all,
		},
	},
	["look"] = {
		find_color = find_color,
	},
	["beach"] = {
		build_beach = build_beach,
	},
	["comber"] = {
		keep = keep,
	},
	["treasure"] = {
		bury = bury,
		bury_all = bury_all,
		flat = flat,
		nearest = nearest,
		dig = dig,
	},
}
