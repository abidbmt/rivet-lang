-- Run by tools/roblox-run.py as an Open Cloud Luau execution task, in the test
-- place as it is, so every setting the owner made there stays. It puts Anvil's
-- scripts (build/anvil.rbxm, which roblox-run.py sends as the task's binary
-- input) into the place in place of any earlier ones, then starts the program
-- by requiring it: scripts do not start on their own in a task. With a number of seconds, it lets the game
-- run that long and prints what the workspace holds. Nothing is saved; the
-- place is unchanged.
local ServerScriptService = game:GetService("ServerScriptService")
local SerializationService = game:GetService("SerializationService")

local MODEL: buffer = ({...})[1].BinaryInput
local SECONDS = {{ANVIL_SECONDS}}

local earlier = ServerScriptService:FindFirstChild("Anvil")
if earlier then
	earlier:Destroy()
end
for _, instance in SerializationService:DeserializeInstancesAsync(MODEL) do
	instance.Parent = ServerScriptService
end
print(`Roblox {version()}, place {game.PlaceId}, version {game.PlaceVersion}`)
require(ServerScriptService.Anvil.main)
if SECONDS > 0 then
	-- Let the game run, then say what the workspace holds, by name.
	task.wait(SECONDS)
	local counts, names = {}, {}
	for _, child in workspace:GetChildren() do
		if not counts[child.Name] then
			table.insert(names, child.Name)
		end
		counts[child.Name] = (counts[child.Name] or 0) + 1
	end
	table.sort(names)
	local parts = {}
	for _, name in names do
		table.insert(parts, `{name} {counts[name]}`)
	end
	print(`after {SECONDS} s the workspace holds: {table.concat(parts, ", ")}`)
end
return "finished"
