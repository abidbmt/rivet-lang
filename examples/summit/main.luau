--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2227 650 2236 0 2322 961 2326 0 2328 17 2329 18 2330 19 2331 20 2333 23 2334 24 2336 26 2337 27 2340 30 2342 32 2343 33 2347 38 2348 39 2349 40 2352 43 2353 44 2355 46 2356 47 2357 48 2358 49 2363 55 2364 56 2367 57 2368 58 2371 61 2389 63 2390 64 2394 65 2395 66 2400 73 2401 74 2402 75 2405 78 2406 79 2408 81 2409 82 2410 83 2412 85 2416 89 2417 90 2420 93 2421 94 2422 95 2424 97 2429 103 2430 104 2431 105 2434 108 2435 109 2436 110 2438 112 2439 113 2443 117 2444 118 2445 119 2448 122 2450 123 2468 125 2469 126 2470 127 2474 131 2476 133 2477 137 2478 138 2479 139 2481 141 2482 142 2485 145 2486 146 2490 133 2491 152 2492 153 2493 152 2495 201 2496 202 2497 203 2498 204 2499 205 2500 206 2501 207 2503 211 2504 212 2505 213 2508 216 2514 218 2517 219 2520 222 2521 223 2522 224 2524 226 2525 227 2528 230 2530 231 2531 232 2532 234 2533 232 2535 245 2536 246 2537 247 2538 249 2539 250 2540 251 2541 252 2542 253 2543 254 2544 255 2545 256 2546 257 2547 258 2548 260 2549 258 2551 281 2552 282 2553 283 2554 285 2555 286 2556 287 2557 288 2558 289 2559 290 2560 291 2561 292 2562 293 2563 294 2564 295 2565 296 2566 298 2568 316 2569 317 2572 320 2573 322 2575 328 2576 329 2579 332 2580 333 2581 334 2582 336 2583 334 2585 344 2586 345 2587 346 2589 348 2590 349 2596 350 2597 351 2599 353 2602 354 2603 355 2604 356 2605 358 2608 359 2610 361 2611 362 2615 366 2616 367 2617 368 2620 371 2621 372 2624 375 2625 376 2626 377 2627 378 2628 377 2630 382 2631 383 2632 384 2634 386 2635 387 2636 388 2638 390 2639 391 2640 392 2641 393 2642 394 2644 396 2645 397 2650 399 2651 400 2653 401 2656 402 2658 404 2659 405 2660 406 2661 407 2664 400 2668 413 2669 414 2670 415 2673 418 2676 419 2679 420 2682 421 2687 426 2690 427 2691 428 2692 429 2696 433 2697 434 2700 435 2706 443 2707 444 2710 447 2712 449 2713 450 2716 451 2717 452 2720 454 2721 455 2724 458 2725 459 2728 462 2729 463 2734 468 2737 473 2738 474 2739 475 2742 478 2744 480 2745 481 2746 482 2749 485 2755 486 2772 488 2773 489 2776 492 2777 493 2783 494 2784 495 2788 499 2789 502 2791 504 2792 505 2795 508 2796 509 2797 510 2798 511 2800 513 2801 514 2807 516 2810 517 2814 521 2815 517 2817 499 2818 527 2819 528 2820 530 2823 531 2825 533 2827 535 2828 536 2829 537 2834 542 2835 543 2838 546 2839 547 2840 548 2842 550 2843 551 2848 574 2849 577 2850 581 2851 582 2853 585 2854 592 2857 593 2858 592 2860 594 2861 592 2863 595 2864 592 2865 585 2867 600 2868 601 2871 602 2872 601 2873 603 2874 601 2875 604 2876 601 2879 609 2880 610 2881 609 2883 614 2884 615 2885 614 2887 623 2888 624 2889 623 2891 650 2901 651 2913 654 2925 657 2938 662 2939 663 2945 664 2948 665 2952 667 2953 668 2956 669 2962 672 2963 673 2964 674 2965 675 2966 676 2967 677 2968 678 2969 679 2970 680 2971 681 2972 682 2973 683 2974 684 2975 685 2977 722 2978 723 2984 724 2985 726 2989 727 2991 728 2992 729 2993 730 2994 731 2995 732 2996 733 2997 727 3000 736 3002 737 3003 738 3004 739 3005 740 3006 741 3007 742 3008 743 3009 736 3012 746 3014 747 3016 748 3017 749 3018 750 3019 751 3020 752 3021 753 3022 747 3028 726 3030 761 3031 762 3032 763 3035 766 3036 767 3037 768 3038 769 3039 770 3040 771 3041 772 3042 773 3043 774 3044 767 3047 778 3048 779 3049 780 3050 781 3051 782 3052 783 3053 784 3054 785 3055 786 3056 778 3057 789 3058 790 3059 791 3060 792 3061 793 3062 794 3063 795 3064 796 3065 797 3066 798 3067 799 3068 800 3069 789 3070 778 3072 804 3073 805 3074 806 3075 807 3076 808 3077 809 3078 810 3079 811 3080 812 3081 805 3084 816 3085 817 3086 818 3092 819 3094 821 3095 822 3102 827 3103 828 3104 829 3110 830 3116 834 3117 835 3118 836 3124 837 3129 839 3130 840 3131 841 3138 847 3139 848 3145 849 3146 850 3149 893 3151 897 3152 898 3153 899 3159 901 3163 910 3164 911 3166 913 3170 914 3177 915 3180 916 3184 920 3186 913 3190 923 3191 913 3193 928 3194 929 3195 930 3197 932 3198 933 3204 934 3206 936 3207 937 3208 938 3212 942 3217 943 3218 942 3220 967 3221 968 3234 969 3235 970 3236 971 3237 972 3240 976 3241 977 3242 978 3243 979 3244 980 3245 981 3246 982 3247 983 3248 984 3249 985 3250 986 3251 987 3253 990 3254 991 3258 996 3259 997 3265 998 3278 999 3280 1001 3281 1002 3284 1005 3286 1007 3287 1008 3288 1009 3292 1014 3293 1015 3299 1016 3305 1017 3307 1019 3308 1020 3311 1023 3312 1024 3314 1025 3315 1026 3316 1027 3317 1028 3318 1030 3321 1031 3322 1032 3326 1075 3327 1076 3328 1077 3330 1079 3331 1080 3332 1081 3333 1082 3336 1085 3339 1089 3340 1090 3341 1091 3345 1113 3347 1114 3349 1115 3352 1117 3353 1118 3364 1117 3366 1121 3367 1122 3373 1125 3374 1126 3395 1130 3396 1131 3404 1132 3406 1134 3408 1136 3409 1137 3426 1138 3431 1142 3432 1143 3435 1144 3436 1143 3437 1145 3438 1143 3439 1146 3440 1143 3441 1142 3443 1151 3444 1152 3446 1154 3447 1155 3464 1156 3468 1160 3469 1156 3471 1163 3472 1164 3474 1165 3477 1167 3478 1168 3482 1171 3483 1172 3487 1176 3488 1177 3489 1178 3492 1180 3493 1181 3499 1182 3500 1183 3502 1185 3503 1186 3505 1187 3508 1188 3510 1186 3514 1195 3515 1196 3516 1197 3517 1198 3518 1199 3519 1200 3521 1202 3544 1203 3545 1204 3548 1207 3549 1208 3554 1257 3555 1258 3556 1257 3558 1267 3559 1268 3560 1269 3561 1270 3564 1271 3567 1274 3570 1271 3572 1279 3573 1280 3574 1281 3577 1280 3579 1285 3580 1286 3581 1285 3583 1445 3584 0", {"rivet/players.rivet", 0, "rivet/parts.rivet", 155, "rules.rivet", 555, "champion.rivet", 646, "look.rivet", 671, "rivet/note.rivet", 685, "hill.rivet", 699, "rivet/hits.rivet", 883, "moves.rivet", 944, "rivet/round.rivet", 1074, "round.rivet", 1093, "rivet/time.rivet", 1255, "screen.rivet", 1287, "main.rivet", 1441}, debug.info(1, "l") - 16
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
	false,
	false,
	false,
	false,
	rivet_set(), -- Champion.best
	rivet_set(), -- Champion.coins
	rivet_set(), -- Champion.wins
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

