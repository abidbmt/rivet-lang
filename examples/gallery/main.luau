--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2511 184 2519 0 2520 1 2521 2 2522 4 2524 24 2525 31 2528 32 2529 31 2530 33 2531 31 2532 24 2535 39 2538 40 2539 39 2540 41 2541 39 2542 42 2543 39 2544 24 2546 69 2547 70 2548 69 2550 81 2551 82 2552 81 2554 90 2555 91 2556 90 2558 95 2559 96 2561 98 2562 99 2563 100 2567 104 2568 100 2570 108 2571 109 2572 108 2574 113 2575 114 2576 113 2578 118 2579 119 2580 121 2583 122 2586 125 2587 126 2590 129 2591 126 2593 157 2594 158 2595 159 2596 160 2597 161 2598 162 2599 163 2600 164 2601 165 2602 166 2603 167 2604 168 2605 169 2606 170 2607 171 2609 184 2619 185 2631 188 2644 193 2645 194 2651 195 2654 198 2655 199 2661 200 2664 204 2665 205 2666 204 2668 209 2669 210 2675 211 2678 215 2679 216 2682 247 2684 248 2687 250 2688 251 2689 250 2691 254 2692 255 2696 256 2697 257 2698 258 2699 259 2700 260 2701 261 2702 262 2703 255 2705 265 2706 266 2707 267 2708 268 2709 269 2710 270 2711 271 2712 272 2713 273 2714 274 2715 275 2717 277 2718 278 2727 265 2728 281 2729 265 2731 284 2740 287 2741 288 2742 289 2744 291 2745 292 2749 293 2752 294 2758 299 2760 300 2764 304 2765 305 2771 306 2772 305 2773 307 2774 305 2788 304 2790 313 2791 314 2804 316 2805 317 2808 320 2809 321 2812 322 2815 325 2819 327 2821 328 2822 329 2823 330 2825 332 2826 333 2827 334 2829 336 2830 337 2832 339 2835 340 2836 341 2838 343 2839 344 2841 345 2842 346 2847 351 2853 360 2854 361 2855 362 2859 364 2861 365 2863 366 2864 367 2865 368 2867 370 2868 371 2870 372 2871 373 2878 382 2879 383 2880 384 2881 385 2885 387 2887 388 2889 389 2890 390 2891 392 2894 393 2897 394 2902 397 2905 399 2906 400 2908 401 2909 402 2917 411 2918 412 2934 411 2936 468 2938 472 2939 473 2940 474 2946 476 2950 485 2951 486 2953 488 2957 489 2964 490 2967 491 2971 495 2973 488 2977 498 2978 488 2980 503 2981 504 2982 505 2984 507 2985 508 2991 509 2993 511 2994 512 2995 513 2999 517 3004 518 3005 517 3007 561 3010 564 3011 565 3015 567 3016 568 3022 572 3023 573 3024 575 3025 576 3026 577 3027 578 3028 579 3029 580 3030 581 3031 582 3032 583 3033 586 3034 587 3035 588 3036 589 3037 590 3038 591 3039 592 3040 593 3041 594 3042 597 3047 599 3052 601 3053 602 3054 603 3055 604 3056 605 3057 606 3058 607 3059 608 3060 609 3061 612 3062 601 3064 615 3073 619 3074 620 3094 621 3096 623 3097 624 3100 627 3114 624 3116 630 3117 631 3128 630 3130 635 3131 636 3134 637 3147 639 3148 640 3152 644 3153 640 3155 648 3156 649 3158 650 3160 652 3161 653 3162 654 3165 657 3167 658 3168 657 3170 661 3171 662 3172 663 3173 664 3174 665 3177 668 3178 669 3181 671 3182 672 3186 677 3187 678 3204 680 3205 681 3210 686 3211 687 3227 688 3228 689 3229 690 3232 696 3233 697 3234 699 3238 701 3241 702 3243 703 3246 704 3249 706 3250 707 3253 709 3256 710 3259 709 3260 702 3263 714 3264 716 3267 717 3271 721 3274 722 3275 723 3276 724 3278 726 3279 727 3280 728 3284 731 3286 733 3290 737 3293 738 3295 740 3299 745 3302 749 3303 750 3304 751 3305 752 3308 756 3309 757 3311 759 3316 760 3317 759 3318 761 3319 759 3320 762 3321 759 3324 765 3327 768 3328 769 3329 770 3333 774 3334 775 3337 776 3338 775 3339 777 3340 775 3341 774 3343 781 3344 782 3347 783 3348 782 3349 784 3350 782 3351 781 3353 832 3354 833 3360 834 3366 835 3367 836 3368 837 3369 838 3370 840 3371 842 3375 843 3380 844 3381 845 3382 846 3383 847 3384 848 3385 849 3386 843 3389 852 3393 853 3394 854 3395 855 3396 856 3397 857 3398 858 3399 852 3402 861 3404 862 3405 863 3406 864 3407 865 3408 866 3409 867 3410 868 3411 861 3414 871 3417 872 3419 873 3421 875 3429 876 3430 877 3434 880 3435 881 3436 882 3438 884 3440 885 3445 886 3452 842 3453 891 3454 892 3455 893 3456 894 3457 895 3458 896 3459 897 3460 898 3461 899 3462 900 3464 902 3465 903 3471 904 3473 905 3474 906 3475 907 3476 908 3477 909 3478 910 3479 911 3480 904 3484 903 3487 891 3491 917 3492 918 3493 919 3494 920 3495 921 3496 922 3497 923 3498 924 3499 918 3500 917 3502 929 3503 930 3506 931 3507 933 3508 934 3509 935 3510 936 3511 937 3512 938 3513 939 3515 940 3516 941 3522 942 3524 943 3525 944 3526 945 3527 946 3528 947 3529 948 3530 949 3531 942 3537 933 3538 942 3540 956 3541 957 3542 958 3543 959 3544 960 3545 961 3546 962 3547 963 3548 964 3549 965 3551 966 3552 967 3561 957 3562 967 3564 971 3565 972 3566 971 3568 981 3569 982 3570 983 3571 984 3574 985 3577 988 3580 985 3582 993 3583 994 3584 995 3587 994 3589 999 3590 1000 3591 999 3593 1122 3594 1123 3595 0", {"rules.rivet", 0, "look.rivet", 156, "thieves.rivet", 171, "rivet/note.rivet", 217, "gems.rivet", 231, "rivet/hits.rivet", 458, "guards.rivet", 519, "hall.rivet", 825, "rivet/time.rivet", 969, "screen.rivet", 1001, "main.rivet", 1118}, debug.info(1, "l") - 16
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

