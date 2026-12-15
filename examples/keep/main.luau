--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2210 259 2221 0 2307 377 2311 500 2319 0 2322 283 2332 391 2344 17 2345 18 2346 19 2347 20 2349 23 2350 24 2352 26 2353 27 2356 30 2358 32 2359 33 2363 38 2364 39 2365 40 2368 43 2369 44 2371 46 2372 47 2373 48 2374 49 2379 55 2380 56 2383 57 2384 58 2387 61 2405 63 2406 64 2410 65 2411 66 2416 73 2417 74 2418 75 2421 78 2422 79 2424 81 2425 82 2426 83 2428 85 2432 89 2433 90 2436 93 2437 94 2438 95 2440 97 2445 103 2446 104 2447 105 2450 108 2451 109 2452 110 2454 112 2455 113 2459 131 2461 133 2462 152 2463 153 2464 152 2466 156 2467 157 2468 158 2469 159 2470 160 2471 161 2472 162 2473 163 2474 164 2476 167 2477 168 2478 167 2480 178 2481 179 2482 180 2483 181 2484 182 2485 183 2486 184 2487 185 2488 186 2489 187 2490 188 2491 189 2493 192 2494 193 2498 214 2499 220 2500 221 2501 220 2502 222 2503 220 2504 223 2505 220 2506 214 2509 229 2512 230 2513 229 2514 231 2515 229 2516 232 2517 229 2519 235 2520 236 2523 239 2524 236 2526 243 2527 244 2528 243 2530 247 2531 248 2532 247 2534 251 2535 252 2536 251 2538 255 2539 256 2540 255 2542 259 2552 263 2564 266 2577 272 2578 273 2579 272 2581 276 2603 278 2609 279 2610 280 2611 282 2614 283 2615 284 2618 287 2620 288 2622 289 2625 277 2628 294 2629 302 2630 303 2631 302 2632 304 2633 302 2634 305 2635 302 2636 306 2637 302 2638 294 2641 311 2642 312 2643 311 2644 313 2645 311 2646 314 2647 311 2648 315 2649 311 2650 294 2653 320 2654 321 2655 320 2656 322 2657 320 2658 323 2659 320 2660 324 2661 320 2662 294 2665 329 2666 330 2667 329 2668 331 2669 329 2670 332 2671 329 2672 333 2673 329 2674 294 2677 338 2678 339 2679 338 2680 340 2681 338 2682 341 2683 338 2684 342 2685 338 2686 294 2689 347 2690 348 2691 347 2692 349 2693 347 2694 350 2695 347 2696 351 2697 347 2698 294 2700 359 2701 382 2702 383 2704 384 2707 386 2708 387 2709 388 2710 390 2711 391 2712 392 2713 393 2714 394 2715 395 2716 396 2717 397 2719 399 2720 400 2722 401 2723 402 2724 403 2725 404 2726 405 2727 406 2728 407 2729 408 2730 400 2734 390 2735 412 2736 413 2740 416 2741 417 2744 418 2747 421 2750 423 2751 424 2754 427 2756 428 2757 429 2763 430 2769 431 2770 432 2772 433 2774 434 2775 435 2778 438 2779 439 2780 440 2783 443 2784 444 2788 448 2789 449 2791 451 2792 452 2793 453 2796 456 2798 457 2800 459 2801 460 2803 461 2805 463 2806 464 2810 466 2811 467 2818 472 2819 473 2820 474 2824 478 2842 506 2843 507 2849 508 2850 507 2852 512 2853 513 2854 515 2855 516 2856 517 2857 518 2858 519 2859 520 2860 521 2861 522 2862 523 2864 526 2865 527 2869 532 2870 533 2871 534 2877 535 2883 536 2889 537 2891 539 2892 540 2895 543 2896 544 2898 546 2899 547 2901 549 2902 550 2903 551 2907 555 2913 556 2914 558 2917 559 2920 562 2921 563 2922 564 2925 568 2926 569 2932 570 2938 571 2944 572 2946 574 2947 575 2950 578 2952 579 2953 580 2955 582 2956 583 2957 584 2962 588 2963 589 2964 590 2966 592 2967 593 2968 594 2969 595 2972 598 2975 602 2976 603 2977 604 2981 641 2983 642 2986 645 2987 646 2989 648 2990 649 2993 652 2994 653 2995 654 2999 658 3000 659 3001 660 3005 664 3006 665 3009 668 3010 665 3012 672 3013 673 3015 675 3016 676 3022 677 3026 680 3033 682 3034 683 3038 686 3039 683 3041 689 3042 690 3043 691 3046 693 3047 694 3053 696 3054 697 3059 700 3060 701 3063 702 3065 703 3067 705 3071 709 3075 712 3076 713 3079 714 3081 716 3082 717 3084 718 3086 719 3088 721 3089 722 3090 723 3092 725 3093 726 3097 730 3098 731 3101 734 3102 735 3105 738 3106 739 3108 740 3110 741 3114 745 3115 746 3116 747 3117 748 3121 751 3122 752 3123 753 3125 754 3127 755 3128 756 3130 757 3132 758 3133 759 3137 763 3138 764 3139 763 3141 773 3142 774 3143 775 3144 776 3147 777 3150 780 3153 777 3155 785 3156 786 3157 787 3160 786 3162 791 3163 792 3164 791 3166 1033 3167 1034 3168 1033 3170 1038 3172 1039 3173 1040 3174 1041 3175 1042 3176 1043 3177 1044 3178 1045 3179 1038 3181 1048 3182 1049 3183 1050 3184 1051 3185 1052 3187 1053 3192 1054 3194 1055 3203 1056 3205 1058 3206 1059 3219 1061 3225 1062 3228 1063 3233 1064 3234 1065 3235 1066 3236 1067 3237 1068 3238 1069 3239 1062 3243 1061 3246 1048 3248 1074 3250 1075 3251 1076 3252 1077 3253 1078 3254 1079 3255 1080 3256 1081 3257 1074 3259 1084 3261 1085 3262 1086 3263 1087 3264 1088 3265 1084 3267 1091 3268 1092 3270 1094 3271 1095 3273 1096 3274 1097 3275 1098 3276 1099 3277 1100 3278 1101 3279 1102 3280 1095 3284 1107 3285 1108 3288 0", {"rivet/players.rivet", 0, "look.rivet", 155, "rivet/note.rivet", 195, "hero.rivet", 209, "monsters.rivet", 290, "powers.rivet", 479, "rivet/round.rivet", 587, "round.rivet", 606, "rivet/time.rivet", 761, "screen.rivet", 793, "main.rivet", 1028}, debug.info(1, "l") - 15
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
	end
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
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
	rivet_set(), -- heart
	false,
	false,
	false,
	false,
	rivet_set(), -- Hero.best_wave
	false,
	false,
	rivet_set(), -- Hero.wins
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
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = rivet_remotes
local remote_synced_heart = Instance.new("RemoteEvent")
remote_synced_heart.Name = "synced_heart"
remote_synced_heart.Parent = rivet_remotes
local remote_synced_left = Instance.new("RemoteEvent")
remote_synced_left.Name = "synced_left"
remote_synced_left.Parent = rivet_remotes
local remote_synced_round = Instance.new("RemoteEvent")
remote_synced_round.Name = "synced_round"
remote_synced_round.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
local remote_input_Spells_bolt = Instance.new("RemoteEvent")
remote_input_Spells_bolt.Name = "input Spells.bolt"
remote_input_Spells_bolt.Parent = rivet_remotes
local remote_input_Spells_nova = Instance.new("RemoteEvent")
remote_input_Spells_nova.Name = "input Spells.nova"
remote_input_Spells_nova.Parent = rivet_remotes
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

