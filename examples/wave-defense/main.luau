--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread
do
	local map, files, shift = "1 0 504 2 505 10 506 29 507 30 508 31 509 30 510 32 511 30 512 29 513 36 514 37 515 38 516 37 517 39 518 37 519 36 520 79 521 80 522 81 523 82 524 83 525 86 526 87 527 88 528 89 530 90 531 91 532 92 533 93 534 94 535 95 536 96 537 89 539 99 540 100 541 101 542 102 544 103 545 104 546 105 547 107 548 108 549 109 550 110 551 111 552 112 553 114 554 115 555 116 556 117 557 118 558 119 559 120 560 123 561 124 562 125 565 130 566 132 567 133 570 134 576 137 577 138 579 141 580 142 584 143 585 144 589 145 591 149 592 150 595 149 596 153 597 154 601 155 602 156 604 157 605 158 607 160 608 161 609 162 610 163 612 165 618 166 619 167 620 168 621 169 622 170 623 171 624 172 625 173 626 175 627 176 628 177 629 178 631 153 640 182 641 183 642 184 648 185 650 187 652 188 653 189 654 190 656 192 659 193 660 194 662 196 664 197 665 198 666 199 668 201 672 205 674 206 676 208 677 209 681 213 682 214 688 222 689 223 690 224 691 225 693 227 698 228 700 229 702 231 703 232 704 233 705 234 706 235 708 237 710 238 711 239 712 240 713 241 714 242 715 243 716 244 717 246 718 247 720 249 725 254 726 255 729 256 730 257 734 260 760 261 762 262 763 263 764 264 767 267 781 270 782 271 785 272 789 277 790 278 792 279 793 280 794 281 795 282 796 283 797 284 798 285 799 286 800 287 801 288 802 289 803 290 804 292 816 296 817 297 818 298 822 299 823 300 826 303 827 304 828 305 829 306 832 307 835 309 836 310 838 312 840 315 841 316 845 318 848 319 849 320 850 321 854 325 855 326 857 328 858 329 860 331 861 332 863 334 866 337 870 341 874 342 875 343 876 344 880 348 881 349 882 350 886 356 887 357 888 358 889 359 890 360 891 361 892 362 894 0", {"main.rivet", 0}, debug.info(1, "l") - 10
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
	function rivet_thread(started: string, f: (...any) -> ...any): (...any) -> ()
		return function(...)
			local ok, message = xpcall(f, trace, ...)
			if not ok then
				error(`{message}\n  in the {started}`, 0)
			end
		end
	end
end
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_build = Instance.new("RemoteEvent")
remote_build.Name = "build"
remote_build.Parent = rivet_remotes
local remote_say = Instance.new("RemoteEvent")
remote_say.Name = "say"
remote_say.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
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
		return type(raw) == "string" and shape.cases[raw] == true, raw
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
			local key = if shape.key == "int" then tonumber(k) else k
			local key_fits = rivet_decode(shape.key, key)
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
		return true, v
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
			out[tostring(k)] = value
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
local function rivet_saved_start(kinds: { any })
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
				if last then
					meta.rivet_lock = nil
				end
				return out, { player.UserId }, meta
			end)
		end)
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
		local session = { lock = lock, record = record, live = ok, busy = false, again = false, final = false }
		if ok then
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
local Progress = rivet_saved("Progress", function()
	return {coins = 40, best_wave = 0}
end, {
	{"coins", "int", nil},
	{"best_wave", "int", nil},
}, false)
local PATH = {Vector3.new(-48, 1, -40), Vector3.new(-48, 1, 24), Vector3.new(0, 1, 24), Vector3.new(0, 1, -24), Vector3.new(48, 1, -24), Vector3.new(48, 1, 40)}
local WAVES = {5, 8, 12, 18, 25}
local function price(kind)
	if kind == "Turret" then
		return 20
	else
		return 5
	end
end
local function name(kind)
	if kind == "Turret" then
		return "turret"
	else
		return "wall"
	end
