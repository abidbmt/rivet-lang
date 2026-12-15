--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from until-body.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rivet_thread

do
	local map, files, shift = "1 0 521 17 522 18 523 19 524 20 526 23 527 24 529 26 530 27 533 30 535 32 536 33 540 38 541 39 542 40 545 43 546 44 548 46 549 47 550 48 551 49 556 55 557 56 560 57 561 58 564 61 582 63 583 64 587 65 588 66 593 73 594 74 595 75 598 78 599 79 601 81 602 82 603 83 605 85 609 89 610 90 613 93 614 94 615 95 617 97 622 103 623 104 624 105 627 108 628 109 629 110 631 112 632 113 636 117 637 118 638 119 641 122 643 123 661 125 664 126 665 127 669 131 671 133 672 137 673 138 674 139 676 141 677 142 680 145 681 146 685 133 686 152 687 153 688 152 690 181 691 182 692 183 694 186 695 187 701 188 702 189 703 190 704 191 705 192 706 193 712 195 713 196 717 197 718 198 722 202 725 210 726 211 732 212 738 213 739 214 741 216 742 217 745 220 746 221 747 222 748 223 749 224 750 225 752 227 753 228 754 229 758 233 759 234 760 235 761 236 766 241 767 242 768 243 772 247 773 248 776 251 777 248 779 256 780 257 781 258 787 260 788 261 791 264 792 265 794 267 795 268 801 270 802 271 807 277 808 278 814 279 820 281 821 282 824 285 825 286 826 287 828 289 829 290 833 294 834 295 835 296 838 299 840 300 858 302 861 303 862 304 866 309 867 310 868 311 870 313 871 314 874 317 875 318 878 319 882 323 883 324 884 325 887 328 892 332 893 333 894 334 897 337 898 338 900 340 901 341 907 345 909 347 910 352 911 353 912 354 914 356 915 357 918 360 919 361 923 375 924 376 925 377 931 378 932 379 934 381 935 382 939 385 940 386 943 389 944 390 949 395 950 396 953 398 954 399 958 402 959 403 962 406 963 407 968 0", {"rivet/players.rivet", 0, "rivet/lives.rivet", 155, "until-body.rivet", 372}, debug.info(1, "l") - 10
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

local rivet_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		rivet_logs = service
	end
end)

if rivet_logs == nil then
	local function fill(template: string, values: { [string]: any }): string
		local out, at = {}, 1

		while true do
			local brace = string.find(template, "[{}]", at)

			if brace == nil then
				table.insert(out, string.sub(template, at))
				return table.concat(out)
			end

			table.insert(out, string.sub(template, at, brace - 1))
			local c = string.sub(template, brace, brace)
			local close = string.find(template, "}", brace + 1, true)

			if string.sub(template, brace + 1, brace + 1) == c then
				table.insert(out, c)
				at = brace + 2
			elseif c == "{" and close ~= nil then
				local v = values[string.sub(template, brace + 1, close - 1)]
				table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
				at = close + 1
			else
				table.insert(out, c)
				at = brace + 1
			end
		end
	end

	rivet_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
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

local greet, give_life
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

	local g_stays_: {any} = g.stays

	for player, stay in table.clone(g_stays_) do
		g_stays_[player] = nil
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

local spawners: {any} = {}
local livings: {any} = {}
local lives_heard: boolean = false

@native local function life_stops(player, l: {any})
	local it = l.watch

	if it ~= nil then
		rivet_life_end(it)
	end

	l.watch = nil
	local life = l.life
	l.life = nil
	l.body = nil
	l.character = nil
	local ended = life

	if ended == nil then
		return
	end

	for _, s: {any} in table.clone(spawners) do
		local s_lives: {any} = s.lives
		local own = s_lives[player]

		if own ~= nil then
			s_lives[player] = nil
			rivet_life_end(own)
		end
	end

	rivet_life_end(ended)
end

@native local function life_begins(player, l: {any}, body)
	local character = rivet_as_kids(body, rivet_kids_Character, false)

	if character == nil then
		return false
	end

	local it_ = l.watch

	if it_ ~= nil then
		rivet_life_end(it_)
	end

	l.watch = nil
	local humanoid = rivet_child_sure(character, "Humanoid")

	if humanoid.Health <= 0 then
		return true
	end

	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	l.body = body
	l.character = character
	l.life = life
	l.watch = watch

	rivet_tie(humanoid:GetPropertyChangedSignal("Health"):Connect(rivet_thread("`on` at rivet/lives.rivet:72", function()
		if humanoid.Health <= 0 and l.life == life then
			life_stops(player, l)
		end
	end, true)), watch)

	if RunService:IsRunning() then
		rivet_tie(humanoid.Died:Connect(rivet_thread("`on` at rivet/lives.rivet:79", function()
			if l.life == life then
				life_stops(player, l)
			end
		end, true)), watch)
	end

	rivet_tie(body.Destroying:Connect(rivet_thread("`on` at rivet/lives.rivet:86", function()
		if l.life == life then
			life_stops(player, l)
		end
	end, true)), watch)

	for _, s: {any} in table.clone(spawners) do
		give_life(s, player)
	end

	return true
