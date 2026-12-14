-- Roblox off Roblox, for the port's run in cargo test: Vector3 is Luau's
-- vector, as on Roblox.
Vector3 = { new = function(x, y, z) return vector.create(x, y, z) end }
