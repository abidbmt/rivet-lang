Debounce = true
script.Parent.Touched:connect(function(hit)
	pcall(function()
		if hit.Parent:FindFirstChild("Humanoid") then
			local Player = game.Players:GetPlayerFromCharacter(hit.Parent)
			if Player then
				if Debounce then
					if Player.Backpack:FindFirstChild("DrBerza") == nil and Player.Character ~= nil and Player.Character:FindFirstChild("DrBerza") == nil then
						Debounce = false
						local tool = game.Lighting.DrBerza:Clone()
						tool.Parent = Player.Backpack
						wait(3)
						Debounce = true
					end
				end
			end
		end
	end)
end)