local function rivet_Lava_burn(i: Instance): any
	local v = i:GetAttribute("burn")

	if type(v) == "number" and v * 0 == 0 then
		return v
	end

	return 40
end

local function rivet_Pool_heal(i: Instance): any
	local v = i:GetAttribute("heal")

	if type(v) == "number" and v * 0 == 0 then
		return v
	end

	return 15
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

local Summit_Empty = table.freeze({"Empty"})
local Round_Waiting = table.freeze({"Waiting"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_synced_round = Instance.new("RemoteEvent")
remote_synced_round.Name = "synced_round"
remote_synced_round.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
local remote_synced_summit = Instance.new("RemoteEvent")
remote_synced_summit.Name = "synced_summit"
remote_synced_summit.Parent = rivet_remotes
local remote_input_Moves_shove = Instance.new("RemoteEvent")
remote_input_Moves_shove.Name = "input Moves.shove"
remote_input_Moves_shove.Parent = rivet_remotes
local remote_input_Moves_sling = Instance.new("RemoteEvent")
remote_input_Moves_sling.Name = "input Moves.sling"
remote_input_Moves_sling.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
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

	function rivet_pack.synced_round(a1)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, if c1 == "Waiting" then 0 elseif c1 == "Playing" then 1 else 2)
		at += 1

		if c1 == "Playing" then
			if at + 8 > room then
				grow(at + 8)
			end

			buffer.writef64(out, at, a1[2])
			at += 8
		elseif c1 == "Over" then
			if at + 1 > room then
				grow(at + 1)
			end

			if a1[2] == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, a1[2])
			end

			if at + 8 > room then
				grow(at + 8)
			end

			buffer.writef64(out, at, a1[3])
			at += 8
		end

		return taken(at)
	end

	@native function rivet_pack.synced_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, v3.points)
		end

		return taken(at)
	end

	function rivet_pack.synced_summit(a1)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, if c1 == "Empty" then 0 elseif c1 == "Held" then 1 else 2)
		at += 1

		if c1 == "Held" then
			at = str(at, a1[2])
		elseif c1 == "Contested" then
			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, a1[2])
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

	local rest = { Bool = false, Direction1D = 0, Direction2D = Vector2.zero }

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

		if hears == "presses" then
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

		remote.OnServerEvent:Connect(function(player, v)
			if not allowed(player) then
				return
			elseif kind == "Bool" then
				if type(v) ~= "boolean" then
					return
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

			if kind == "Bool" then
				if v then
					noted(player, pressed)
					s.Pressed.fire(player)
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

local input_Moves = rivet_heard({
	{ "shove", "Bool", "presses", remote_input_Moves_shove, nil, 1 },
	{ "sling", "Bool", "presses", remote_input_Moves_sling, nil, 2 },
})

rivet_said[1] = {"Moves.shove.Pressed", false}
rivet_said[2] = {"Moves.sling.Pressed", false}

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

local Champion = rivet_saved("Champion", function()
	return {wins = 0, best = 0, coins = 0}
end, {
	{"wins", "int", nil},
	{"best", "int", nil},
	{"coins", "int", nil},
}, rivet_dirty)

Champion.remote = rivet_mirror_remote("Champion")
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

local Fighter = rivet_per_player(function()
	return {shove_ready = workspace:GetServerTimeNow(), sling_ready = workspace:GetServerTimeNow()}
end, { "shove_ready", "sling_ready" })

rivet_per_player_start()
local greet, lava, player_of, colour_of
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

@native local function drop_greeter(g: {any})
	if not g.live then
		return
	end

	g.live = false

	do
		local _4 = greeters
		local _5 = 0

		for _6 = 1, #_4 do
			local x = _4[_6]

			if x ~= g then
				_5 += 1
				_4[_5] = x
			end
		end

		for _6 = #_4, _5 + 1, -1 do
			_4[_6] = nil
		end
	end

	for player, stay in table.clone(g.stays) do
		g.stays[player] = nil
		rivet_life_end(stay)
	end
end

hear_players()

@native local function Players_entered(self, heard, life)
	hear_players()
	local g: {any} = {heard = heard, stays = {}, live = true}
	table.insert(greeters, g)

	for _, player in table.clone(players_in) do
		greet(g, player)
	end

	life:Connect(rivet_thread("`on` at rivet/players.rivet:145", function()
		drop_greeter(g)
	end, true))
end

local function Players_playing(self)
	hear_players()
	return table.clone(players_in)
end

local part_hearers: {any} = {}
local parts_beat = nil
local parts_clock: number = 0
local roots_last: {any} = {}
local roots_spare: {any} = {}
local stays_ending: {any} = {}
local stays_coming: {any} = {}

@native local function body_box(player)
	if player.Presence ~= Enum.PlayerPresence.Connected then
		return nil
	end

	local body, _7, _8 = rivet_is_Character(player.Character, false)

	if body == nil then
		return nil
	end

	local body_Humanoid = _7

	if body_Humanoid.Health <= 0 then
		return nil
	end

	local root = _8
	local size: vector = root.Size
	local legs: number = body_Humanoid.HipHeight

	if legs <= 0 then
		legs = 2
	end

	local size_Y: number = size.Y
	local down: number = size_Y / 2 + legs + 0.5
	local up: number = size_Y / 2 + 1.5
	local half: vector = Vector3.new(size.X / 2, (up + down) / 2, size.Z / 2)
	return {player = player, at = root.CFrame * CFrame.new(0, (up - down) / 2, 0), half = half, reach = vector.magnitude(half), root = root, moved = nil}
end

@native local function boxes_overlap(a: CFrame, ha: vector, b: CFrame, hb: vector)
	local a0: vector, a1: vector, a2: vector = a.RightVector, a.UpVector, a.LookVector
	local b0: vector, b1: vector, b2: vector = b.RightVector, b.UpVector, b.LookVector
	local r00: number, r01: number, r02: number = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10: number, r11: number, r12: number = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20: number, r21: number, r22: number = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00: number, q01: number, q02: number = math.abs(r00) + 1e-5, math.abs(r01) + 1e-5, math.abs(r02) + 1e-5
	local q10: number, q11: number, q12: number = math.abs(r10) + 1e-5, math.abs(r11) + 1e-5, math.abs(r12) + 1e-5
	local q20: number, q21: number, q22: number = math.abs(r20) + 1e-5, math.abs(r21) + 1e-5, math.abs(r22) + 1e-5
	local d: vector = b.Position - a.Position
	local t0: number, t1: number, t2: number = vector.dot(d, a0), vector.dot(d, a1), vector.dot(d, a2)
	local x0: number, x1: number, x2: number = ha.X, ha.Y, ha.Z
	local y0: number, y1: number, y2: number = hb.X, hb.Y, hb.Z
	return not (math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 or math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 or math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 or math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 or math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 or math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 or math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 or math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 or math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 or math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 or math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 or math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 or math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 or math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 or math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20)
end

@native local function box_sweeps(a: CFrame, ha: vector, b: CFrame, hb: vector, d: vector)
	local a0: vector, a1: vector, a2: vector = a.RightVector, a.UpVector, a.LookVector
	local b0: vector, b1: vector, b2: vector = b.RightVector, b.UpVector, b.LookVector
	local r00: number, r01: number, r02: number = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10: number, r11: number, r12: number = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20: number, r21: number, r22: number = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00: number, q01: number, q02: number = math.abs(r00) + 1e-5, math.abs(r01) + 1e-5, math.abs(r02) + 1e-5
	local q10: number, q11: number, q12: number = math.abs(r10) + 1e-5, math.abs(r11) + 1e-5, math.abs(r12) + 1e-5
	local q20: number, q21: number, q22: number = math.abs(r20) + 1e-5, math.abs(r21) + 1e-5, math.abs(r22) + 1e-5
	local c: vector = b.Position - d / 2 - a.Position
	local t0: number, t1: number, t2: number = vector.dot(c, a0), vector.dot(c, a1), vector.dot(c, a2)
	local u0: number, u1: number, u2: number = vector.dot(d, a0) / 2, vector.dot(d, a1) / 2, vector.dot(d, a2) / 2
	local v0: number, v1: number, v2: number = vector.dot(d, b0) / 2, vector.dot(d, b1) / 2, vector.dot(d, b2) / 2
	local x0: number, x1: number, x2: number = ha.X, ha.Y, ha.Z
	local y0: number, y1: number, y2: number = hb.X, hb.Y, hb.Z
	local by_faces: boolean = math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 + math.abs(u0) or math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 + math.abs(u1) or math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 + math.abs(u2) or math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 + math.abs(v0) or math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 + math.abs(v1) or math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 + math.abs(v2) or math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 + math.abs(u2 * r10 - u1 * r20) or math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 + math.abs(u2 * r11 - u1 * r21) or math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 + math.abs(u2 * r12 - u1 * r22) or math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 + math.abs(u0 * r20 - u2 * r00) or math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 + math.abs(u0 * r21 - u2 * r01) or math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 + math.abs(u0 * r22 - u2 * r02) or math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 + math.abs(u1 * r00 - u0 * r10) or math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 + math.abs(u1 * r01 - u0 * r11) or math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20 + math.abs(u1 * r02 - u0 * r12)

	if by_faces then
		return false
	end

	local n: number = (math.abs(u0) + math.abs(u1) + math.abs(u2)) * 1e-5
	local by_way: boolean = math.abs(u1 * t2 - u2 * t1) > x1 * math.abs(u2) + x2 * math.abs(u1) + y0 * math.abs(u1 * r20 - u2 * r10) + y1 * math.abs(u1 * r21 - u2 * r11) + y2 * math.abs(u1 * r22 - u2 * r12) + n or math.abs(u2 * t0 - u0 * t2) > x0 * math.abs(u2) + x2 * math.abs(u0) + y0 * math.abs(u2 * r00 - u0 * r20) + y1 * math.abs(u2 * r01 - u0 * r21) + y2 * math.abs(u2 * r02 - u0 * r22) + n or math.abs(u0 * t1 - u1 * t0) > x0 * math.abs(u1) + x1 * math.abs(u0) + y0 * math.abs(u0 * r10 - u1 * r00) + y1 * math.abs(u0 * r11 - u1 * r01) + y2 * math.abs(u0 * r12 - u1 * r02) + n

	if by_way then
		return false
	end

	local w00: number, w10: number, w20: number = v1 * r02 - v2 * r01, v1 * r12 - v2 * r11, v1 * r22 - v2 * r21
	local w01: number, w11: number, w21: number = v2 * r00 - v0 * r02, v2 * r10 - v0 * r12, v2 * r20 - v0 * r22
	local w02: number, w12: number, w22: number = v0 * r01 - v1 * r00, v0 * r11 - v1 * r10, v0 * r21 - v1 * r20
	return not (math.abs(t0 * w00 + t1 * w10 + t2 * w20) > x0 * math.abs(w00) + x1 * math.abs(w10) + x2 * math.abs(w20) + y1 * math.abs(v2) + y2 * math.abs(v1) + n or math.abs(t0 * w01 + t1 * w11 + t2 * w21) > x0 * math.abs(w01) + x1 * math.abs(w11) + x2 * math.abs(w21) + y0 * math.abs(v2) + y2 * math.abs(v0) + n or math.abs(t0 * w02 + t1 * w12 + t2 * w22) > x0 * math.abs(w02) + x1 * math.abs(w12) + x2 * math.abs(w22) + y0 * math.abs(v1) + y1 * math.abs(v0) + n)
end

@native local function body_boxes()
	local seen: {any} = roots_spare
	local bodies: {any} = {}

	for _, player in Players:GetPlayers() do
		local b: {any} = body_box(player)

		if b == nil then
			continue
		end

		local here: vector = b.at.Position
		local b_root = b.root
		local was: {any} = roots_last[b_root] or {at = here, since = parts_clock, speed = 0}
		local was_at: vector = was.at

		if here ~= was_at then
			local d: vector = here - was_at
			local far: number = vector.magnitude(d)
			local speed: number = 0
			local b_half: vector = b.half

			if far > math.min(b_half.X, b_half.Y, b_half.Z) then
				speed = vector.magnitude(b_root.AssemblyLinearVelocity)

				if far <= math.max(speed, was.speed) * (parts_clock - was.since) * 1.5 then
					b.moved = d
				end
			end

			was.at = here
			was.since = parts_clock
			was.speed = speed
		end

		seen[b_root] = was
		table.insert(bodies, b)
	end

	roots_spare = roots_last
	roots_last = seen
	table.clear(roots_spare)
	return bodies
end

@native local function parts_frame(dt: number)
	parts_clock += dt
	local bodies: {any} = body_boxes()

	for part, heard: {any} in part_hearers do
		local now: {any} = {}
		local crossed: {any}? = nil

		if part:IsDescendantOf(workspace) then
			local at: CFrame = part.CFrame
			local half: vector = part.Size / 2
			local middle: vector = at.Position
			local reach: number = vector.magnitude(half)

			for _, b: {any} in bodies do
				local b_at_: CFrame = b.at
				local b_at_Position: vector = b_at_.Position
				local b_reach: number = b.reach
				local near: boolean = vector.magnitude(middle - b_at_Position) <= b_reach + reach

				if near and boxes_overlap(at, half, b_at_, b.half) then
					now[b.player] = true
				else
					local d: vector? = b.moved

					if d ~= nil then
						local swept: boolean = vector.magnitude(middle - b_at_Position + d / 2) <= b_reach + reach + vector.magnitude(d) / 2

						if swept and box_sweeps(at, half, b_at_, b.half, d) then
							local more: {any} = crossed or {}
							more[b.player] = true
							crossed = more
						end
					end
				end
			end
		end

		for _, h: {any} in heard do
			if not h.live then
				continue
			end

			local passed: {any}? = crossed

			if passed ~= nil then
				local h_inside: {any} = h.inside

				for _, b: {any} in bodies do
					local b_player = b.player

					if passed[b_player] ~= nil and h_inside[b_player] == nil then
						table.insert(stays_coming, {h = h, part = part, player = b_player, through = true})
					end
				end
			end

			local h_inside_: {any} = h.inside

			for player, stay in h_inside_ do
				if not (now[player] ~= nil) then
					h_inside_[player] = nil
					table.insert(stays_ending, stay)
				end
			end

			for _, b: {any} in bodies do
				local b_player_ = b.player

				if now[b_player_] ~= nil and h_inside_[b_player_] == nil then
					table.insert(stays_coming, {h = h, part = part, player = b_player_, through = false})
				end
			end
		end
	end

	for _, stay in stays_ending do
		rivet_life_end(stay)
	end

	table.clear(stays_ending)

	for _, c: {any} in stays_coming do
		local c_h: {any} = c.h

		if c_h.live and c_h.inside[c.player] == nil and c.part.Parent ~= nil then
			local stay = rivet_life(c.part)
			local c_h_: {any} = c.h
			local run = c_h_.heard

			if not c.through then
				c_h_.inside[c.player] = stay
			end

			task.spawn(rivet_thread("`spawn` at rivet/parts.rivet:303", function()
				rivet_run(run, c.player, stay)
			end))

			if c.through then
				rivet_life_end(stay)
			end
		end
	end

	table.clear(stays_coming)
end

@native local function drop_hearer(part, h: {any})
	if not h.live then
		return
	end

	h.live = false

	for player, stay in table.clone(h.inside) do
		h.inside[player] = nil
		rivet_life_end(stay)
	end

	local heard: {any} = part_hearers[part]

	if heard == nil then
		return
	end

	do
		local _9 = 0

		for _10 = 1, #heard do
			local x = heard[_10]

			if x ~= h then
				_9 += 1
				heard[_9] = x
			end
		end

		for _10 = #heard, _9 + 1, -1 do
			heard[_10] = nil
		end
	end

	if #heard == 0 then
		part_hearers[part] = nil
	end

	if next(part_hearers) == nil then
		local it = parts_beat

		if it ~= nil then
			rivet_life_end(it)
		end

		parts_beat = nil
		table.clear(roots_last)
	end
end

@native local function BasePart_players(self)
	local out: {any} = {}

	if not self:IsDescendantOf(workspace) then
		return out
	end

	local at: CFrame = self.CFrame
	local half: vector = self.Size / 2
	local middle: vector = at.Position
	local reach: number = vector.magnitude(half)

	for _, player in Players:GetPlayers() do
		local b: {any} = body_box(player)

		if b == nil then
			continue
		end

		local b_at: CFrame = b.at

		if vector.magnitude(middle - b_at.Position) <= b.reach + reach and boxes_overlap(at, half, b_at, b.half) then
			table.insert(out, player)
		end
	end

	return out
end

local function BasePart_entered(self, heard, life)
	local h: {any} = {heard = heard, inside = {}, live = true}
	local part = self
	local mine: {any}? = part_hearers[part]

	if mine ~= nil then
		table.insert(mine, h)
	else
		part_hearers[part] = {h}

		part.Destroying:Connect(rivet_thread("`on` at rivet/parts.rivet:380", @native function()
			for _, x: {any} in table.clone(part_hearers[part] or {}) do
				drop_hearer(part, x)
			end
		end, true))
	end

	life:Connect(rivet_thread("`on` at rivet/parts.rivet:387", function()
		drop_hearer(part, h)
	end, true))

	if parts_beat == nil then
		local b = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
		parts_beat = b

		rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at rivet/parts.rivet:395", @native function(dt: number)
			parts_frame(dt)
		end, true)), b)
	end
