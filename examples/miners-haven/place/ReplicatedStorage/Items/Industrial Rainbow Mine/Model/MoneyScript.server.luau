		wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)

script.Parent.Lava.Touched:connect(function(hit)
	if hit:FindFirstChild("Fuel") then

	if script.Parent.Parent.Parent.Producing.Value then
		pcall(function()
					
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



			part.BrickColor = script.Parent.Drop.BrickColor
			part.TopSurface = "Smooth"
			part.BottomSurface = "Smooth"
			if script.Parent.Drop.BrickColor == BrickColor.new("Really red") then
				cash.Value = 100
			elseif script.Parent.Drop.BrickColor == BrickColor.new("Bright orange") then
				cash.Value = 300
			elseif script.Parent.Drop.BrickColor == BrickColor.new("New Yeller") then
				cash.Value = 600
			elseif script.Parent.Drop.BrickColor == BrickColor.new("Lime green") then
				cash.Value = 1000
			elseif script.Parent.Drop.BrickColor == BrickColor.new("Teal") then
				cash.Value = 2300
			elseif script.Parent.Drop.BrickColor == BrickColor.new("Really blue") then
				cash.Value = 4500
			elseif script.Parent.Drop.BrickColor == BrickColor.new("Royal purple") then
				cash.Value = 10000
			else
				cash.Value = 1
			end
			part.CFrame = script.Parent.Drop.CFrame
			part.Size=Vector3.new(1,1,1) -- Size of the drops
		end)
		hit:Destroy()
		end
	end
end)

while true do
	for i,v in pairs(script.Parent:GetChildren()) do
		if v.Name == "Rainbow" then
			v.BrickColor = BrickColor.new("Really red")
		end
	end
	script.Parent.Drop.BrickColor = BrickColor.new("Really red")
	wait(0.3)
	for i,v in pairs(script.Parent:GetChildren()) do
		if v.Name == "Rainbow" then
			v.BrickColor = BrickColor.new("Bright orange")
		end
	end
	script.Parent.Drop.BrickColor = BrickColor.new("Bright orange")
	wait(0.3)
	for i,v in pairs(script.Parent:GetChildren()) do
		if v.Name == "Rainbow" then
			v.BrickColor = BrickColor.new("New Yeller")
		end
	end
	script.Parent.Drop.BrickColor = BrickColor.new("New Yeller")
	wait(0.3)
	for i,v in pairs(script.Parent:GetChildren()) do
		if v.Name == "Rainbow" then
			v.BrickColor = BrickColor.new("Lime green")
		end
	end
	script.Parent.Drop.BrickColor = BrickColor.new("Lime green")
	wait(0.3)
	for i,v in pairs(script.Parent:GetChildren()) do
		if v.Name == "Rainbow" then
			v.BrickColor = BrickColor.new("Teal")
		end
	end
	script.Parent.Drop.BrickColor = BrickColor.new("Teal")
	wait(0.3)
	for i,v in pairs(script.Parent:GetChildren()) do
		if v.Name == "Rainbow" then
			v.BrickColor = BrickColor.new("Really blue")
		end
	end
	script.Parent.Drop.BrickColor = BrickColor.new("Really blue")
	wait(0.3)
	for i,v in pairs(script.Parent:GetChildren()) do
		if v.Name == "Rainbow" then
			v.BrickColor = BrickColor.new("Royal purple")
		end
	end
	script.Parent.Drop.BrickColor = BrickColor.new("Royal purple")
	wait(0.3)
end