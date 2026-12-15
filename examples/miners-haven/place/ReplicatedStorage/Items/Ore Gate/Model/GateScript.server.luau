game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Player.Name == script.Parent.Parent.Parent.Owner.Value and Target.Parent == script.Parent then
		if Target == script.Parent.Button then
			script.Parent.Gate.PointLight.Enabled = true
			script.Parent.Gate.Transparency = 0.5
			script.Parent.Gate.CanCollide = true
		elseif Target == script.Parent.Open then
			script.Parent.Gate.PointLight.Enabled = false
			script.Parent.Gate.Transparency = 0.9
			script.Parent.Gate.CanCollide = false
		end
	end
end)
