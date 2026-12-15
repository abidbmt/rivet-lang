-- Game 13, Hedge, played by a test player on real Roblox: the maze is built,
-- a firefly goes in the jar, the gardener comes after the light, the fountain
-- sets the jar free, a full jar takes no more, the gardener catches a carrier
-- and puts them back at the gate, then walks home. The client's screen is made
-- too, and follows the keeper. The game's package, astar, comes from its
-- build/rivet.rbxm, which tests/roblox/run.py sends beside this task.
local real = game
local input = ({ ... })[1]
local store = real:GetService("DataStoreService"):GetDataStore("Keeper")

{{SERVERS}}

local function tidy()
	for _, d in workspace:GetChildren() do
		if d.Name == "Garden" or d.Name == "Ava" then
			d:Destroy()
		end
	end
	local earlier = real:GetService("ServerStorage"):FindFirstChild("HedgeCheck")
	if earlier then
		earlier:Destroy()
	end
end
tidy()

-- The game's own Rivet folder, with its Packages, in ServerStorage for this run.
local rivet = real:GetService("SerializationService"):DeserializeInstancesAsync(input.BinaryInput)[1]
rivet.Name = "HedgeCheck"
rivet.Parent = real:GetService("ServerStorage")
local PACKAGES = rivet:FindFirstChild("Packages")

-- The game carves its maze from the clock; here it is carved from seed 14,
-- whose maze has 6 dead ends, so every run plays the same maze.
local SEED = 14
local function program(game, Instance, expose)
	local os = setmetatable({ time = function() return SEED end }, { __index = os })
{{PROGRAM}}
end

-- A player's client, whose remotes the test fires, with its screen put in a
-- Folder standing in for the PlayerGui.
local heard = {}
local gui = RealInstance.new("Folder")
gui.Name = "PlayerGui"
local function client_part(expose_client)
	local remote = function(name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[name] = f end },
			FireServer = function() end,
		}
	end
	local folder = { WaitForChild = function(_, name) return remote(name) end }
	local me = {
		Name = "Ava",
		WaitForChild = function()
			return { root = gui, IsA = function(_, class) return class == "PlayerGui" end }
		end,
		FindFirstChild = function()
			return { root = gui, IsA = function(_, class) return class == "PlayerGui" end }
		end,
	}
	local game = {
		GetService = function(_, name)
			if name == "Players" then
				return { LocalPlayer = me }
			elseif name == "ReplicatedStorage" then
				return { WaitForChild = function() return folder end }
			end
			return real:GetService(name)
		end,
	}
	local Instance = { new = function(class) return wrap(RealInstance.new(class)) end }
{{CLIENT}}
end

local A = server()
-- What a script can't fire: a Part's touch.
local touches = {}
A.fakes_for = function(class, inst)
	if class == "Part" then
		-- Roblox fires no touch on a part with CanTouch off.
		return { Touched = { Connect = function(_, f)
			touches[inst] = function(hit) if inst.CanTouch then f(hit) end end
		end } }
	end
	return nil
end
local K
program(A.game, A.Instance, function(k) K = k end)

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end
local function wait_for(cond, limit)
	local started = os.clock()
	while not cond() and os.clock() - started < limit do
		task.wait(0.1)
	end
	return cond()
end
local function unlocked(id)
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local _, info = store:GetAsync("player_" .. id, options)
	return info == nil or info:GetMetadata().rivet_lock == nil
end
local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

local garden = workspace:FindFirstChild("Garden")
local hedges, flies = 0, {}
local fountain, gardener
if garden then
	for _, d in garden:GetChildren() do
		if d.Name == "Hedge" then
			hedges += 1
		elseif d.Name == "Firefly" then
			table.insert(flies, d)
		elseif d.Name == "Fountain" then
			fountain = d
		elseif d.Name == "Gardener" then
			gardener = d
		end
	end
end
-- 13 by 13 cells: 49 rooms and the 48 ways between them are open, and the
-- clearing of 9 cells at the fountain opens 4 posts and 0 to 3 more ways, so
-- 65 to 68 hedges are inside, and 55 on the ring around them, with a gap at
-- the gate.
print(`{hedges} hedges, {#flies} fireflies`)
check("the maze is built: its hedges, the fountain and the gardener", hedges >= 120 and hedges <= 123 and fountain ~= nil and gardener ~= nil)
-- The dead ends the hedges make: rooms (odd cells) away from the fountain
-- with hedges on three sides. Each has a firefly, and no other cell does.
local CELL, MIDDLE, SIZE = 8, 7, 13
local function key(x, y)
	return `{x},{y}`
end
local hedged = {}
if garden then
	for _, d in garden:GetChildren() do
		if d.Name == "Hedge" then
			hedged[key(math.round(d.Position.X / CELL) + MIDDLE, math.round(d.Position.Z / CELL) + MIDDLE)] = true
		end
	end
end
local function open(x, y)
	return x >= 1 and x <= SIZE and y >= 1 and y <= SIZE and not hedged[key(x, y)]
end
local ends = {}
local count = 0
for y = 1, SIZE, 2 do
	for x = 1, SIZE, 2 do
		if open(x, y) and math.abs(x - MIDDLE) + math.abs(y - MIDDLE) > 4 then
			local ways = 0
			for _, w in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
				if open(x + w[1], y + w[2]) then
					ways += 1
				end
			end
			if ways == 1 then
				ends[key(x, y)] = true
				count += 1
			end
		end
	end
