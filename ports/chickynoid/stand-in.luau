-- Roblox off Roblox, for the port's run in cargo test: Vector3 is Luau's
-- vector, as on Roblox; a Vector2 a vector whose Z is 0 (the step only keeps
-- one); RunService a server's.
Vector3 = { new = function(x, y, z) return vector.create(x, y, z) end }
Vector2 = { new = function(x, y) return vector.create(x, y, 0) end }
local RunService = { IsClient = function(_self) return false end }
game = { GetService = function(_self, name) assert(name == "RunService"); return RunService end }
