--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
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
local function rivet_saved(name: string, fresh: () -> any, shape: { [string]: string })
	local handlers = {}
	return {
		name = name,
		fresh = fresh,
		shape = shape,
		saves = {},
		loaded_ok = {},
		handlers = handlers,
		loaded = { Connect = function(_, f) table.insert(handlers, f) end },
	}
end
local function rivet_saved_start(kinds: { any })
	local Players = game:GetService("Players")
	local DataStoreService = game:GetService("DataStoreService")
	-- Three tries, a second and two apart; none more once the place is refused.
	local function attempt(f)
		local err
		for try = 1, 3 do
			local ok, result = pcall(f)
			if ok then
				return true, result
			end
			err = result
			local text = tostring(err)
			if string.find(text, "403", 1, true) or string.find(text, "publish", 1, true) then
				break
			end
			if try < 3 then
				task.wait(try)
			end
		end
		return false, err
	end
	local function fits(kind, v)
		if kind == "int" then
			return type(v) == "number" and v // 1 == v and v * 0 == 0
		elseif kind == "number" then
			return type(v) == "number" and v * 0 == 0
		elseif kind == "string" then
			return type(v) == "string"
		end
		return type(v) == "boolean"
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
	local function save(saved, player, record)
		if not saved.loaded_ok[player] then
			return
		end
		local data = {}
		for key in saved.shape do
			data[key] = record[key]
		end
		local ok, err = attempt(function()
			store(saved):UpdateAsync("player_" .. player.UserId, function()
				return data
			end)
		end)
		if not ok then
			warn(`{saved.name} for {player.Name} was not saved: {err}`)
		end
	end
	local function load(player)
		for _, saved in kinds do
			task.spawn(function()
				local ok, data = attempt(function()
					return store(saved):GetAsync("player_" .. player.UserId)
				end)
				if player.Parent == nil then
					return
				end
				local record = saved.fresh()
				if ok then
					if type(data) == "table" then
						for key, kind in saved.shape do
							if fits(kind, data[key]) then
								record[key] = data[key]
							end
						end
					end
					saved.loaded_ok[player] = true
				else
					warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {data}`)
				end
				saved.saves[player] = record
				for _, f in saved.handlers do
					task.spawn(f, player, record)
				end
			end)
		end
	end
	Players.PlayerAdded:Connect(load)
	for _, player in Players:GetPlayers() do
		load(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		for _, saved in kinds do
			local record = saved.saves[player]
			saved.saves[player] = nil
			if record ~= nil then
				save(saved, player, record)
			end
			saved.loaded_ok[player] = nil
		end
	end)
	local function save_all()
		local waiting = 0
		for _, saved in kinds do
			for player, record in saved.saves do
				waiting += 1
				task.spawn(function()
					save(saved, player, record)
					waiting -= 1
				end)
			end
		end
		return function()
			return waiting == 0
		end
	end
	game:BindToClose(function()
		local done = save_all()
		local started = os.clock()
		while not done() and os.clock() - started < 25 do
			task.wait(0.1)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(60)
			save_all()
		end
	end)
end
local Progress = rivet_saved("Progress", function()
	return {coins = 40, best_wave = 0}
end, {coins = "int", best_wave = "int"})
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
Progress.loaded:Connect(function(player, progress)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	local _3 = Instance.new("IntValue")
	_3.Name = "Coins"
	_3.Value = progress.coins
	_3.Parent = stats
	counters[player] = _3
end)
Players.PlayerRemoving:Connect(function(player)
	counters[player] = nil
end)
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
	return math.floor(at.X / 4 + 0.5) * 1000 + math.floor(at.Z / 4 + 0.5)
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
	local spot = Vector3.new(math.floor(at.X / 4 + 0.5) * 4, 0, math.floor(at.Z / 4 + 0.5) * 4)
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
remote_build.OnServerEvent:Connect(function(player, kind, at)
	if not (kind == "Turret" or kind == "Wall") then
		return
	end
	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end
	build(player, kind, at)
end)
local function step(now, dt)
	local reach = 6 * dt
	local PATH = PATH
	local PATH_len = #PATH
	local grid = grid
	do
		local enemies_position, enemies_next, enemies_health, enemies_goal, enemies_goal_1, enemies_goal_2 = enemies.position, enemies.next, enemies.health, enemies.goal, enemies.goal_1, enemies.goal_2
		for enemy = 1, #enemies.part do
			local _4 = enemies_goal[enemy]
			if _4 == "Walking" then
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
			elseif _4 == "Hitting" then
				local building, next_swing = enemies_goal_1[enemy], enemies_goal_2[enemy]
				local building_health = building.health
				if building_health <= 0 then
					enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Walking", false, false
				elseif now >= next_swing then
					building.health = building_health - 10
					enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Hitting", building, now + 1
				end
			else
				local until_ = enemies_goal_1[enemy]
				if now >= until_ then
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
				task.delay(0.1, function()
					shot:Destroy()
				end)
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
		local _5 = 0
		local _6 = #enemies_part
		for enemy = 1, _6 do
			if enemies_health[enemy] > 0 then
				_5 += 1
				enemies_part[_5] = enemies_part[enemy]
				enemies_position[_5] = enemies_position[enemy]
				enemies_next[_5] = enemies_next[enemy]
				enemies_health[_5] = enemies_health[enemy]
				enemies_goal[_5] = enemies_goal[enemy]
				enemies_goal_1[_5] = enemies_goal_1[enemy]
				enemies_goal_2[_5] = enemies_goal_2[enemy]
			end
		end
		for _7 = _6, _5 + 1, -1 do
			enemies_part[_7] = nil
			enemies_position[_7] = nil
			enemies_next[_7] = nil
			enemies_health[_7] = nil
			enemies_goal[_7] = nil
			enemies_goal_1[_7] = nil
			enemies_goal_2[_7] = nil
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
		local _8 = 0
		for _9 = 1, #buildings do
			local building = buildings[_9]
			if building.health > 0 then
				_8 += 1
				buildings[_8] = building
			end
		end
		for _9 = #buildings, _8 + 1, -1 do
			buildings[_9] = nil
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
			local _10 = #enemies.part + 1
			enemies.part[_10] = part
			enemies.position[_10] = position
			enemies.next[_10] = 1
			enemies.health[_10] = 20
			enemies.goal[_10] = "Walking"
			enemies.goal_1[_10] = false
			enemies.goal_2[_10] = false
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
	local _11 = round
	local _12 = _11[1]
	if _12 == "Lobby" then
		local starts = _11[2]
		show(`Wave 1 in {math.ceil(starts - now)}`)
		if now >= starts then
			round = {"Fighting", 1}
			spawn_wave(1)
		end
	elseif _12 == "Fighting" then
		local wave = _11[2]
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
	elseif _12 == "Resting" then
		local wave, until_ = _11[2], _11[3]
		show(`Wave {wave + 1} in {math.ceil(until_ - now)}`)
		if now >= until_ then
			round = {"Fighting", wave + 1}
			spawn_wave(wave + 1)
		end
	else
		local again = _11[2]
		if now >= again then
			base_health = 10
			round = {"Lobby", now + 15}
		end
	end
end
RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()
	step(now, dt)
	fire(now)
	clear()
	draw()
	step_round(now)
end)
rivet_saved_start({Progress})
return nil