end

local TIERS: {any} = {60, 36, 16}
local CROWN: vector = Vector3.new(14, 6, 14)
local START: vector = Vector3.new(0, 3, 70)
local POOL: vector = Vector3.new(24, 0.3, 64)

local function Summit_text(self: {any})
	local _11 = self[1]

	if _11 == "Empty" then
		return "Nobody holds the summit"
	elseif _11 == "Held" then
		local name = self[2]
		return name .. " holds the summit"
	else
		local count = self[2]
		return `{count} fight for the summit`
	end
end

local function summit_of(names: {any})
	local names_len: number = #names

	if names_len == 0 then
		return Summit_Empty
	elseif names_len == 1 then
		return {"Held", names[1] or rivet_past_end(names, 1)}
	else
		return {"Contested", names_len}
	end
end

@native local function start_of(n: number)
	return START + Vector3.new((n - 1) % 8 * 5 - 17.5, 0, (n - 1) // 8 * 5)
end

local function springs()
	return {Vector3.new(0, 0.5, 46), Vector3.new(46, 0.5, 0), Vector3.new(0, 0.5, -46), Vector3.new(-46, 0.5, 0)}
end

@native local function throw_from(at: vector)
	return vector.normalize(Vector3.new(-at.X, 0, -at.Z)) * 42 + Vector3.new(0, 62, 0)
end

Champion.loaded:Connect(rivet_thread("`on` at champion.rivet:4", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _12 = Instance.new("Folder")
		_12.Name = "leaderstats"
		_12.Parent = rivet_player
		rivet_board = _12
	end

	do
		local _13 = Instance.new("IntValue")
		_13.Name = "Wins"

		local function _14()
			_13.Value = rivet_it.wins
		end

		rivet_follow(_13, _14, rivet_shows[8])
		_13.Parent = rivet_board
	end

	do
		local _15 = Instance.new("IntValue")
		_15.Name = "Best"

		local function _16()
			_15.Value = rivet_it.best
		end

		rivet_follow(_15, _16, rivet_shows[6])
		_15.Parent = rivet_board
	end

	do
		local _17 = Instance.new("IntValue")
		_17.Name = "Coins"

		local function _18()
			_17.Value = rivet_it.coins
		end

		rivet_follow(_17, _18, rivet_shows[7])
		_17.Parent = rivet_board
	end
end, true))

@native local function reward(player, points: number, won: boolean)
	local champion: {any} = Champion.saves[player]

	if champion == nil then
		return
	end

	champion.coins += points * 1
	rivet_show(rivet_shows[7])
	rivet_dirty(Champion, champion)
	champion.best = math.max(champion.best, points)
	rivet_show(rivet_shows[6])
	rivet_dirty(Champion, champion)

	if won then
		champion.wins += 1
		rivet_show(rivet_shows[8])
		rivet_dirty(Champion, champion)
		champion.coins += 25
		rivet_show(rivet_shows[7])
		rivet_dirty(Champion, champion)
	end
end

local GRASS: Color3 = Color3.fromRGB(96, 150, 74)
local ROCK: Color3 = Color3.fromRGB(128, 122, 112)
local DARK_ROCK: Color3 = Color3.fromRGB(92, 88, 82)
local LAVA: Color3 = Color3.fromRGB(255, 96, 30)
local SPRING: Color3 = Color3.fromRGB(80, 200, 120)
local WATER: Color3 = Color3.fromRGB(70, 190, 230)
local CROWN_EMPTY: Color3 = Color3.fromRGB(240, 240, 255)
local CROWN_HELD: Color3 = Color3.fromRGB(255, 206, 84)
local CROWN_FOUGHT: Color3 = Color3.fromRGB(240, 80, 70)
local PEBBLE: Color3 = Color3.fromRGB(230, 230, 210)
local PANEL: Color3 = Color3.fromRGB(28, 26, 34)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 226)
local DIM: Color3 = Color3.fromRGB(160, 154, 146)
local GOLD: Color3 = Color3.fromRGB(255, 206, 84)

