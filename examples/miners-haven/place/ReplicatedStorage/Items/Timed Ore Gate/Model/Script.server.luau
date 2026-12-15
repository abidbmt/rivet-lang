script.Parent.Timer.Changed:connect(function()
	script.Parent.Number.SurfaceGui.Number.Text = script.Parent.Timer.Value
end)

game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent then
		local Owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			if Owner == Player then
			local Count = script.Parent.Timer.Value
			
			if Target == script.Parent.ButtonDown then
				Count = Count - 1
			elseif Target == script.parent.Button then
				Count = Count + 1
			end
			
			if Count < 2 then
				Count = 2
			elseif Count > 120 then
				Count = 120
			end
			
			script.Parent.Timer.Value = Count
		end
	end
end)

while script.Parent ~= nil and script.Parent.Parent ~= nil do
	script.Parent.Open.Transparency = 0
	script.Parent.Open.CanCollide = true
	script.Parent.Closed.CanCollide = false
	script.Parent.Closed.Transparency = 1
	
	wait(2)
	
	script.Parent.Open.Transparency = 1
	script.Parent.Open.CanCollide = false
	script.Parent.Closed.CanCollide = true
	script.Parent.Closed.Transparency = 0	
	
	wait(script.Parent.Timer.Value)
end