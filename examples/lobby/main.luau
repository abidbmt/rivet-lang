--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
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
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_status = Instance.new("RemoteEvent")
remote_status.Name = "status"
remote_status.Parent = rivet_remotes
local remote_shout = Instance.new("RemoteEvent")
remote_shout.Name = "shout"
remote_shout.Parent = rivet_remotes
local remote_knocked = Instance.new("RemoteEvent")
remote_knocked.Name = "knocked"
remote_knocked.Parent = rivet_remotes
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
local Record = rivet_saved("Record", function()
	return {wins = 0, played = 0}
end, {wins = "int", played = "int"})
local standing
local LOBBY = Vector3.new(0, 3, 0)
local ARENA = Vector3.new(0, 80, 160)
do
	local _1 = Instance.new("Part")
	_1.Name = "Lobby"
	_1.Size = Vector3.new(70, 2, 70)
	_1.CFrame = CFrame.new(Vector3.new(0, -1, 0))
	_1.Color = Color3.fromRGB(110, 160, 110)
	_1.Material = Enum.Material.Grass
	_1.Anchored = true
	_1.Parent = workspace
end
do
	local _2 = Instance.new("SpawnLocation")
	_2.Size = Vector3.new(10, 1, 10)
	_2.CFrame = CFrame.new(Vector3.new(0, 0.5, 0))
	_2.Anchored = true
	_2.Parent = workspace
end
local counters = {}
Record.loaded:Connect(function(player, record)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	local _3 = Instance.new("IntValue")
	_3.Name = "Wins"
	_3.Value = record.wins
	_3.Parent = stats
	counters[player] = _3
end)
Players.PlayerRemoving:Connect(function(player)
	counters[player] = nil
end)
local function add_win(player)
	local record = Record.saves[player]
	if record == nil then
		return
	end
	record.wins += 1
	local counter = counters[player]
	if counter == nil then
		return
	end
	counter.Value = record.wins
end
local function add_played(player)
	local record = Record.saves[player]
	if record == nil then
		return
	end
	record.played += 1
end
local function root_of(player)
	local character = player.Character
	if character == nil then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid ~= nil and not humanoid:IsA("Humanoid") then
		humanoid = nil
	end
	if humanoid == nil then
		return nil
	end
	if humanoid.Health <= 0 then
		return nil
	end
	return humanoid.RootPart
end
local function send(player, to)
	local character = player.Character
	if character == nil then
		return
	end
	character:PivotTo(CFrame.new(to))
end
local function build_arena()
	local arena = Instance.new("Folder")
	arena.Name = "Arena"
	arena.Parent = workspace
	for x = 1, 9 do
		for z = 1, 9 do
			local light = (x + z) % 2 == 0
			local tile = Instance.new("Part")
			tile.Name = "Tile"
			tile.Size = Vector3.new(7.7, 1, 7.7)
			tile.CFrame = CFrame.new(ARENA + Vector3.new((x - 5) * 8, 0, (z - 5) * 8))
			tile.Color = if light then Color3.fromRGB(235, 235, 245) else Color3.fromRGB(150, 160, 200)
			tile.Material = Enum.Material.SmoothPlastic
			tile.Anchored = true
			tile.Parent = arena
			local stepped = false
			tile.Touched:Connect(function(hit)
				if stepped then
					return
				end
				local character = hit.Parent
				if character ~= nil and not character:IsA("Model") then
					character = nil
				end
				if character == nil then
					return
				end
				local player = Players:GetPlayerFromCharacter(character)
				if player ~= nil then
					stepped = true
					tile.Color = Color3.fromRGB(230, 70, 60)
					rivet_until(task.delay(0.5, function()
						tile.Anchored = false
						tile.CanCollide = false
					end), arena)
				end
			end)
		end
	end
	return arena