local rivet_zone_players = game:GetService("Players")
local rivet_zones = {}
local rivet_zone_beat = nil
local rivet_zone_time = 0
local rivet_zone_last = {}
local rivet_zone_spare = {}

local function rivet_body(player: any): (CFrame?, vector, number, BasePart?)
	local body = player.Character

	if body == nil or player.Presence ~= Enum.PlayerPresence.Connected then
		return nil, vector.zero, 0, nil
	end

	local root = body:FindFirstChild("HumanoidRootPart")
	local humanoid = body:FindFirstChildOfClass("Humanoid")

	if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
		return nil, vector.zero, 0, nil
	end

	local size: vector = root.Size
	local legs: number = humanoid.HipHeight

	if legs <= 0 then
		legs = 2
	end

	local down = size.y / 2 + legs + 0.5
	local up = size.y / 2 + 1.5
	local half = vector.create(size.x / 2, (up + down) / 2, size.z / 2)
	return root.CFrame * CFrame.new(0, (up - down) / 2, 0), half, vector.magnitude(half), root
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

local function rivet_sweeps(a: CFrame, ha: vector, b: CFrame, hb: vector, d: vector): boolean
	local a0, a1, a2 = a.RightVector, a.UpVector, a.LookVector
	local b0, b1, b2 = b.RightVector, b.UpVector, b.LookVector
	local e = 0.00001
	local r00, r01, r02 = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10, r11, r12 = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20, r21, r22 = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00, q01, q02 = math.abs(r00) + e, math.abs(r01) + e, math.abs(r02) + e
	local q10, q11, q12 = math.abs(r10) + e, math.abs(r11) + e, math.abs(r12) + e
	local q20, q21, q22 = math.abs(r20) + e, math.abs(r21) + e, math.abs(r22) + e
	local c = b.Position - d / 2 - a.Position
	local t0, t1, t2 = vector.dot(c, a0), vector.dot(c, a1), vector.dot(c, a2)
	local u0, u1, u2 = vector.dot(d, a0) / 2, vector.dot(d, a1) / 2, vector.dot(d, a2) / 2
	local v0, v1, v2 = vector.dot(d, b0) / 2, vector.dot(d, b1) / 2, vector.dot(d, b2) / 2
	local x0, x1, x2 = ha.x, ha.y, ha.z
	local y0, y1, y2 = hb.x, hb.y, hb.z
	if math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 + math.abs(u0) then return false end
	if math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 + math.abs(u1) then return false end
	if math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 + math.abs(u2) then return false end
	if math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 + math.abs(v0) then return false end
	if math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 + math.abs(v1) then return false end
	if math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 + math.abs(v2) then return false end
	if math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 + math.abs(u2 * r10 - u1 * r20) then return false end
	if math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 + math.abs(u2 * r11 - u1 * r21) then return false end
	if math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 + math.abs(u2 * r12 - u1 * r22) then return false end
	if math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 + math.abs(u0 * r20 - u2 * r00) then return false end
	if math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 + math.abs(u0 * r21 - u2 * r01) then return false end
	if math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 + math.abs(u0 * r22 - u2 * r02) then return false end
	if math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 + math.abs(u1 * r00 - u0 * r10) then return false end
	if math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 + math.abs(u1 * r01 - u0 * r11) then return false end
	if math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20 + math.abs(u1 * r02 - u0 * r12) then return false end
	local n = (math.abs(u0) + math.abs(u1) + math.abs(u2)) * e
	if math.abs(u1 * t2 - u2 * t1) > x1 * math.abs(u2) + x2 * math.abs(u1) + y0 * math.abs(u1 * r20 - u2 * r10) + y1 * math.abs(u1 * r21 - u2 * r11) + y2 * math.abs(u1 * r22 - u2 * r12) + n then return false end
	if math.abs(u2 * t0 - u0 * t2) > x0 * math.abs(u2) + x2 * math.abs(u0) + y0 * math.abs(u2 * r00 - u0 * r20) + y1 * math.abs(u2 * r01 - u0 * r21) + y2 * math.abs(u2 * r02 - u0 * r22) + n then return false end
	if math.abs(u0 * t1 - u1 * t0) > x0 * math.abs(u1) + x1 * math.abs(u0) + y0 * math.abs(u0 * r10 - u1 * r00) + y1 * math.abs(u0 * r11 - u1 * r01) + y2 * math.abs(u0 * r12 - u1 * r02) + n then return false end
	local w00, w10, w20 = v1 * r02 - v2 * r01, v1 * r12 - v2 * r11, v1 * r22 - v2 * r21
	local w01, w11, w21 = v2 * r00 - v0 * r02, v2 * r10 - v0 * r12, v2 * r20 - v0 * r22
	local w02, w12, w22 = v0 * r01 - v1 * r00, v0 * r11 - v1 * r10, v0 * r21 - v1 * r20
	if math.abs(t0 * w00 + t1 * w10 + t2 * w20) > x0 * math.abs(w00) + x1 * math.abs(w10) + x2 * math.abs(w20) + y1 * math.abs(v2) + y2 * math.abs(v1) + n then return false end
	if math.abs(t0 * w01 + t1 * w11 + t2 * w21) > x0 * math.abs(w01) + x1 * math.abs(w11) + x2 * math.abs(w21) + y0 * math.abs(v2) + y2 * math.abs(v0) + n then return false end
	if math.abs(t0 * w02 + t1 * w12 + t2 * w22) > x0 * math.abs(w02) + x1 * math.abs(w12) + x2 * math.abs(w22) + y0 * math.abs(v1) + y1 * math.abs(v0) + n then return false end
	return true
