--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2203 301 2214 0 2300 668 2308 0 2310 17 2311 18 2312 19 2313 20 2315 23 2316 24 2318 26 2319 27 2322 30 2324 32 2325 33 2329 38 2330 39 2331 40 2334 43 2335 44 2337 46 2338 47 2339 48 2340 49 2345 55 2346 56 2349 57 2350 58 2353 61 2371 63 2372 64 2376 65 2377 66 2382 73 2383 74 2384 75 2387 78 2388 79 2390 81 2391 82 2392 83 2394 85 2398 89 2399 90 2402 93 2403 94 2404 95 2406 97 2411 103 2412 104 2413 105 2416 108 2417 109 2418 110 2420 112 2421 113 2425 131 2427 133 2428 152 2429 153 2430 152 2432 158 2433 164 2436 165 2437 164 2438 166 2439 164 2440 167 2441 164 2443 170 2444 164 2446 158 2447 175 2448 176 2449 175 2450 177 2451 175 2452 178 2453 175 2454 158 2457 184 2458 185 2459 184 2460 186 2461 184 2462 187 2463 184 2464 158 2467 193 2468 194 2469 193 2470 195 2471 193 2472 196 2473 193 2474 158 2476 207 2477 208 2478 207 2480 211 2481 212 2483 214 2484 215 2487 218 2488 215 2490 222 2491 223 2493 225 2494 226 2497 229 2498 226 2500 233 2501 234 2502 235 2504 237 2505 238 2508 241 2509 238 2511 245 2512 246 2513 245 2515 249 2516 250 2517 249 2519 254 2520 255 2521 254 2523 301 2533 302 2545 308 2558 315 2559 316 2560 317 2561 318 2562 319 2563 320 2564 321 2565 322 2566 323 2567 324 2568 325 2570 327 2571 328 2572 329 2573 328 2574 330 2575 328 2576 331 2577 328 2578 327 2580 346 2581 347 2582 348 2585 351 2586 352 2589 356 2590 357 2591 358 2593 360 2594 361 2595 362 2599 366 2600 367 2601 369 2605 370 2607 371 2608 372 2609 373 2610 374 2611 375 2612 376 2613 370 2616 379 2618 380 2619 381 2620 382 2621 383 2622 384 2623 385 2624 379 2628 369 2630 390 2633 391 2634 392 2635 393 2636 394 2640 398 2641 399 2642 400 2643 401 2644 402 2645 403 2646 404 2647 405 2649 408 2651 409 2652 410 2653 411 2654 412 2655 413 2656 414 2657 415 2658 408 2660 418 2663 421 2664 422 2666 423 2667 424 2668 425 2669 426 2670 427 2671 428 2672 429 2673 422 2675 432 2676 433 2677 434 2678 435 2679 436 2680 437 2681 438 2682 441 2685 463 2686 464 2699 465 2700 464 2702 469 2703 470 2709 472 2710 473 2713 476 2714 477 2715 478 2718 481 2720 483 2721 484 2722 485 2725 488 2729 489 2731 490 2732 491 2735 495 2736 496 2742 498 2743 499 2744 500 2747 503 2748 504 2749 505 2752 508 2754 509 2755 510 2758 511 2761 512 2763 513 2766 523 2767 524 2773 526 2776 527 2778 528 2781 529 2783 527 2786 535 2787 536 2788 537 2789 538 2793 542 2794 538 2796 545 2797 546 2798 547 2801 550 2802 547 2804 602 2806 606 2807 607 2808 608 2814 610 2818 619 2819 620 2821 622 2825 623 2832 624 2835 625 2839 629 2841 622 2845 632 2846 622 2848 637 2849 638 2850 639 2852 641 2853 642 2859 643 2861 645 2862 646 2863 647 2867 651 2872 652 2873 651 2875 674 2928 676 2934 678 2935 679 2938 682 2939 683 2940 684 2943 687 2944 688 2945 689 2948 692 2954 693 2955 694 2957 695 2960 675 2963 698 2964 699 2965 700 2969 704 2970 706 2976 707 2982 708 2988 709 2989 710 2996 712 3000 713 3001 714 3004 717 3007 718 3008 719 3011 722 3014 723 3015 724 3018 727 3022 728 3026 729 3029 730 3032 731 3034 732 3036 733 3037 734 3040 705 3052 737 3053 739 3059 740 3065 741 3066 742 3069 738 3081 746 3082 747 3083 748 3089 750 3099 751 3104 1041 3105 0", {"rivet/players.rivet", 0, "rules.rivet", 155, "grower.rivet", 297, "look.rivet", 312, "orchard.rivet", 333, "rivet/note.rivet", 442, "picking.rivet", 456, "rivet/hits.rivet", 592, "trading.rivet", 653, "screen.rivet", 819, "main.rivet", 1038}, debug.info(1, "l") - 10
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
		local first = table.create(5, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(5, false)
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
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 5))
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