@native local function build_hill()
	local it_ = workspace:FindFirstChild("Baseplate")

	if it_ ~= nil then
		it_:Destroy()
	end

	Lighting.ClockTime = 15
	local hill = Instance.new("Model")
	hill.Name = "Hill"

	do
		do
			local _19 = Instance.new("Part")
			_19.Name = "Ground"
			_19.Size = Vector3.new(220, 2, 220)
			_19.CFrame = CFrame.new(0, -1, 0)
			_19.Color = GRASS
			_19.Material = Enum.Material.Grass
			_19.Anchored = true
			_19.Parent = hill
		end

		do
			local _20 = Instance.new("SpawnLocation")
			_20.Name = "Start"
			_20.Size = Vector3.new(12, 1, 12)
			_20.CFrame = CFrame.new(START + Vector3.new(0, -2.5, 14))
			_20.Color = ROCK
			_20.Material = Enum.Material.Slate
			_20.Anchored = true
			_20.Neutral = true
			_20.Parent = hill
		end

		do
			for i: number, wide: number in TIERS do
				do
					local _21 = Instance.new("Part")
					_21.Name = `Tier {i}`
					_21.Size = Vector3.new(wide, 4, wide)
					_21.CFrame = CFrame.new(0, i * 4 - 2, 0)
					_21.Color = if i % 2 == 1 then ROCK else DARK_ROCK
					_21.Material = Enum.Material.Rock
					_21.Anchored = true
					_21.Parent = hill
				end
			end
		end
	end

	hill.Parent = workspace

	for _, side: number in {-1, 1} do
		lava(Vector3.new(76, 0.4, 8), Vector3.new(0, 0.2, side * 34), hill)
		lava(Vector3.new(8, 0.4, 60), Vector3.new(side * 34, 0.2, 0), hill)
	end

	for _, at: vector in springs() do
		local _22 = Instance.new("Part")
		_22.Name = "Spring"
		_22.Size = Vector3.new(6, 1, 6)
		_22.CFrame = CFrame.new(at)
		_22.Color = SPRING
		_22.Material = Enum.Material.Neon
		_22.Anchored = true
		_22.Parent = hill
		rivet_tag(_22, "Spring")
	end

	local _23 = Instance.new("Part")
	_23.Name = "Pool"
	_23.Size = Vector3.new(10, 0.6, 10)
	_23.CFrame = CFrame.new(POOL)
	_23.Color = WATER
	_23.Material = Enum.Material.Glass
	_23.Transparency = 0.3
	_23.Anchored = true
	_23.Parent = hill
	rivet_tag(_23, "Pool")
	local _24 = Instance.new("Part")
	_24.Name = "Crown"
	_24.Size = CROWN
	_24.CFrame = CFrame.new(0, 12 + CROWN.Y / 2, 0)
	_24.Color = CROWN_EMPTY
	_24.Material = Enum.Material.ForceField
	_24.Transparency = 0.4
	_24.Anchored = true
	_24.CanCollide = false
	_24.CanQuery = false
	_24.CanTouch = false
	_24.Parent = hill
	return rivet_tag(_24, "Crown")
