wait()
local Backup = script.Parent.Zombie:Clone()
function Repair()
	wait(math.random(1,30))
	
	for i,Child in pairs(script.Parent:GetChildren()) do
		if Child.Name == "Zombie" then
			Child:Destroy()
		end
	end
	
	local Zombie = Backup:Clone()
	Zombie.Parent = script.Parent
	Zombie.Humanoid.Died:connect(function()
		wait(2)
		Zombie:Destroy()
		Repair()
	end)
end

script.Parent.Zombie.Humanoid.Died:connect(function()
	wait(2)
	script.Parent.Zombie:Destroy()
	Repair()
end)