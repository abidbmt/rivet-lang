-- A playtest restarted by a build, on a real Roblox server: tests/roblox/live.py
-- puts Anvil's plugin in the function below and sends two builds of a game,
-- joined by a NUL byte. Each goes in with the plugin's `Sync.restart`, as in a
-- playtest, and its start script runs as Studio would run it: scripts don't
-- start on their own in a task, so its text runs as a ModuleScript beside it,
-- told it runs in Studio, as a playtest does.
local INPUT = buffer.tostring(({ ... })[1].BinaryInput)

local Sync = (function(plugin)
	{{PLUGIN}}
end)(nil)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local builds = string.split(INPUT, "\0")
local failed = 0

local function check(name: string, ok: boolean, detail: string?)
	if ok then
		print(`ok {name}`)
	else
		failed += 1
		print(`FAIL {name}{if detail then ": " .. detail else ""}`)
	end
end

local function coins(): number
	local n = 0
	for _, child in workspace:GetChildren() do
		if child.Name == "Coin" then
			n += 1
		end
	end
	return n
end

local function names(parent: Instance): string
	local list = {}
	for _, child in parent:GetChildren() do
		table.insert(list, `{child.ClassName} {child.Name}`)
	end
	table.sort(list)
	return table.concat(list, ", ")
end

-- The start script of Anvil's server folder, run as Studio runs it.
local function run()
	local folder = ServerScriptService:FindFirstChild("Anvil")
	local start = folder:FindFirstChild("start")
	local runnable = Instance.new("ModuleScript")
	runnable.Name = "start as run"
	local text = string.gsub(start.Source, ":IsStudio%(%)", ":IsServer()")
	runnable.Source = text .. "\nreturn nil\n"
	runnable.Parent = folder
	require(runnable)
end

local place = names(workspace)
local stored = names(ReplicatedStorage)

local first = Sync.decode(builds[1])
Sync.restart(first)
run()
check("the first run puts in 3 coins", coins() == 3, `{coins()}`)
check("the first run is run 1", ReplicatedStorage:GetAttribute("AnvilRun") == 1)
local made = names(ReplicatedStorage)
check("the first run makes the synced var's remotes", made ~= stored, made)

local second = Sync.decode(builds[2])
local ms = Sync.restart(second)
print(`the second build went in in {ms} ms`)
local folders = 0
for _, child in ServerScriptService:GetChildren() do
	if child.Name == "Anvil" then
		folders += 1
	end
end
check("one server folder after the restart", folders == 1, `{folders}`)
local scripts = StarterPlayer:FindFirstChildOfClass("StarterPlayerScripts")
local client = scripts and scripts:FindFirstChild("Anvil")
check(
	"the client's folder is the new build's, with the start that restarts it",
	client ~= nil and string.find(client.start.Source, "anvil_live", 1, true) ~= nil
)
run()
check("the second run's 5 coins, and none of the first's", coins() == 5, `{coins()}`)
check("the second run is run 2", ReplicatedStorage:GetAttribute("AnvilRun") == 2)
check("the remotes are made once again, not twice", names(ReplicatedStorage) == made, names(ReplicatedStorage))
local now = {}
for _, child in workspace:GetChildren() do
	if child.Name ~= "Coin" then
		table.insert(now, `{child.ClassName} {child.Name}`)
	end
end
table.sort(now)
check("the place's own instances stay", table.concat(now, ", ") == place, table.concat(now, ", "))

for _, child in workspace:GetChildren() do
	if child.Name == "Coin" then
		child:Destroy()
	end
end
if failed == 0 then
	print("passed")
end
