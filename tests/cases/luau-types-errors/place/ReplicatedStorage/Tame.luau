local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage:WaitForChild("Pets").Types)

local function Tame(pet: Types.Pet): boolean
	return #pet.Friends > 0
end

return Tame
