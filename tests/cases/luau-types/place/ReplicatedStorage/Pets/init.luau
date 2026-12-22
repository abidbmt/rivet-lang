local Types = require(script.Types)

local Pets = {}

local function GetMood(self: Types.Pet): Types.Mood
	if self.Bites >= 3 then
		return "Happy"
	end
	return "Hungry"
end

local function Feed(self: Types.Pet, food: Types.Food): boolean
	if food.Bites <= 0 then
		return false
	end
	self.Bites += if food.Treat then food.Bites * 2 else food.Bites
	return true
end

local function Befriend(self: Types.Pet, other: Types.Pet): ()
	table.insert(self.Friends, other)
	table.insert(other.Friends, self)
end

function Pets.new(name: string): Types.Pet
	return {
		Name = name,
		Bites = 0,
		Home = nil,
		Friends = {},
		GetMood = GetMood,
		Feed = Feed,
		Befriend = Befriend,
	}
end

return Pets
