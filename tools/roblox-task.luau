-- Run by tools/roblox-run.py as an Open Cloud Luau execution task, in the test
-- place as it is, so every setting the owner made there stays. It puts Rivet's
-- scripts (build/rivet.rbxm, filled in below by roblox-run.py) into the place in
-- place of any earlier ones, then starts the program by requiring it: scripts do
-- not start on their own in a task. Nothing is saved; the place is unchanged.
local ServerScriptService = game:GetService("ServerScriptService")
local SerializationService = game:GetService("SerializationService")
local EncodingService = game:GetService("EncodingService")

local MODEL = "{{RIVET_MODEL_BASE64}}"

local earlier = ServerScriptService:FindFirstChild("Rivet")
if earlier then
	earlier:Destroy()
end
for _, instance in SerializationService:DeserializeInstancesAsync(EncodingService:Base64Decode(buffer.fromstring(MODEL))) do
	instance.Parent = ServerScriptService
end
print(`Roblox {version()}, place {game.PlaceId}, version {game.PlaceVersion}`)
require(ServerScriptService.Rivet.main)
return "finished"
