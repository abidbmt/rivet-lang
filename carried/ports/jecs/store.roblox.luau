-- A stand-in for Roblox: on Roblox a Vector3 is Luau's `vector`.
local Vector3 = { new = function(x, y, z) return vector.create(x, y, z) end }
