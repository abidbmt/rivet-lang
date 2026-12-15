local DB = true

for i,v in pairs(script.Parent:GetChildren()) do
	if v.Name == "Giver" and v:IsA("BasePart") then
		v.Touched:connect(function(hit)
			if DB then
				local Player = game.Players:GetPlayerFromCharacter(hit.Parent)
				if Player and Player.Backpack:FindFirstChild("Burger") == nil and hit.Parent:FindFirstChild("Burger") == nil then
					DB = false
					game.Lighting.Burger:Clone().Parent = Player.Backpack
					wait(3)
					DB = true
				end
			end
		end)
	end
end