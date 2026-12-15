-- The port on the stand-in world: the names the port's Luau reads as globals, roblox.luau and world.luau,
-- the port, then the play.
local function expose(world)
	game, workspace, Instance, task, Vector3, CFrame = world.game, world.workspace, world.Instance, world.task, world.Vector3, world.CFrame
	Color3, Enum, Random, warn, typeof, os, User = world.Color3, world.Enum, world.Random, world.warn, world.typeof, world.os, world.User
	time, require = world.time, world.require
end
local VECTORS = "vector"
--#include roblox.luau
--#include world.luau
expose({
	game = game, workspace = workspace, Instance = Instance, task = task, Vector3 = Vector3, CFrame = CFrame,
	Color3 = Color3, Enum = Enum, Random = Random, warn = warn, typeof = typeof,
	time = time, require = require,
	os = setmetatable(os, { __index = _G.os }),
	-- A user's id as Roblox's `User` now names it: here the number itself.
	User = { fromId = function(id) return id end },
})
--#program
--#include play.luau
