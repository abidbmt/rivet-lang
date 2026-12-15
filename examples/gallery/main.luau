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
	local map, files, shift = "1 0 2159 739 2167 0 2168 17 2169 18 2170 19 2171 20 2173 23 2174 24 2176 26 2177 27 2180 30 2182 32 2183 33 2187 38 2188 39 2189 40 2192 43 2193 44 2195 46 2196 47 2197 48 2198 49 2203 55 2204 56 2207 57 2208 58 2211 61 2229 63 2230 64 2234 65 2235 66 2240 73 2241 74 2242 75 2245 78 2246 79 2248 81 2249 82 2250 83 2252 85 2256 89 2257 90 2260 93 2261 94 2262 95 2264 97 2269 103 2270 104 2271 105 2274 108 2275 109 2276 110 2278 112 2279 113 2283 131 2285 133 2286 152 2287 153 2288 152 2290 201 2291 202 2292 203 2293 204 2294 205 2295 206 2296 207 2298 211 2299 212 2300 213 2303 216 2309 218 2312 219 2315 222 2316 223 2317 224 2319 226 2320 227 2323 230 2325 231 2326 232 2327 234 2328 232 2330 245 2331 246 2332 247 2333 249 2334 250 2335 251 2336 252 2337 253 2338 254 2339 255 2340 256 2341 257 2342 258 2343 260 2344 258 2346 281 2347 282 2348 283 2349 285 2350 286 2351 287 2352 288 2353 289 2354 290 2355 291 2356 292 2357 293 2358 294 2359 295 2360 296 2361 298 2363 316 2364 317 2367 320 2368 322 2370 328 2371 329 2374 332 2375 333 2376 334 2377 336 2378 334 2380 344 2381 345 2382 346 2384 348 2385 349 2391 350 2392 351 2394 353 2397 354 2398 355 2399 356 2400 358 2403 359 2405 361 2406 362 2410 366 2411 367 2412 368 2415 371 2416 372 2419 375 2420 376 2421 377 2422 378 2423 377 2425 382 2426 383 2427 384 2429 386 2430 387 2431 388 2433 390 2434 391 2435 392 2436 393 2437 394 2439 396 2440 397 2445 399 2446 400 2448 401 2451 402 2453 404 2454 405 2455 406 2456 407 2459 400 2463 413 2464 414 2465 415 2468 418 2471 419 2474 420 2477 421 2482 426 2485 427 2486 428 2487 429 2491 433 2492 434 2495 435 2501 443 2502 444 2505 447 2507 449 2508 450 2511 451 2512 452 2514 454 2515 455 2518 458 2519 459 2522 462 2523 463 2528 468 2531 473 2532 474 2533 475 2536 478 2537 480 2540 481 2541 482 2544 485 2550 486 2567 488 2568 489 2571 492 2572 493 2578 494 2579 495 2583 499 2584 527 2585 528 2586 530 2589 531 2591 533 2593 535 2594 536 2595 537 2600 542 2601 543 2604 546 2605 547 2606 548 2608 550 2609 551 2614 556 2615 557 2616 559 2618 579 2619 586 2622 587 2623 586 2624 588 2625 586 2626 579 2629 594 2632 595 2633 594 2634 596 2635 594 2636 597 2637 594 2638 579 2640 624 2641 625 2642 624 2644 636 2645 637 2646 636 2648 645 2649 646 2650 645 2652 650 2653 651 2655 653 2656 654 2657 655 2661 659 2662 655 2664 663 2665 664 2666 663 2668 668 2669 669 2670 668 2672 673 2673 674 2674 676 2677 677 2680 680 2681 681 2684 684 2685 681 2687 712 2688 713 2689 714 2690 715 2691 716 2692 717 2693 718 2694 719 2695 720 2696 721 2697 722 2698 723 2699 724 2700 725 2701 726 2703 739 2713 740 2725 743 2738 748 2739 749 2745 750 2748 753 2749 754 2755 755 2758 759 2759 760 2760 759 2762 764 2763 765 2769 766 2772 770 2773 771 2776 802 2778 803 2781 805 2782 806 2783 805 2785 809 2786 810 2790 811 2791 812 2792 813 2793 814 2794 815 2795 816 2796 817 2797 810 2799 820 2800 821 2801 822 2802 823 2803 824 2804 825 2805 826 2806 827 2807 828 2808 829 2809 830 2811 832 2812 833 2821 820 2822 836 2823 820 2825 839 2834 842 2835 843 2836 844 2838 846 2839 847 2843 848 2846 849 2852 854 2854 855 2858 859 2859 860 2865 861 2866 860 2867 862 2868 860 2882 859 2884 868 2885 869 2898 871 2899 872 2902 875 2903 876 2906 877 2909 880 2913 882 2915 883 2916 884 2917 885 2919 887 2920 888 2921 889 2923 891 2924 892 2926 894 2929 895 2930 896 2932 898 2933 899 2935 900 2936 901 2941 906 2947 915 2948 916 2949 917 2953 919 2955 920 2957 921 2958 922 2959 923 2961 925 2962 926 2964 927 2965 928 2972 937 2973 938 2974 939 2975 940 2979 942 2981 943 2983 944 2984 945 2985 947 2988 948 2991 949 2996 952 2999 954 3000 955 3002 956 3003 957 3013 966 3014 967 3030 966 3032 1023 3034 1027 3035 1028 3036 1029 3042 1031 3046 1040 3047 1041 3049 1043 3053 1044 3060 1045 3063 1046 3067 1050 3069 1043 3073 1053 3074 1043 3076 1058 3077 1059 3078 1060 3080 1062 3081 1063 3087 1064 3089 1066 3090 1067 3091 1068 3095 1072 3100 1073 3101 1072 3103 1116 3106 1119 3107 1120 3111 1122 3112 1123 3118 1127 3119 1128 3120 1130 3121 1131 3122 1132 3123 1133 3124 1134 3125 1135 3126 1136 3127 1137 3128 1138 3129 1141 3130 1142 3131 1143 3132 1144 3133 1145 3134 1146 3135 1147 3136 1148 3137 1149 3138 1152 3143 1154 3148 1156 3149 1157 3150 1158 3151 1159 3152 1160 3153 1161 3154 1162 3155 1163 3156 1164 3157 1167 3158 1156 3160 1170 3169 1174 3170 1175 3190 1176 3192 1178 3193 1179 3196 1182 3210 1179 3212 1185 3213 1186 3224 1185 3226 1190 3227 1191 3230 1192 3243 1194 3244 1195 3248 1199 3249 1195 3251 1203 3252 1204 3254 1205 3256 1207 3257 1208 3258 1209 3261 1212 3263 1213 3264 1212 3266 1216 3267 1217 3268 1218 3269 1219 3270 1220 3273 1223 3274 1224 3277 1226 3278 1227 3282 1232 3283 1233 3300 1235 3301 1236 3306 1241 3307 1242 3323 1243 3324 1244 3325 1245 3328 1251 3329 1252 3330 1254 3334 1256 3337 1257 3339 1258 3342 1259 3345 1261 3346 1262 3349 1264 3352 1265 3355 1264 3356 1257 3359 1269 3360 1271 3363 1272 3367 1276 3370 1277 3371 1278 3372 1279 3374 1281 3375 1282 3376 1283 3380 1286 3382 1288 3386 1292 3389 1293 3391 1295 3395 1300 3398 1304 3399 1305 3400 1306 3401 1307 3404 1311 3405 1312 3407 1314 3412 1315 3413 1314 3414 1316 3415 1314 3416 1317 3417 1314 3420 1320 3423 1323 3424 1324 3425 1325 3429 1329 3430 1330 3433 1331 3434 1330 3435 1332 3436 1330 3437 1329 3439 1336 3440 1337 3443 1338 3444 1337 3445 1339 3446 1337 3447 1336 3449 1387 3450 1388 3456 1389 3462 1390 3463 1391 3464 1392 3465 1393 3466 1395 3467 1397 3471 1398 3476 1399 3477 1400 3478 1401 3479 1402 3480 1403 3481 1404 3482 1398 3485 1407 3489 1408 3490 1409 3491 1410 3492 1411 3493 1412 3494 1413 3495 1407 3498 1416 3500 1417 3501 1418 3502 1419 3503 1420 3504 1421 3505 1422 3506 1423 3507 1416 3510 1426 3513 1427 3515 1428 3517 1430 3525 1431 3526 1432 3530 1435 3531 1436 3532 1437 3534 1439 3536 1440 3541 1441 3548 1397 3549 1446 3550 1447 3551 1448 3552 1449 3553 1450 3554 1451 3555 1452 3556 1453 3557 1454 3558 1455 3560 1457 3561 1458 3567 1459 3569 1460 3570 1461 3571 1462 3572 1463 3573 1464 3574 1465 3575 1466 3576 1459 3580 1458 3583 1446 3587 1472 3588 1473 3589 1474 3590 1475 3591 1476 3592 1477 3593 1478 3594 1479 3595 1473 3596 1472 3598 1484 3599 1485 3602 1486 3603 1488 3604 1489 3605 1490 3606 1491 3607 1492 3608 1493 3609 1494 3611 1495 3612 1496 3618 1497 3620 1498 3621 1499 3622 1500 3623 1501 3624 1502 3625 1503 3626 1504 3627 1497 3633 1488 3634 1497 3636 1511 3637 1512 3638 1513 3639 1514 3640 1515 3641 1516 3642 1517 3643 1518 3644 1519 3645 1520 3647 1521 3648 1522 3657 1512 3658 1522 3660 1526 3661 1527 3662 1526 3664 1536 3665 1537 3666 1538 3667 1539 3670 1540 3673 1543 3676 1540 3678 1548 3679 1549 3680 1550 3683 1549 3685 1554 3686 1555 3687 1554 3689 1677 3690 1678 3691 0", {"rivet/players.rivet", 0, "rivet/parts.rivet", 155, "rules.rivet", 555, "look.rivet", 711, "thieves.rivet", 726, "rivet/note.rivet", 772, "gems.rivet", 786, "rivet/hits.rivet", 1013, "guards.rivet", 1074, "hall.rivet", 1380, "rivet/time.rivet", 1524, "screen.rivet", 1556, "main.rivet", 1673}, debug.info(1, "l") - 16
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

