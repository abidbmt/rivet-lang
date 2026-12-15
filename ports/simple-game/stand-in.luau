-- The port on the stand-in world: roblox.luau, the names the port's Luau reads as globals, the port, the play.
local function expose(world)
	game, workspace, Instance, task, os = world.game, world.Workspace, world.Instance, world.task, world.os
	Vector3, Vector2, CFrame, BrickColor, Color3 = world.Vector3, world.Vector2, world.CFrame, world.BrickColor, world.Color3
	ColorSequence, NumberSequence, NumberSequenceKeypoint = world.ColorSequence, world.NumberSequence, world.NumberSequenceKeypoint
	NumberRange, UDim, UDim2, Enum = world.NumberRange, world.UDim, world.UDim2, world.Enum
	-- A user's id as Roblox's `User` now names it: here the number itself, as the stand-in keeps names.
	User = { fromId = function(id) return id end }
	-- The game's own modules, by their path in the world.
	require = world.require
end
--#include roblox.luau
task.cancel = function(thread) coroutine.close(thread) end
task.defer = function(f, ...) task.spawn(f, ...) end
expose({
	game = game, Workspace = Workspace, Instance = Instance, task = task, os = os, Vector3 = Vector3, Vector2 = Vector2,
	CFrame = CFrame, BrickColor = BrickColor, Color3 = Color3, ColorSequence = ColorSequence,
	NumberSequence = NumberSequence, NumberSequenceKeypoint = NumberSequenceKeypoint, NumberRange = NumberRange,
	UDim = UDim, UDim2 = UDim2, Enum = Enum, require = require,
})
--#program
--#include play.luau