end
local enemies = {part = {}, position = {}, next = {}, health = {}, goal = {}, goal_1 = {}, goal_2 = {}}
local buildings = {}
local grid = {}
local base_health = 10
local round = {"Lobby", os.clock() + 15}
for i = 1, #PATH - 1 do
	local a = (PATH[i] or rivet_past_end(PATH, i)) - Vector3.new(0, 0.9, 0)
	local b = (PATH[i + 1] or rivet_past_end(PATH, i + 1)) - Vector3.new(0, 0.9, 0)
	do
		local _1 = Instance.new("Part")
		_1.Name = "Path"
		_1.Size = Vector3.new(6, 0.2, vector.magnitude(b - a) + 6)
		_1.CFrame = CFrame.lookAt((a + b) / 2, b)
		_1.Color = Color3.fromRGB(200, 170, 110)
		_1.Material = Enum.Material.Sand
		_1.Anchored = true
		_1.Parent = workspace
	end
end
local base = Instance.new("Part")
base.Name = "Base"
base.Size = Vector3.new(10, 6, 10)
local _2 = #PATH
base.CFrame = CFrame.new((PATH[_2] or rivet_past_end(PATH, _2)) + Vector3.new(0, 2, 0))
base.Color = Color3.fromRGB(240, 220, 120)
base.Anchored = true
base.Parent = workspace
local sign = Instance.new("BillboardGui")
sign.Size = UDim2.new(0, 360, 0, 60)
sign.StudsOffset = Vector3.new(0, 7, 0)
sign.AlwaysOnTop = true
sign.Adornee = base
sign.Parent = base
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 1, 0)
status.BackgroundTransparency = 1
status.TextScaled = true
status.TextColor3 = Color3.fromRGB(255, 255, 255)
status.TextStrokeTransparency = 0
status.Parent = sign
local function show(text)
	if status.Text ~= text then
		status.Text = text
	end
end
local counters = {}
Progress.loaded:Connect(rivet_thread("`on` at main.rivet:132", function(player, progress)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	local _3 = Instance.new("IntValue")
	_3.Name = "Coins"
	_3.Value = progress.coins
	_3.Parent = stats
	counters[player] = _3
end))
Players.PlayerRemoving:Connect(rivet_thread("`on` at main.rivet:137", function(player)
	counters[player] = nil
end))
local function pay(player, coins)
	local progress = Progress.saves[player]
	if progress == nil then
		return
	end
	progress.coins += coins
	local counter = counters[player]
	if counter == nil then
		return
	end
	counter.Value = progress.coins
end
local function key_of(at)
	local _4 = math.floor(at.X / 4 + 0.5) * 1000 + math.floor(at.Z / 4 + 0.5)
	if _4 * 0 ~= 0 then rivet_whole("math.floor") end
	return _4
end
local function build(player, kind, at)
	local progress = Progress.saves[player]
	if progress == nil then
		return
	end
	local cost = price(kind)
	local progress_coins = progress.coins
	if progress_coins < cost then
		remote_say:FireClient(player, `A {name(kind)} costs {cost} coins, and you have {progress_coins}`)
		return
	end
	local key = key_of(at)
	if grid[key] ~= nil or vector.magnitude(at) > 120 then
		remote_say:FireClient(player, "You can't build there")
		return
	end
	local _5 = math.floor(at.X / 4 + 0.5) * 4
	if _5 * 0 ~= 0 then rivet_whole("math.floor") end
	local _6 = _5
	local _7 = math.floor(at.Z / 4 + 0.5) * 4
	if _7 * 0 ~= 0 then rivet_whole("math.floor") end
	local spot = Vector3.new(_6, 0, _7)
	local height = if kind == "Turret" then 5 else 3
	local part = Instance.new("Part")
	part.Name = name(kind)
	part.Size = Vector3.new(4, height, 4)
	part.CFrame = CFrame.new(spot + Vector3.new(0, height / 2, 0))
	part.Color = if kind == "Turret" then Color3.fromRGB(60, 120, 230) else Color3.fromRGB(130, 130, 130)
	part.Anchored = true
	part.Parent = workspace
	local building = {kind = kind, owner = player, key = key, center = spot, part = part, health = 40, next_shot = 0}
	table.insert(buildings, building)
	grid[key] = building
	pay(player, -cost)