local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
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

local function rivet_go(m: any, from: number, to: number, place: string, ...)
	if not m[from][to] then
		error(`{place} can't go from {m.names[from]} to {m.names[to]}: {m.ways[from]}`, 2)
	end
end

local rivet_goes_Watch = {
	names = { "Patrol", "Listen", "Chase", "Search" },
	ways = {
		"Patrol goes to Patrol, Listen or Chase",
		"Listen goes to Search or Chase",
		"Chase goes to Search or Patrol",
		"Search goes to Chase or Patrol",
	},
	{ [1] = true, [2] = true, [3] = true },
	{ [4] = true, [3] = true },
	{ [4] = true, [1] = true },
	{ [3] = true, [1] = true },
}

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

local rivet_states = setmetatable({}, { __mode = "k" })
local rivet_var_states = {}

local function rivet_state_life(holder: any, key: any): any
	local lives = if holder == nil then rivet_var_states else rivet_states[holder]

	if lives == nil then
		lives = {}
		rivet_states[holder] = lives
	end

	local life = lives[key]

	if life == nil then
		life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
		lives[key] = life
	end

	return life
end

local function rivet_went(holder: any, key: any)
	local lives = if holder == nil then rivet_var_states else rivet_states[holder]

	if lives ~= nil then
		local life = lives[key]

		if life ~= nil then
			lives[key] = nil
			rivet_life_end(life)
		end
	end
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
	rivet_set(), -- Haul.coins
	rivet_set(), -- Haul.gems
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