local remote_buy_limit = rivet_limit(6)
local remote_input_Spells_bolt_limit = rivet_limit(10)
local remote_input_Spells_nova_limit = rivet_limit(2)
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

	function rivet_unpack.buy(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 2 then
			return false
		end

		return true, a1
	end

	function rivet_pack.synced_heart(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.synced_left(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.synced_round(a1)
		local out, at = buffer.create(10), 0
		buffer.writeu8(out, at, a1.stage)
		buffer.writeu8(out, at + 1, a1.wave)
		buffer.writef64(out, at + 2, a1.ends)
		return out
	end

	@native function rivet_pack.synced_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, v3.rank)
			at = str(at, v3.name)

			if at + 32 > room then
				grow(at + 32)
			end

			at = int(at, v3.kills)
			at = int(at, v3.coins)
		end

		return taken(at)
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

local input_Spells = rivet_heard({
	{ "bolt", "Aim", "presses", remote_input_Spells_bolt, remote_input_Spells_bolt_limit, 2 },
	{ "nova", "Bool", "presses", remote_input_Spells_nova, remote_input_Spells_nova_limit, 3 },
})

rivet_said[2] = {"Spells.bolt.Pressed", false, "a"}
rivet_said[3] = {"Spells.nova.Pressed", false}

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

local Hero = rivet_saved("Hero", function()
	return {coins = 0, levels = {}, wins = 0, best_wave = 0, kills = 0}
end, {
	{"coins", "int", nil},
	{"levels", {key = {cases = {"Bolt", "Nova", "Haste"}}, map = "int"}, nil},
	{"wins", "int", nil},
	{"best_wave", "int", nil},
	{"kills", "int", nil},
}, rivet_dirty)

Hero.remote = rivet_mirror_remote("Hero")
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

local Score = rivet_per_player(function()
	return {kills = 0, coins = 0}
end, { "kills", "coins" })

local Ready = rivet_per_player(function()
	return {bolt = 0, nova_ready = workspace:GetServerTimeNow()}
end, { "bolt", "nova_ready" })

rivet_mirror_kind(Ready, "Ready", {
	{"nova_ready", "number", nil},
})

rivet_per_player_start()
local greet, bolt_damage, nova_radius, bolt_wait

local function rivet_show_Power(value: number)
	if value == 0 then
		return "Bolt"
	elseif value == 1 then
		return "Nova"
	else
		return "Haste"
	end
end

local function rivet_show_Kind(value: number)
	if value == 0 then
		return "Grunt"
	elseif value == 1 then
		return "Runner"
	elseif value == 2 then
		return "Brute"
	else
		return "Boss"
	end
end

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

local GOLD: Color3 = Color3.fromRGB(240, 196, 80)
local EMBER: Color3 = Color3.fromRGB(255, 110, 50)
local FROST: Color3 = Color3.fromRGB(120, 200, 255)
local STONE: Color3 = Color3.fromRGB(78, 74, 84)
local PANEL: Color3 = Color3.fromRGB(28, 26, 34)
local GREEN: Color3 = Color3.fromRGB(70, 170, 100)
local GREY: Color3 = Color3.fromRGB(92, 92, 100)
local RED: Color3 = Color3.fromRGB(200, 60, 60)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 228)

local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end

local function flash(at: vector, color: Color3, size: number)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(at)
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Transparency = 0.4
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace

	task.delay(0.2, rivet_thread("`after` at look.rivet:37", function()
		part:Destroy()
	end, true))
end

local function Power_says(self: number, level_: number)
	if self == 0 then
		return `{bolt_damage(level_)} damage a click`
	elseif self == 1 then
		return `{nova_radius(level_)} studs around you, Q`
	else
		return `bolt every {bolt_wait(level_)} s`
	end
end

@native local function Power_price(self: number, level_: number)
	local p: number

	if self == 0 then
		p = 20
	elseif self == 1 then
		p = 30
	else
		p = 25
	end

	for _ = 3, level_ do
		p = p * 3 // 2
	end

	return p
end

function bolt_damage(level_: number)
	return 6 + level_ * 4
end

function nova_radius(level_: number)
	return 10 + level_ * 2
end

local function nova_damage(level_: number)
	return 15 + level_ * 5
end

function bolt_wait(level_: number)
	return math.max(0.15, 0.6 - level_ * 0.05)
end

Hero.loaded:Connect(rivet_thread("`on` at hero.rivet:50", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _4 = Instance.new("Folder")
		_4.Name = "leaderstats"
		_4.Parent = rivet_player
		rivet_board = _4
	end

	do
		local _5 = Instance.new("IntValue")
		_5.Name = "Wins"

		local function _6()
			_5.Value = rivet_it.wins
		end

		rivet_follow(_5, _6, rivet_shows[10])
		_5.Parent = rivet_board
	end

	do
		local _7 = Instance.new("IntValue")
		_7.Name = "Best wave"

		local function _8()
			_7.Value = rivet_it.best_wave
		end

		rivet_follow(_7, _8, rivet_shows[7])
		_7.Parent = rivet_board
	end
end, true))

local function level(hero: {any}, power: number)
	return hero.levels[power] or 1
end

local function buy(player, rivet_b)
	if not remote_buy_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local power = buffer.readu8(rivet_b, rivet_at)

	if power > 2 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local now: number = level(hero, power)
	local cost: number = Power_price(power, now + 1)
	local hero_coins: number = hero.coins

	if hero_coins < cost then
		remote_tell:FireClient(player, `{rivet_rich(rivet_show_Power(power))} {now + 1}: {rivet_rich(short(cost))} coins, and you have {rivet_rich(short(hero_coins))}`)
		return
	end

	hero.coins -= cost
	rivet_dirty(Hero, hero)
	hero.levels[power] = now + 1
	rivet_dirty(Hero, hero)
	remote_tell:FireClient(player, `{rivet_rich(rivet_show_Power(power))} {now + 1}: {rivet_rich(Power_says(power, now + 1))}`)
end

remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", buy, true, nil, 1))
rivet_said[1] = {"buy", rivet_unpack.buy, {"Bolt", "Nova", "Haste"}}

local function Kind_speed(self: number)
	if self == 0 then
		return 7
	elseif self == 1 then
		return 13
	elseif self == 2 then
		return 4.5
	else
		return 3
	end
end

local function Kind_toughness(self: number)
	if self == 0 then
		return 30
	elseif self == 1 then
		return 18
	elseif self == 2 then
		return 120
	else
		return 900
	end
end

local function Kind_reward(self: number)
	if self == 0 then
		return 3
	elseif self == 1 then
		return 4
	elseif self == 2 then
		return 10
	else
		return 60
	end
end

local function Kind_bite(self: number)
	if self == 0 then
		return 4
	elseif self == 1 then
		return 3
	elseif self == 2 then
		return 12
	else
		return 40
	end
end

local function Kind_size(self: number)
	if self == 0 then
		return Vector3.new(3, 4, 3)
	elseif self == 1 then
		return Vector3.new(2, 3, 2)
	elseif self == 2 then
		return Vector3.new(5, 6, 5)
	else
		return Vector3.new(9, 11, 9)
	end
end

local function Kind_color(self: number)
	if self == 0 then
		return Color3.fromRGB(110, 160, 70)
	elseif self == 1 then
		return Color3.fromRGB(220, 200, 60)
	elseif self == 2 then
		return Color3.fromRGB(150, 70, 60)
	else
		return Color3.fromRGB(110, 40, 140)
	end
end

local GATES: {any} = {Vector3.new(0, 0, -76), Vector3.new(76, 0, 0), Vector3.new(0, 0, 76), Vector3.new(-76, 0, 0)}
local monsters: {any} = {}
local heart: number = 400
rivet_syncs[1] = rivet_sync(function() return heart end, function(v) remote_synced_heart:FireAllClients(rivet_pack.synced_heart(v)) end, function(p, v) remote_synced_heart:FireClient(p, rivet_pack.synced_heart(v)) end)
local left: number = 0
rivet_syncs[2] = rivet_sync(function() return left end, function(v) remote_synced_left:FireAllClients(rivet_pack.synced_left(v)) end, function(p, v) remote_synced_left:FireClient(p, rivet_pack.synced_left(v)) end)

@native local function spawn_monster(kind: number, gate: number)
	local tall: number = Kind_size(kind).Y
	local at: vector = (GATES[gate] or rivet_past_end(GATES, gate)) + Vector3.new(math.random(-8, 8), tall / 2, math.random(-8, 8))
	local part = Instance.new("Part")
	part.Name = rivet_show_Kind(kind)
	part.Size = Kind_size(kind)
	part.CFrame = CFrame.new(at)
	part.Color = Kind_color(kind)
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false

	do
		do
			local _9 = Instance.new("Part")
			_9.Name = "Eye"
			_9.Shape = Enum.PartType.Ball
			_9.Size = Vector3.new(1, 1, 1)
			_9.Color = EMBER
			_9.Material = Enum.Material.Neon
			_9.Anchored = true
			_9.CanCollide = false
			_9.CFrame = CFrame.new(at + Vector3.new(0, tall / 4, -Kind_size(kind).Z / 2))
			_9.Parent = part
		end
	end

	part.Parent = workspace
	table.insert(monsters, {kind = kind, part = part, position = at, health = Kind_toughness(kind), next_bite = 0})
	left += 1
	rivet_synced(2)
end

local function hurt(monster: {any}, damage: number, by)
	local monster_health: number = monster.health

	if monster_health <= 0 then
		return
	end

	local monster_health_: number = monster_health - damage
	monster.health = monster_health_

	if monster_health_ > 0 then
		return
	end

	left -= 1
	rivet_synced(2)
	flash(monster.position, EMBER, Kind_size(monster.kind).Y)
	local hero: {any} = Hero.saves[by]

	if hero == nil then
		return
	end

	local score: {any} = Score.of[by]

	if score == nil then
		return
	end

	local coins: number = Kind_reward(monster.kind)
	hero.coins += coins
	rivet_dirty(Hero, hero)
	hero.kills += 1
	rivet_dirty(Hero, hero)
	score.kills += 1
	score.coins += coins
end

@native local function clear_monsters()
	for _, monster: {any} in monsters do
		monster.part:Destroy()
	end

	table.clear(monsters)
	left = 0
	rivet_synced(2)
end

RunService.Heartbeat:Connect(rivet_thread("`on` at monsters.rivet:158", @native function(dt: number)
	local now: number = os.clock()

	for _, monster: {any} in monsters do
		if monster.health <= 0 then
			continue
		end

		local monster_position: vector = monster.position
		local flat: vector = Vector3.new(-monster_position.X, 0, -monster_position.Z)
		local away: number = vector.magnitude(flat)

		if away > 8 then
			local monster_position_: vector = monster_position + vector.normalize(flat) * math.min(Kind_speed(monster.kind) * dt, away - 8)
			monster.position = monster_position_
			monster.part.CFrame = CFrame.lookAt(monster_position_, monster_position_ + flat)
		elseif now >= monster.next_bite and heart > 0 then
			monster.next_bite = now + 1
			heart = heart - Kind_bite(monster.kind)
			rivet_show(rivet_shows[2])
			rivet_synced(1)

			if heart < 0 then
				heart = 0
				rivet_show(rivet_shows[2])
				rivet_synced(1)
			end
		end
	end

	for _, monster: {any} in monsters do
		if monster.health <= 0 then
			monster.part:Destroy()
		end
	end

	do
		local _10 = 0

		for _11 = 1, #monsters do
			local monster = monsters[_11]

			if monster.health > 0 then
				_10 += 1
				monsters[_10] = monster
			end
		end

		for _11 = #monsters, _10 + 1, -1 do
			monsters[_11] = nil
		end
	end
end, true))

local function root_of(player)
	local body, _12, _13 = rivet_is_Character(player.Character, false)

	if body == nil then
		return nil
	end

	return if _12.Health > 0 then _13 else nil
end

local function beam(from: vector, to: vector)
	local middle: vector = (from + to) / 2
	local part = Instance.new("Part")
	part.Size = Vector3.new(0.3, 0.3, vector.magnitude(to - from))
	part.CFrame = CFrame.lookAt(middle, to)
	part.Color = FROST
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace

	task.delay(0.12, rivet_thread("`after` at powers.rivet:47", function()
		part:Destroy()
	end, true))
end

input_Spells.bolt.Pressed:Connect(rivet_thread("`on` at powers.rivet:53", @native function(player, aim: {any})
	local at: vector = aim.at
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local root = root_of(player)

	if root == nil then
		return
	end

	local r: {any} = Ready.of[player]

	if r == nil then
		return
	end

	local now: number = os.clock()

	if now < r.bolt then
		return
	end

	local target: {any}? = nil
	local nearest: number = 7

	for _, monster: {any} in monsters do
		local d: number = vector.magnitude(monster.position - at)

		if monster.health > 0 and d < nearest then
			target = monster
			nearest = d
		end
	end

	local monster: {any} = target

	if monster == nil then
		return
	end

	local hand: vector = root.Position + Vector3.new(0, 1.5, 0)
	local monster_position__: vector = monster.position

	if vector.magnitude(monster_position__ - hand) > 90 then
		return
	end

	r.bolt = now + bolt_wait(level(hero, 2))
	beam(hand, monster_position__)
	hurt(monster, bolt_damage(level(hero, 0)), player)
end, true, nil, 2))

input_Spells.nova.Pressed:Connect(rivet_thread("`on` at powers.rivet:89", @native function(player)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local root = root_of(player)

	if root == nil then
		return
	end

	local r: {any} = Ready.of[player]

	if r == nil then
		return
	end

	local now: number = workspace:GetServerTimeNow()

	if now < r.nova_ready then
		return
	end

	r.nova_ready = now + 6
	rivet_dirty(Ready, r)
	local radius: number = nova_radius(level(hero, 1))
	flash(root.Position, EMBER, radius * 2)

	for _, monster: {any} in monsters do
		if vector.magnitude(monster.position - root.Position) <= radius then
			hurt(monster, nova_damage(level(hero, 1)), player)
		end
	end
end, true, nil, 3))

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
	while #Players_playing(Players) < count do
		task.wait(1)
	end
end

local round: {any} = {stage = 0, wave = 0, ends = workspace:GetServerTimeNow()}
rivet_syncs[3] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)
local board: {any} = {}
rivet_syncs[4] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)

