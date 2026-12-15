wait()
local Backup = script.Parent.Bunny:Clone()
function Repair()
	wait(math.random(1,30))
	
	for i,Child in pairs(script.Parent:GetChildren()) do
		if Child.Name == "Bunny" then
			Child:Destroy()
		end
	end
	
	local Bunny = Backup:Clone()
	Bunny.Parent = script.Parent
	Bunny.Humanoid.Died:connect(function()
		wait(2)
		Bunny:Destroy()
		Repair()
	end)
end

script.Parent.Bunny.Humanoid.Died:connect(function()
	wait(2)
	script.Parent.Bunny:Destroy()
	Repair()
end)