--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local Teams = game:GetService("Teams")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1978 741 1993 0 2079 456 2083 0 2085 575 2093 764 2105 801 2117 3 2118 8 2119 9 2120 8 2121 10 2122 8 2123 3 2125 15 2126 22 2127 23 2128 22 2129 24 2130 22 2131 25 2132 22 2133 26 2134 22 2135 15 2138 31 2139 32 2140 31 2141 33 2142 31 2143 34 2144 31 2145 35 2146 31 2147 15 2150 40 2151 41 2152 40 2153 42 2154 40 2155 43 2156 40 2157 44 2158 40 2159 15 2162 49 2163 15 2165 53 2166 60 2167 61 2168 60 2169 62 2170 60 2171 63 2172 60 2173 64 2174 60 2175 53 2178 70 2179 71 2180 70 2181 72 2182 70 2183 73 2184 70 2185 74 2186 70 2187 53 2190 79 2191 80 2192 79 2193 81 2194 79 2195 82 2196 79 2197 83 2198 79 2199 53 2202 88 2203 53 2205 126 2206 127 2207 128 2208 129 2211 131 2212 132 2217 135 2218 136 2221 135 2223 140 2224 141 2225 142 2228 145 2231 142 2233 149 2234 150 2235 149 2237 154 2238 155 2239 156 2240 157 2241 158 2246 162 2247 163 2248 162 2250 166 2251 167 2252 166 2254 171 2255 172 2256 173 2258 174 2259 175 2260 176 2261 177 2262 176 2264 187 2265 188 2266 187 2268 201 2269 202 2274 206 2275 207 2276 208 2279 211 2280 212 2281 213 2285 217 2286 213 2288 221 2289 222 2290 223 2293 226 2294 227 2297 230 2298 227 2300 234 2301 235 2304 234 2306 238 2307 239 2308 238 2310 243 2311 244 2312 245 2315 248 2316 249 2319 252 2320 249 2322 255 2323 256 2324 255 2326 266 2327 267 2328 266 2330 389 2331 390 2332 391 2333 392 2334 393 2335 394 2336 395 2337 396 2338 397 2339 398 2341 400 2342 401 2343 402 2344 401 2345 403 2346 401 2347 400 2349 407 2350 408 2351 407 2353 412 2354 413 2355 414 2356 413 2357 415 2358 413 2359 416 2360 413 2361 417 2362 413 2363 412 2365 421 2366 422 2367 423 2368 422 2369 424 2370 422 2371 425 2372 422 2373 426 2374 422 2375 421 2377 434 2378 469 2379 470 2380 471 2381 472 2382 473 2383 476 2384 477 2385 478 2386 479 2387 480 2389 483 2390 484 2391 485 2392 484 2393 486 2394 484 2395 483 2397 490 2398 491 2399 490 2401 494 2402 495 2403 494 2405 498 2406 499 2408 501 2409 502 2419 503 2423 507 2424 503 2426 510 2427 511 2428 512 2429 513 2433 517 2434 513 2436 520 2437 521 2453 520 2455 524 2456 525 2458 527 2459 528 2460 529 2464 533 2465 529 2467 537 2468 538 2470 540 2472 541 2473 542 2474 543 2475 544 2476 545 2477 546 2479 547 2488 548 2489 549 2490 550 2491 551 2492 540 2494 554 2496 555 2497 556 2499 557 2508 558 2509 554 2512 562 2513 563 2516 564 2521 565 2523 566 2532 567 2533 563 2535 570 2538 573 2539 574 2540 575 2541 576 2542 577 2543 578 2544 579 2545 580 2546 581 2547 582 2548 583 2549 586 2552 589 2553 590 2554 591 2555 592 2556 593 2557 594 2558 595 2559 596 2560 597 2561 600 2564 603 2565 604 2567 605 2568 606 2569 607 2570 608 2571 609 2572 610 2573 611 2574 612 2575 604 2577 615 2579 616 2580 617 2581 618 2582 619 2583 620 2584 621 2585 622 2586 623 2587 624 2588 615 2590 627 2591 628 2592 629 2595 633 2596 634 2598 636 2600 637 2601 638 2602 639 2603 640 2604 641 2605 642 2606 643 2607 636 2609 646 2610 647 2612 648 2613 649 2614 650 2615 651 2616 652 2617 653 2618 654 2619 647 2622 658 2623 659 2624 661 2625 662 2626 663 2627 664 2628 665 2629 666 2630 667 2632 669 2633 670 2637 671 2639 672 2640 673 2641 674 2642 675 2643 676 2644 677 2645 678 2646 679 2647 671 2651 670 2654 661 2656 684 2658 685 2659 686 2660 687 2661 688 2662 689 2663 690 2664 691 2665 684 2668 696 2669 697 2670 698 2673 701 2674 702 2675 703 2676 704 2680 709 2681 710 2687 711 2690 715 2691 716 2693 718 2694 719 2695 720 2699 741 2709 742 2721 745 2734 761 2756 763 2762 764 2763 766 2766 767 2767 768 2768 769 2771 772 2772 774 2775 775 2776 776 2779 779 2781 780 2783 781 2784 782 2787 785 2788 787 2791 788 2792 789 2795 792 2797 793 2799 794 2801 795 2804 762 2807 798 2829 800 2835 801 2837 803 2838 804 2840 805 2841 806 2844 809 2845 811 2848 812 2849 813 2852 816 2854 817 2856 818 2858 819 2861 799 2864 823 2886 825 2892 827 2893 828 2894 829 2897 832 2901 824 2904 836 2905 838 2907 839 2909 840 2912 847 2914 848 2917 851 2918 852 2925 851 2927 890 2928 891 2934 892 2935 891 2937 896 2938 897 2940 899 2941 900 2947 902 2948 903 2951 906 2957 908 2958 909 2962 913 2963 909 2965 917 2966 918 2979 919 2985 920 2986 921 2987 923 2990 924 2993 927 2994 928 2997 931 2998 933 3001 934 3005 937 3006 938 3009 939 3013 942 3019 944 3022 945 3025 948 3026 949 3032 950 3035 951 3037 952 3040 955 3041 956 3044 957 3047 960 3048 961 3049 963 3052 964 3056 968 3057 969 3060 970 3063 973 3064 974 3065 976 3068 977 3071 980 3072 981 3073 982 3077 987 3078 988 3080 989 3084 991 3085 992 3087 994 3088 995 3089 996 3090 997 3093 1000 3096 1003 3097 1004 3098 1005 3102 1046 3103 1047 3104 1048 3105 1049 3106 1050 3108 1052 3109 1053 3110 1054 3111 1055 3116 1060 3117 1061 3118 1063 3119 1074 3122 1077 3123 1078 3124 1077 3126 1081 3127 1082 3128 1081 3130 1086 3131 1087 3132 1088 3133 1089 3137 1091 3138 1092 3139 1093 3140 1094 3142 1096 3143 1097 3148 1102 3149 1103 3150 1104 3152 1106 3153 1107 3158 1112 3159 1113 3160 1114 3162 1116 3163 1117 3168 1122 3169 1123 3179 1124 3182 1127 3202 1128 3204 1130 3205 1131 3210 1136 3211 1137 3212 1138 3214 1140 3215 1141 3218 1144 3221 1153 3222 1154 3223 1155 3224 1156 3228 1158 3229 1159 3230 1160 3231 1161 3234 1164 3235 1165 3239 1169 3240 1170 3241 1171 3242 1172 3245 1175 3246 1176 3250 1180 3251 1181 3252 1182 3253 1183 3256 1186 3257 1187 3261 1191 3262 1192 3272 1193 3275 1196 3295 1198 3296 1199 3297 1200 3298 1201 3301 1204 3303 1206 3304 1207 3305 1208 3308 1211 3313 1217 3314 1218 3315 1219 3316 1220 3319 1221 3320 1222 3322 1224 3323 1225 3325 1227 3329 1231 3346 1233 3347 1234 3348 1235 3351 1238 3352 1239 3353 1240 3357 1244 3358 1245 3359 1246 3362 1249 3364 1251 3365 1252 3366 1253 3370 1341 3372 1384 3373 1386 3374 1387 3377 1390 3383 1391 3389 1392 3395 1393 3408 1394 3409 1395 3415 1396 3416 1397 3418 1399 3419 1400 3422 1403 3424 1405 3425 1406 3428 1409 3430 1410 3431 1411 3433 1413 3434 1414 3435 1415 3438 1418 3443 1419 3447 1385 3463 1432 3464 1434 3465 1435 3468 1438 3474 1439 3480 1440 3486 1441 3499 1442 3501 1444 3502 1445 3505 1448 3507 1450 3508 1451 3511 1454 3512 1455 3514 1457 3515 1458 3517 1459 3519 1460 3521 1461 3525 1433 3537 1465 3538 1466 3539 1467 3540 1468 3543 1472 3544 1473 3545 1475 3546 1476 3547 1477 3548 1478 3549 1479 3550 1480 3551 1481 3552 1482 3553 1483 3554 1484 3555 1485 3556 1486 3558 1489 3565 1491 3566 1492 3570 1497 3571 1498 3572 1499 3582 1500 3585 1503 3591 1505 3592 1506 3593 1507 3597 1511 3600 1515 3601 1516 3602 1517 3603 1519 3604 1520 3605 1521 3606 1522 3607 1523 3608 1524 3609 1525 3611 1527 3612 1528 3614 1529 3615 1530 3616 1531 3617 1532 3618 1533 3619 1534 3620 1535 3621 1536 3622 1528 3626 1519 3627 1540 3629 1542 3630 1543 3632 1545 3633 1546 3634 1547 3635 1548 3641 1549 3642 1550 3645 1553 3649 1558 3650 1559 3651 1560 3653 1562 3654 1563 3664 1564 3667 1567 3687 1568 3689 1570 3690 1571 3691 1572 3695 1576 3696 1572 3698 1579 3699 1580 3700 1581 3704 1631 3706 1632 3708 1633 3711 1653 3733 1655 3739 1657 3740 1658 3741 1659 3745 1654 3748 1663 3749 1665 3755 1667 3756 1668 3757 1669 3761 1664 3773 1673 3774 1675 3780 1677 3781 1678 3782 1679 3786 1674 3801 1683 3803 1685 3804 1686 3806 1688 3807 1689 3817 1690 3821 1694 3822 1690 3824 1697 3825 1698 3827 1700 3828 1701 3838 1702 3842 1706 3843 1702 3845 1709 3846 1710 3848 1712 3849 1713 3855 1714 3861 1716 3866 1726 3867 1716 3869 1729 3870 1730 3871 1731 3873 1733 3874 1734 3876 1736 3877 1737 3878 1738 3882 1742 3883 1738 3885 1746 3886 1747 3887 1748 3893 1749 3894 1750 3895 1751 3896 1752 3899 1753 3903 1757 3904 1758 3906 1759 3907 1760 3908 1761 3909 1762 3912 1764 3913 1765 3926 1766 3932 1767 3933 1768 3936 1770 3937 1771 3941 1773 3945 1776 3946 1784 3950 1788 3951 1789 3952 1790 3953 1791 3954 1792 3955 1793 3957 1794 3958 1795 3960 1796 3964 1798 3965 1799 3968 1802 3969 1803 3972 1806 3973 1807 3974 1808 3975 1809 3976 1810 3977 1811 3978 1812 3981 1815 3982 1816 3983 1817 3985 1818 3986 1819 3988 1820 3991 1822 3992 1823 3993 1824 3995 1826 3996 1827 3999 1830 4001 1832 4002 1833 4007 1837 4008 1838 4013 1845 4014 1846 4015 1847 4016 1848 4018 1849 4020 1850 4022 1851 4024 1852 4029 2065 4030 2066 4031 2067 4032 2068 4035 2069 4038 2072 4041 2074 4042 2072 4044 2083 4045 2084 4046 2085 4049 2084 4051 2089 4052 2090 4053 2089 4055 2675 4057 2677 4058 2678 4061 0", {"rules.rivet", 0, "look.rivet", 386, "arena.rivet", 428, "rivet/note.rivet", 722, "fighter.rivet", 736, "combat.rivet", 841, "rivet/round.rivet", 990, "shots.rivet", 1007, "weapons.rivet", 1333, "round.rivet", 1583, "shop.rivet", 1854, "rivet/time.rivet", 2062, "screen.rivet", 2091, "main.rivet", 2671}, debug.info(1, "l") - 12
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

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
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
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	rivet_set(), -- Fighter.kills
	false,
	rivet_set(), -- Fighter.wins
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	rivet_set(), -- Beacon.hp
	rivet_set(), -- Relay.side
	rivet_set(), -- Relay.hp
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