@native local function wave_kinds(wave: number)
	local kinds: {any} = {}

	for _ = 1, 4 + wave * 2 do
		table.insert(kinds, 0)
	end

	if wave >= 3 then
		for _ = 1, wave do
			table.insert(kinds, 1)
		end
	end

	if wave >= 5 then
		for _ = 1, wave // 2 do
			table.insert(kinds, 2)
		end
	end

	if wave % 5 == 0 then
		table.insert(kinds, 3)
	end

	return kinds
end

@native local function lines()
	local all: {any} = {}

	for _, player in Players_playing(Players) do
		local score: {any} = Score.of[player]

		if score == nil then
			continue
		end

		table.insert(all, {rank = 0, name = player.DisplayName, kills = score.kills, coins = score.coins})
		rivet_synced(4)
	end

	local function _14(a: {any}, b: {any})
		return a.kills > b.kills
	end

	rivet_sort(all, _14)
	rivet_synced(4)

	for i: number, line: {any} in all do
		line.rank = i
		rivet_synced(4)
	end

	return all
end

@native local function finish(won: boolean)
	local wave: number = round.wave
	round.stage = if won then 4 else 5
	rivet_synced(3)

	for _, player in Players_playing(Players) do
		local hero: {any} = Hero.saves[player]

		if hero == nil then
			continue
		end

		if wave > hero.best_wave then
			hero.best_wave = wave
			rivet_show(rivet_shows[7])
			rivet_dirty(Hero, hero)
		end

		if won then
			hero.wins += 1
			rivet_show(rivet_shows[10])
			rivet_dirty(Hero, hero)
			hero.coins += 50
			rivet_dirty(Hero, hero)
			remote_tell:FireClient(player, `The heart held! +{50} coins`)
		else
			remote_tell:FireClient(player, `The heart fell on wave {wave}`)
		end
	end

	board = lines()
	rivet_synced(4)