end

local function rivet_inside(part: BasePart): { Player }
	local out = {}

	if not part:IsDescendantOf(workspace) then
		return out
	end

	local pcf = part.CFrame
	local phalf: vector = part.Size / 2
	local pat, preach = pcf.Position, vector.magnitude(phalf)

	for _, player in rivet_zone_players:GetPlayers() do
		local cf, half, reach = rivet_body(player)

		if cf ~= nil and vector.magnitude(pat - cf.Position) <= reach + preach and rivet_overlaps(pcf, phalf, cf, half) then
			table.insert(out, player)
		end
	end

	return out
end

local function rivet_zone_step(dt: number)
	rivet_zone_time += dt
	local time = rivet_zone_time
	local last = rivet_zone_last
	local seen = rivet_zone_spare
	local bodies = {}

	for _, player in rivet_zone_players:GetPlayers() do
		local cf, half, reach, root = rivet_body(player)

		if cf ~= nil then
			local at = cf.Position
			local was = last[root]
			local moved = nil

			if was == nil then
				was = { at = at, since = time, speed = 0 }
			elseif at ~= was.at then
				local d = at - was.at
				local far = vector.magnitude(d)
				local speed = 0

				if far > math.min(half.x, half.y, half.z) then
					speed = vector.magnitude((root :: BasePart).AssemblyLinearVelocity)

					if far <= math.max(speed, was.speed) * (time - was.since) * 1.5 then
						moved = d
					end
				end

				was.at = at
				was.since = time
				was.speed = speed
			end

			seen[root] = was
			table.insert(bodies, { player, cf, half, reach, moved })
		end
	end

	rivet_zone_last = seen
	rivet_zone_spare = last
	table.clear(last)

	for part, zone in rivet_zones do
		local now = {}
		local crossed = nil

		if part:IsDescendantOf(workspace) then
			local pcf = part.CFrame
			local phalf: vector = part.Size / 2
			local pat, preach = pcf.Position, vector.magnitude(phalf)

			for _, b in bodies do
				local cf, d = b[2], b[5]

				if vector.magnitude(pat - cf.Position) <= b[4] + preach and rivet_overlaps(pcf, phalf, cf, b[3]) then
					now[b[1]] = true
				elseif d ~= nil and vector.magnitude(pat - cf.Position + d / 2) <= b[4] + preach + vector.magnitude(d) / 2 and rivet_sweeps(pcf, phalf, cf, b[3], d) then
					crossed = crossed or {}
					crossed[b[1]] = true
				end
			end
		end

		for _, h in table.clone(zone.heard) do
			if h.live then
				if crossed ~= nil then
					for _, b in bodies do
						local player = b[1]

						if crossed[player] and h.inside[player] == nil and h.live and part.Parent ~= nil then
							local stay = rivet_life(part)
							task.spawn(h.f, player, stay)
							rivet_life_end(stay)
						end
					end
				end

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
				table.clear(rivet_zone_last)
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
local flat, player_of, stand, caught, show, wall, panel, lamp
local START: vector = Vector3.new(0, 3, 54)
local HALL: vector = Vector3.new(120, 16, 80)
local FENCE: vector = Vector3.new(22, 3, 56)

