local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Pets = require(ReplicatedStorage.Pets)
local Types = require(ReplicatedStorage.Pets.Types)

local Kennel = {}

local kept: {Types.Pet} = {}

Kennel.Name = "Hilltop"
Kennel.Opened = {} :: {string}

function Kennel.adopt(name: string): Types.Pet
	local pet = Pets.new(name)
	table.insert(kept, pet)
	return pet
end

function Kennel.count(): (number, string)
	return #kept, Kennel.Name
end

function Kennel.find(name: string): Types.Pet?
	for _, pet in kept do
		if pet.Name == name then
			return pet
		end
	end
	return nil
end

Kennel.Gate = workspace:FindFirstChild("Gate")

return Kennel
