local Debounce = true
game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Player.Name == script.Parent.Parent.Parent.Owner.Value and Target.Parent == script.Parent then
		if Debounce then
			Debounce = false
			if script.Parent.Forward.Light.Enabled then
				script.Parent.Forward.Light.Enabled = false
				script.Parent.Backward.Light.Enabled = true
				script.Parent.Forward.BrickColor = BrickColor.new("Cocoa")
				script.Parent.Backward.BrickColor = BrickColor.new("Really blue")
				script.Parent.Fore.Transparency = 0.95
				script.Parent.Back.Transparency = 0.85
				script.Parent.Conv.Velocity = script.Parent.Conv.CFrame.lookVector*(-10)
			else
				script.Parent.Forward.Light.Enabled = true
				script.Parent.Backward.Light.Enabled = false
				script.Parent.Forward.BrickColor = BrickColor.new("Really red")
				script.Parent.Backward.BrickColor = BrickColor.new("Dark blue")
				script.Parent.Fore.Transparency = 0.85
				script.Parent.Back.Transparency = 0.95
				script.Parent.Conv.Velocity = script.Parent.Conv.CFrame.lookVector*(10)
			end
			wait(0.5)
			Debounce = true
		end
	end
end)

wait(0.3)
script.Parent.Conv.Velocity = script.Parent.Conv.CFrame.lookVector*(10)