end
local lit = 0
for _, f in flies do
	if ends[key(math.round(f.Position.X / CELL) + MIDDLE, math.round(f.Position.Z / CELL) + MIDDLE)] then
		lit += 1
	end
end
print(`{count} dead ends`)
check("fireflies glow in its dead ends, one in each", count == 6 and #flies == count and lit == count)
check("dusk falls", math.abs(real:GetService("Lighting").ClockTime - 18.4) < 0.01)

-- A test player whose body is a HumanoidRootPart.
store:RemoveAsync("player_9921")
local ava = A.player(9921, "Ava")
local body = RealInstance.new("Model")
body.Name = "Ava"
local root = RealInstance.new("Part")
root.Name = "HumanoidRootPart"
root.Anchored = true
root.CanCollide = false
root.Size = Vector3.new(2, 2, 1)
root.Parent = body
RealInstance.new("Humanoid").Parent = body
body.PrimaryPart = root
body.Parent = workspace
ava.Character = body
A.join(ava)
check("Ava loads", wait_for(function() return K.saves[ava] ~= nil end, 15))
local a = K.saves[ava]
check("with an empty jar", a.jar == 0 and a.banked == 0)
local stats = ava.root:FindFirstChild("leaderstats")
check("the leaderboard shows fireflies", stats ~= nil and stats:FindFirstChild("Fireflies") ~= nil)

-- Ava walks to the firefly farthest from the gardener and catches it.
table.sort(flies, function(x, y)
	return (x.Position - gardener.Position).Magnitude > (y.Position - gardener.Position).Magnitude
end)
local fly = flies[1]
local start = gardener.Position
task.wait(1)
check("the gardener waits by the fountain while nobody carries light", gardener.Position == start)
root.CFrame = CFrame.new(fly.Position.X, 3, fly.Position.Z)
touches[fly](root)
check("a firefly goes in the jar", a.jar == 1 and fly.Transparency == 1 and fly.CanTouch == false)
check("and the gardener sees it", A.last("tell", ava) == "The gardener has seen your light")
touches[fly](root)
check("it is gone until it comes back", a.jar == 1)
local walked, last = 0, gardener.Position
for _ = 1, 30 do
	task.wait(0.1)
	walked += (flat(gardener.Position) - flat(last)).Magnitude
	last = gardener.Position
end
print(`the gardener walked {math.round(walked)} studs in 3 s`)
check("the gardener walks after the light, a cell of 8 studs in 0.55 s", walked >= 34 and walked <= 48)
local stray = RealInstance.new("Part")
touches[flies[2]](stray)
check("a part that is nobody's catches nothing", a.jar == 1 and flies[2].Transparency == 0)
stray:Destroy()

-- The fountain sets the jar free.
root.CFrame = CFrame.new(fountain.Position.X, 3, fountain.Position.Z)
touches[fountain](root)
check("the fountain sets the jar free", a.jar == 0 and a.banked == 1 and stats.Fireflies.Value == 1)
check("and says so", A.last("tell", ava) == "1 fireflies set free at the fountain")
a.banked = 14
a.jar = 1
touches[fountain](root)
check("15 set free make a Moth Friend", a.banked == 15 and A.last("tell", ava) == "You are now a Moth Friend")
a.jar = 5
root.CFrame = CFrame.new(flies[2].Position.X, 3, flies[2].Position.Z)
touches[flies[2]](root)
check("a full jar takes no more", a.jar == 5 and flies[2].Transparency == 0 and A.last("tell", ava) == "Your jar is full: bring it to the fountain")

-- The gardener catches a carrier.
local beside = gardener.Position + Vector3.new(2, 0, 0)
root.CFrame = CFrame.new(beside.X, 3, beside.Z)
check("the gardener catches Ava", wait_for(function() return a.jar == 0 end, 2))
check("the jar's fireflies fly off", A.last("tell", ava) == "The gardener caught you: your 5 fireflies flew off" and a.banked == 15)
check("and Ava is back at the gate", (root.Position - Vector3.new(0, 4, 72)).Magnitude < 0.5)
local home = Vector3.new(0, 0, 8)
local was = (flat(gardener.Position) - home).Magnitude
task.wait(3)
local now = (flat(gardener.Position) - home).Magnitude
check("with nobody carrying light, the gardener walks home", now < was or now < 0.5)

-- The client's screen.
client_part(function() end)
local screen = gui:FindFirstChild("Hedge")
check("the client's screen is made", screen ~= nil)
local function find(pattern)
	for _, d in screen:GetDescendants() do
		if d:IsA("TextLabel") and string.find(d.Text, pattern) then
			return d
		end
	end
	return nil
end
check("it starts at the defaults", find("^Jar 0 / 5$") ~= nil and find("^0 set free    Wanderer$") ~= nil)
heard.Keeper({ banked = 60, jar = 2 })
check("and follows the keeper", find("^Jar 2 / 5$") ~= nil and find("^60 set free    Night Warden$") ~= nil)
heard.tell("The gardener has seen your light")
check("what the server tells shows", find("^The gardener has seen your light$") ~= nil)

check("the firefly comes back", wait_for(function() return fly.CanTouch == true and fly.Transparency == 0 end, 15))
A.leave(ava)
check("leaving saves and lets go", wait_for(function() return unlocked(9921) end, 20))
local options = Instance.new("DataStoreGetOptions")
options.UseCache = false
local saved = store:GetAsync("player_9921", options)
check("the save holds the fireflies set free", saved ~= nil and saved.banked == 15)
store:RemoveAsync("player_9921")
tidy()
print(if failed == 0 then "all passed" else `{failed} failed`)
