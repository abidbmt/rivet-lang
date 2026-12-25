-- Game 12, Starfall, played by two test players on real Roblox: the meadow is
-- built, stars fall and break into motes, a mote walked over is gathered, one
-- nearby flies to its player, dust poured into the well is banked, a star
-- landing beside a player knocks a third of their dust loose, and motes go
-- out after 30 seconds. Stars and motes are entity structs: their parts are
-- the only Instances the sky makes. tests/roblox/run.py builds and runs it.
local real = game
local store = real:GetService("DataStoreService"):GetDataStore("Gatherer")

{{SERVERS}}

local function tidy()
	for _, d in workspace:GetChildren() do
		if d.Name == "Meadow" or d.Name == "Sky" or d.Name == "Ava" or d.Name == "Bo" or d.Name == "Flash" then
			d:Destroy()
		end
	end
end
tidy()

local function program(game, Instance, expose)
{{PROGRAM}}
end

local A = server()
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
	local t = os.clock()
	while not cond() and os.clock() - t < limit do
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

-- A test player with a body: a Model whose root stands at `at`.
local function walker(id, name, at)
	store:RemoveAsync("player_" .. id)
	local p = A.player(id, name)
	local body = RealInstance.new("Model")
	body.Name = name
	local root = RealInstance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	root.CanCollide = false
	root.CFrame = CFrame.new(at)
	root.Parent = body
	RealInstance.new("Humanoid").Parent = body
	body.PrimaryPart = root
	body.Parent = workspace
	p.Character = body
	A.join(p)
	return p, root
end

local meadow = workspace:FindFirstChild("Meadow")
check("the meadow is built: grass, its edge, the well, its pool and 14 trees", meadow ~= nil and #meadow:GetChildren() == 4 + 28)
check("it is night", real:GetService("Lighting").ClockTime == 0.5)

local WELL = Vector3.new(0, 0.5, -26)
local ava, ava_root = walker(9951, "Ava", Vector3.new(30, 3.5, 30))
local bo, bo_root = walker(9952, "Bo", Vector3.new(-30, 3.5, 30))
check("two gatherers load", wait_for(function() return K.saves[ava] ~= nil and K.saves[bo] ~= nil end, 15))
local a, b = K.saves[ava], K.saves[bo]
check("with no dust", a.carried == 0 and a.banked == 0)
local stats = ava.root:FindFirstChild("leaderstats")
check("the leaderboard shows dust banked and in hand", stats ~= nil and stats:FindFirstChild("Banked") ~= nil and stats:FindFirstChild("In hand") ~= nil)

local sky = workspace:FindFirstChild("Sky")
-- When each mote was thrown.
local born = {}
sky.ChildAdded:Connect(function(d)
	if d.Name == "Mote" then
		born[d] = os.clock()
	end
end)
local function parts(name)
	local out = {}
	for _, d in sky:GetChildren() do
		if d.Name == name then
			table.insert(out, d)
		end
	end
	return out
end
check("stars fall", wait_for(function() return #parts("Star") > 0 end, 8))
local star = parts("Star")[1]
local high = star.Position.Y
task.wait(0.3)
check("a star moves down each step", star.Parent == nil or star.Position.Y < high - 10)
check("a star that lands breaks into motes", wait_for(function() return #parts("Mote") >= 12 end, 10))

-- A resting mote away from both players.
local function lying(far)
	for _, m in parts("Mote") do
		local p = m.Position
		if p.Y < 1.2 and (p - ava_root.Position).Magnitude > far and (p - bo_root.Position).Magnitude > far then
			return m
		end
	end
	return nil
end
check("motes come to rest on the grass", wait_for(function() return lying(14) ~= nil end, 6))
local mote = lying(14)
ava_root.CFrame = CFrame.new(mote.Position + Vector3.new(0, 1.5, 0))
check("walking onto a mote gathers it", wait_for(function() return mote.Parent == nil end, 2) and a.carried >= 1)
check("the leaderboard shows the dust in hand", wait_for(function() return stats["In hand"].Value == a.carried end, 2))
local pulled = lying(14)
check("another mote lies away from both", pulled ~= nil)
local had = a.carried
ava_root.CFrame = CFrame.new(pulled.Position + Vector3.new(7, 1.5, 0))
check("a mote within 11 studs flies to its player and is gathered", wait_for(function() return pulled.Parent == nil and a.carried > had end, 3))

-- The well.
a.carried = 7
ava_root.CFrame = CFrame.new(WELL + Vector3.new(0, 3, 0))
check("dust poured into the well is banked", wait_for(function() return a.carried == 0 and a.banked >= 7 end, 3))
check("and the gatherer hears so", string.find(A.last("tell", ava) or "", "^You poured %d+ dust into the well$") ~= nil)
check("the leaderboard shows it", wait_for(function() return stats.Banked.Value == a.banked end, 2))

-- A star lands beside Bo, standing still with 30 dust. The dust knocked
-- loose flies off before Bo can catch it again.
b.carried = 30
local knocked = wait_for(function() return b.carried < 30 end, 45)
check("a star lands beside a gatherer", knocked)
-- A third of 30, or of 20 if a second star landed first.
local lost = tonumber(string.match(A.last("tell", bo) or "", "^A star landed beside you: (%d+) dust flew from your hands$"))
check("it knocks a third of the dust from their hands", knocked and lost ~= nil and lost >= 6 and lost <= 11)
check("and throws them clear, on their own client", typeof(A.last("thrown", bo)) == "Vector3")

-- Motes go out.
local first, first_at = nil, math.huge
for d, at in born do
	if d.Parent == sky and at < first_at and (d.Position - ava_root.Position).Magnitude > 14 and (d.Position - bo_root.Position).Magnitude > 14 then
		first, first_at = d, at
	end
end
check("a mote nobody gathers goes out after 30 seconds", first ~= nil and wait_for(function() return first.Parent == nil end, 33 - (os.clock() - first_at)) and os.clock() - first_at > 28)

A.leave(ava)
A.leave(bo)
check("leaving saves and lets go", wait_for(function() return unlocked(9951) and unlocked(9952) end, 20))
local options = Instance.new("DataStoreGetOptions")
options.UseCache = false
local saved = store:GetAsync("player_9951", options)
check("the save holds the dust banked", saved ~= nil and saved.banked == a.banked and saved.banked >= 7)
store:RemoveAsync("player_9951")
store:RemoveAsync("player_9952")
tidy()
print(if failed == 0 then "all passed" else `{failed} failed`)
