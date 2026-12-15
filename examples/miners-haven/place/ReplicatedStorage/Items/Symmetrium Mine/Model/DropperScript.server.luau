
local function toggleFire(Bool)
	for i,Child in pairs(script.Parent:GetChildren()) do
		if Child:FindFirstChild("Fire") then
			Child.Fire.Enabled = Bool
		end
	end
end

wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")

local lib = require(game.ReplicatedStorage.OreLibrary)

wait(1)

while true do
	wait() -- OOPS I ACCIDENTLY CREATED INFINITE LOOPS WITH NO WAIT STATEMENTS!!! :D :D :D :D :D	
	if script.Parent.Parent.Parent.Producing.Value then

				
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



		cash.Value = math.random(10000000) * 1000 -- How much the drops are worth
		script.Parent.FirePart.Fire:Clone().Parent = part
		part.Material = "Neon"
		part.Reflectance = 0
		part.Transparency = 0
		part.BrickColor = BrickColor.new("Dark blue")
		part.CFrame = script.Parent.Drop.CFrame 
	
		part.Size=Vector3.new(1,1,1) -- Size of the drops

		script.Parent.Drop.Thump:Play()
		
		local Count = 0
		
		toggleFire(true)
		
		while wait(1) do
			if part and part.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then
				if Count < 400 then
					part.Cash.Value = part.Cash.Value * 1.013
					Count = Count + 1
				else
					toggleFire(false)
				end
			else
				wait()
				break
			end
		end
	end
end
