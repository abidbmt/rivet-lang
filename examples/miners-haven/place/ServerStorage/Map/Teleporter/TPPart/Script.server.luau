script.Parent.Touched:Connect(function(Part)
	if Part.Parent:FindFirstChild("Humanoid") then
		local Player = game.Players:GetPlayerFromCharacter(Part.Parent)
		if Player then
			game.ReplicatedStorage.TeleportPrompt:FireClient(Player,1719602755)
		end
	end
end)