end
remote_build.OnServerEvent:Connect(rivet_thread("remote `build`", function(player, kind, at)
	if not (kind == "Turret" or kind == "Wall") then
		return
	end
	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end
	build(player, kind, at)
end))
local function step(now, dt)
	local reach = 6 * dt
	local PATH = PATH
	local PATH_len = #PATH
	local grid = grid
	do
		local enemies_position, enemies_next, enemies_health, enemies_goal, enemies_goal_1, enemies_goal_2 = enemies.position, enemies.next, enemies.health, enemies.goal, enemies.goal_1, enemies.goal_2
		for enemy = 1, #enemies.part do
			local _8 = enemies_goal[enemy]
			if _8 == "Walking" then
				local enemy_next = enemies_next[enemy]
				if enemy_next > PATH_len then
					base_health -= 1
					enemies_health[enemy] = 0
					continue
				end
				local enemy_position = enemies_position[enemy]
				local building = grid[key_of(enemy_position)]
				if building ~= nil then
					enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Hitting", building, now + 1
					continue
				end
				local PATH_item = PATH[enemy_next] or rivet_past_end(PATH, enemy_next)
				local offset = PATH_item - enemy_position
				if vector.magnitude(offset) <= reach then
					enemies_position[enemy] = PATH_item
					enemies_next[enemy] = enemy_next + 1
				else
					enemies_position[enemy] = enemy_position + vector.normalize(offset) * reach
				end
			elseif _8 == "Hitting" then
				local building, next_swing = enemies_goal_1[enemy], enemies_goal_2[enemy]
				local building_health = building.health
				if building_health <= 0 then
					enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Walking", false, false
				elseif now >= next_swing then
					building.health = building_health - 10
					enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Hitting", building, now + 1
				end
			else
				local ends = enemies_goal_1[enemy]
				if now >= ends then
					enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Walking", false, false
				end
			end
		end
	end
end
local function fire(now)
	for _, turret in buildings do
		if turret.kind ~= "Turret" or now < turret.next_shot then
			continue
		end
		local turret_center = turret.center
		local turret_owner = turret.owner
		do
			local enemies_position, enemies_health, enemies_goal, enemies_goal_1, enemies_goal_2 = enemies.position, enemies.health, enemies.goal, enemies.goal_1, enemies.goal_2
			for enemy = 1, #enemies.part do
				local enemy_health = enemies_health[enemy]
				if enemy_health <= 0 or vector.magnitude(enemies_position[enemy] - turret_center) > 20 then
					continue
				end
				turret.next_shot = now + 0.6
				enemies_health[enemy] = enemy_health - 5
				enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Stunned", now + 0.3, false
				if enemies_health[enemy] <= 0 then
					pay(turret_owner, 2)
				end
				local enemy_position_ = enemies_position[enemy]
				local shot = Instance.new("Part")
				shot.Size = Vector3.new(0.3, 0.3, vector.magnitude(enemy_position_ - turret_center))
				shot.CFrame = CFrame.lookAt((enemy_position_ + turret_center) / 2, enemy_position_)
				shot.Color = Color3.fromRGB(255, 240, 120)
				shot.Material = Enum.Material.Neon
				shot.Anchored = true
				shot.CanCollide = false
				shot.Parent = workspace
				task.delay(0.1, rivet_thread("`after` at main.rivet:246", function()
					shot:Destroy()
				end))
				break
			end
		end
	end
end
local function clear()
	do
		local enemies_part, enemies_health = enemies.part, enemies.health
		for enemy = 1, #enemies_part do
			if enemies_health[enemy] <= 0 then
				enemies_part[enemy]:Destroy()
			end
		end
	end
	do
		local enemies_part, enemies_position, enemies_next, enemies_health, enemies_goal, enemies_goal_1, enemies_goal_2 = enemies.part, enemies.position, enemies.next, enemies.health, enemies.goal, enemies.goal_1, enemies.goal_2
		local _9 = 0
		local _10 = #enemies_part
		for enemy = 1, _10 do
			if enemies_health[enemy] > 0 then
				_9 += 1
				enemies_part[_9] = enemies_part[enemy]
				enemies_position[_9] = enemies_position[enemy]
				enemies_next[_9] = enemies_next[enemy]
				enemies_health[_9] = enemies_health[enemy]
				enemies_goal[_9] = enemies_goal[enemy]
				enemies_goal_1[_9] = enemies_goal_1[enemy]
				enemies_goal_2[_9] = enemies_goal_2[enemy]
			end
		end
		for _11 = _10, _9 + 1, -1 do
			enemies_part[_11] = nil
			enemies_position[_11] = nil
			enemies_next[_11] = nil
			enemies_health[_11] = nil
			enemies_goal[_11] = nil
			enemies_goal_1[_11] = nil
			enemies_goal_2[_11] = nil
		end
	end
	local grid = grid
	for _, building in buildings do
		if building.health <= 0 then
			building.part:Destroy()
			grid[building.key] = nil
		end
	end
	do
		local _12 = 0
		for _13 = 1, #buildings do
			local building = buildings[_13]
			if building.health > 0 then
				_12 += 1
				buildings[_12] = building
			end
		end
		for _13 = #buildings, _12 + 1, -1 do
			buildings[_13] = nil
		end
	end