end

@native local function play_round()
	heart = 400
	rivet_show(rivet_shows[2])
	rivet_synced(1)
	rivet_reset(Score)

	for w = 1, 10 do
		round.wave = w
		rivet_synced(3)
		round.stage = 2
		rivet_synced(3)
		local kinds: {any} = wave_kinds(w)

		for i: number, kind: number in kinds do
			spawn_monster(kind, (i - 1) % 4 + 1)
			task.wait(if w < 5 then 0.6 else 0.35)

			if heart <= 0 then
				break
			end
		end

		while left > 0 and heart > 0 do
			task.wait(0.25)
		end

		if heart <= 0 then
			break
		end

		if w < 10 then
			round.stage = 3
			rivet_synced(3)
			round.ends = workspace:GetServerTimeNow() + 8
			rivet_synced(3)
			task.wait(8)
		end
	end

	finish(heart > 0)
	clear_monsters()
	task.wait(10)
	board = {}
	rivet_synced(4)
end

@native local function run_rounds()
	while true do
		round.stage = 0
		rivet_synced(3)
		round.wave = 0
		rivet_synced(3)
		wait_for_players(1)
		round.stage = 1
		rivet_synced(3)
		round.ends = workspace:GetServerTimeNow() + 15
		rivet_synced(3)
		task.wait(15)
		play_round()
	end