end

@native function lava(size: vector, at: vector, hill)
	local _25 = Instance.new("Part")
	_25.Name = "Lava"
	_25.Size = size
	_25.CFrame = CFrame.new(at)
	_25.Color = LAVA
	_25.Material = Enum.Material.Neon
	_25.Anchored = true
	_25.Parent = hill
	rivet_tag(_25, "Lava")
end

rivet_tag_signal("Lava", "Part", true):Connect(rivet_thread("`on` at hill.rivet:117", function(lava_)
	local _26 = rivet_thread("`entered` at hill.rivet:118", function(player, stay)
		local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if body == nil then
			return
		end

		remote_tell:FireClient(player, "Lava! Get out")

		rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at hill.rivet:122", @native function(dt: number)
			rivet_child_sure(body, "Humanoid"):TakeDamage(rivet_Lava_burn(lava_) * dt)
		end, true)), stay)
	end, true)

	BasePart_entered(lava_, _26, rivet_life(lava_))
end, true))

rivet_tag_signal("Spring", "Part", true):Connect(rivet_thread("`on` at hill.rivet:128", function(spring)
	local _27 = rivet_thread("`entered` at hill.rivet:129", function(player)
		local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if body == nil then
			return
		end

		rivet_child_sure(body, "HumanoidRootPart").AssemblyLinearVelocity = throw_from(spring.Position)
	end, true)

	BasePart_entered(spring, _27, rivet_life(spring))
end, true))

