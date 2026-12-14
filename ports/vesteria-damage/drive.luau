-- Vesteria's damage manager, unchanged, in the stand-in world: Roblox (roblox.luau), the players, monsters
-- and remotes (world.luau), Vesteria's other modules (modules.luau), the original as a module, then the play.
local VECTORS = "table"
--#include roblox.luau
--#include world.luau
--#include modules.luau
local damageManager = (function()
--#include original/manager_damage.lua
end)()
damageManager.init(Modules)
--#include play.luau
