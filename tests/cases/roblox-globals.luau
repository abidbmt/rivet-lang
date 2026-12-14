--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from roblox-globals.rivet at -O1. Edit the Rivet file, not this one.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local started: number = time()
local dice: Random = Random.new(7)
local roll: number = dice:NextNumber()
local wide: number = dice:NextNumber(10, 20)
local module = ReplicatedStorage:FindFirstChild("Settings")

if module ~= nil and not module:IsA("ModuleScript") then
	module = nil
end

if module ~= nil then
	local settings: {any} = require(module)

	if type(settings) ~= "table" then
		settings = nil
	end

	if settings == nil then
		settings = {}
	end

	local _2 = settings["speed"]
	if type(_2) ~= "number" then _2 = nil end
	local _1 = _2

	if _1 == nil then
		_1 = 16
	end

	print(_1)
end

print(time() - started + roll + wide)
return nil
