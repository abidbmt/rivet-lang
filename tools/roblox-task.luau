-- Run by tools/roblox-run.py as an Open Cloud Luau execution task, in the test
-- place as it is, so every setting the owner made there stays. It puts Rivet's
-- scripts (build/rivet.rbxm, filled in below by roblox-run.py) into the place in
-- place of any earlier ones, then starts the program by requiring it: scripts do
-- not start on their own in a task. With a number of seconds, it lets the game
-- run that long and prints what the workspace holds. Nothing is saved; the
-- place is unchanged.
local ServerScriptService = game:GetService("ServerScriptService")
local SerializationService = game:GetService("SerializationService")
local EncodingService = game:GetService("EncodingService")

local MODEL = "{{RIVET_MODEL_BASE64}}"
local SECONDS = {{RIVET_SECONDS}}

local earlier = ServerScriptService:FindFirstChild("Rivet")
if earlier then
	earlier:Destroy()
end
for _, instance in SerializationService:DeserializeInstancesAsync(EncodingService:Base64Decode(buffer.fromstring(MODEL))) do
	instance.Parent = ServerScriptService
end
print(`Roblox {version()}, place {game.PlaceId}, version {game.PlaceVersion}`)
require(ServerScriptService.Rivet.main)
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
