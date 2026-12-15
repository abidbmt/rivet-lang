local DB = true
script.Parent.Button.Touched:connect(function(Hit)
	if Hit.Parent:FindFirstChild("Humanoid") and DB then
		local Player = game.Players:GetPlayerFromCharacter(Hit.Parent)

	local Owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
		if Player ~= nil and Player == Owner then
			
			if script.Parent.Button.BrickColor == BrickColor.new("Really red") then
				DB = false
				script.Parent.Button.BrickColor = BrickColor.new("Really black")
				
				for i,Part in pairs(script.Parent.Open:GetChildren()) do
					Part.Transparency = 0
					Part.CanCollide = true
				end
				for i,Part in pairs(script.Parent.Closed:GetChildren()) do
					Part.Transparency = 1
					Part.CanCollide = false
				end
				wait(1)
				script.Parent.Button.BrickColor = BrickColor.new("Lime green")
				DB = true
				
			elseif script.Parent.Button.BrickColor == BrickColor.new("Lime green") then
				DB = false
				script.Parent.Button.BrickColor = BrickColor.new("Really black")
				
				for i,Part in pairs(script.Parent.Open:GetChildren()) do
					Part.Transparency = 1
					Part.CanCollide = false
				end
				for i,Part in pairs(script.Parent.Closed:GetChildren()) do
					Part.Transparency = 0
					Part.CanCollide = true
				end
				wait(1)
				script.Parent.Button.BrickColor = BrickColor.new("Really red")
				DB = true				
			end
			
		end
	end
end)

for i,Part in pairs(script.Parent.Open:GetChildren()) do
	Part.Transparency = 1
	Part.CanCollide = false
end
for i,Part in pairs(script.Parent.Closed:GetChildren()) do
	Part.Transparency = 0
	Part.CanCollide = true
end
script.Parent.Button.BrickColor = BrickColor.new("Really red")