local function rivet_watch_tag(tag: string, class: string, attribute: string?, set: any)
	local seen = setmetatable({}, { __mode = "k" })

	local function watch(i: Instance)
		if not i:IsA(class) then
			return
		end

		if attribute == nil then
			rivet_show(set)
		elseif not seen[i] then
			seen[i] = true

			i:GetAttributeChangedSignal(attribute):Connect(function()
				rivet_show(set)
			end)
		end
	end

	rivet_tags:GetInstanceAddedSignal(tag):Connect(watch)

	if attribute == nil then
		rivet_tags:GetInstanceRemovedSignal(tag):Connect(watch)
	else
		for _, i in rivet_tags:GetTagged(tag) do
			watch(i)
		end
	end
end

rivet_watch_tag("Beacon", "BasePart", "hp", rivet_shows[31])
rivet_watch_tag("Relay", "BasePart", "side", rivet_shows[32])
rivet_watch_tag("Relay", "BasePart", "hp", rivet_shows[33])
local rivet_names_Side = {"Red", "Blue"}

local function rivet_Beacon_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Beacon_hp(i: Instance): any
	local v = i:GetAttribute("hp")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1000
end

local function rivet_Relay_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Relay_hp(i: Instance): any
	local v = i:GetAttribute("hp")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 300
end

local function rivet_Turret_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Turret_hp(i: Instance): any
	local v = i:GetAttribute("hp")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 80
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
local remote_buy_weapon = Instance.new("RemoteEvent")
remote_buy_weapon.Name = "buy_weapon"
remote_buy_weapon.Parent = rivet_remotes
local remote_buy_ability = Instance.new("RemoteEvent")
remote_buy_ability.Name = "buy_ability"
remote_buy_ability.Parent = rivet_remotes
local remote_hold = Instance.new("RemoteEvent")
remote_hold.Name = "hold"
remote_hold.Parent = rivet_remotes
local remote_fell = Instance.new("RemoteEvent")
remote_fell.Name = "fell"
remote_fell.Parent = rivet_remotes
local remote_shots_flew = Instance.new("RemoteEvent")
remote_shots_flew.Name = "shots_flew"
remote_shots_flew.Parent = rivet_remotes
local remote_shots_landed = Instance.new("RemoteEvent")
remote_shots_landed.Name = "shots_landed"
remote_shots_landed.Parent = rivet_remotes
local remote_fired = Instance.new("RemoteEvent")
remote_fired.Name = "fired"
remote_fired.Parent = rivet_remotes
local remote_ability_used = Instance.new("RemoteEvent")
remote_ability_used.Name = "ability_used"
remote_ability_used.Parent = rivet_remotes
local remote_ring = Instance.new("RemoteEvent")
remote_ring.Name = "ring"
remote_ring.Parent = rivet_remotes
local remote_fire = Instance.new("RemoteEvent")
remote_fire.Name = "fire"
remote_fire.Parent = rivet_remotes
local remote_use_ability = Instance.new("RemoteEvent")
remote_use_ability.Name = "use_ability"
remote_use_ability.Parent = rivet_remotes
local remote_show_side = Instance.new("RemoteEvent")
remote_show_side.Name = "show_side"
remote_show_side.Parent = rivet_remotes
local remote_show_lobby = Instance.new("RemoteEvent")
remote_show_lobby.Name = "show_lobby"
remote_show_lobby.Parent = rivet_remotes
local remote_show_pick = Instance.new("RemoteEvent")
remote_show_pick.Name = "show_pick"
remote_show_pick.Parent = rivet_remotes
local remote_pick = Instance.new("RemoteEvent")
remote_pick.Name = "pick"
remote_pick.Parent = rivet_remotes
local remote_pick_any = Instance.new("RemoteEvent")
remote_pick_any.Name = "pick_any"
remote_pick_any.Parent = rivet_remotes
local remote_set_ready = Instance.new("RemoteEvent")
remote_set_ready.Name = "set_ready"
remote_set_ready.Parent = rivet_remotes
local remote_synced_red_kills = Instance.new("RemoteEvent")
remote_synced_red_kills.Name = "synced_red_kills"
remote_synced_red_kills.Parent = rivet_remotes
local remote_synced_blue_kills = Instance.new("RemoteEvent")
remote_synced_blue_kills.Name = "synced_blue_kills"
remote_synced_blue_kills.Parent = rivet_remotes
local remote_synced_round = Instance.new("RemoteEvent")
remote_synced_round.Name = "synced_round"
remote_synced_round.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
local remote_synced_results = Instance.new("RemoteEvent")
remote_synced_results.Name = "synced_results"
remote_synced_results.Parent = rivet_remotes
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