rivet_tag_signal("Pool", "Part", true):Connect(rivet_thread("`on` at hill.rivet:135", function(pool)
	local _28 = rivet_thread("`entered` at hill.rivet:136", function(player, stay)
		local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if body == nil then
			return
		end

		local sparkles = Instance.new("Sparkles")
		sparkles.SparkleColor = WATER
		sparkles.Parent = rivet_child_sure(body, "HumanoidRootPart")
		rivet_tie({ Disconnect = function() sparkles:Destroy() end }, stay)

		rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at hill.rivet:140", @native function(dt: number)
			local humanoid = rivet_child_sure(body, "Humanoid")
			humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + rivet_Pool_heal(pool) * dt)
		end, true)), stay)
	end, true)

	BasePart_entered(pool, _28, rivet_life(pool))
end, true))

@native local function put(player, at: vector)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	local middle: vector = Vector3.new(0, at.Y, 0)
	body:PivotTo(if vector.magnitude(middle - at) > 1 then CFrame.new(at, middle) else CFrame.new(at))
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
	local near: {any} = {}
	local away: {any} = {}

	for _, player in Players_playing(Players) do
		local body, _29, _30 = rivet_is_Character(player.Character, false)

		if body == nil then
			continue
		end

		local distance: number = vector.magnitude(_30.Position - at)

		if distance <= reach and _29.Health > 0 and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
			away[player] = distance
		end
	end

	local function _31(a, b)
		return (away[a] or error("`away[a]` is nil")) < (away[b] or error("`away[b]` is nil"))
	end

	rivet_sort(near, _31)
	return near