end
local function draw()
	do
		local enemies_part, enemies_position = enemies.part, enemies.position
		for enemy = 1, #enemies_part do
			enemies_part[enemy].CFrame = CFrame.new(enemies_position[enemy])
		end
	end
end
local function spawn_wave(wave)
	local PATH_item_ = PATH[1] or rivet_past_end(PATH, 1)
	local back = vector.normalize(PATH_item_ - (PATH[2] or rivet_past_end(PATH, 2)))
	for i = 1, WAVES[wave] or rivet_past_end(WAVES, wave) do
		local position = PATH_item_ + back * (i * 4)
		local part = Instance.new("Part")
		part.Name = "Enemy"
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(2, 2, 2)
		part.Color = Color3.fromRGB(220, 50, 50)
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.CanCollide = false
		part.CFrame = CFrame.new(position)
		part.Parent = workspace
		do
			local _14 = #enemies.part + 1
			enemies.part[_14] = part
			enemies.position[_14] = position
			enemies.next[_14] = 1
			enemies.health[_14] = 20
			enemies.goal[_14] = "Walking"
			enemies.goal_1[_14] = false
			enemies.goal_2[_14] = false
		end
	end
end
local function end_round(now, waves_held)
	for _, player in Players:GetPlayers() do
		local progress = Progress.saves[player]
		if progress == nil then
			continue
		end
		if waves_held > progress.best_wave then
			progress.best_wave = waves_held
		end
	end
	local won = waves_held == #WAVES
	remote_say:FireAllClients(if won then "The base held!" else `The base fell after {waves_held} waves`)
	show(if won then "The base held!" else "The base fell")
	do
		local enemies_health = enemies.health
		for enemy = 1, #enemies.part do
			enemies_health[enemy] = 0
		end
	end
	for _, building in buildings do
		building.health = 0
	end
	round = {"Over", now + 10}
end
local function step_round(now)
	local _15 = round
	local _16 = _15[1]
	if _16 == "Lobby" then
		local starts = _15[2]
		local _17 = math.ceil(starts - now)
		if _17 * 0 ~= 0 then rivet_whole("math.ceil") end
		show(`Wave 1 in {_17}`)
		if now >= starts then
			round = {"Fighting", 1}
			spawn_wave(1)
		end
	elseif _16 == "Fighting" then
		local wave = _15[2]
		if base_health <= 0 then
			end_round(now, wave - 1)
		elseif #enemies.part == 0 then
			for _, player in Players:GetPlayers() do
				pay(player, 10)
			end
			if wave == #WAVES then
				end_round(now, wave)
			else
				round = {"Resting", wave, now + 6}
			end
		else
			show(`Wave {wave} of {#WAVES}, base {base_health}`)
		end
	elseif _16 == "Resting" then
		local wave, ends = _15[2], _15[3]
		local _18 = wave + 1
		local _19 = math.ceil(ends - now)
		if _19 * 0 ~= 0 then rivet_whole("math.ceil") end
		show(`Wave {_18} in {_19}`)
		if now >= ends then
			round = {"Fighting", wave + 1}
			spawn_wave(wave + 1)
		end
	else
		local again = _15[2]
		if now >= again then
			base_health = 10
			round = {"Lobby", now + 15}
		end
	end
end
RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:356", function(dt)
	local now = os.clock()
	step(now, dt)
	fire(now)
	clear()
	draw()
	step_round(now)
end))
rivet_saved_start({Progress})
return nil
