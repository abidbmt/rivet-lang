--!strict
-- ClassNameTypePairs: Instance.new's class name gives the Instance's type.
local Pairs = require("./ClassNameTypePairs")
type Classes = Pairs.ClassNameTypePairs

local function make<K>(className: K & keyof<Classes>): index<Classes, K>
	return Instance.new(className :: any) :: any
end

local part = make("Part")
part.Anchored = true
part.Speed = 3 -- wrong: a Part has no Speed
local count: number = make("Part") -- wrong: a Part is not a number
make("Prat") -- wrong: no class is named Prat