local function Watch_speed(self: {any})
	local _1 = self[1]

	if _1 == "Patrol" or _1 == "Listen" or _1 == "Search" then
		return 9
	else
		return 17
	end
end

local function Watch_mark(self: {any})
	local _2 = self[1]

	if _2 == "Patrol" then
		return ""
	elseif _2 == "Listen" or _2 == "Search" then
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
		local _3 = Instance.new("Folder")
		_3.Name = "leaderstats"
		_3.Parent = rivet_player
		rivet_board = _3
	end

	do
		local _4 = Instance.new("IntValue")
		_4.Name = "Coins"

		local function _5()
			_4.Value = rivet_it.coins
		end

		rivet_follow(_4, _5, rivet_shows[5])
		_4.Parent = rivet_board
	end

	do
		local _6 = Instance.new("IntValue")
		_6.Name = "Gems"

		local function _7()
			_6.Value = rivet_it.gems
		end

		rivet_follow(_6, _7, rivet_shows[6])
		_6.Parent = rivet_board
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
		local _8 = Instance.new("Part")
		_8.Name = kind_name .. " stand"
		_8.Size = Vector3.new(3, 4, 3)
		_8.CFrame = CFrame.new(kind.stand + Vector3.new(0, 2, 0))
		_8.Color = STONE
		_8.Material = Enum.Material.Marble
		_8.Anchored = true
		_8.Parent = workspace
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
			local _9 = Instance.new("PointLight")
			_9.Color = kind.colour
			_9.Range = 10
			_9.Brightness = 2
			_9.Parent = part
		end
	end

	part.Parent = workspace
	return {kind = kind, part = part, hold = Hold_Stand}
end

