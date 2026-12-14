-- The original server of Simple Roblox Game on the stand-in world: roblox.luau, then each file of original/,
-- unchanged, inside a function given its `script`, then the play. CoinManager and GameLogic are ModuleScripts
-- in ServerScriptService.Modules beside the stand-in's two; the server scripts run GameLogic's first.
--#include roblox.luau
module(Modules, "CoinManager", function(script)
--#include original/CoinManager.lua
end)
module(Modules, "GameLogic", function(script)
--#include original/GameLogic.lua
end)
do
	local script = make("Script", "GameLogic")
	instances[script].Parent = ServerScriptService
	local function run(script)
--#include original/GameLogic.server.lua
	end
	run(script)
end
do
	local script = make("Script", "GlobalLeaderboard")
	instances[script].Parent = ServerScriptService
	local function run(script)
--#include original/GlobalLeaderboard.server.lua
	end
	run(script)
end
--#include play.luau