local remote_buy_weapon_limit = rivet_limit(4)
local remote_buy_ability_limit = rivet_limit(4)
local remote_hold_limit = rivet_limit(6)
local remote_fire_limit = rivet_limit(12)
local remote_use_ability_limit = rivet_limit(4)
local remote_pick_limit = rivet_limit(4)
local remote_pick_any_limit = rivet_limit(4)
local remote_set_ready_limit = rivet_limit(4)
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

	function rivet_unpack.buy_weapon(b, x)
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

	function rivet_unpack.buy_ability(b, x)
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

	function rivet_unpack.hold(b, x)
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

	function rivet_pack.fell(a1)
		local at = 0
		at = str(at, a1.by)
		at = str(at, a1.who)
		at = str(at, a1.with)

		if at + 1 > room then
			grow(at + 1)
		end

		buffer.writeu8(out, at, a1.side)
		at += 1
		return taken(at)
	end

	@native function rivet_pack.shots_flew(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 42 > room then
			grow(at + 8 + n4 * 42)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = int(at, v3.id)
			buffer.writeu8(out, at, v3.weapon)
			buffer.writeu8(out, at + 1, v3.side)
			local p5 = v3.at
			buffer.writef32(out, at + 2, p5.X)
			buffer.writef32(out, at + 6, p5.Y)
			buffer.writef32(out, at + 10, p5.Z)
			local p6 = v3.speed
			buffer.writef32(out, at + 14, p6.X)
			buffer.writef32(out, at + 18, p6.Y)
			buffer.writef32(out, at + 22, p6.Z)
			at += 26
		end

		return taken(at)
	end

	@native function rivet_pack.shots_landed(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 37 > room then
			grow(at + 8 + n4 * 37)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = int(at, v3.id)
			local p5 = v3.at
			buffer.writef32(out, at, p5.X)
			buffer.writef32(out, at + 4, p5.Y)
			buffer.writef32(out, at + 8, p5.Z)
			buffer.writef64(out, at + 12, v3.blast)
			buffer.writeu8(out, at + 20, v3.side)
			at += 21
		end

		return taken(at)
	end

	function rivet_pack.show_side(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_pack.show_pick(a1, a2)
		local at = 0

		if a1 == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			buffer.writeu8(out, at + 1, a1)
			at += 2
		end

		buffer.writeu8(out, at, if a2 then 1 else 0)
		at += 1
		return taken(at)
	end

	function rivet_unpack.pick(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 1 then
			return false
		end

		return true, a1
	end

	function rivet_pack.synced_red_kills(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.synced_blue_kills(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.synced_round(a1)
		local at = 0
		buffer.writeu8(out, at, a1.stage)
		buffer.writef64(out, at + 1, a1.ends)
		at += 9
		at = int(at, a1.red_players)
		at = int(at, a1.blue_players)
		at = int(at, a1.ready)
		at = int(at, a1.waiting)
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

			if at + 65 > room then
				grow(at + 65)
			end

			buffer.writeu8(out, at, v3.side)
			at += 1
			at = int(at, v3.kills)
			at = int(at, v3.deaths)
			at = int(at, v3.hurt)
			at = int(at, v3.broke)
		end

		return taken(at)
	end

	@native function rivet_pack.synced_results(a1)
		local at = 0

		if a1.winner == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			buffer.writeu8(out, at + 1, a1.winner)
			at += 2
		end

		at = str(at, a1.best)
		local l1 = a1.rows
		local n4 = #l1

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 65 > room then
				grow(at + 65)
			end

			buffer.writeu8(out, at, v3.side)
			at += 1
			at = int(at, v3.kills)
			at = int(at, v3.deaths)
			at = int(at, v3.hurt)
			at = int(at, v3.broke)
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

local Fighter = rivet_saved("Fighter", function()
	return {wins = 0, kills = 0, coins = 0, losses = 0, deaths = 0, guns = {[0] = 1}, powers = {[0] = true}, weapon = 0, ability = 0, packs = 0}
end, {
	{"wins", "int", nil},
	{"kills", "int", nil},
	{"coins", "int", nil},
	{"losses", "int", nil},
	{"deaths", "int", nil},
	{"guns", {key = {cases = {"Blaster", "Scatter", "Lance", "Mortar"}}, map = "int"}, nil},
	{"powers", {key = {cases = {"Dash", "Shield", "Mend", "Turret"}}, map = "bool"}, nil},
	{"weapon", {cases = {"Blaster", "Scatter", "Lance", "Mortar"}}, nil},
	{"ability", {cases = {"Dash", "Shield", "Mend", "Turret"}}, nil},
	{"packs", "int", nil},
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

local Soldier = rivet_per_player(function()
	return {pick = nil, ready = false, side = nil, kills = 0, deaths = 0, hurt = 0, broke = 0, shield = 0, fire = 0, ability = 0}
end, { "pick", "ready", "side", "kills", "deaths", "hurt", "broke", "shield", "fire", "ability" })

rivet_per_player_start()

@native local function rivet_show_Side(value: number)
	if value == 0 then
		return "Red"
	else
		return "Blue"
	end
end

@native local function rivet_show_Weapon(value: number)
	if value == 0 then
		return "Blaster"
	elseif value == 1 then
		return "Scatter"
	elseif value == 2 then
		return "Lance"
	else
		return "Mortar"
	end
end

local function rivet_show_Ability(value: number)
	if value == 0 then
		return "Dash"
	elseif value == 1 then
		return "Shield"
	elseif value == 2 then
		return "Mend"
	else
		return "Turret"
	end
end

@native local function Side_other(self: number)
	if self == 0 then
		return 1
	else
		return 0
	end
end

@native local function Weapon_gun(self: number)
	if self == 0 then
		return {damage = 14, speed = 110, reach = 180, wait = 0.35, pellets = 1, spread = 0, splash = 0, drops = false, pierces = false, walls = 1}
	elseif self == 1 then
		return {damage = 8, speed = 140, reach = 70, wait = 0.9, pellets = 6, spread = 4, splash = 0, drops = false, pierces = false, walls = 1}
	elseif self == 2 then
		return {damage = 40, speed = 420, reach = 320, wait = 1.4, pierces = true, pellets = 1, spread = 0, splash = 0, drops = false, walls = 1}
	else
		return {damage = 50, speed = 75, reach = 260, wait = 2.2, splash = 12, drops = true, walls = 1.5, pellets = 1, spread = 0, pierces = false}
	end
end

local function Weapon_says(self: number)
	if self == 0 then
		return "Steady orbs. Good at any range."
	elseif self == 1 then
		return "Six pellets at once. Deadly up close."
	elseif self == 2 then
		return "A fast bolt through everyone in its way."
	else
		return "A shell that lands where you aim. Breaks beacons."
	end
end

local function Weapon_price(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 60
	elseif self == 2 then
		return 120
	else
		return 200
	end
end

local function Weapon_all()
	return {0, 1, 2, 3}
end

local function Ability_says(self: number)
	if self == 0 then
		return "A quick jump the way you face."
	elseif self == 1 then
		return "A bubble that stops enemy shots for 4 s."
	elseif self == 2 then
		return "Heals you and your side near you."
	else
		return "A turret that fires at enemies for 12 s."
	end
end

local function Ability_cooldown(self: number)
	if self == 0 then
		return 4
	elseif self == 1 then
		return 14
	elseif self == 2 then
		return 12
	else
		return 20
	end
end

local function Ability_price(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 80
	elseif self == 2 then
		return 80
	else
		return 150
	end
end

local function Ability_all()
	return {0, 1, 2, 3}
end

local function damage(weapon: number, level: number, flown: number)
	local g: {any} = Weapon_gun(weapon)
	local full: number = g.damage * (1 + (level - 1) * 0.12)
	local g_reach: number = g.reach
	local near: number = g_reach / 3

	if g.drops or flown <= near then
		local _1 = math.round(full)
		if _1 * 0 ~= 0 then rivet_whole("math.round") end
		return _1
	end

	local past: number = math.min(1, (flown - near) / (g_reach - near))
	local _2 = math.round(full * (1 - past / 2))
	if _2 * 0 ~= 0 then rivet_whole("math.round") end
	return _2
end

@native local function blast(full: number, d: number, radius: number)
	if d > radius then
		return 0
	end

	local _3 = math.round(full * (1 - d / radius / 2))
	if _3 * 0 ~= 0 then rivet_whole("math.round") end
	return _3
end

local function beacon_damage(damage_: number, relays: number)
	return if relays > 0 then damage_ // 2 else damage_
end

@native local function pellet(aim: vector, i: number, pellets: number, spread: number)
	local turn: number = math.rad((i - (pellets + 1) / 2) * spread)
	local c: number = math.cos(turn)
	local s: number = math.sin(turn)
	local aim_X: number = aim.X
	local aim_Z: number = aim.Z
	return Vector3.new(aim_X * c - aim_Z * s, aim.Y, aim_X * s + aim_Z * c)
end

@native local function fly(at: vector, speed: vector, dt: number)
	return at + speed * dt
end

@native local function fall(speed: vector, dt: number, drops: boolean)
	return if drops then speed - Vector3.new(0, 60 * dt, 0) else speed
end

local function lob(from: vector, to: vector, across: number, reach: number)
	local flat: vector = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	local flat_Magnitude: number = vector.magnitude(flat)
	local far: number = math.clamp(flat_Magnitude, 4, reach * 0.6)
	local way: vector = if flat_Magnitude > 0.01 then vector.normalize(flat) else Vector3.new(1, 0, 0)
	local t: number = far / across
	local up: number = 60 * t / 2 + (to.Y - from.Y) / t
	return way * across + Vector3.new(0, up, 0)
end

local function covers()
	return {{at = Vector3.new(-24, 3, -40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(24, 3, -40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(-24, 3, 40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(24, 3, 40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(0, 4, 0), size = Vector3.new(6, 8, 24)}, {at = Vector3.new(-60, 3, 0), size = Vector3.new(14, 6, 4)}, {at = Vector3.new(60, 3, 0), size = Vector3.new(14, 6, 4)}, {at = Vector3.new(-80, 5, -55), size = Vector3.new(12, 10, 12)}, {at = Vector3.new(80, 5, 55), size = Vector3.new(12, 10, 12)}}
end

@native function rivet_top.inside(at: vector, box: {any})
	local box_at: vector = box.at
	local box_size: vector = box.size
	return math.abs(at.X - box_at.X) <= box_size.X / 2 and math.abs(at.Y - box_at.Y) <= box_size.Y / 2 and math.abs(at.Z - box_at.Z) <= box_size.Z / 2
end

@native local function blocked(at: vector, boxes: {any})
	if at.Y < 0 then
		return true
	end

	for _, box: {any} in boxes do
		if rivet_top.inside(at, box) then
			return true
		end
	end

	return false
end

@native local function pick_side(wants: number?, red: number, blue: number)
	if wants == 0 and red <= blue then
		return 0
	end

	if wants == 1 and blue <= red then
		return 1
	end

	return if blue < red then 1 else 0
end

local function upgrade_price(level: number)
	local _4 = math.round(30 * 2 ^ (level - 2))
	if _4 * 0 ~= 0 then rivet_whole("math.round") end
	return _4
end

local function over(red: number, blue: number, seconds_left: number)
	return red <= 0 or blue <= 0 or seconds_left <= 0
end

local function winner(red: number, blue: number, red_kills: number, blue_kills: number)
	if red ~= blue then
		return if red > blue then 0 else 1
	end

	if red_kills ~= blue_kills then
		return if red_kills > blue_kills then 0 else 1
	end

	return nil
end

@native local function reward(won: boolean, draw: boolean)
	return if won then 40 else if draw then 20 else 10
end

@native local function score(kills_: number, deaths: number, hurt_: number, broke: number)
	return kills_ * 100 + hurt_ + broke - deaths * 25
end

local RED: Color3 = Color3.fromRGB(220, 64, 64)
local BLUE: Color3 = Color3.fromRGB(64, 128, 235)
local GOLD: Color3 = Color3.fromRGB(240, 196, 80)
local PANEL: Color3 = Color3.fromRGB(26, 28, 36)
local DARK: Color3 = Color3.fromRGB(16, 17, 22)
local GREY: Color3 = Color3.fromRGB(92, 94, 104)
local GREEN: Color3 = Color3.fromRGB(70, 170, 100)
local LIGHT: Color3 = Color3.fromRGB(238, 238, 232)
local SLATE: Color3 = Color3.fromRGB(70, 74, 86)
rivet_top.ROBUX = Color3.fromRGB(0, 176, 111)

@native local function side_color(side: number)
	if side == 0 then
		return RED
	else
		return BLUE
	end
end

local function maybe_color(side: number?)
	return if side ~= nil then side_color(side) else GREY
end

@native function rivet_top.shot_size(weapon: number)
	if weapon == 0 then
		return 1.6
	elseif weapon == 1 then
		return 0.8
	elseif weapon == 2 then
		return 1
	else
		return 2.4
	end
end

local function ability_color(ability: number)
	if ability == 0 then
		return GOLD
	elseif ability == 1 then
		return Color3.fromRGB(120, 200, 255)
	elseif ability == 2 then
		return GREEN
	else
		return Color3.fromRGB(200, 150, 255)
	end
end

local LOBBY: vector = Vector3.new(0, 160, 0)
rivet_top.red_team = Instance.new("Team")
rivet_top.red_team.Name = "Red"
rivet_top.red_team.TeamColor = BrickColor.Red()
rivet_top.red_team.AutoAssignable = false
rivet_top.red_team.Parent = Teams
rivet_top.blue_team = Instance.new("Team")
rivet_top.blue_team.Name = "Blue"
rivet_top.blue_team.TeamColor = BrickColor.Blue()
rivet_top.blue_team.AutoAssignable = false
rivet_top.blue_team.Parent = Teams

@native local function team_of(side: number)
	if side == 0 then
		return rivet_top.red_team
	else
		return rivet_top.blue_team
	end
end

local function base_x(side: number)
	return if side == 0 then -130 else 130
end

@native local function spawn_at(side: number)
	return Vector3.new(base_x(side) * 0.88, 4, 0)
end

@native local function count(side: number)
	local n: number = 0

	for _, player in Players:GetPlayers() do
		local _5
		local it: {any}? = Soldier.of[player]

		if it ~= nil then
			_5 = it.side
		else
			_5 = nil
		end

		if _5 == side then
			n += 1
		end
	end

	return n
end

@native function rivet_top.beacon_of(side: number)
	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == side then
			return beacon_
		end
	end

	return nil
end

local function beacon_hp(side: number)
	local _7
	local it_ = rivet_top.beacon_of(side)

	if it_ ~= nil then
		_7 = rivet_Beacon_hp(it_)
	else
		_7 = nil
	end

	local _6 = _7

	if _6 == nil then
		_6 = 0
	end

	return _6
end

@native local function relays_up(side: number)
	local n: number = 0

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == side and rivet_Relay_hp(relay_) > 0 then
			n += 1
		end
	end

	return n
end

rivet_tag_signal("Beacon", "BasePart", true):Connect(rivet_thread("`on` at arena.rivet:109", function(beacon_)
	local color: Color3 = side_color(rivet_Beacon_side(beacon_))

	do
		local _8 = Instance.new("Part")
		_8.Name = "Core"
		_8.Shape = Enum.PartType.Ball
		_8.Size = beacon_.Size * 0.7
		_8.CFrame = beacon_.CFrame
		_8.Color = color
		_8.Material = Enum.Material.Neon

		local function _9()
			if rivet_Beacon_hp(beacon_) > 0 then
				_8.Transparency = 0
			else
				_8.Transparency = 1
			end
		end

		rivet_follow(_8, _9, rivet_shows[31])
		_8.Anchored = true
		_8.CanCollide = false
		_8.CanQuery = false
		_8.Parent = beacon_
	end

	do
		local _10 = Instance.new("PointLight")
		_10.Color = color
		_10.Range = 32

		local function _11()
			if rivet_Beacon_hp(beacon_) > 0 then
				_10.Brightness = 3
			else
				_10.Brightness = 0
			end
		end

		rivet_follow(_10, _11, rivet_shows[31])
		_10.Parent = beacon_
	end
end, true))

rivet_tag_signal("Relay", "BasePart", true):Connect(rivet_thread("`on` at arena.rivet:134", function(relay_)
	do
		local _12 = Instance.new("PointLight")

		local function _13()
			_12.Color = side_color(rivet_Relay_side(relay_))
		end

		rivet_follow(_12, _13, rivet_shows[32])
		_12.Range = 16

		local function _14()
			if rivet_Relay_hp(relay_) > 0 then
				_12.Brightness = 2
			else
				_12.Brightness = 0
			end
		end

		rivet_follow(_12, _14, rivet_shows[33])
		_12.Parent = relay_
	end

	relay_.Transparency = 0.1
end, true))

function rivet_top.beacon(side: number)
	local part = Instance.new("Part")
	part.Name = `{rivet_show_Side(side)}Beacon`
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(11, 11, 11)
	part.CFrame = CFrame.new(Vector3.new(base_x(side) * 1.07, 8, 0))
	part.Color = side_color(side)
	part.Material = Enum.Material.Glass
	part.Transparency = 0.5
	part.Anchored = true
	part.Parent = workspace
	rivet_tag(part, "Beacon", "side", rivet_names_Side[side + 1], "hp", 1000)
end

local function relay(side: number, z: number)
	local part = Instance.new("Part")
	part.Name = `{rivet_show_Side(side)}Relay`
	part.Size = Vector3.new(3, 9, 3)
	part.CFrame = CFrame.new(Vector3.new(base_x(side) * 0.8, 4.5, z))
	part.Color = side_color(side)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.Parent = workspace
	rivet_tag(part, "Relay", "side", rivet_names_Side[side + 1], "hp", 300)
end

local function base(side: number)
	do
		local _15 = Instance.new("Part")
		_15.Name = "Base"
		_15.Size = Vector3.new(50, 1, 90)
		_15.CFrame = CFrame.new(Vector3.new(base_x(side) * 0.96, 0.6, 0))
		_15.Color = side_color(side)
		_15.Material = Enum.Material.Glass
		_15.Transparency = 0.4
		_15.Anchored = true
		_15.Parent = workspace
	end

	do
		local _16 = Instance.new("SpawnLocation")
		_16.Name = `{rivet_show_Side(side)}Spawn`
		_16.Size = Vector3.new(10, 1, 10)
		_16.CFrame = CFrame.new(spawn_at(side) - Vector3.new(0, 3, 0))
		_16.TeamColor = team_of(side).TeamColor
		_16.Neutral = false
		_16.AllowTeamChangeOnTouch = false
		_16.Duration = 3
		_16.Anchored = true
		_16.Parent = workspace
	end

	rivet_top.beacon(side)
	relay(side, -36)
	relay(side, 36)
end

@native function rivet_top.build_arena()
	Players.RespawnTime = 5

	do
		local _17 = Instance.new("Part")
		_17.Name = "Field"
		_17.Size = Vector3.new(320, 2, 170)
		_17.CFrame = CFrame.new(Vector3.new(0, -1, 0))
		_17.Color = Color3.fromRGB(64, 92, 70)
		_17.Material = Enum.Material.Grass
		_17.Anchored = true
		_17.Parent = workspace
	end

	for _, box: {any} in covers() do
		do
			local _18 = Instance.new("Part")
			_18.Name = "Cover"
			_18.Size = box.size
			_18.CFrame = CFrame.new(box.at)
			_18.Color = SLATE
			_18.Material = Enum.Material.Concrete
			_18.Anchored = true
			_18.Parent = workspace
		end
	end

	base(0)
	base(1)
	local part_ = Instance.new("Part")
	part_.Name = "Lobby"
	part_.Size = Vector3.new(60, 2, 60)
	part_.CFrame = CFrame.new(LOBBY - Vector3.new(0, 1, 0))
	part_.Color = SLATE
	part_.Material = Enum.Material.Marble
	part_.Anchored = true

	do
		local surfacegui = Instance.new("SurfaceGui")
		surfacegui.Face = Enum.NormalId.Top

		do
			do
				local _19 = Instance.new("TextLabel")
				_19.Text = "BEACONS"
				_19.Size = UDim2.new(1, 0, 0.3, 0)
				_19.Position = UDim2.new(0, 0, 0.35, 0)
				_19.BackgroundTransparency = 1
				_19.TextColor3 = GOLD
				_19.TextTransparency = 0.6
				_19.TextScaled = true
				_19.Font = Enum.Font.BuilderSansBold
				_19.Parent = surfacegui
			end
		end

		surfacegui.Parent = part_
	end

	part_.Parent = workspace

	do
		local _20 = Instance.new("SpawnLocation")
		_20.Name = "LobbySpawn"
		_20.Size = Vector3.new(12, 1, 12)
		_20.CFrame = CFrame.new(LOBBY + Vector3.new(0, 0.5, 0))
		_20.Color = LIGHT
		_20.Neutral = true
		_20.Anchored = true
		_20.Parent = workspace
	end
end

@native function rivet_top.mend_field()
	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		beacon_:SetAttribute("hp", 1000)
	end

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		relay_:SetAttribute("hp", 300)
		relay_.Transparency = 0.1
		relay_.CanCollide = true
	end
end

@native local function send_to(player, at: vector)
	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character == nil then
		return
	end

	character:PivotTo(CFrame.new(at))
end

@native function rivet_top.back_to_lobby()
	rivet_reset(Soldier)

	for _, player in Players:GetPlayers() do
		player.Team = nil
		send_to(player, LOBBY + Vector3.new(math.random(-12, 12), 4, math.random(-12, 12)))
	end
end

Fighter.loaded:Connect(rivet_thread("`on` at fighter.rivet:5", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _21 = Instance.new("Folder")
		_21.Name = "leaderstats"
		_21.Parent = rivet_player
		rivet_board = _21
	end

	do
		local _22 = Instance.new("IntValue")
		_22.Name = "Wins"

		local function _23()
			_22.Value = rivet_it.wins
		end

		rivet_follow(_22, _23, rivet_shows[22])
		_22.Parent = rivet_board
	end

	do
		local _24 = Instance.new("IntValue")
		_24.Name = "Kills"

		local function _25()
			_24.Value = rivet_it.kills
		end

		rivet_follow(_24, _25, rivet_shows[20])
		_24.Parent = rivet_board
	end
end, true))

local function buy_weapon(player, rivet_b)
	if not remote_buy_weapon_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local weapon = buffer.readu8(rivet_b, rivet_at)

	if weapon > 3 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local name: string = `{rivet_show_Weapon(weapon)}`
	local level: number? = fighter.guns[weapon]

	if level ~= nil then
		if level >= 5 then
			remote_tell:FireClient(player, `Your {name} is at its best`)
			return
		end

		local cost: number = upgrade_price(level + 1)
		local fighter_coins: number = fighter.coins

		if fighter_coins < cost then
			remote_tell:FireClient(player, `{name} {level + 1}: {cost} coins, and you have {fighter_coins}`)
			return
		end

		fighter.coins -= cost
		rivet_dirty(Fighter, fighter)
		fighter.guns[weapon] = level + 1
		rivet_dirty(Fighter, fighter)
		remote_tell:FireClient(player, `{name} {level + 1}: every shot hits harder`)
		return
	end

	local cost: number = Weapon_price(weapon)
	local fighter_coins_: number = fighter.coins

	if fighter_coins_ < cost then
		remote_tell:FireClient(player, `The {name}: {cost} coins, and you have {fighter_coins_}`)
		return
	end

	fighter.coins -= cost
	rivet_dirty(Fighter, fighter)
	fighter.guns[weapon] = 1
	rivet_dirty(Fighter, fighter)
	fighter.weapon = weapon
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, `The {name} is yours, and in your hands`)
end

remote_buy_weapon.OnServerEvent:Connect(rivet_thread("remote `buy_weapon`", buy_weapon, true, nil, 1))
rivet_said[1] = {"buy_weapon", rivet_unpack.buy_weapon, {"Blaster", "Scatter", "Lance", "Mortar"}}

local function buy_ability(player, rivet_b)
	if not remote_buy_ability_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local ability = buffer.readu8(rivet_b, rivet_at)

	if ability > 3 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 2, rivet_b
	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local name: string = `{rivet_show_Ability(ability)}`

	if fighter.powers[ability] == true then
		fighter.ability = ability
		rivet_dirty(Fighter, fighter)
		remote_tell:FireClient(player, `{name} is ready on Q`)
		return
	end

	local cost: number = Ability_price(ability)
	local fighter_coins__: number = fighter.coins

	if fighter_coins__ < cost then
		remote_tell:FireClient(player, `{name}: {cost} coins, and you have {fighter_coins__}`)
		return
	end

	fighter.coins -= cost
	rivet_dirty(Fighter, fighter)
	fighter.powers[ability] = true
	rivet_dirty(Fighter, fighter)
	fighter.ability = ability
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, `{name} is yours, ready on Q`)
end

remote_buy_ability.OnServerEvent:Connect(rivet_thread("remote `buy_ability`", buy_ability, true, nil, 2))
rivet_said[2] = {"buy_ability", rivet_unpack.buy_ability, {"Dash", "Shield", "Mend", "Turret"}}

local function hold(player, rivet_b)
	if not remote_hold_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local weapon = buffer.readu8(rivet_b, rivet_at)

	if weapon > 3 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 3, rivet_b
	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	if fighter.guns[weapon] == nil then
		remote_tell:FireClient(player, `Buy the {rivet_show_Weapon(weapon)} in the shop (B) first`)
		return
	end

	fighter.weapon = weapon
	rivet_dirty(Fighter, fighter)
end

remote_hold.OnServerEvent:Connect(rivet_thread("remote `hold`", hold, true, nil, 3))
rivet_said[3] = {"hold", rivet_unpack.hold, {"Blaster", "Scatter", "Lance", "Mortar"}}

local function coin_pack(player, fighter: {any})
	fighter.coins += 250
	rivet_dirty(Fighter, fighter)
	fighter.packs += 1
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, `Thank you! +{250} coins`)
end

local red_kills: number = 0
rivet_syncs[1] = rivet_sync(function() return red_kills end, function(v) remote_synced_red_kills:FireAllClients(rivet_pack.synced_red_kills(v)) end, function(p, v) remote_synced_red_kills:FireClient(p, rivet_pack.synced_red_kills(v)) end)
local blue_kills: number = 0
rivet_syncs[2] = rivet_sync(function() return blue_kills end, function(v) remote_synced_blue_kills:FireAllClients(rivet_pack.synced_blue_kills(v)) end, function(p, v) remote_synced_blue_kills:FireClient(p, rivet_pack.synced_blue_kills(v)) end)

local function soldier(player)
	local _26 = player

	if _26 == nil then
		return nil
	end

	return Soldier.of[_26]
end

@native local function body_of(player)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return nil
	end

	return if rivet_child_sure(body, "Humanoid").Health > 0 then body else nil
end

@native function rivet_top.shielded(at: vector, side: number)
	local now: number = os.clock()

	for _, player in Players:GetPlayers() do
		local soldier_: {any} = Soldier.of[player]

		if soldier_ == nil then
			continue
		end

		if soldier_.side ~= Side_other(side) or soldier_.shield < now then
			continue
		end

		local body = body_of(player)

		if body == nil then
			continue
		end

		if vector.magnitude(rivet_child_sure(body, "HumanoidRootPart").Position - at) < 8 then
			return true
		end
	end

	return false
end

@native local function hurt(player, damage_: number, by, with_: string, side: number)
	local humanoid
	local it__ = body_of(player)

	if it__ ~= nil then
		humanoid = rivet_child_sure(it__, "Humanoid")
	else
		humanoid = nil
	end

	if humanoid == nil then
		return
	end

	local fallen: {any} = Soldier.of[player]

	if fallen == nil then
		return
	end

	local fell_now: boolean = humanoid.Health - damage_ <= 0
	humanoid:TakeDamage(damage_)
	local s: {any}? = soldier(by)

	if s ~= nil then
		s.hurt += damage_
	end

	if not fell_now then
		return
	end

	fallen.deaths += 1
	local lost: {any}? = Fighter.saves[player]

	if lost ~= nil then
		lost.deaths += 1
		rivet_dirty(Fighter, lost)
	end

	if side == 0 then
		red_kills += 1
		rivet_synced(1)
	else
		blue_kills += 1
		rivet_synced(2)
	end

	local taker = by

	if taker == nil then
		return
	end

	local s: {any}? = Soldier.of[taker]

	if s ~= nil then
		s.kills += 1
	end

	remote_fell:FireAllClients(rivet_pack.fell({by = taker.DisplayName, who = player.DisplayName, with = with_, side = side}))
	local fighter: {any} = Fighter.saves[taker]

	if fighter == nil then
		return
	end

	fighter.kills += 1
	rivet_show(rivet_shows[20])
	rivet_dirty(Fighter, fighter)
	fighter.coins += 5
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(taker, `You took down {player.DisplayName}: +{5} coins`)
end

@native local function hit_beacon(beacon_, damage_: number, by)
	local beacon_hp__: number = rivet_Beacon_hp(beacon_)

	if beacon_hp__ <= 0 then
		return
	end

	local taken: number = math.min(beacon_hp__, beacon_damage(damage_, relays_up(rivet_Beacon_side(beacon_))))
	beacon_:SetAttribute("hp", beacon_hp__ - taken)
	local s: {any}? = soldier(by)

	if s ~= nil then
		s.broke += taken
	end
end

@native local function hit_relay(relay_, damage_: number, by)
	local relay_hp_: number = rivet_Relay_hp(relay_)

	if relay_hp_ <= 0 then
		return
	end

	local taken: number = math.min(relay_hp_, damage_)
	relay_:SetAttribute("hp", relay_hp_ - taken)
	local s: {any}? = soldier(by)

	if s ~= nil then
		s.broke += taken
	end

	if rivet_Relay_hp(relay_) <= 0 then
		relay_.Transparency = 0.85
		relay_.CanCollide = false
	end
end

function rivet_top.fresh_tallies()
	red_kills = 0
	rivet_synced(1)
	blue_kills = 0
	rivet_synced(2)
end

@native function rivet_top.count_down(seconds: number, shown)
	local left: number = seconds

	while left > 0 do
		shown(left)
		task.wait(1)
		left -= 1
	end

	shown(0)
end

@native function rivet_top.wait_for_players(count_: number)
	while #Players:GetPlayers() < count_ do
		task.wait(1)
	end
end

local shots: {any} = {}
rivet_top.COVER = covers()
local next_id: number = 0
local flew: {any} = {}
local landed: {any} = {}

Players.PlayerRemoving:Connect(rivet_thread("`on` at shots.rivet:45", @native function(player)
	for _, shot: {any} in shots do
		if shot.by == player then
			shot.by = nil
		end
	end
end, true))

@native local function launch(weapon: number, side: number, by, level: number, at: vector, speed: vector, turret: boolean)
	next_id += 1
	table.insert(shots, {id = next_id, weapon = weapon, side = side, by = by, level = level, at = at, speed = speed, turret = turret, flown = 0, last = nil, done = false})
	table.insert(flew, {id = next_id, weapon = weapon, side = side, at = at, speed = speed})
end

@native local function power(shot: {any})
	return if shot.turret then 9 else damage(shot.weapon, shot.level, shot.flown)
end

@native local function with(shot: {any})
	return if shot.turret then "Turret" else `{rivet_show_Weapon(shot.weapon)}`
end

@native function rivet_top.burst(shot: {any}, radius: number)
	local enemy: number = Side_other(shot.side)
	local full: number = power(shot)
	local _27 = math.round(full * Weapon_gun(shot.weapon).walls)
	if _27 * 0 ~= 0 then rivet_whole("math.round") end
	local walls: number = _27

	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == enemy then
			local d: number = math.max(0, vector.magnitude(beacon_.Position - shot.at) - beacon_.Size.X / 2)
			local hit: number = blast(walls, d, radius)

			if hit > 0 then
				hit_beacon(beacon_, hit, shot.by)
			end
		end
	end

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == enemy then
			local hit: number = blast(walls, vector.magnitude(relay_.Position - shot.at), radius)

			if hit > 0 then
				hit_relay(relay_, hit, shot.by)
			end
		end
	end

	for _, turret in rivet_tagged("Turret", "BasePart") do
		if rivet_Turret_side(turret) == enemy then
			local hit: number = blast(walls, vector.magnitude(turret.Position - shot.at), radius)

			if hit > 0 then
				turret:SetAttribute("hp", rivet_Turret_hp(turret) - hit)
			end
		end
	end

	for _, player in Players:GetPlayers() do
		local _28
		local it___: {any}? = Soldier.of[player]

		if it___ ~= nil then
			_28 = it___.side
		else
			_28 = nil
		end

		if _28 ~= enemy then
			continue
		end

		local at: vector
		local it_____
		local it____ = body_of(player)

		if it____ ~= nil then
			it_____ = rivet_child_sure(it____, "HumanoidRootPart")
		else
			it_____ = nil
		end

		if it_____ ~= nil then
			at = it_____.Position
		else
			at = nil
		end

		if at == nil then
			continue
		end

		local hit: number = blast(full, vector.magnitude(at - shot.at), radius)

		if hit > 0 then
			hurt(player, hit, shot.by, with(shot), shot.side)
		end
	end
end

@native local function land(shot: {any})
	shot.done = true
	local radius: number = Weapon_gun(shot.weapon).splash

	if radius > 0 and not shot.turret then
		rivet_top.burst(shot, radius)
	end

	table.insert(landed, {id = shot.id, at = shot.at, blast = if shot.turret then 0 else radius, side = shot.side})
end

@native function rivet_top.strike(shot: {any})
	local g: {any} = Weapon_gun(shot.weapon)
	local enemy: number = Side_other(shot.side)
	local _29 = math.round(power(shot) * g.walls)
	if _29 * 0 ~= 0 then rivet_whole("math.round") end
	local walls: number = _29

	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == enemy and vector.magnitude(beacon_.Position - shot.at) < beacon_.Size.X / 2 + 1 then
			if g.splash == 0 then
				hit_beacon(beacon_, walls, shot.by)
			end

			land(shot)
			return
		end
	end

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == enemy and rivet_Relay_hp(relay_) > 0 and vector.magnitude(relay_.Position - shot.at) < 4 then
			if g.splash == 0 then
				hit_relay(relay_, walls, shot.by)
			end

			land(shot)
			return
		end
	end

	for _, turret in rivet_tagged("Turret", "BasePart") do
		if rivet_Turret_side(turret) == enemy and vector.magnitude(turret.Position - shot.at) < 3 then
			if g.splash == 0 then
				turret:SetAttribute("hp", rivet_Turret_hp(turret) - walls)
			end

			land(shot)
			return
		end
	end

	for _, player in Players:GetPlayers() do
		local _30
		local it______: {any}? = Soldier.of[player]

		if it______ ~= nil then
			_30 = it______.side
		else
			_30 = nil
		end

		if _30 ~= enemy or shot.last == player then
			continue
		end

		local at: vector
		local it________
		local it_______ = body_of(player)

		if it_______ ~= nil then
			it________ = rivet_child_sure(it_______, "HumanoidRootPart")
		else
			it________ = nil
		end

		if it________ ~= nil then
			at = it________.Position
		else
			at = nil
		end

		if at == nil then
			continue
		end

		if vector.magnitude(at - shot.at) < 3.5 then
			if g.splash > 0 then
				land(shot)
				return
			end

			hurt(player, power(shot), shot.by, with(shot), shot.side)

			if not g.pierces then
				land(shot)
				return
			end

			shot.last = player
		end
	end
end

@native function rivet_top.step_shots(dt: number)
	for _, shot: {any} in shots do
		local g: {any} = Weapon_gun(shot.weapon)
		local shot_speed: vector = shot.speed
		local shot_at: vector = fly(shot.at, shot_speed, dt)
		shot.at = shot_at
		shot.flown += vector.magnitude(shot_speed) * dt
		shot.speed = fall(shot_speed, dt, g.drops)

		if rivet_top.shielded(shot_at, shot.side) or blocked(shot.at, rivet_top.COVER) or shot.flown > g.reach then
			land(shot)
		else
			rivet_top.strike(shot)
		end
	end

	do
		local _31 = 0

		for _32 = 1, #shots do
			local shot = shots[_32]

			if not shot.done then
				_31 += 1
				shots[_31] = shot
			end
		end

		for _32 = #shots, _31 + 1, -1 do
			shots[_32] = nil
		end
	end

	if #flew > 0 then
		remote_shots_flew:FireAllClients(rivet_pack.shots_flew(flew))
		flew = {}
	end

	if #landed > 0 then
		remote_shots_landed:FireAllClients(rivet_pack.shots_landed(landed))
		landed = {}
	end
end

@native function rivet_top.clear_shots()
	for _, shot: {any} in shots do
		table.insert(landed, {id = shot.id, at = shot.at, blast = 0, side = shot.side})
	end

	table.clear(shots)

	if #landed > 0 then
		remote_shots_landed:FireAllClients(rivet_pack.shots_landed(landed))
		landed = {}
	end
end

local fighting: boolean = false

@native local function fire(player, at: vector)
	if not fighting then
		return
	end

	local soldier_: {any} = Soldier.of[player]

	if soldier_ == nil then
		return
	end

	local side: number = soldier_.side

	if side == nil then
		return
	end

	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local root
	local it_________ = body_of(player)

	if it_________ ~= nil then
		root = rivet_child_sure(it_________, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local weapon: number = fighter.weapon
	local level: number = fighter.guns[weapon]

	if level == nil then
		return
	end

	local g: {any} = Weapon_gun(weapon)
	local now: number = os.clock()

	if now < soldier_.fire then
		return
	end

	local hand: vector = root.Position + Vector3.new(0, 1.5, 0)

	if vector.magnitude(at - hand) < 1 then
		return
	end

	local g_wait: number = g.wait
	soldier_.fire = now + g_wait
	remote_fired:FireClient(player, g_wait)
	local aim: vector = vector.normalize(at - hand)

	if g.drops then
		launch(weapon, side, player, level, hand + aim * 2, lob(hand, at, g.speed, g.reach), false)
		return
	end

	local g_pellets: number = g.pellets
	local g_spread: number = g.spread
	local g_speed: number = g.speed

	for i = 1, g_pellets do
		launch(weapon, side, player, level, hand + aim * 3, pellet(aim, i, g_pellets, g_spread) * g_speed, false)
	end
end

remote_fire.OnServerEvent:Connect(rivet_thread("remote `fire`", function(player, at)
	if not remote_fire_limit(player) then
		return
	end

	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 4, at
	fire(player, at)
end, true, nil, 4))

rivet_said[4] = {"fire", false, "v"}

local function use_ability(player)
	if not fighting then
		return
	end

	local soldier_: {any} = Soldier.of[player]

	if soldier_ == nil then
		return
	end

	local side: number = soldier_.side

	if side == nil then
		return
	end

	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local root
	local it__________ = body_of(player)

	if it__________ ~= nil then
		root = rivet_child_sure(it__________, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local ability: number = fighter.ability

	if fighter.powers[ability] ~= true then
		return
	end

	local now: number = os.clock()

	if now < soldier_.ability then
		return
	end

	soldier_.ability = now + Ability_cooldown(ability)
	remote_ability_used:FireClient(player, Ability_cooldown(ability))

	if ability == 0 then
		rivet_top.dash(root)
	elseif ability == 1 then
		rivet_top.shield(soldier_, root)
	elseif ability == 2 then
		rivet_top.mend(root, side)
	else
		rivet_top.set_turret(player, root, side)
	end
end

remote_use_ability.OnServerEvent:Connect(rivet_thread("remote `use_ability`", function(player)
	if not remote_use_ability_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 5
	use_ability(player)
end, true, nil, 5))

rivet_said[5] = {"use_ability", false}

function rivet_top.dash(root)
	local look: vector = root.CFrame.LookVector
	local way: vector = vector.normalize(Vector3.new(look.X, 0, look.Z))
	root.CFrame += way * 22
end

function rivet_top.shield(soldier_: {any}, root)
	soldier_.shield = os.clock() + 4
	local bubble = Instance.new("Part")
	bubble.Name = "Shield"
	bubble.Shape = Enum.PartType.Ball
	bubble.Size = Vector3.new(16, 16, 16)
	bubble.CFrame = root.CFrame
	bubble.Color = ability_color(1)
	bubble.Material = Enum.Material.ForceField
	bubble.Transparency = 0.3
	bubble.CanCollide = false
	bubble.CanQuery = false
	bubble.Massless = true
	bubble.Parent = workspace

	do
		local _33 = Instance.new("WeldConstraint")
		_33.Part0 = root
		_33.Part1 = bubble
		_33.Parent = bubble
	end

	task.delay(4, rivet_thread("`after` at weapons.rivet:158", function()
		bubble:Destroy()
	end, true))
end

@native function rivet_top.mend(root, side: number)
	for _, player in Players:GetPlayers() do
		local _34
		local it___________: {any}? = Soldier.of[player]

		if it___________ ~= nil then
			_34 = it___________.side
		else
			_34 = nil
		end

		if _34 ~= side then
			continue
		end

		local body = body_of(player)

		if body == nil then
			continue
		end

		if vector.magnitude(rivet_child_sure(body, "HumanoidRootPart").Position - root.Position) <= 18 then
			local humanoid = rivet_child_sure(body, "Humanoid")
			humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 35)
		end
	end

	remote_ring:FireAllClients(root.Position, ability_color(2), 36)
end

function rivet_top.set_turret(player, root, side: number)
	local look: vector = root.CFrame.LookVector
	local at: vector = root.Position + vector.normalize(Vector3.new(look.X, 0, look.Z)) * 5
	local part = Instance.new("Part")
	part.Name = "Turret"
	part.Size = Vector3.new(2.5, 4, 2.5)
	part.CFrame = CFrame.new(Vector3.new(at.X, 2, at.Z))
	part.Color = side_color(side)
	part.Material = Enum.Material.Metal
	part.Anchored = true

	do
		do
			local _35 = Instance.new("Part")
			_35.Name = "Eye"
			_35.Shape = Enum.PartType.Ball
			_35.Size = Vector3.new(1.6, 1.6, 1.6)
			_35.CFrame = CFrame.new(Vector3.new(at.X, 4.4, at.Z))
			_35.Color = ability_color(3)
			_35.Material = Enum.Material.Neon
			_35.Anchored = true
			_35.CanCollide = false
			_35.Parent = part
		end
	end

	part.Parent = workspace
	local turret = rivet_tag(part, "Turret", "side", rivet_names_Side[side + 1], "hp", 80)

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at weapons.rivet:209", @native function()
		local ends: number = os.clock() + 12

		while os.clock() < ends and rivet_Turret_hp(turret) > 0 and fighting do
			task.wait(0.6)
			local eye: vector = turret.Position + Vector3.new(0, 2.4, 0)
			local target: vector = rivet_top.nearest(eye, Side_other(side))

			if target == nil then
				continue
			end

			local aim: vector = vector.normalize(target - eye)
			launch(0, side, player, 1, eye + aim * 2, aim * Weapon_gun(0).speed, true)
		end

		part:Destroy()
	end)), part))
end

@native function rivet_top.nearest(from: vector, enemy: number)
	local best: vector? = nil
	local near: number = 70

	for _, player in Players:GetPlayers() do
		local _36
		local it____________: {any}? = Soldier.of[player]

		if it____________ ~= nil then
			_36 = it____________.side
		else
			_36 = nil
		end

		if _36 ~= enemy then
			continue
		end

		local at: vector
		local it______________
		local it_____________ = body_of(player)

		if it_____________ ~= nil then
			it______________ = rivet_child_sure(it_____________, "HumanoidRootPart")
		else
			it______________ = nil
		end

		if it______________ ~= nil then
			at = it______________.Position
		else
			at = nil
		end

		if at == nil then
			continue
		end

		local d: number = vector.magnitude(at - from)

		if d < near then
			near = d
			best = at
		end
	end

	return best
end

@native function rivet_top.clear_turrets()
	for _, turret in rivet_tagged("Turret", "BasePart") do
		turret:Destroy()
	end
end

local round: {any} = {stage = 0, ends = workspace:GetServerTimeNow(), red_players = 0, blue_players = 0, ready = 0, waiting = 0}
rivet_syncs[3] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)
rivet_top.board = {}
rivet_syncs[4] = rivet_sync(function() return rivet_top.board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)
local results: {any} = {winner = nil, best = "", rows = {}}
rivet_syncs[5] = rivet_sync(function() return results end, function(v) remote_synced_results:FireAllClients(rivet_pack.synced_results(v)) end, function(p, v) remote_synced_results:FireClient(p, rivet_pack.synced_results(v)) end)

local function pick(player, rivet_b)
	if not remote_pick_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local side = buffer.readu8(rivet_b, rivet_at)

	if side > 1 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 6, rivet_b
	local soldier_: {any} = Soldier.of[player]

	if soldier_ == nil then
		return
	end

	if not fighting then
		soldier_.pick = side
		remote_show_pick:FireClient(player, rivet_pack.show_pick(side, soldier_.ready))
	end
end

remote_pick.OnServerEvent:Connect(rivet_thread("remote `pick`", pick, true, nil, 6))
rivet_said[6] = {"pick", rivet_unpack.pick, {"Red", "Blue"}}

local function pick_any(player)
	local soldier_: {any} = Soldier.of[player]

	if soldier_ == nil then
		return
	end

	if not fighting then
		soldier_.pick = nil
		remote_show_pick:FireClient(player, rivet_pack.show_pick(nil, soldier_.ready))
	end
end

remote_pick_any.OnServerEvent:Connect(rivet_thread("remote `pick_any`", function(player)
	if not remote_pick_any_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 7
	pick_any(player)
end, true, nil, 7))

rivet_said[7] = {"pick_any", false}

local function set_ready(player, ok: boolean)
	local soldier_: {any} = Soldier.of[player]

	if soldier_ == nil then
		return
	end

	if not fighting then
		soldier_.ready = ok
		remote_show_pick:FireClient(player, rivet_pack.show_pick(soldier_.pick, ok))
	end
end

remote_set_ready.OnServerEvent:Connect(rivet_thread("remote `set_ready`", function(player, ok)
	if not remote_set_ready_limit(player) then
		return
	end

	if not (type(ok) == "boolean") then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 8, ok
	set_ready(player, ok)
end, true, nil, 8))

rivet_said[8] = {"set_ready", false, "v"}
local won: number? = nil

@native local function picked_count(side: number)
	local n: number = 0

	for _, player in Players:GetPlayers() do
		local _37
		local it_______________: {any}? = Soldier.of[player]

		if it_______________ ~= nil then
			_37 = it_______________.pick
		else
			_37 = nil
		end

		if _37 == side then
			n += 1
		end
	end

	return n
end

@native local function ready_count()
	local n: number = 0

	for _, player in Players:GetPlayers() do
		local _38
		local it________________: {any}? = Soldier.of[player]

		if it________________ ~= nil then
			_38 = it________________.ready
		else
			_38 = nil
		end

		if _38 == true then
			n += 1
		end
	end

	return n
end

@native local function rows()
	local out: {any} = {}

	for _, player in Players:GetPlayers() do
		local s: {any} = Soldier.of[player]

		if s == nil then
			continue
		end

		local side: number = s.side

		if side == nil then
			continue
		end

		table.insert(out, {name = player.DisplayName, side = side, kills = s.kills, deaths = s.deaths, hurt = s.hurt, broke = s.broke})
		rivet_synced(4)
		rivet_synced(5)
	end

	return out
end

@native function rivet_top.best_of(list: {any})
	local best: string = ""
	local high: number = -1000000

	for _, row: {any} in list do
		local s: number = score(row.kills, row.deaths, row.hurt, row.broke)

		if s > high then
			high = s
			best = row.name
		end
	end

	return best
end

@native function rivet_top.split_sides()
	for _, player in Players:GetPlayers() do
		local soldier_: {any} = Soldier.of[player]

		if soldier_ == nil then
			continue
		end

		local side: number = pick_side(soldier_.pick, count(0), count(1))
		soldier_.side = side
		player.Team = team_of(side)
		local _39 = buffer.create(1)
		buffer.writeu8(_39, 0, side)
		remote_show_side:FireClient(player, _39)
		send_to(player, spawn_at(side) + Vector3.new(math.random(-6, 6), 0, math.random(-10, 10)))
	end
end

@native function rivet_top.finish()
	round.stage = 3
	rivet_synced(3)
	fighting = false
	won = winner(beacon_hp(0), beacon_hp(1), red_kills, blue_kills)
	local list: {any} = rows()
	results = {winner = won, best = rivet_top.best_of(list), rows = list}
	rivet_synced(5)

	for _, player in Players:GetPlayers() do
		local side: number
		local it_________________: {any}? = Soldier.of[player]

		if it_________________ ~= nil then
			side = it_________________.side
		else
			side = nil
		end

		if side == nil then
			continue
		end

		local fighter: {any} = Fighter.saves[player]

		if fighter == nil then
			continue
		end

		local coins: number = reward(won == side, won == nil)
		fighter.coins += coins
		rivet_dirty(Fighter, fighter)

		if won == side then
			fighter.wins += 1
			rivet_show(rivet_shows[22])
			rivet_dirty(Fighter, fighter)
		elseif won ~= nil then
			fighter.losses += 1
			rivet_dirty(Fighter, fighter)
		end

		local result: string = if won == nil then "A draw" else if won == side then "Your beacon held. You win!" else `{rivet_show_Side(side)} lost this one`
		remote_tell:FireClient(player, `{result} +{coins} coins`)
	end
end

@native function rivet_top.play_match()
	won = nil
	rivet_top.mend_field()
	rivet_top.fresh_tallies()
	rivet_top.split_sides()
	round.stage = 2
	rivet_synced(3)
	fighting = true
	round.ends = workspace:GetServerTimeNow() + 240
	rivet_synced(3)
	local fight = Instance.new("Folder")
	fight.Name = "Fight"
	fight.Parent = workspace

	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at round.rivet:215", @native function(dt: number)
		rivet_top.step_shots(dt)
	end, true)), fight)

	while not over(beacon_hp(0), beacon_hp(1), round.ends - workspace:GetServerTimeNow()) do
		task.wait(0.1)
	end

	rivet_top.finish()
	fight:Destroy()
	rivet_top.clear_shots()
	rivet_top.clear_turrets()
	task.wait(10)
	rivet_top.back_to_lobby()
	remote_show_lobby:FireAllClients()
end

@native function rivet_top.run_matches()
	while true do
		round.stage = 0
		rivet_synced(3)
		rivet_top.wait_for_players(1)
		round.stage = 1
		rivet_synced(3)
		round.ends = workspace:GetServerTimeNow() + 20
		rivet_synced(3)

		while workspace:GetServerTimeNow() < round.ends do
			task.wait(1)
			local all: number = #Players:GetPlayers()

			if all == 0 then
				break
			end

			local soon: number = workspace:GetServerTimeNow() + 3

			if ready_count() == all and soon < round.ends then
				round.ends = soon
				rivet_synced(3)
			end
		end

		if #Players:GetPlayers() > 0 then
			rivet_top.play_match()
		end
	end
end

task.spawn(rivet_thread("`spawn` at round.rivet:262", @native function()
	while true do
		task.wait(0.25)
		round.red_players = if fighting then count(0) else picked_count(0)
		rivet_synced(3)
		round.blue_players = if fighting then count(1) else picked_count(1)
		rivet_synced(3)
		round.ready = ready_count()
		rivet_synced(3)
		round.waiting = #Players:GetPlayers()
		rivet_synced(3)
		rivet_top.board = rows()
		rivet_synced(4)
	end
end))

local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _40 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _40 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _40
		return string.format(`%s.%0{places}d`, clock(ticks // scale, 0), ticks % scale)
	end

	local _41 = math.floor(math.max(seconds, 0) + 1e-6)
	if _41 * 0 ~= 0 then rivet_whole("math.floor") end
	local whole: number = _41
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _42 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _42 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_42 / scale, places)
end

function rivet_top.clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

rivet_top.build_arena()

task.spawn(rivet_thread("`spawn` at main.rivet:6", function()
	rivet_top.run_matches()
end))

rivet_saved_start({Fighter}, { [3746135600] = { Fighter, "coin_pack", rivet_thread("product `coin_pack`", coin_pack, true) } })

return {
	["rules"] = {
		damage = damage,
		blast = blast,
		beacon_damage = beacon_damage,
		pellet = pellet,
		fly = fly,
		fall = fall,
		lob = lob,
		covers = covers,
		inside = rivet_top.inside,
		blocked = blocked,
		pick_side = pick_side,
		upgrade_price = upgrade_price,
		over = over,
		winner = winner,
		reward = reward,
		score = score,
		Side = {
			Red = 0,
			Blue = 1,
			other = Side_other,
		},
		Weapon = {
			Blaster = 0,
			Scatter = 1,
			Lance = 2,
			Mortar = 3,
			gun = Weapon_gun,
			says = Weapon_says,
			price = Weapon_price,
			all = Weapon_all,
		},
		Ability = {
			Dash = 0,
			Shield = 1,
			Mend = 2,
			Turret = 3,
			says = Ability_says,
			cooldown = Ability_cooldown,
			price = Ability_price,
			all = Ability_all,
		},
	},
	["look"] = {
		side_color = side_color,
		maybe_color = maybe_color,
		shot_size = rivet_top.shot_size,
		ability_color = ability_color,
	},
	["arena"] = {
		team_of = team_of,
		base_x = base_x,
		spawn_at = spawn_at,
		count = count,
		beacon_of = rivet_top.beacon_of,
		beacon_hp = beacon_hp,
		relays_up = relays_up,
		build_arena = rivet_top.build_arena,
		mend_field = rivet_top.mend_field,
		send_to = send_to,
		back_to_lobby = rivet_top.back_to_lobby,
	},
	["combat"] = {
		body_of = body_of,
		shielded = rivet_top.shielded,
		hurt = hurt,
		hit_beacon = hit_beacon,
		hit_relay = hit_relay,
		fresh_tallies = rivet_top.fresh_tallies,
	},
	["shots"] = {
		launch = launch,
		step_shots = rivet_top.step_shots,
		clear_shots = rivet_top.clear_shots,
	},
	["weapons"] = {
		clear_turrets = rivet_top.clear_turrets,
	},
	["round"] = {
		run_matches = rivet_top.run_matches,
		Stage = {
			Waiting = 0,
			Starting = 1,
			Fighting = 2,
			Over = 3,
		},
	},
}
