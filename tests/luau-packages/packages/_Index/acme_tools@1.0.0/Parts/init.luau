-- A part that finds one of its own, and one beside it, by its place.
local two = require(script.Two)
local three = require(script.Parent:WaitForChild("Three"))

local found = script:FindFirstChild("Four") == nil and script.Parent.Name == "tools"

return { sum = if found then two + three else 0 }