end

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _15 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _15 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _15
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _16 = math.floor(math.max(seconds, 0) + 1e-6)
	if _16 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_16)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _17 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _17 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_17 / scale, places)
end

local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

local function heart_color(health: number)
	return FROST:Lerp(RED, 1 - health / 400)
end

do
	local _18 = Instance.new("Part")
	_18.Name = "Yard"
	_18.Size = Vector3.new(180, 2, 180)
	_18.CFrame = CFrame.new(Vector3.new(0, -1, 0))
	_18.Color = STONE
	_18.Material = Enum.Material.Cobblestone
	_18.Anchored = true
	_18.Parent = workspace
end

local part_ = Instance.new("Part")
part_.Name = "Heart"
part_.Shape = Enum.PartType.Ball
part_.Size = Vector3.new(8, 8, 8)
part_.CFrame = CFrame.new(Vector3.new(0, 6, 0))

local function _19()
	part_.Color = heart_color(heart)
end

rivet_follow(part_, _19, rivet_shows[2])
part_.Material = Enum.Material.Neon

local function _20()
	if heart > 0 then
		part_.Transparency = 0.1
	else
		part_.Transparency = 0.8
	end
end

rivet_follow(part_, _20, rivet_shows[2])
part_.Anchored = true

do
	do
		local _21 = Instance.new("PointLight")

		local function _22()
			_21.Color = heart_color(heart)
		end

		rivet_follow(_21, _22, rivet_shows[2])
		_21.Range = 30
		_21.Brightness = 2
		_21.Parent = part_
	end

	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 220, 0, 50)
	billboardgui.StudsOffset = Vector3.new(0, 7, 0)
	billboardgui.AlwaysOnTop = true

	do
		do
			local _23 = Instance.new("TextLabel")

			local function _24()
				_23.Text = `{short(heart)} / {400}`
			end

			rivet_follow(_23, _24, rivet_shows[2])
			_23.Size = UDim2.new(1, 0, 1, 0)
			_23.BackgroundTransparency = 1
			_23.TextColor3 = GOLD
			_23.TextStrokeTransparency = 0
			_23.TextScaled = true
			_23.Font = Enum.Font.BuilderSansBold
			_23.Parent = billboardgui
		end
	end

	billboardgui.Parent = part_
