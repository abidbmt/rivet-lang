-- The port on the stand-in world: roblox.luau, the names the port's Luau reads as globals, the port, the play.
-- The port is the client's part, as the original is a client's module.
local function expose(world)
	game, workspace, Instance, task, Enum, typeof = world.game, world.Workspace, world.Instance, world.task, world.Enum,
		world.typeof
end
-- Rivet's Luau says when a handler ran long. On a busy computer any can, which is nothing the port does.
function warn(text)
	assert(string.find(text, "^slow:"), text)
end
--#include roblox.luau
expose(world)
--#program
--#include play.luau