local function rivet_sort(list: { any }, before: (any, any) -> boolean)
	local n = #list

	for lo = 1, n, 16 do
		local hi = math.min(lo + 15, n)

		for i = lo + 1, hi do
			local x = list[i]
			local j = i - 1

			while j >= lo and before(x, list[j]) do
				list[j + 1] = list[j]
				j -= 1
			end

			list[j + 1] = x
		end
	end

	if n <= 16 then
		return
	end

	local from, to = list, table.create(n)
	local width = 16

	while width < n do
		for lo = 1, n, 2 * width do
			local mid = math.min(lo + width, n + 1)
			local hi = math.min(lo + 2 * width, n + 1)
			local i, j = lo, mid

			for k = lo, hi - 1 do
				if j < hi and (i >= mid or before(from[j], from[i])) then
					to[k] = from[j]
					j += 1
				else
					to[k] = from[i]
					i += 1
				end
			end
		end

		from, to = to, from
		width *= 2
	end

	if from ~= list then
		table.move(from, 1, n, 1, list)
	end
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
	rivet_set(), -- Grower.coins
	rivet_set(), -- Grower.pies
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

local rivet_names_Fruit = {"Apple", "Pear", "Plum"}

local function rivet_Tree_fruit(i: Instance): any
	local v = i:GetAttribute("fruit")
	local c = if type(v) == "string" then table.find(rivet_names_Fruit, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Tree_ripe(i: Instance): any
	local v = i:GetAttribute("ripe")

	if type(v) == "boolean" then
		return v
	end

	return true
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

local function rivet_is_Character(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Humanoid")

	if c1 == nil or not c1:IsA("Humanoid") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("HumanoidRootPart")

	if c2 == nil or not c2:IsA("BasePart") then
		return nil, nil, nil
	end

	return x, c1, c2
end

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_offer = Instance.new("RemoteEvent")
remote_offer.Name = "offer"
remote_offer.Parent = rivet_remotes
local remote_accept = Instance.new("RemoteEvent")
remote_accept.Name = "accept"
remote_accept.Parent = rivet_remotes
local remote_decline = Instance.new("RemoteEvent")
remote_decline.Name = "decline"
remote_decline.Parent = rivet_remotes
local remote_input_Hands_reach = Instance.new("RemoteEvent")
remote_input_Hands_reach.Name = "input Hands.reach"
remote_input_Hands_reach.Parent = rivet_remotes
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

local remote_offer_limit = rivet_limit(2)
local remote_accept_limit = rivet_limit(2)
local remote_decline_limit = rivet_limit(2)
local remote_input_Hands_reach_limit = rivet_limit(4)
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

	function rivet_unpack.offer(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if type(x) ~= "table" then
			return false
		end

		local len, at = buffer.len(b), 0
		local xn = 0
		xn += 1
		local a1 = x[xn]

		if not (typeof(a1) == "Instance" and a1:IsA("Player")) then
			return false
		end

		if at + 1 > len then
			return false
		end

		local a2 = buffer.readu8(b, at)

		if a2 > 2 then
			return false
		end

		at += 1
		local a3
		a3, at = readint(b, at, len)

		if a3 == nil then
			return false
		end

		local a4
		a4, at = readint(b, at, len)

		if a4 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1, a2, a3, a4
	end
end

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

local input_Hands = rivet_heard({
	{ "reach", "Aim", "presses", remote_input_Hands_reach, remote_input_Hands_reach_limit, 4 },
})

rivet_said[4] = {"Hands.reach.Pressed", false, "a"}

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

local Grower = rivet_saved("Grower", function()
	return {coins = 0, basket = {}, picked = 0, pies = 0, trades = 0}
end, {
	{"coins", "int", nil},
	{"basket", {key = {cases = {"Apple", "Pear", "Plum"}}, map = "int"}, nil},
	{"picked", "int", nil},
	{"pies", "int", nil},
	{"trades", "int", nil},
}, rivet_dirty)

Grower.remote = rivet_mirror_remote("Grower")
local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string }, life: { string }?)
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

local Trader = rivet_per_player(function()
	return {offer = nil, offered = ""}
end, { "offer", "offered" })

rivet_mirror_kind(Trader, "Trader", {
	{"offered", "string", nil},
})

rivet_per_player_start()
local greet, tree, player_of
local players_in: {any} = {}
local players_loading: {any} = {}
local players_heard: boolean = false
local greeters: {any} = {}

@native local function player_comes(player)
	players_loading[player] = nil

	if player.Parent == nil or table.find(players_in, player) ~= nil then
		return
	end

	table.insert(players_in, player)

	for _, g: {any} in table.clone(greeters) do
		greet(g, player)
	end
end

@native local function player_loads(player)
	if players_loading[player] ~= nil then
		return
	end

	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	players_loading[player] = watch

	rivet_tie(player:GetPropertyChangedSignal("Presence"):Connect(rivet_thread("`on` at rivet/players.rivet:46", function()
		if player.Presence == Enum.PlayerPresence.Connected then
			rivet_life_end(watch)
			player_comes(player)
		end
	end, true)), watch)
end

@native local function player_leaves(player)
	local watch = players_loading[player]

	if watch ~= nil then
		players_loading[player] = nil
		rivet_life_end(watch)
	end

	do
		local _1 = players_in
		local _2 = 0

		for _3 = 1, #_1 do
			local p = _1[_3]

			if p ~= player then
				_2 += 1
				_1[_2] = p
			end
		end

		for _3 = #_1, _2 + 1, -1 do
			_1[_3] = nil
		end
	end

	for _, g: {any} in table.clone(greeters) do
		local g_stays: {any} = g.stays
		local stay = g_stays[player]

		if stay ~= nil then
			g_stays[player] = nil
			rivet_life_end(stay)
		end
	end
end

@native local function hear_players()
	if players_heard then
		return
	end

	players_heard = true
	local always = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	rivet_tie(Players.PlayerAdded:Connect(rivet_thread("`on` at rivet/players.rivet:81", function(player)
		if player.Presence == Enum.PlayerPresence.Connected then
			player_comes(player)
		else
			player_loads(player)
		end
	end, true)), always)

	rivet_tie(Players.PlayerRemoving:Connect(rivet_thread("`on` at rivet/players.rivet:89", function(player)
		player_leaves(player)
	end, true)), always)

	for _, player in Players:GetPlayers() do
		if player.Presence == Enum.PlayerPresence.Connected then
			table.insert(players_in, player)
		else
			player_loads(player)
		end
	end
end

@native function greet(g: {any}, player)
	if not g.live or g.stays[player] ~= nil then
		return
	end

	local stay = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local run = g.heard
	g.stays[player] = stay

	task.spawn(rivet_thread("`spawn` at rivet/players.rivet:112", function()
		rivet_run(run, player, stay)
	end))
end

hear_players()

local function Players_playing(self)
	hear_players()
	return table.clone(players_in)
end

@native local function Fruit_name(self: number, count: number)
	local one: string

	if self == 0 then
		one = "Apple"
	elseif self == 1 then
		one = "Pear"
	else
		one = "Plum"
	end

	return if count == 1 then "1 " .. one else `{count} {one}s`
end

@native local function Fruit_price(self: number)
	if self == 0 then
		return 2
	elseif self == 1 then
		return 3
	else
		return 5
	end
end

local function Fruit_crop(self: number)
	if self == 0 then
		return 4
	elseif self == 1 then
		return 3
	else
		return 2
	end
end

@native local function Fruit_needs(self: number)
	if self == 0 then
		return 3
	elseif self == 1 then
		return 2
	else
		return 1
	end
end

@native local function held(basket: {any}, fruit: number)
	return basket[fruit] or 0
end

@native local function basket_count(basket: {any})
	local n: number = 0

	for fruit: number = 0, 2 do
		n = n + held(basket, fruit)
	end

	return n
end

@native local function pies_in(basket: {any})
	local pies: number = 24

	for fruit: number = 0, 2 do
		pies = math.min(pies, held(basket, fruit) // Fruit_needs(fruit))
	end

	return pies
end

@native local function sale(basket: {any})
	local pies: number = pies_in(basket)
	local coins: number = pies * 40

	for fruit: number = 0, 2 do
		coins = coins + (held(basket, fruit) - pies * Fruit_needs(fruit)) * Fruit_price(fruit)
	end

	return coins
end

local function room_for(basket: {any}, count: number)
	return math.max(0, math.min(count, 24 - basket_count(basket)))
end

local function fair_price(asked: number)
	return asked >= 1 and asked <= 999
end

local function title(pies: number)
	return if pies >= 50 then "Orchard keeper" else if pies >= 20 then "Master baker" else if pies >= 5 then "Baker" else if pies >= 1 then "Picker" else "Newcomer"
end

Grower.loaded:Connect(rivet_thread("`on` at grower.rivet:4", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _4 = Instance.new("Folder")
		_4.Name = "leaderstats"
		_4.Parent = rivet_player
		rivet_board = _4
	end

	do
		local _5 = Instance.new("IntValue")
		_5.Name = "Coins"

		local function _6()
			_5.Value = rivet_it.coins
		end

		rivet_follow(_5, _6, rivet_shows[3])
		_5.Parent = rivet_board
	end

	do
		local _7 = Instance.new("IntValue")
		_7.Name = "Pies"

		local function _8()
			_7.Value = rivet_it.pies
		end

		rivet_follow(_7, _8, rivet_shows[4])
		_7.Parent = rivet_board
	end
end, true))

local PANEL: Color3 = Color3.fromRGB(34, 30, 26)
local LIGHT: Color3 = Color3.fromRGB(240, 232, 214)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(110, 106, 100)
local GRASS: Color3 = Color3.fromRGB(96, 150, 70)
local PATH: Color3 = Color3.fromRGB(176, 150, 110)
local BARK: Color3 = Color3.fromRGB(96, 66, 44)
local LEAF: Color3 = Color3.fromRGB(70, 120, 60)
local WOOD: Color3 = Color3.fromRGB(150, 104, 64)
local AWNING: Color3 = Color3.fromRGB(200, 70, 60)
local OFFER: Color3 = Color3.fromRGB(120, 200, 140)

local function fruit_color(fruit: number)
	if fruit == 0 then
		return Color3.fromRGB(220, 50, 50)
	elseif fruit == 1 then
		return Color3.fromRGB(200, 210, 80)
	else
		return Color3.fromRGB(120, 60, 160)
	end
end

local function paint(tree_)
	tree_.Color = if rivet_Tree_ripe(tree_) then fruit_color(rivet_Tree_fruit(tree_)) else LEAF
	tree_.Material = if rivet_Tree_ripe(tree_) then Enum.Material.SmoothPlastic else Enum.Material.Grass
end

rivet_tag_signal("Tree", "BasePart", true):Connect(rivet_thread("`on` at orchard.rivet:18", function(tree_)
	paint(tree_)
end, true))

local function regrow(tree_)
	tree_:SetAttribute("ripe", false)
	paint(tree_)

	rivet_until(task.delay(15, rivet_thread("`after` at orchard.rivet:27", function()
		tree_:SetAttribute("ripe", true)
		paint(tree_)
	end, true)), tree_)
end

@native local function plant_orchard()
	Lighting.ClockTime = 16.5
	local orchard = Instance.new("Folder")
	orchard.Name = "Orchard"

	do
		do
			local _9 = Instance.new("Part")
			_9.Name = "Meadow"
			_9.Size = Vector3.new(120, 1, 120)
			_9.CFrame = CFrame.new(0, 0.5, 0)
			_9.Color = GRASS
			_9.Material = Enum.Material.Grass
			_9.Anchored = true
			_9.Parent = orchard
		end

		do
			local _10 = Instance.new("Part")
			_10.Name = "Path"
			_10.Size = Vector3.new(8, 1.1, 120)
			_10.CFrame = CFrame.new(0, 0.55, 0)
			_10.Color = PATH
			_10.Material = Enum.Material.Ground
			_10.Anchored = true
			_10.Parent = orchard
		end
	end

	orchard.Parent = workspace

	for row: number = 1, 3 do
		local fruit: number = row - 1

		for i = 0, 3 do
			local z: number = -40 + row * 24 + 0
			tree(Vector3.new(-18 - i * 12, 0, z), fruit, orchard)
			tree(Vector3.new(18 + i * 12, 0, z), fruit, orchard)
		end
	end

	local counter = Instance.new("Part")
	counter.Name = "Stall"
	counter.Size = Vector3.new(12, 4, 4)
	counter.CFrame = CFrame.new(0, 3, -50)
	counter.Color = WOOD
	counter.Material = Enum.Material.WoodPlanks
	counter.Anchored = true
	counter.Parent = orchard

	do
		local _11 = Instance.new("Part")
		_11.Name = "Awning"
		_11.Size = Vector3.new(14, 1, 7)
		_11.CFrame = CFrame.new(0, 10, -51)
		_11.Color = AWNING
		_11.Material = Enum.Material.Fabric
		_11.Anchored = true
		_11.Parent = orchard
	end

	rivet_tag(counter, "Stall")
end

@native function tree(at: vector, fruit: number, orchard)
	do
		local _12 = Instance.new("Part")
		_12.Name = "Trunk"
		_12.Size = Vector3.new(1.6, 8, 1.6)
		_12.CFrame = CFrame.new(at + Vector3.new(0, 5, 0))
		_12.Color = BARK
		_12.Material = Enum.Material.Wood
		_12.Anchored = true
		_12.Parent = orchard
	end

	local crown = Instance.new("Part")
	crown.Name = "Tree"
	crown.Shape = Enum.PartType.Ball
	crown.Size = Vector3.new(8, 8, 8)
	crown.CFrame = CFrame.new(at + Vector3.new(0, 11, 0))
	crown.Anchored = true
	crown.Parent = orchard
	rivet_tag(crown, "Tree", "fruit", rivet_names_Fruit[fruit + 1])
end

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

	return vector.magnitude(root.Position - part.Position) <= 12 + vector.magnitude(part.Size) / 2
end

local function pick(player, tree_)
	local grower: {any} = Grower.saves[player]

	if grower == nil then
		return
	end

	if not rivet_Tree_ripe(tree_) then
		return
	end

	if not near(player, tree_) then
		remote_tell:FireClient(player, "Walk up to the tree to pick it")
		return
	end

	local count: number = room_for(grower.basket, Fruit_crop(rivet_Tree_fruit(tree_)))

	if count == 0 then
		remote_tell:FireClient(player, "Your basket is full: sell at the stall")
		return
	end

	local grower_basket: {any} = grower.basket
	local tree_fruit: number = rivet_Tree_fruit(tree_)
	grower_basket[tree_fruit] = held(grower_basket, tree_fruit) + count
	rivet_dirty(Grower, grower)
	grower.picked += count
	rivet_dirty(Grower, grower)
	remote_tell:FireClient(player, `+{rivet_rich(Fruit_name(rivet_Tree_fruit(tree_), count))}`)
	regrow(tree_)
end

local function sell(player, stall)
	local grower: {any} = Grower.saves[player]

	if grower == nil then
		return
	end

	if not near(player, stall) then
		remote_tell:FireClient(player, "Walk up to the stall to sell")
		return
	end

	if basket_count(grower.basket) == 0 then
		remote_tell:FireClient(player, "Your basket is empty: click a ripe tree to pick it")
		return
	end

	local grower_basket_: {any} = grower.basket
	local pies: number = pies_in(grower_basket_)
	local coins: number = sale(grower_basket_)
	grower.coins += coins
	rivet_show(rivet_shows[3])
	rivet_dirty(Grower, grower)
	grower.pies += pies
	rivet_show(rivet_shows[4])
	rivet_dirty(Grower, grower)
	grower.basket = {}
	rivet_dirty(Grower, grower)
	remote_tell:FireClient(player, if pies > 0 then `Baked {pies} pies and sold the rest: +{coins} coins` else `Sold your fruit: +{coins} coins`)
end

input_Hands.reach.Pressed:Connect(rivet_thread("`on` at picking.rivet:67", function(player, aim: {any})
	local target = aim.part

	if target == nil then
		return
	end

	local tree_ = rivet_as_tag(target, "Tree", "BasePart")

	if tree_ ~= nil then
		pick(player, tree_)
	else
		local stall = rivet_as_tag(target, "Stall", "BasePart")

		if stall ~= nil then
			sell(player, stall)
		end
	end
end, true, nil, 4))

@native local function ripe_tree(fruit: number)
	for _, tree_ in rivet_tagged("Tree", "BasePart") do
		if rivet_Tree_fruit(tree_) == fruit and rivet_Tree_ripe(tree_) then
			return tree_
		end
	end

	return nil
end

@native local function the_stall()
	for _, stall in rivet_tagged("Stall", "BasePart") do
		return stall
	end

	return nil
end

local params: RaycastParams = RaycastParams.new()

local function ray(from: vector, to: vector, except: {any})
	params.ExcludeInstances = except
	local found: RaycastResult = workspace:Raycast(from, to - from, params)

	if found == nil then
		return nil
	end

	local found_Instance = found.Instance
	return {part = found_Instance, at = found.Position, normal = found.Normal, player = player_of(found_Instance)}
end

@native function player_of(part)
	local at = part.Parent

	while true do
		local here = at

		if here ~= nil then
			local body = here

			if not body:IsA("Model") then
				body = nil
			end

			if body ~= nil then
				local player = Players:GetPlayerFromCharacter(body)

				if player ~= nil then
					return player
				end
			end

			at = here.Parent
		else
			break
		end
	end

	return nil
end

@native local function players_near(at: vector, reach: number, except: {any})
	local near_: {any} = {}
	local away: {any} = {}

	for _, player in Players_playing(Players) do
		local body, _13, _14 = rivet_is_Character(player.Character, false)

		if body == nil then
			continue
		end

		local distance: number = vector.magnitude(_14.Position - at)

		if distance <= reach and _13.Health > 0 and not (table.find(except, player) ~= nil) then
			table.insert(near_, player)
			away[player] = distance
		end
	end

	local function _15(a, b)
		return (away[a] or error("`away[a]` is nil")) < (away[b] or error("`away[b]` is nil"))
	end

	rivet_sort(near_, _15)
	return near_
end

local function offer(player, rivet_b, rivet_x)
	if not remote_offer_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if type(rivet_x) ~= "table" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_xn = 0
	rivet_xn += 1
	local buyer = rivet_x[rivet_xn]

	if not (typeof(buyer) == "Instance" and buyer:IsA("Player")) then
		return
	end

	if rivet_at + 1 > rivet_len then
		return
	end

	local fruit = buffer.readu8(rivet_b, rivet_at)

	if fruit > 2 then
		return
	end

	rivet_at += 1
	local count
	count, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if count == nil then
		return
	end

	local asked
	asked, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if asked == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4], rivet_r[5] = rivet_r[1], player, rivet_stamp + 1, rivet_b, rivet_x
	local seller: {any} = Grower.saves[player]

	if seller == nil then
		return
	end

	if buyer == player or Grower.saves[buyer] == nil then
		return
	end

	if count < 1 or held(seller.basket, fruit) < count then
		remote_tell:FireClient(player, `You have {rivet_rich(Fruit_name(fruit, held(seller.basket, fruit)))} to offer`)
		return
	end

	if not fair_price(asked) then
		remote_tell:FireClient(player, "A trade asks 1 to 999 coins")
		return
	end

	local trader: {any} = Trader.of[buyer]

	if trader == nil then
		return
	end

	trader.offer = {seller = player, fruit = fruit, count = count, asked = asked}
	trader.offered = `{player.Name} offers {Fruit_name(fruit, count)} for {asked} coins`
	rivet_dirty(Trader, trader)
	remote_tell:FireClient(player, `You offered {rivet_rich(buyer.Name)} {rivet_rich(Fruit_name(fruit, count))} for {asked} coins`)
end

remote_offer.OnServerEvent:Connect(rivet_thread("remote `offer`", offer, true, nil, 1))
rivet_said[1] = {"offer", rivet_unpack.offer, "i", {"Apple", "Pear", "Plum"}, "v", "v"}

local function withdraw(trader: {any})
	trader.offer = nil
	trader.offered = ""
	rivet_dirty(Trader, trader)
end

local function accept(player)
	local buyer: {any} = Grower.saves[player]

	if buyer == nil then
		return
	end

	local trader: {any} = Trader.of[player]

	if trader == nil then
		return
	end

	local o: {any} = trader.offer

	if o == nil then
		return
	end

	withdraw(trader)
	local o_seller = o.seller
	local seller: {any} = Grower.saves[o_seller]

	if seller == nil then
		return
	end

	local o_fruit: number = o.fruit
	local o_count: number = o.count

	if held(seller.basket, o_fruit) < o_count then
		remote_tell:FireClient(player, `{rivet_rich(o_seller.Name)} no longer has {rivet_rich(Fruit_name(o_fruit, o_count))}`)
		return
	end

	local o_asked: number = o.asked

	if buyer.coins < o_asked then
		remote_tell:FireClient(player, `You need {o_asked} coins for that`)
		return
	end

	local o_count_: number = o.count

	if room_for(buyer.basket, o_count_) < o_count_ then
		remote_tell:FireClient(player, `Your basket has no room for {rivet_rich(Fruit_name(o.fruit, o_count_))}`)
		return
	end

	local seller_basket: {any} = seller.basket
	local o_fruit_: number = o.fruit
	seller_basket[o_fruit_] = held(seller_basket, o_fruit_) - o.count
	rivet_dirty(Grower, seller)
	local buyer_basket: {any} = buyer.basket
	local o_fruit__: number = o.fruit
	buyer_basket[o_fruit__] = held(buyer_basket, o_fruit__) + o.count
	rivet_dirty(Grower, buyer)
	seller.coins += o.asked
	rivet_show(rivet_shows[3])
	rivet_dirty(Grower, seller)
	buyer.coins -= o.asked
	rivet_show(rivet_shows[3])
	rivet_dirty(Grower, buyer)
	seller.trades += 1
	rivet_dirty(Grower, seller)
	buyer.trades += 1
	rivet_dirty(Grower, buyer)
	remote_tell:FireClient(o.seller, `{rivet_rich(player.Name)} paid {o.asked} coins for {rivet_rich(Fruit_name(o.fruit, o.count))}`)
	remote_tell:FireClient(player, `You bought {rivet_rich(Fruit_name(o.fruit, o.count))} for {o.asked} coins`)
end

remote_accept.OnServerEvent:Connect(rivet_thread("remote `accept`", function(player)
	if not remote_accept_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 2
	accept(player)
end, true, nil, 2))

rivet_said[2] = {"accept", false}

local function decline(player)
	local trader: {any} = Trader.of[player]

	if trader == nil then
		return
	end

	local o: {any} = trader.offer

	if o == nil then
		return
	end

	withdraw(trader)
	remote_tell:FireClient(o.seller, `{rivet_rich(player.Name)} turned down your offer`)
end

remote_decline.OnServerEvent:Connect(rivet_thread("remote `decline`", function(player)
	if not remote_decline_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 3
	decline(player)
end, true, nil, 3))

rivet_said[3] = {"decline", false}

Players.PlayerRemoving:Connect(rivet_thread("`on` at trading.rivet:93", @native function(player)
	for _, other in Players_playing(Players) do
		local trader: {any} = Trader.of[other]

		if trader == nil then
			continue
		end

		local _16
		local it_: {any}? = trader.offer

		if it_ ~= nil then
			_16 = it_.seller
		else
			_16 = nil
		end

		if _16 == player then
			withdraw(trader)
		end
	end
end, true))

plant_orchard()
rivet_saved_start({Grower})

return {
	["rules"] = {
		held = held,
		basket_count = basket_count,
		pies_in = pies_in,
		sale = sale,
		room_for = room_for,
		fair_price = fair_price,
		title = title,
		Fruit = {
			Apple = 0,
			Pear = 1,
			Plum = 2,
			name = Fruit_name,
			price = Fruit_price,
			crop = Fruit_crop,
			needs = Fruit_needs,
		},
	},
	["look"] = {
		fruit_color = fruit_color,
	},
	["orchard"] = {
		paint = paint,
		regrow = regrow,
		plant_orchard = plant_orchard,
	},
	["picking"] = {
		near = near,
	},
}
