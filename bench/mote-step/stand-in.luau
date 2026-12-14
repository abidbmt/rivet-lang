-- Off Roblox: Luau's own vector stands in for Roblox's Vector3, which is that vector type on
-- Roblox, and `task.wait()` gives back at once, as if a frame had passed.
local Vector3 = { new = vector.create }
local task = { wait = function() return 1 / 60 end }