end

local function knock(player, from: vector, speed: number)
	local root
	local it__ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it__ ~= nil then
		root = rivet_child_sure(it__, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local away: vector = root.Position - from
	local flat: vector = Vector3.new(away.X, 0, away.Z)
	local way: vector = if vector.magnitude(flat) > 0.01 then vector.normalize(flat) else root.CFrame.LookVector
	root.AssemblyLinearVelocity = way * speed + Vector3.new(0, speed * 0.4, 0)
end

local function trail(from: vector, to: vector)
	local path = Instance.new("Part")
	path.Name = "Pebble"
	path.Size = Vector3.new(0.2, 0.2, vector.magnitude(to - from))
	path.CFrame = CFrame.new((from + to) / 2, to)
	path.Color = PEBBLE
	path.Material = Enum.Material.Neon
	path.Anchored = true
	path.CanCollide = false
	path.CanQuery = false
	path.CanTouch = false
	path.Parent = workspace

	task.delay(0.15, rivet_thread("`after` at moves.rivet:46", function()
		path:Destroy()
	end, true))
end

input_Moves.shove.Pressed:Connect(rivet_thread("`on` at moves.rivet:52", @native function(player)
	local fighter: {any} = Fighter.of[player]

	if fighter == nil then
		return
	end

	local root
	local it___ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it___ ~= nil then
		root = rivet_child_sure(it___, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local now: number = workspace:GetServerTimeNow()

	if now < fighter.shove_ready then
		return
	end

	fighter.shove_ready = now + 1.2

	for _, other in players_near(root.Position + root.CFrame.LookVector * 3, 3.5, {player}) do
		knock(other, root.Position, 70)
		remote_tell:FireClient(other, `{rivet_rich(player.Name)} shoved you`)
	end
end, true, nil, 1))

input_Moves.sling.Pressed:Connect(rivet_thread("`on` at moves.rivet:70", function(player)
	local fighter: {any} = Fighter.of[player]

	if fighter == nil then
		return
	end

	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	local now: number = workspace:GetServerTimeNow()

	if now < fighter.sling_ready then
		return
	end

	fighter.sling_ready = now + 0.8
	local body_HumanoidRootPart = rivet_child_sure(body, "HumanoidRootPart")
	local from: vector = body_HumanoidRootPart.Position + Vector3.new(0, 0.5, 0)
	local to: vector = from + body_HumanoidRootPart.CFrame.LookVector * 90
	local hit: {any}? = ray(from, to, {body})
	local landed: vector = (if hit ~= nil then hit.at else nil) or to
	trail(from, landed)
	local other = if hit ~= nil then hit.player else nil

	if other ~= nil then
		knock(other, from, 45)
		remote_tell:FireClient(other, `{rivet_rich(player.Name)}'s pebble hit you`)
	end
end, true, nil, 2))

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

local round: {any} = Round_Waiting
rivet_syncs[1] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)
local board: {any} = {}
rivet_syncs[2] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)
local summit: {any} = Summit_Empty
rivet_syncs[3] = rivet_sync(function() return summit end, function(v) remote_synced_summit:FireAllClients(rivet_pack.synced_summit(v)) end, function(p, v) remote_synced_summit:FireClient(p, rivet_pack.synced_summit(v)) end)