end

local function life_starts(player, l: {any}, body)
	life_stops(player, l)
	local b = body

	if b == nil then
		return
	end

	if life_begins(player, l, b) then
		return
	end

	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	l.watch = watch

	rivet_tie(b.ChildAdded:Connect(rivet_thread("`on` at rivet/lives.rivet:112", function()
		local now = player.Character

		if now ~= nil and not now:IsA("Model") then
			now = nil
		end

		if l.life == nil and now == b then
			life_begins(player, l, b)
		end
	end, true)), watch)
end

@native function give_life(s: {any}, player)
	local l: {any} = livings[player]

	if l == nil then
		return
	end

	local character = l.character

	if character == nil then
		return
	end

	if not s.live or l.life == nil or s.lives[player] ~= nil then
		return
	end

	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local run = s.heard
	s.lives[player] = life

	task.spawn(rivet_thread("`spawn` at rivet/lives.rivet:134", function()
		rivet_run(run, player, character, life)
	end))
end

@native local function drop_spawner(s: {any})
	if not s.live then
		return
	end

	s.live = false

	do
		local _7 = spawners
		local _8 = 0

		for _9 = 1, #_7 do
			local x = _7[_9]

			if x ~= s then
				_8 += 1
				_7[_8] = x
			end
		end

		for _9 = #_7, _8 + 1, -1 do
			_7[_9] = nil
		end
	end

	local s_lives_: {any} = s.lives

	for player, life in table.clone(s_lives_) do
		s_lives_[player] = nil
		rivet_life_end(life)
	end
end

local function lives_come(player, stay)
	local l: {any} = {body = nil, character = nil, life = nil, watch = nil}
	livings[player] = l

	rivet_tie(player.CharacterAdded:Connect(rivet_thread("`on` at rivet/lives.rivet:158", function(body)
		life_starts(player, l, body)
	end, true)), stay)

	rivet_tie(player.CharacterRemoving:Connect(rivet_thread("`on` at rivet/lives.rivet:162", function(body)
		local l_body = l.body

		if l_body == nil or l_body == body then
			life_stops(player, l)
		end
	end, true)), stay)

	stay:Connect(rivet_thread("`on` at rivet/lives.rivet:168", function()
		life_stops(player, l)
		livings[player] = nil
	end, true))

	local _10 = player.Character
	if _10 ~= nil and not _10:IsA("Model") then _10 = nil end
	life_starts(player, l, _10)
end

local function hear_lives()
	if lives_heard then
		return
	end

	lives_heard = true
	local always = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	local _11 = rivet_thread("`entered` at rivet/lives.rivet:185", function(player, stay)
		lives_come(player, stay)
	end, true)

	Players_entered(Players, _11, always)
end

hear_lives()

@native local function Players_spawned(self, heard, life)
	hear_lives()
	local s: {any} = {heard = heard, lives = {}, live = true}
	table.insert(spawners, s)

	for _, player in Players_playing(Players) do
		give_life(s, player)
	end

	life:Connect(rivet_thread("`on` at rivet/lives.rivet:205", function()
		drop_spawner(s)
	end, true))
end

Players.PlayerAdded:Connect(rivet_thread("`on` at until-body.rivet:3", function(player)
	rivet_until(player.CharacterAdded:Connect(rivet_thread("`on` at until-body.rivet:4", function(body)
		local character, _12, _13 = rivet_is_Character(body, false)

		if character == nil then
			return
		end

		local root = _13
		local carrying = rivet_life(body)

		rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at until-body.rivet:9", @native function()
			local character_Humanoid = rivet_child_sure(character, "Humanoid")
			character_Humanoid.Health += 1
		end, true)), character)

		rivet_until(task.delay(3, rivet_thread("`after` at until-body.rivet:13", function()
			rivet_logs:Output("{player.Name} still standing", { ["player.Name"] = player.Name })
		end, true)), root)

		carrying:Connect(rivet_thread("`on` at until-body.rivet:17", function()
			rivet_logs:Output("{player.Name} put it down", { ["player.Name"] = player.Name })
		end, true))
	end, true)), player)
end, true))

local _14 = rivet_thread("`spawned` at until-body.rivet:23", function(player, character, life)
	local glow = Instance.new("Highlight")
	glow.Parent = character

	rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at until-body.rivet:26", @native function()
		local character_Humanoid_ = rivet_child_sure(character, "Humanoid")
		character_Humanoid_.Health += 1
	end, true)), life)

	rivet_tie(task.delay(3, rivet_thread("`after` at until-body.rivet:30", function()
		rivet_logs:Output("{player.Name} still standing", { ["player.Name"] = player.Name })
	end, true)), life)

	life:Connect(rivet_thread("`on` at until-body.rivet:34", function()
		glow.FillColor = Color3.new(0.4, 0.4, 0.4)
	end, true))
end, true)

Players_spawned(Players, _14, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
return nil