local Hold_Stand = table.freeze({"Stand"})
local Hold_Sold = table.freeze({"Sold"})
local Alarm_Quiet = table.freeze({"Quiet"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_synced_carried = Instance.new("RemoteEvent")
remote_synced_carried.Name = "synced_carried"
remote_synced_carried.Parent = rivet_remotes
local remote_synced_on_stands = Instance.new("RemoteEvent")
remote_synced_on_stands.Name = "synced_on_stands"
remote_synced_on_stands.Parent = rivet_remotes
local remote_synced_alarm = Instance.new("RemoteEvent")
remote_synced_alarm.Name = "synced_alarm"
remote_synced_alarm.Parent = rivet_remotes
local remote_input_Heist_grab = Instance.new("RemoteEvent")
remote_input_Heist_grab.Name = "input Heist.grab"
remote_input_Heist_grab.Parent = rivet_remotes
local remote_input_Heist_sneak = Instance.new("RemoteEvent")
remote_input_Heist_sneak.Name = "input Heist.sneak"
remote_input_Heist_sneak.Parent = rivet_remotes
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

	@native function rivet_pack.synced_carried(a1)
		local at = 0
		local m1, n2 = a1, 0

		for _ in m1 do
			n2 += 1
		end

		at = uint(out, at, n2)

		for k3, v4 in m1 do
			at = str(at, k3)
			at = str(at, v4)
		end

		return taken(at)
	end

	function rivet_pack.synced_on_stands(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.synced_alarm(a1)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, if c1 == "Quiet" then 0 else 1)
		at += 1

		if c1 == "Ringing" then
			buffer.writef64(out, at, a1[2])
			at += 8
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

local input_Heist = rivet_heard({
	{ "grab", "Bool", "presses", remote_input_Heist_grab, nil, 1 },
	{ "sneak", "Bool", "changes", remote_input_Heist_sneak, nil, 2, 3 },
})

rivet_said[1] = {"Heist.grab.Pressed", false}
rivet_said[2] = {"Heist.sneak.Pressed", false}
rivet_said[3] = {"Heist.sneak.Released", false}
rivet_said[4] = {"Heist.sneak.StateChanged", false, "v"}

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

local Haul = rivet_saved("Haul", function()
	return {coins = 0, gems = 0}
end, {
	{"coins", "int", nil},
	{"gems", "int", nil},
}, rivet_dirty)

Haul.remote = rivet_mirror_remote("Haul")
local greet, flat, player_of, stand, caught, show, wall, panel, lamp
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

	local body, _4, _5 = rivet_is_Character(player.Character, false)

	if body == nil then
		return nil
	end

	local body_Humanoid = _4

	if body_Humanoid.Health <= 0 then
		return nil
	end

	local root = _5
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

	for part, heard_: {any} in part_hearers do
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

		for _, h: {any} in heard_ do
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
			local run = c_h.heard

			if not c.through then
				c_h.inside[c.player] = stay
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
	local h_inside__: {any} = h.inside

	for player, stay in table.clone(h_inside__) do
		h_inside__[player] = nil
		rivet_life_end(stay)
	end

	local heard_: {any} = part_hearers[part]

	if heard_ == nil then
		return
	end

	do
		local _6 = 0

		for _7 = 1, #heard_ do
			local x = heard_[_7]

			if x ~= h then
				_6 += 1
				heard_[_6] = x
			end
		end

		for _7 = #heard_, _6 + 1, -1 do
			heard_[_7] = nil
		end
	end

	if #heard_ == 0 then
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

local function BasePart_entered(self, heard_, life)
	local h: {any} = {heard = heard_, inside = {}, live = true}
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

local START: vector = Vector3.new(0, 3, 54)
local HALL: vector = Vector3.new(120, 16, 80)
local FENCE: vector = Vector3.new(22, 3, 56)

local function Watch_speed(self: {any})
	local _8 = self[1]

	if _8 == "Patrol" or _8 == "Listen" or _8 == "Search" then
		return 9
	else
		return 17
	end
end

local function Watch_mark(self: {any})
	local _9 = self[1]

	if _9 == "Patrol" then
		return ""
	elseif _9 == "Listen" or _9 == "Search" then
		return "?"
	else
		return "!"
	end
end

local function kinds()
	return {{name = "Ruby", worth = 10, colour = Color3.fromRGB(230, 40, 70), stand = Vector3.new(-52, 0, -30)}, {name = "Sapphire", worth = 10, colour = Color3.fromRGB(50, 90, 240), stand = Vector3.new(0, 0, -32)}, {name = "Emerald", worth = 10, colour = Color3.fromRGB(40, 200, 110), stand = Vector3.new(52, 0, -30)}, {name = "Topaz", worth = 6, colour = Color3.fromRGB(255, 170, 40), stand = Vector3.new(-52, 0, 14)}, {name = "Amethyst", worth = 6, colour = Color3.fromRGB(160, 80, 230), stand = Vector3.new(52, 0, 14)}, {name = "Diamond", worth = 25, colour = Color3.fromRGB(220, 245, 255), stand = Vector3.new(0, 0, -6)}}
end

local function routes()
	return {{Vector3.new(-40, 0, 30), Vector3.new(-40, 0, -20), Vector3.new(-12, 0, -20), Vector3.new(-12, 0, 30)}, {Vector3.new(40, 0, 30), Vector3.new(12, 0, 30), Vector3.new(12, 0, -20), Vector3.new(40, 0, -20)}, {Vector3.new(-46, 0, -38), Vector3.new(46, 0, -38)}}
end

local function next_stop(stop: number, route: {any})
	return stop % rivet_nonzero(#route, "%") + 1
end

@native local function nearest_stop(route: {any}, at: vector)
	local best: number = 1

	for i: number, stop: vector in route do
		if vector.magnitude(flat(stop - at)) < vector.magnitude(flat((route[best] or rivet_past_end(route, best)) - at)) then
			best = i
		end
	end

	return best
end

@native local function inside(at: vector)
	return math.abs(at.X) < HALL.X / 2 and math.abs(at.Z) < HALL.Z / 2
end

@native function flat(v: vector)
	return Vector3.new(v.X, 0, v.Z)
end

local function in_view(from: vector, facing: vector, to: vector, reach: number)
	local way: vector = flat(to - from)
	local way_Magnitude: number = vector.magnitude(way)

	if way_Magnitude > reach then
		return false
	end

	if way_Magnitude < 0.01 then
		return true
	end

	return vector.dot(vector.normalize(way), vector.normalize(flat(facing))) >= math.cos(math.rad(55))
end

local FLOOR: Color3 = Color3.fromRGB(70, 52, 40)
local WALL: Color3 = Color3.fromRGB(196, 186, 168)
local PANEL_WALL: Color3 = Color3.fromRGB(120, 34, 40)
local FRAME: Color3 = Color3.fromRGB(196, 160, 60)
local STONE: Color3 = Color3.fromRGB(150, 146, 140)
local TERRACE: Color3 = Color3.fromRGB(90, 96, 104)
local UNIFORM: Color3 = Color3.fromRGB(30, 40, 78)
local SKIN: Color3 = Color3.fromRGB(230, 190, 150)
local LANTERN: Color3 = Color3.fromRGB(255, 226, 160)
local ALERT: Color3 = Color3.fromRGB(255, 70, 60)
local WARY: Color3 = Color3.fromRGB(255, 190, 60)
local PANEL: Color3 = Color3.fromRGB(24, 22, 30)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 226)
local DIM: Color3 = Color3.fromRGB(160, 154, 146)
local GOLD: Color3 = Color3.fromRGB(255, 206, 84)

Haul.loaded:Connect(rivet_thread("`on` at thieves.rivet:13", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _10 = Instance.new("Folder")
		_10.Name = "leaderstats"
		_10.Parent = rivet_player
		rivet_board = _10
	end

	do
		local _11 = Instance.new("IntValue")
		_11.Name = "Coins"

		local function _12()
			_11.Value = rivet_it.coins
		end

		rivet_follow(_11, _12, rivet_shows[5])
		_11.Parent = rivet_board
	end

	do
		local _13 = Instance.new("IntValue")
		_13.Name = "Gems"

		local function _14()
			_13.Value = rivet_it.gems
		end

		rivet_follow(_13, _14, rivet_shows[6])
		_13.Parent = rivet_board
	end
end, true))

input_Heist.sneak.Pressed:Connect(rivet_thread("`on` at thieves.rivet:22", function(player)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	rivet_child_sure(body, "Humanoid").WalkSpeed = 9
end, true, nil, 2))

input_Heist.sneak.Released:Connect(rivet_thread("`on` at thieves.rivet:27", function(player)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	rivet_child_sure(body, "Humanoid").WalkSpeed = 16
end, true, nil, 3))

@native local function sneaking(player)
	return input_Heist.of(player).sneak
end

local function put(player, at: vector)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	body:PivotTo(CFrame.new(at, at + Vector3.new(0, 0, -1)))
end

local function send_out(player)
	put(player, START)
end

local carried: {any} = {}
rivet_syncs[1] = rivet_sync(function() return carried end, function(v) remote_synced_carried:FireAllClients(rivet_pack.synced_carried(v)) end, function(p, v) remote_synced_carried:FireClient(p, rivet_pack.synced_carried(v)) end)
local on_stands: number = 6
rivet_syncs[2] = rivet_sync(function() return on_stands end, function(v) remote_synced_on_stands:FireAllClients(rivet_pack.synced_on_stands(v)) end, function(p, v) remote_synced_on_stands:FireClient(p, rivet_pack.synced_on_stands(v)) end)

@native local function on_stand(kind: {any})
	return CFrame.new(kind.stand + Vector3.new(0, 5, 0))
end

local function make(kind: {any})
	local kind_name: string = kind.name

	do
		local _15 = Instance.new("Part")
		_15.Name = kind_name .. " stand"
		_15.Size = Vector3.new(3, 4, 3)
		_15.CFrame = CFrame.new(kind.stand + Vector3.new(0, 2, 0))
		_15.Color = STONE
		_15.Material = Enum.Material.Marble
		_15.Anchored = true
		_15.Parent = workspace
	end

	local part = Instance.new("Part")
	part.Name = kind_name
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(1.6, 1.6, 1.6)
	part.CFrame = on_stand(kind)
	part.Color = kind.colour
	part.Material = Enum.Material.Glass
	part.Transparency = 0.15
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false

	do
		do
			local _16 = Instance.new("PointLight")
			_16.Color = kind.colour
			_16.Range = 10
			_16.Brightness = 2
			_16.Parent = part
		end
	end

	part.Parent = workspace
	return {kind = kind, part = part, hold = Hold_Stand}
end

local _17 = kinds()
local _18 = table.create(#_17)

for _19, kind: {any} in _17 do
	_18[_19] = make(kind)
end

local gems: {any} = _18

@native local function tally()
	local held: {any} = {}
	local standing: number = 0

	for _, gem: {any} in gems do
		local _20 = gem.hold
		local _21 = _20[1]

		if _21 == "Stand" then
			standing += 1
		elseif _21 == "Carried" then
			local by = _20[2]
			held[by.Name] = gem.kind.name
			rivet_synced(1)
		else
		end
	end

	carried = held
	rivet_synced(1)
	on_stands = standing
	rivet_synced(2)
end

local function carrying(player)
	local function _22(gem: {any})
		local _23 = gem.hold
		local _24 = _23[1]

		if _24 == "Carried" then
			local by = _23[2]
			return by == player
		else
			return false
		end
	end

	local _25 = _22
	local _26 = nil

	for _, _27 in gems do
		if _25(_27) then
			_26 = _27
			break
		end
	end

	return _26
end

input_Heist.grab.Pressed:Connect(rivet_thread("`on` at gems.rivet:82", @native function(player)
	local root
	local it_ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it_ ~= nil then
		root = rivet_child_sure(it_, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	if carrying(player) ~= nil then
		return
	end

	for _, gem: {any} in gems do
		local gem_part = gem.part

		if vector.magnitude(gem_part.Position - root.Position) > 7 then
			continue
		end

		local _28 = gem.hold
		local _29 = _28[1]

		if _29 == "Stand" or _29 == "Dropped" then
			gem.hold = {"Carried", player}
			rivet_went(gem, "hold")
			gem_part.Transparency = 0.15
			remote_tell:FireClient(player, `You took the {rivet_rich(gem.kind.name)}: bring it to the fence, outside`)
			tally()

			rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at gems.rivet:101", @native function()
				local body = rivet_as_kids(player.Character, rivet_kids_Character, false)
				local alive: boolean = body ~= nil and rivet_child_sure(body or error("`body` is nil"), "Humanoid").Health > 0

				if alive then
					gem.part.CFrame = CFrame.new(rivet_child_sure(body or error("`body` is nil"), "HumanoidRootPart").Position + Vector3.new(0, 3.5, 0))
				else
					local gem_part_ = gem.part
					gem.hold = {"Dropped", gem_part_.Position}
					rivet_went(gem, "hold")
					gem_part_.CFrame = CFrame.new(gem_part_.Position - Vector3.new(0, 3, 0))
					tally()

					rivet_tie(task.delay(12, rivet_thread("`after` at gems.rivet:112", function()
						gem.hold = Hold_Stand
						rivet_went(gem, "hold")
						gem.part.CFrame = on_stand(gem.kind)
						tally()
					end, true)), rivet_state_life(gem, "hold"))
				end
			end, true)), rivet_state_life(gem, "hold"))

			return
		else
		end
	end
end, true, nil, 1))

@native local function drop_from(player)
	for _, gem: {any} in gems do
		local _30 = gem.hold
		local _31 = _30[1]

		if _31 == "Carried" and _30[2] == player then
			local gem_part__ = gem.part
			local at: vector = gem_part__.Position - Vector3.new(0, 3, 0)
			gem.hold = {"Dropped", at}
			rivet_went(gem, "hold")
			gem_part__.CFrame = CFrame.new(at)
			remote_tell:FireClient(player, `You dropped the {rivet_rich(gem.kind.name)}`)
			tally()

			rivet_tie(task.delay(12, rivet_thread("`after` at gems.rivet:139", function()
				gem.hold = Hold_Stand
				rivet_went(gem, "hold")
				gem.part.CFrame = on_stand(gem.kind)
				tally()
			end, true)), rivet_state_life(gem, "hold"))
		else
		end
	end
end

local function sell_at(fence)
	local _32 = rivet_thread("`entered` at gems.rivet:152", @native function(player)
		for _, gem: {any} in gems do
			local _33 = gem.hold
			local _34 = _33[1]

			if _34 == "Carried" and _33[2] == player then
				gem.hold = Hold_Sold
				rivet_went(gem, "hold")
				local gem_part___ = gem.part
				gem_part___.Transparency = 1
				gem_part___.CFrame = on_stand(gem.kind)
				tally()
				local haul: {any}? = Haul.saves[player]

				if haul ~= nil then
					haul.coins += gem.kind.worth
					rivet_show(rivet_shows[5])
					rivet_dirty(Haul, haul)
					haul.gems += 1
					rivet_show(rivet_shows[6])
					rivet_dirty(Haul, haul)
				end

				local gem_kind: {any} = gem.kind
				remote_tell:FireClient(player, `The fence paid {gem_kind.worth} coins for the {rivet_rich(gem_kind.name)}`)

				rivet_tie(task.delay(25, rivet_thread("`after` at gems.rivet:168", function()
					gem.hold = Hold_Stand
					rivet_went(gem, "hold")
					gem.part.Transparency = 0.15
					tally()
				end, true)), rivet_state_life(gem, "hold"))
			else
			end
		end
	end, true)

	BasePart_entered(fence, _32, rivet_life(fence))
end

local function gem_named(name: string)
	local _36 = nil

	for _, gem: {any} in gems do
		if gem.kind.name == name then
			_36 = gem
			break
		end
	end

	local _35 = _36

	if _35 == nil then
		_35 = error("`gems.find(|gem| gem.kind.name == name)` is nil")
	end

	return _35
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
		local body, _37, _38 = rivet_is_Character(player.Character, false)

		if body == nil then
			continue
		end

		local distance: number = vector.magnitude(_38.Position - at)

		if distance <= reach and _37.Health > 0 and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
			away[player] = distance
		end
	end

	local function _39(a, b)
		return (away[a] or error("`away[a]` is nil")) < (away[b] or error("`away[b]` is nil"))
	end

	rivet_sort(near, _39)
	return near
end

local alarm: {any} = Alarm_Quiet
rivet_syncs[3] = rivet_sync(function() return alarm end, function(v) remote_synced_alarm:FireAllClients(rivet_pack.synced_alarm(v)) end, function(p, v) remote_synced_alarm:FireClient(p, rivet_pack.synced_alarm(v)) end)

local function ring()
	alarm = {"Ringing", workspace:GetServerTimeNow() + 10}
	rivet_synced(3)
	rivet_went(nil, 394)

	rivet_tie(task.delay(10, rivet_thread("`after` at guards.rivet:48", function()
		alarm = Alarm_Quiet
		rivet_synced(3)
		rivet_went(nil, 394)
	end, true)), rivet_state_life(nil, 394))
end

local function make_(route: {any})
	local at: vector = (route[1] or rivet_past_end(route, 1)) + Vector3.new(0, 2.5, 0)
	local body = Instance.new("Part")
	body.Name = "Guard"
	body.Size = Vector3.new(2.4, 5, 1.4)
	body.CFrame = CFrame.new(at)
	body.Color = UNIFORM
	body.Material = Enum.Material.Fabric
	body.Anchored = true
	body.CanCollide = false
	body.Parent = workspace
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(1.6, 1.6, 1.6)
	head.CFrame = CFrame.new(at + Vector3.new(0, 3.3, 0))
	head.Color = SKIN
	head.Anchored = true
	head.CanCollide = false
	head.Parent = body
	local lantern = Instance.new("PointLight")
	lantern.Color = LANTERN
	lantern.Range = 34
	lantern.Brightness = 2
	lantern.Parent = body
	local board = Instance.new("BillboardGui")
	board.Size = UDim2.new(0, 40, 0, 40)
	board.StudsOffset = Vector3.new(0, 3, 0)
	board.MaxDistance = 90
	board.Parent = head
	local sign = Instance.new("TextLabel")
	sign.Text = ""
	sign.Size = UDim2.new(1, 0, 1, 0)
	sign.BackgroundTransparency = 1
	sign.TextColor3 = WARY
	sign.TextStrokeTransparency = 0.2
	sign.TextScaled = true
	sign.Font = Enum.Font.BuilderSansBold
	sign.Parent = board
	return {route = route, body = body, head = head, lantern = lantern, sign = sign, watch = "Patrol", watch_1 = 1, facing = Vector3.new(0, 0, -1), seen = workspace:GetServerTimeNow(), last = Vector3.new(0, 0, 0)}
end

local _40 = routes()
local _41 = table.create(#_40)

for _42, route: {any} in _40 do
	_41[_42] = make_(route)
end

local guards: {any} = _41

local function sight_of(guard: {any}, player)
	local at: vector
	local it___
	local it__ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it__ ~= nil then
		it___ = rivet_child_sure(it__, "HumanoidRootPart")
	else
		it___ = nil
	end

	if it___ ~= nil then
		at = it___.Position
	else
		at = nil
	end

	if at == nil then
		return nil
	end

	local reach: number = if sneaking(player) then 16 else 34

	if not inside(at) or not in_view(guard.body.Position, guard.facing, at, reach) then
		return nil
	end

	local _43
	local it____: {any}? = ray(guard.head.Position, at, {guard.body})

	if it____ ~= nil then
		_43 = it____.player
	else
		_43 = nil
	end

	if _43 == player then
		return at
	else
		return nil
	end
end

local function spotted(guard: {any})
	local _44 = Players_playing(Players)
	local _45 = nil

	for _, player in _44 do
		if sight_of(guard, player) ~= nil then
			_45 = player
			break
		end
	end

	return _45
end

@native local function heard(guard: {any})
	local guard_body = guard.body

	for _, player in Players_playing(Players) do
		local root
		local it_____ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it_____ ~= nil then
			root = rivet_child_sure(it_____, "HumanoidRootPart")
		else
			root = nil
		end

		if root == nil then
			continue
		end

		if not sneaking(player) and inside(root.Position) and vector.magnitude(flat(root.Position - guard_body.Position)) <= 15 then
			return root.Position
		end
	end

	return nil
end

local function walk(guard: {any}, to: vector, speed: number, dt: number)
	local guard_body_ = guard.body
	local way: vector = flat(to - guard_body_.Position)
	local step_: number = speed * dt

	if vector.magnitude(way) <= step_ then
		stand(guard, Vector3.new(to.X, 0, to.Z), guard.facing)
		return true
	end

	local way_Unit: vector = vector.normalize(way)
	stand(guard, flat(guard_body_.Position) + way_Unit * step_, way_Unit)
	return false
end

function stand(guard: {any}, at: vector, facing: vector)
	local foot: vector = at + Vector3.new(0, 2.5, 0)
	guard.facing = facing
	guard.body.CFrame = CFrame.lookAt(foot, foot + facing)
	guard.head.CFrame = CFrame.new(foot + Vector3.new(0, 3.3, 0))
end

local function face(guard: {any}, to: vector)
	local guard_body__ = guard.body
	local way: vector = flat(to - guard_body__.Position)

	if vector.magnitude(way) > 0.1 then
		stand(guard, flat(guard_body__.Position), vector.normalize(way))
	end
end

local function search(guard: {any}, at: vector)
	local _46
	local _47 = guard.watch

	if _47 == "Patrol" then
		_46 = 1
	elseif _47 == "Listen" then
		_46 = 2
	elseif _47 == "Chase" then
		_46 = 3
	else
		_46 = 4
	end

	rivet_go(rivet_goes_Watch, _46, 4, "guard.watch")
	guard.watch, guard.watch_1 = "Search", at
	rivet_went(guard, "watch")

	rivet_tie(task.delay(6, rivet_thread("`after` at guards.rivet:161", function()
		guard.watch, guard.watch_1 = "Patrol", nearest_stop(guard.route, guard.body.Position)
		rivet_went(guard, "watch")
	end, true)), rivet_state_life(guard, "watch"))
end

local function chase(guard: {any}, thief)
	local _48
	local _49 = guard.watch

	if _49 == "Patrol" then
		_48 = 1
	elseif _49 == "Listen" then
		_48 = 2
	elseif _49 == "Chase" then
		_48 = 3
	else
		_48 = 4
	end

	rivet_go(rivet_goes_Watch, _48, 3, "guard.watch")
	guard.watch, guard.watch_1 = "Chase", thief
	rivet_went(guard, "watch")
	guard.seen = workspace:GetServerTimeNow()
	guard.last = sight_of(guard, thief) or guard.body.Position
	ring()
end

local function step(guard: {any}, dt: number)
	local speed: number = Watch_speed({guard.watch, guard.watch_1}) * (if alarm == Alarm_Quiet then 1 else 1.3)
	local _50 = guard.watch

	if _50 == "Patrol" then
		local stop = guard.watch_1
		local thief = spotted(guard)

		if thief ~= nil then
			chase(guard, thief)
		else
			local at: vector? = heard(guard)

			if at ~= nil then
				guard.watch, guard.watch_1 = "Listen", at
				rivet_went(guard, "watch")

				rivet_tie(task.delay(2, rivet_thread("`after` at guards.rivet:187", function()
					search(guard, at)
				end, true)), rivet_state_life(guard, "watch"))
			else
				local guard_route: {any} = guard.route

				if walk(guard, guard_route[stop] or rivet_past_end(guard_route, stop), speed, dt) then
					guard.watch, guard.watch_1 = "Patrol", next_stop(stop, guard_route)
					rivet_went(guard, "watch")
				end
			end
		end
	elseif _50 == "Listen" then
		local at = guard.watch_1
		face(guard, at)
		local thief = spotted(guard)

		if thief ~= nil then
			chase(guard, thief)
		end
	elseif _50 == "Chase" then
		local thief = guard.watch_1
		local at: vector? = sight_of(guard, thief)

		if at ~= nil then
			guard.seen = workspace:GetServerTimeNow()
			guard.last = at
			walk(guard, at, speed, dt)

			if vector.magnitude(flat(at - guard.body.Position)) <= 4.5 then
				caught(thief)
				guard.watch, guard.watch_1 = "Patrol", nearest_stop(guard.route, guard.body.Position)
				rivet_went(guard, "watch")
			end
		elseif workspace:GetServerTimeNow() - guard.seen > 1.5 then
			search(guard, guard.last)
		else
			walk(guard, guard.last, speed, dt)
		end
	else
		local at = guard.watch_1
		local thief = spotted(guard)

		if thief ~= nil then
			chase(guard, thief)
		else
			walk(guard, at, speed, dt)
		end
	end

	show(guard)
end

function caught(thief)
	drop_from(thief)
	send_out(thief)
	remote_tell:FireClient(thief, "A guard caught you and put you out")
end

function show(guard: {any})
	local guard_sign = guard.sign
	guard_sign.Text = Watch_mark({guard.watch, guard.watch_1})
	local guard_lantern = guard.lantern
	local _51
	local _52 = guard.watch

	if _52 == "Patrol" then
		_51 = LANTERN
	elseif _52 == "Listen" or _52 == "Search" then
		_51 = WARY
	else
		_51 = ALERT
	end

	guard_lantern.Color = _51
	guard_sign.TextColor3 = guard_lantern.Color
end

RunService.Heartbeat:Connect(rivet_thread("`on` at guards.rivet:249", @native function(dt: number)
	for _, guard: {any} in guards do
		step(guard, dt)
	end
end, true))

local function listening(guard: {any})
	local _53 = guard.watch

	if _53 == "Listen" then
		return true
	else
		return false
	end
end

local function searching(guard: {any})
	local _54 = guard.watch

	if _54 == "Search" then
		return true
	else
		return false
	end
end

local function build_hall()
	local it______ = workspace:FindFirstChild("Baseplate")

	if it______ ~= nil then
		it______:Destroy()
	end

	local it_______ = workspace:FindFirstChild("SpawnLocation")

	if it_______ ~= nil then
		it_______:Destroy()
	end

	Lighting.ClockTime = 0
	Lighting.Brightness = 0.6
	Lighting.Ambient = Color3.fromRGB(40, 40, 60)
	Lighting.OutdoorAmbient = Color3.fromRGB(50, 50, 74)
	local half: vector = HALL / 2
	local hall = Instance.new("Model")
	hall.Name = "Gallery"

	do
		local HALL_X: number = HALL.X
		local HALL_Z: number = HALL.Z

		do
			local _55 = Instance.new("Part")
			_55.Name = "Floor"
			_55.Size = Vector3.new(HALL_X, 2, HALL_Z)
			_55.CFrame = CFrame.new(0, -1, 0)
			_55.Color = FLOOR
			_55.Material = Enum.Material.WoodPlanks
			_55.Anchored = true
			_55.Parent = hall
		end

		local half_Z: number = half.Z

		do
			local _56 = Instance.new("Part")
			_56.Name = "Terrace"
			_56.Size = Vector3.new(60, 2, 28)
			_56.CFrame = CFrame.new(0, -1, half_Z + 14)
			_56.Color = TERRACE
			_56.Material = Enum.Material.Slate
			_56.Anchored = true
			_56.Parent = hall
		end

		do
			local _57 = Instance.new("SpawnLocation")
			_57.Name = "Start"
			_57.Size = Vector3.new(10, 1, 6)
			_57.CFrame = CFrame.new(START + Vector3.new(0, -2.5, 4))
			_57.Color = TERRACE
			_57.Material = Enum.Material.Slate
			_57.Anchored = true
			_57.Neutral = true
			_57.Parent = hall
		end

		local HALL_Y: number = HALL.Y
		local half_Y: number = half.Y
		wall(Vector3.new(HALL_X + 4, HALL_Y, 2), Vector3.new(0, half_Y, -half_Z - 1)).Parent = hall
		local half_X: number = half.X
		wall(Vector3.new(2, HALL_Y, HALL_Z), Vector3.new(-half_X - 1, half_Y, 0)).Parent = hall
		wall(Vector3.new(2, HALL_Y, HALL_Z), Vector3.new(half_X + 1, half_Y, 0)).Parent = hall

		do
			local half_X_: number = half.X
			local HALL: vector = HALL
			local HALL_Y_: number = HALL.Y
			local half_Y_: number = half.Y
			local half_Z_: number = half.Z

			for _, side: number in {-1, 1} do
				local wide: number = half_X_ - 6 + 2
				wall(Vector3.new(wide, HALL_Y_, 2), Vector3.new(side * (6 + wide / 2), half_Y_, half_Z_ + 1)).Parent = hall
			end
		end

		panel(Vector3.new(1.2, 10, 20), Vector3.new(-26, 5, 2)).Parent = hall
		panel(Vector3.new(1.2, 10, 20), Vector3.new(26, 5, 2)).Parent = hall
		panel(Vector3.new(16, 10, 1.2), Vector3.new(0, 5, 14)).Parent = hall

		do
			for _, x: number in {-45, -15, 15, 45} do
				do
					local HALL: vector = HALL
					local HALL_Y__: number = HALL.Y

					for _, z: number in {-25, 25} do
						lamp(Vector3.new(x, HALL_Y__ - 1, z)).Parent = hall
					end
				end
			end
		end
	end

	hall.Parent = workspace
	local part_ = Instance.new("Part")
	part_.Name = "Fence"
	part_.Size = Vector3.new(16, 8, 8)
	part_.CFrame = CFrame.new(FENCE)
	part_.Color = LANTERN
	part_.Material = Enum.Material.ForceField
	part_.Transparency = 0.7
	part_.Anchored = true
	part_.CanCollide = false
	part_.CanQuery = false

	do
		local billboardgui = Instance.new("BillboardGui")
		billboardgui.Size = UDim2.new(0, 220, 0, 40)
		billboardgui.StudsOffset = Vector3.new(0, 5, 0)
		billboardgui.MaxDistance = 120

		do
			do
				local _58 = Instance.new("TextLabel")
				_58.Text = "Bring gems here"
				_58.Size = UDim2.new(1, 0, 1, 0)
				_58.BackgroundTransparency = 1
				_58.TextColor3 = LANTERN
				_58.TextStrokeTransparency = 0.3
				_58.TextScaled = true
				_58.Font = Enum.Font.BuilderSansBold
				_58.Parent = billboardgui
			end
		end

		billboardgui.Parent = part_
	end

	part_.Parent = hall
	return part_
end

function wall(size: vector, at: vector)
	local _59 = Instance.new("Part")
	_59.Name = "Wall"
	_59.Size = size
	_59.CFrame = CFrame.new(at)
	_59.Color = WALL
	_59.Material = Enum.Material.Plaster
	_59.Anchored = true
	return _59
end

function panel(size: vector, at: vector)
	local size_X: number = size.X
	local size_Z: number = size.Z
	local across: vector = if size_X > size_Z then Vector3.new(0, 0, 1) else Vector3.new(1, 0, 0)
	local thick: number = math.min(size_X, size_Z)
	local part__ = Instance.new("Part")
	part__.Name = "Panel"
	part__.Size = size
	part__.CFrame = CFrame.new(at)
	part__.Color = PANEL_WALL
	part__.Material = Enum.Material.Fabric
	part__.Anchored = true

	do
		do
			local size_X_: number = size.X
			local size_Z_: number = size.Z
			local FRAME: Color3 = FRAME

			for _, side: number in {-1, 1} do
				do
					local _60 = Instance.new("Part")
					_60.Name = "Painting"
					_60.Size = if size_X_ > size_Z_ then Vector3.new(size_X_ * 0.6, 4, 0.2) else Vector3.new(0.2, 4, size_Z_ * 0.6)
					_60.CFrame = CFrame.new(at + across * side * (thick / 2 + 0.1) + Vector3.new(0, 1, 0))
					_60.Color = FRAME
					_60.Material = Enum.Material.Wood
					_60.Anchored = true
					_60.CanQuery = false
					_60.Parent = part__
				end
			end
		end
	end

	return part__
end

function lamp(at: vector)
	local part___ = Instance.new("Part")
	part___.Name = "Lamp"
	part___.Size = Vector3.new(1, 0.4, 1)
	part___.CFrame = CFrame.new(at)
	part___.Color = LANTERN
	part___.Material = Enum.Material.Neon
	part___.Anchored = true
	part___.CanCollide = false
	part___.CanQuery = false

	do
		do
			local _61 = Instance.new("PointLight")
			_61.Color = LANTERN
			_61.Range = 26
			_61.Brightness = 0.6
			_61.Parent = part___
		end
	end

	return part___
end

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _62 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _62 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _62
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _63 = math.floor(math.max(seconds, 0) + 1e-6)
	if _63 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_63)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _64 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _64 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_64 / scale, places)
end

local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

local fence = build_hall()
sell_at(fence)
rivet_saved_start({Haul})

return {
	["rules"] = {
		kinds = kinds,
		routes = routes,
		next_stop = next_stop,
		nearest_stop = nearest_stop,
		inside = inside,
		flat = flat,
		in_view = in_view,
		Watch = {
			speed = Watch_speed,
			mark = Watch_mark,
		},
	},
	["thieves"] = {
		sneaking = sneaking,
		put = put,
		send_out = send_out,
	},
	["gems"] = {
		carrying = carrying,
		drop_from = drop_from,
		sell_at = sell_at,
	},
	["guards"] = {},
	["hall"] = {
		build_hall = build_hall,
	},
}
