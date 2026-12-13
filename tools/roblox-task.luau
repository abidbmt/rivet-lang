-- Run by tools/roblox-run.py as an Open Cloud Luau execution task, in the place
-- version it just uploaded. Scripts do not start on their own in a task, so
-- this starts the Rivet program by requiring it.
local ServerScriptService = game:GetService("ServerScriptService")
print(`Roblox {version()}, place {game.PlaceId}, version {game.PlaceVersion}`)
require(ServerScriptService.Rivet.main)
return "finished"