@native local function row_of(player)
	local _32 = board
	local _33 = nil

	for _, row: {any} in _32 do
		if row.name == player.Name then
			_33 = row
			break
		end
	end

	return _33
end

local _34 = rivet_thread("`entered` at round.rivet:28", function(player)
	table.insert(board, {name = player.Name, points = 0})
	rivet_synced(2)
end, true)

Players_entered(Players, _34, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:32", @native function(player)
	do
		local _35 = board
		local _36 = 0

		for _37 = 1, #_35 do
			local row = _35[_37]

			if row.name ~= player.Name then
				_36 += 1
				_35[_36] = row
			end
		end

		for _37 = #_35, _36 + 1, -1 do
			_35[_37] = nil
		end
	end

	rivet_synced(2)
end, true))

local function score(crown)
	local _38 = BasePart_players(crown)
	local _39 = table.create(#_38)

	for _40, player in _38 do
		_39[_40] = player.Name
	end

	local names: {any} = _39
	summit = summit_of(names)
	rivet_synced(3)
	crown.Color = colour_of(summit)

	if #names == 1 then
		local _42 = board
		local _43 = nil

		for _, row: {any} in _42 do
			if row.name == (names[1] or rivet_past_end(names, 1)) then
				_43 = row
				break
			end
		end

		local _41 = _43

		if _41 == nil then
			return
		end

		local row: {any} = _41
		row.points += 1
		rivet_synced(2)
	end
end

function colour_of(summit: {any})
	local _44 = summit[1]

	if _44 == "Empty" then
		return CROWN_EMPTY
	elseif _44 == "Held" then
		return CROWN_HELD
	else
		return CROWN_FOUGHT
	end
end

@native local function leader()
	local top: {any}? = nil

	for _, row: {any} in board do
		local _45 = row.points
		local _47
		local it______: {any}? = top

		if it______ ~= nil then
			_47 = it______.points
		else
			_47 = nil
		end

		local _46 = _47

		if _46 == nil then
			_46 = 0
		end

		if _45 > _46 then
			top = row
		end
	end

	return top
end

@native local function begin_round()
	round = {"Playing", workspace:GetServerTimeNow() + 120}
	rivet_synced(1)
	summit = Summit_Empty
	rivet_synced(3)

	for _, row: {any} in board do
		row.points = 0
		rivet_synced(2)
	end

	for i: number, player in Players_playing(Players) do
		put(player, start_of(i))
	end
end

@native local function end_round()
	local top: {any}? = leader()
	round = {"Over", if top ~= nil then top.name else nil, workspace:GetServerTimeNow() + 8}
	rivet_synced(1)

	for _, player in Players_playing(Players) do
		local row: {any} = row_of(player)

		if row == nil then
			continue
		end

		local won: boolean = row.name == (if top ~= nil then top.name else nil)
		reward(player, row.points, won)

		if won then
			remote_tell:FireClient(player, `You hold the hill! {row.points} points`)
		else
			local name: string? = if top ~= nil then top.name else nil

			if name ~= nil then
				remote_tell:FireClient(player, `{rivet_rich(name)} holds the hill`)
			end
		end
	end
end

local function rounds(crown)
	task.spawn(rivet_thread("`spawn` at round.rivet:103", @native function()
		while true do
			wait_for_players(1)
			begin_round()
			local ends: number = workspace:GetServerTimeNow() + 120

			while true do
				local _48 = workspace:GetServerTimeNow() < ends

				if _48 then
					local _50
					local it__________: {any}? = leader()

					if it__________ ~= nil then
						_50 = it__________.points
					else
						_50 = nil
					end

					local _49 = _50

					if _49 == nil then
						_49 = 0
					end

					_48 = _49 < 30
				end

				if not _48 then break end
				task.wait(1)
				score(crown)
			end

			end_round()
			task.wait(8)
		end
	end))
end

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _51 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _51 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _51
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _52 = math.floor(math.max(seconds, 0) + 1e-6)
	if _52 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_52)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _53 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _53 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_53 / scale, places)
end

local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

rounds(build_hill())
rivet_saved_start({Champion})

return {
	["rules"] = {
		summit_of = summit_of,
		start_of = start_of,
		springs = springs,
		throw_from = throw_from,
		Summit = {
			text = Summit_text,
		},
	},
	["champion"] = {
		reward = reward,
	},
	["hill"] = {
		build_hill = build_hill,
		put = put,
	},
	["moves"] = {},
	["round"] = {
		row_of = row_of,
		score = score,
		leader = leader,
		rounds = rounds,
	},
}