local _10 = kinds()
local _11 = table.create(#_10)

for _12, kind: {any} in _10 do
	_11[_12] = make(kind)
end

local gems: {any} = _11

@native local function tally()
	local held: {any} = {}
	local standing: number = 0

	for _, gem: {any} in gems do
		local _13 = gem.hold
		local _14 = _13[1]

		if _14 == "Stand" then
			standing += 1
		elseif _14 == "Carried" then
			local by = _13[2]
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
	local function _15(gem: {any})
		local _16 = gem.hold
		local _17 = _16[1]

		if _17 == "Carried" then
			local by = _16[2]
			return by == player
		else
			return false
		end
	end

	local _18 = _15
	local _19 = nil

	for _, _20 in gems do
		if _18(_20) then
			_19 = _20
			break
		end
	end

	return _19
end

input_Heist.grab.Pressed:Connect(rivet_thread("`on` at gems.rivet:82", @native function(player)
	local root
	local it = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it ~= nil then
		root = rivet_child_sure(it, "HumanoidRootPart")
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

		local _21 = gem.hold
		local _22 = _21[1]

		if _22 == "Stand" or _22 == "Dropped" then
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
		local _23 = gem.hold
		local _24 = _23[1]

		if _24 == "Carried" and _23[2] == player then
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
	rivet_entered(fence):Connect(rivet_thread("`on` at gems.rivet:152", @native function(player)
		for _, gem: {any} in gems do
			local _25 = gem.hold
			local _26 = _25[1]

			if _26 == "Carried" and _25[2] == player then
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
	end, true))
end

local function gem_named(name: string)
	local _28 = nil

	for _, gem: {any} in gems do
		if gem.kind.name == name then
			_28 = gem
			break
		end
	end

	local _27 = _28

	if _27 == nil then
		_27 = error("`gems.find(|gem| gem.kind.name == name)` is nil")
	end

	return _27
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

	for _, player in rivet_playing() do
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

local alarm: {any} = Alarm_Quiet
rivet_syncs[3] = rivet_sync(function() return alarm end, function(v) remote_synced_alarm:FireAllClients(rivet_pack.synced_alarm(v)) end, function(p, v) remote_synced_alarm:FireClient(p, rivet_pack.synced_alarm(v)) end)

local function ring()
	alarm = {"Ringing", workspace:GetServerTimeNow() + 10}
	rivet_synced(3)
	rivet_went(nil, 166)

	rivet_tie(task.delay(10, rivet_thread("`after` at guards.rivet:48", function()
		alarm = Alarm_Quiet
		rivet_synced(3)
		rivet_went(nil, 166)
	end, true)), rivet_state_life(nil, 166))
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

local _32 = routes()
local _33 = table.create(#_32)

for _34, route: {any} in _32 do
	_33[_34] = make_(route)
end

local guards: {any} = _33

local function sight_of(guard: {any}, player)
	local at: vector
	local it__
	local it_ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it_ ~= nil then
		it__ = rivet_child_sure(it_, "HumanoidRootPart")
	else
		it__ = nil
	end

	if it__ ~= nil then
		at = it__.Position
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

	local _35
	local it___: {any}? = ray(guard.head.Position, at, {guard.body})

	if it___ ~= nil then
		_35 = it___.player
	else
		_35 = nil
	end

	if _35 == player then
		return at
	else
		return nil
	end
end

local function spotted(guard: {any})
	local _36 = rivet_playing()
	local _37 = nil

	for _, player in _36 do
		if sight_of(guard, player) ~= nil then
			_37 = player
			break
		end
	end

	return _37
end

@native local function heard(guard: {any})
	local guard_body = guard.body

	for _, player in rivet_playing() do
		local root
		local it____ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it____ ~= nil then
			root = rivet_child_sure(it____, "HumanoidRootPart")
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
	local _38
	local _39 = guard.watch

	if _39 == "Patrol" then
		_38 = 1
	elseif _39 == "Listen" then
		_38 = 2
	elseif _39 == "Chase" then
		_38 = 3
	else
		_38 = 4
	end

	rivet_go(rivet_goes_Watch, _38, 4, "guard.watch")
	guard.watch, guard.watch_1 = "Search", at
	rivet_went(guard, "watch")

	rivet_tie(task.delay(6, rivet_thread("`after` at guards.rivet:161", function()
		guard.watch, guard.watch_1 = "Patrol", nearest_stop(guard.route, guard.body.Position)
		rivet_went(guard, "watch")
	end, true)), rivet_state_life(guard, "watch"))
end

local function chase(guard: {any}, thief)
	local _40
	local _41 = guard.watch

	if _41 == "Patrol" then
		_40 = 1
	elseif _41 == "Listen" then
		_40 = 2
	elseif _41 == "Chase" then
		_40 = 3
	else
		_40 = 4
	end

	rivet_go(rivet_goes_Watch, _40, 3, "guard.watch")
	guard.watch, guard.watch_1 = "Chase", thief
	rivet_went(guard, "watch")
	guard.seen = workspace:GetServerTimeNow()
	guard.last = sight_of(guard, thief) or guard.body.Position
	ring()
end

local function step(guard: {any}, dt: number)
	local speed: number = Watch_speed({guard.watch, guard.watch_1}) * (if alarm == Alarm_Quiet then 1 else 1.3)
	local _42 = guard.watch

	if _42 == "Patrol" then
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
	elseif _42 == "Listen" then
		local at = guard.watch_1
		face(guard, at)
		local thief = spotted(guard)

		if thief ~= nil then
			chase(guard, thief)
		end
	elseif _42 == "Chase" then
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
	local _43
	local _44 = guard.watch

	if _44 == "Patrol" then
		_43 = LANTERN
	elseif _44 == "Listen" or _44 == "Search" then
		_43 = WARY
	else
		_43 = ALERT
	end

	guard_lantern.Color = _43
	guard_sign.TextColor3 = guard_lantern.Color
end

RunService.Heartbeat:Connect(rivet_thread("`on` at guards.rivet:249", @native function(dt: number)
	for _, guard: {any} in guards do
		step(guard, dt)
	end
end, true))

local function listening(guard: {any})
	local _45 = guard.watch

	if _45 == "Listen" then
		return true
	else
		return false
	end
end

local function searching(guard: {any})
	local _46 = guard.watch

	if _46 == "Search" then
		return true
	else
		return false
	end
end

local function build_hall()
	local it_____ = workspace:FindFirstChild("Baseplate")

	if it_____ ~= nil then
		it_____:Destroy()
	end

	local it______ = workspace:FindFirstChild("SpawnLocation")

	if it______ ~= nil then
		it______:Destroy()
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
			local _47 = Instance.new("Part")
			_47.Name = "Floor"
			_47.Size = Vector3.new(HALL_X, 2, HALL_Z)
			_47.CFrame = CFrame.new(0, -1, 0)
			_47.Color = FLOOR
			_47.Material = Enum.Material.WoodPlanks
			_47.Anchored = true
			_47.Parent = hall
		end

		local half_Z: number = half.Z

		do
			local _48 = Instance.new("Part")
			_48.Name = "Terrace"
			_48.Size = Vector3.new(60, 2, 28)
			_48.CFrame = CFrame.new(0, -1, half_Z + 14)
			_48.Color = TERRACE
			_48.Material = Enum.Material.Slate
			_48.Anchored = true
			_48.Parent = hall
		end

		do
			local _49 = Instance.new("SpawnLocation")
			_49.Name = "Start"
			_49.Size = Vector3.new(10, 1, 6)
			_49.CFrame = CFrame.new(START + Vector3.new(0, -2.5, 4))
			_49.Color = TERRACE
			_49.Material = Enum.Material.Slate
			_49.Anchored = true
			_49.Neutral = true
			_49.Parent = hall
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
				local _50 = Instance.new("TextLabel")
				_50.Text = "Bring gems here"
				_50.Size = UDim2.new(1, 0, 1, 0)
				_50.BackgroundTransparency = 1
				_50.TextColor3 = LANTERN
				_50.TextStrokeTransparency = 0.3
				_50.TextScaled = true
				_50.Font = Enum.Font.BuilderSansBold
				_50.Parent = billboardgui
			end
		end

		billboardgui.Parent = part_
	end

	part_.Parent = hall
	return part_
end

function wall(size: vector, at: vector)
	local _51 = Instance.new("Part")
	_51.Name = "Wall"
	_51.Size = size
	_51.CFrame = CFrame.new(at)
	_51.Color = WALL
	_51.Material = Enum.Material.Plaster
	_51.Anchored = true
	return _51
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
					local _52 = Instance.new("Part")
					_52.Name = "Painting"
					_52.Size = if size_X_ > size_Z_ then Vector3.new(size_X_ * 0.6, 4, 0.2) else Vector3.new(0.2, 4, size_Z_ * 0.6)
					_52.CFrame = CFrame.new(at + across * side * (thick / 2 + 0.1) + Vector3.new(0, 1, 0))
					_52.Color = FRAME
					_52.Material = Enum.Material.Wood
					_52.Anchored = true
					_52.CanQuery = false
					_52.Parent = part__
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
			local _53 = Instance.new("PointLight")
			_53.Color = LANTERN
			_53.Range = 26
			_53.Brightness = 0.6
			_53.Parent = part___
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
		local _54 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _54 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _54
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _55 = math.floor(math.max(seconds, 0) + 1e-6)
	if _55 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_55)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _56 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _56 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_56 / scale, places)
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
