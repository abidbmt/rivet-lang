-- Pain 56: what a server of the test place, run as a Luau execution task, answers for each job that
-- game code in the collection does differently in Studio:
-- python3 tools/roblox-run.py research/bench/studio-probe.luau
-- Nothing is written to a data store or a memory store: each store is read at a key never written.
-- A message goes to a topic of this task's own, and one reserved server's code is asked for and
-- never used. Ids and names of the place's owner are not printed, only whether a call worked.
print(`Roblox {version()}`)

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local function row(job, ask, answer, ms: number?)
	local took = if ms then string.format("%.0f ms", ms) else ""
	print(`live | {job} | {ask} | {answer} | {took}`)
end

local function try(job, ask, f)
	local start = os.clock()
	local ok, value = pcall(f)
	local ms = (os.clock() - start) * 1000
	if ok then
		row(job, ask, `gives {tostring(value)}`, ms)
	else
		row(job, ask, `raises "{tostring(value)}"`, ms)
	end
	return ok, value
end

-- Where the code is.
for _, name in { "IsStudio", "IsRunMode", "IsServer", "IsClient", "IsEdit", "IsRunning" } do
	try("where", `RunService:{name}()`, function()
		return (RunService :: any)[name](RunService)
	end)
end
row("where", "game.PlaceId is the test place's", tostring(game.PlaceId == 91749230632284))
row("where", "game.GameId is the test game's", tostring(game.GameId == 10787179085))
row("where", "game.JobId is empty", tostring(game.JobId == ""))
row("where", "game.PlaceVersion", tostring(game.PlaceVersion))
row("where", "game.CreatorType", tostring(game.CreatorType))
row("where", "game.CreatorId is a user's", tostring(game.CreatorId > 0))
row("where", "game.PrivateServerId is empty", tostring(game.PrivateServerId == ""))
row("where", "game.PrivateServerOwnerId", tostring(game.PrivateServerOwnerId))
row("where", "#Players:GetPlayers()", tostring(#Players:GetPlayers()))
row("where", "Players.MaxPlayers", tostring(Players.MaxPlayers))

-- What a guard costs, asked each time and kept in a local.
local N = 100000
local start = os.clock()
for _ = 1, N do
	RunService:IsStudio()
end
row("guard", "RunService:IsStudio(), per call", string.format("%.3f µs", (os.clock() - start) / N * 1e6))
local IS_STUDIO = RunService:IsStudio()
start = os.clock()
local n = 0
for _ = 1, N do
	if IS_STUDIO then
		n += 1
	end
end
row("guard", "a local that holds it, per read", string.format("%.3f µs", (os.clock() - start) / N * 1e6))

-- Saving.
local DataStoreService = game:GetService("DataStoreService")
local key = `never-{HttpService:GenerateGUID(false)}`
try("saving", "GetDataStore(...):GetAsync of a key never written", function()
	return DataStoreService:GetDataStore("rivet-probe-56"):GetAsync(key)
end)
for _, kind in { "GetAsync", "SetIncrementAsync", "UpdateAsync", "SetIncrementSortedAsync" } do
	try("saving", `GetRequestBudgetForRequestType({kind})`, function()
		return DataStoreService:GetRequestBudgetForRequestType((Enum.DataStoreRequestType :: any)[kind])
	end)
end

-- Between servers.
local MemoryStoreService = game:GetService("MemoryStoreService")
try("cross-server", "MemoryStoreService:GetSortedMap(...):GetAsync of a key never written", function()
	return MemoryStoreService:GetSortedMap("rivet-probe-56"):GetAsync(key)
end)
try("cross-server", "MemoryStoreService:GetHashMap(...):GetAsync of a key never written", function()
	return MemoryStoreService:GetHashMap("rivet-probe-56"):GetAsync(key)
end)
local MessagingService = game:GetService("MessagingService")
local topic = `probe-{string.sub(HttpService:GenerateGUID(false), 1, 8)}`
local heard = {}
local subscribed = try("cross-server", "MessagingService:SubscribeAsync on a topic of its own", function()
	return MessagingService:SubscribeAsync(topic, function(message)
		table.insert(heard, os.clock() - message.Data)
	end)
end)
if subscribed then
	for _ = 1, 5 do
		pcall(function()
			MessagingService:PublishAsync(topic, os.clock())
		end)
		task.wait(1)
	end
	table.sort(heard)
	local middle = heard[math.ceil(#heard / 2)]
	row(
		"cross-server",
		"PublishAsync to it, 5 times a second apart",
		`heard {#heard} of 5, middle {if middle then string.format("%.0f ms", middle * 1000) else "none"} after sending`
	)
end

-- Text filtering.
local TextService = game:GetService("TextService")
local ok, result = try("text filtering", "TextService:FilterStringAsync(text, the owner's id)", function()
	return TextService:FilterStringAsync("call me on 5551234567 tonight", game.CreatorId)
end)
if ok then
	try("text filtering", "  :GetNonChatStringForBroadcastAsync()", function()
		return result:GetNonChatStringForBroadcastAsync()
	end)
end

-- Purchases.
local MarketplaceService = game:GetService("MarketplaceService")
try("purchases", "GetProductInfo(the test place)", function()
	local info = MarketplaceService:GetProductInfo(game.PlaceId, Enum.InfoType.Asset)
	return `a table with AssetTypeId {info.AssetTypeId}`
end)

-- Teleports.
local TeleportService = game:GetService("TeleportService")
try("teleports", "TeleportService:ReserveServer(the test place)", function()
	local code = TeleportService:ReserveServer(game.PlaceId)
	return `a code of {#code} characters`
end)

-- Web requests and secrets.
row("http", "HttpService.HttpEnabled", tostring(HttpService.HttpEnabled))
try("http", "HttpService:GetSecret of a name never set", function()
	return HttpService:GetSecret("rivet-probe-56-never-set")
end)

-- Whose place it is.
try("permissions", "Players:GetNameFromUserIdAsync(game.CreatorId) works", function()
	return type(Players:GetNameFromUserIdAsync(game.CreatorId)) == "string"
end)

-- The world: does it simulate?
local floor = Instance.new("Part")
floor.Anchored = true
floor.Size = Vector3.new(40, 1, 40)
floor.Position = Vector3.new(0, 1000, 0)
floor.Parent = workspace
local ball = Instance.new("Part")
ball.Shape = Enum.PartType.Ball
ball.Size = Vector3.new(2, 2, 2)
ball.Position = Vector3.new(0, 1020, 0)
ball.Parent = workspace
local touches = 0
floor.Touched:Connect(function()
	touches += 1
end)
local counts = {}
local listening = {}
for _, name in { "Heartbeat", "Stepped", "PreSimulation", "PostSimulation" } do
	counts[name] = 0
	table.insert(listening, (RunService :: any)[name]:Connect(function()
		counts[name] += 1
	end))
end
local fade = game:GetService("TweenService"):Create(floor, TweenInfo.new(0.5), { Transparency = 1 })
fade:Play()
task.wait(3)
for _, connection in listening do
	connection:Disconnect()
end
for _, name in { "Heartbeat", "Stepped", "PreSimulation", "PostSimulation" } do
	row("world", `RunService.{name} in 3 s`, tostring(counts[name]))
end
row("world", "RunService.RunState", tostring(RunService.RunState))
row("world", "workspace:GetRealPhysicsFPS()", string.format("%.1f", workspace:GetRealPhysicsFPS()))
row("world", "an unanchored ball 19 studs above a floor, after 3 s, studs fallen", string.format("%.1f", 1020 - ball.Position.Y))
row("world", "floor.Touched fired", tostring(touches))
row("world", "a 0.5 s tween of Transparency to 1, after 3 s", string.format("%.2f", floor.Transparency))
local hit = workspace:Raycast(Vector3.new(0, 1010, 0), Vector3.new(0, -20, 0))
row("world", "workspace:Raycast down onto the floor hits", tostring(hit ~= nil and hit.Instance == floor))
try("world", "RunService:Run(), to start the simulation", function()
	return RunService:Run()
end)
try("world", "workspace:StepPhysics(1/60, { ball }), to step it by hand", function()
	return (workspace :: any):StepPhysics(1 / 60, { ball })
end)
floor:Destroy()
ball:Destroy()