end
local function play(players)
	local arena = build_arena()
	local alive = {}
	for _, player in players do
		local root = root_of(player)
		if root ~= nil then
			send(player, ARENA + Vector3.new(math.random(-3, 3) * 8, 4, math.random(-3, 3) * 8))
			table.insert(alive, player)
			add_played(player)
		end
	end
	if #alive < 1 then
		arena:Destroy()
		return
	end
	local alone = #alive == 1
	rivet_until(Players.PlayerRemoving:Connect(function(player)
		do
			local _4 = 0
			for _5 = 1, #alive do
				local p = alive[_5]
				if p ~= player then
					_4 += 1
					alive[_4] = p
				end
			end
			for _5 = #alive, _4 + 1, -1 do
				alive[_5] = nil
			end
		end
	end), arena)
	local sweeper = Instance.new("Part")
	sweeper.Name = "Sweeper"
	sweeper.Size = Vector3.new(36, 2, 2)
	sweeper.CFrame = CFrame.new(ARENA + Vector3.new(0, 2.5, 0))
	sweeper.Color = Color3.fromRGB(250, 170, 40)
	sweeper.Material = Enum.Material.Neon
	sweeper.Anchored = true
	sweeper.CanCollide = false
	sweeper.Parent = arena
	local angle = 0
	local speed = 0.5
	local hit_at = {}
	rivet_until(RunService.Heartbeat:Connect(function(dt)
		speed += dt * 0.02
		angle += speed * dt
		sweeper.CFrame = CFrame.new(ARENA + Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, angle, 0)
		local now = os.clock()
		for _, player in alive do
			if now < (hit_at[player] or 0) then
				continue
			end
			local root = root_of(player)
			if root == nil then
				continue
			end
			local offset = root.Position - sweeper.Position
			local along = offset:Dot(sweeper.CFrame.RightVector)
			local across = offset:Dot(sweeper.CFrame.LookVector)
			if math.abs(along) < 18 and math.abs(offset.Y) < 4 and math.abs(across) < 2.5 then
				hit_at[player] = now + 1
				local side = if across > 0 then 1 else -1
				remote_knocked:FireClient(player, sweeper.CFrame.LookVector * side * 70 + Vector3.new(0, 35, 0))
			end
		end
	end), arena)
	remote_shout:FireAllClients("Go! Don't fall")
	local start = os.clock()
	local ends = start + 90
	while os.clock() < ends do
		task.wait(0.25)
		do
			local _6 = 0
			for _7 = 1, #alive do
				local player = alive[_7]
				if standing(player) then
					_6 += 1
					alive[_6] = player
				end
			end
			for _7 = #alive, _6 + 1, -1 do
				alive[_7] = nil
			end
		end
		local alive_len = #alive
		if alive_len == 0 or not alone and alive_len == 1 then
			break
		end
		remote_status:FireAllClients(`{alive_len} standing, {math.ceil(ends - os.clock())} s left`)
	end
	if alone then
		if #alive == 1 then
			remote_shout:FireAllClients("You lasted the whole match!")
			add_win(alive[1] or rivet_past_end(alive, 1))
		else
			remote_shout:FireAllClients(`You lasted {math.floor(os.clock() - start)} s`)
		end
	else
		local alive_len_ = #alive
		if alive_len_ == 1 then
			remote_shout:FireAllClients(`{(alive[1] or rivet_past_end(alive, 1)).Name} wins!`)
			add_win(alive[1] or rivet_past_end(alive, 1))
		elseif alive_len_ > 1 then
			remote_shout:FireAllClients(`Time! {alive_len_} players share the win`)
			for _, player in alive do
				add_win(player)
			end
		else
			remote_shout:FireAllClients("Nobody is left standing")
		end
	end
	arena:Destroy()
	for _, player in alive do
		send(player, LOBBY)
	end
end
function standing(player)
	local root = root_of(player)
	if root == nil then
		return false
	end
	if root.Position.Y >= 50 then
		return true
	end
	remote_shout:FireAllClients(`{player.Name} fell`)
	send(player, LOBBY)
	return false
end
local function wait_in_lobby()
	local left = 15
	while left > 0 do
		if #Players:GetPlayers() < 1 then
			remote_status:FireAllClients("Waiting for players")
			left = 15
		else
			remote_status:FireAllClients(`Next match in {left}`)
			left -= 1
		end
		task.wait(1)
	end
end
task.spawn(function()
	while true do
		wait_in_lobby()
		remote_status:FireAllClients("Match on")
		play(Players:GetPlayers())
	end
end)
rivet_saved_start({Record})
return nil
