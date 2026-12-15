local Owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
local Debounce = true
local Opened = false

if Owner then
	script.Parent.Open.Touched:connect(function(hit)
		local Human = hit.Parent:FindFirstChild("Humanoid")
		if Human and not Opened and Debounce then
			Debounce = false
			local Player = game.Players:GetPlayerFromCharacter(Human.Parent)
			if Player and Player == Owner then
				script.Parent.Open.BrickColor = BrickColor.new("Black")
				script.Parent.Close.BrickColor = BrickColor.new("Black")
				for i=1,20 do
					script.Parent.Door.CFrame = script.Parent.Door.CFrame + Vector3.new(0,0.3,0)
					wait()
				end
				Opened = true
				wait(0.5)
				script.Parent.Open.BrickColor = BrickColor.new("Lime green")
				script.Parent.Close.BrickColor = BrickColor.new("Really red")
				
			end
			Debounce = true
		end
	end)
	script.Parent.Close.Touched:connect(function(hit)
		local Human = hit.Parent:FindFirstChild("Humanoid")
		if Human and Opened and Debounce then
			Debounce = false
			local Player = game.Players:GetPlayerFromCharacter(Human.Parent)
			if Player and Player == Owner then
				script.Parent.Open.BrickColor = BrickColor.new("Black")
				script.Parent.Close.BrickColor = BrickColor.new("Black")
				for i=1,20 do
					script.Parent.Door.CFrame = script.Parent.Door.CFrame - Vector3.new(0,0.3,0)
					wait()
				end
				Opened = false
				wait(0.5)
				script.Parent.Open.BrickColor = BrickColor.new("Lime green")
				script.Parent.Close.BrickColor = BrickColor.new("Really red")
				
			end
			Debounce = true
		end
	end)
end