end

part_.Parent = workspace

do
	local _25 = Instance.new("Part")
	_25.Name = "Plinth"
	_25.Size = Vector3.new(12, 2, 12)
	_25.CFrame = CFrame.new(Vector3.new(0, 1, 0))
	_25.Color = STONE
	_25.Material = Enum.Material.Marble
	_25.Anchored = true
	_25.Parent = workspace
end

do
	local _26 = Instance.new("SpawnLocation")
	_26.Size = Vector3.new(8, 1, 8)
	_26.CFrame = CFrame.new(Vector3.new(0, 0.5, 24))
	_26.Anchored = true
	_26.Parent = workspace
end

for _, gate: vector in GATES do
	local side: vector = if gate.X == 0 then Vector3.new(1, 0, 0) else Vector3.new(0, 0, 1)

	for _, pillar: vector in {gate + side * 12, gate - side * 12} do
		do
			local _27 = Instance.new("Part")
			_27.Name = "Gate"
			_27.Size = Vector3.new(4, 16, 4)
			_27.CFrame = CFrame.new(pillar + Vector3.new(0, 8, 0))
			_27.Color = Color3.fromRGB(50, 46, 56)
			_27.Material = Enum.Material.Slate
			_27.Anchored = true
			_27.Parent = workspace
		end
	end
end

task.spawn(rivet_thread("`spawn` at main.rivet:79", function()
	run_rounds()
end))

rivet_saved_start({Hero})

return {
	["look"] = {
		short = short,
		flash = flash,
	},
	["hero"] = {
		bolt_damage = bolt_damage,
		nova_radius = nova_radius,
		nova_damage = nova_damage,
		bolt_wait = bolt_wait,
		level = level,
		Power = {
			Bolt = 0,
			Nova = 1,
			Haste = 2,
			says = Power_says,
			price = Power_price,
		},
	},
	["monsters"] = {
		spawn_monster = spawn_monster,
		hurt = hurt,
		clear_monsters = clear_monsters,
		Kind = {
			Grunt = 0,
			Runner = 1,
			Brute = 2,
			Boss = 3,
			speed = Kind_speed,
			toughness = Kind_toughness,
			reward = Kind_reward,
			bite = Kind_bite,
			size = Kind_size,
			color = Kind_color,
		},
	},
	["round"] = {
		run_rounds = run_rounds,
		Stage = {
			Waiting = 0,
			Starting = 1,
			Fighting = 2,
			Resting = 3,
			Won = 4,
			Lost = 5,
		},
	},
}
