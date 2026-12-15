
local TimeDown = 0

wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
while true do
	local waittime = 1
	if TimeDown >= 12598 then
		waittime = 0.6
	end
	wait(waittime) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then
				
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



		cash.Value = math.floor(200000 * 5000 * ((TimeDown ^ 1.2) /1000)) -- How much the drops are worth
		part.Material = "Neon"
		part.Reflectance = 0.25 -- this is absolutely never getting upgraded lol
		part.Transparency = 0.7 - (TimeDown / 21600)
		part.BrickColor = BrickColor.new("Bright orange")
		part.CFrame = script.Parent.Drop.CFrame 
		
		part.Size=Vector3.new(1,1,1) -- Size of the drops
		script.Parent.Drop.Thump:Play()
		
		if TimeDown <= 12600 then -- previously 10800
			TimeDown = TimeDown + 1
		end
	end
end
