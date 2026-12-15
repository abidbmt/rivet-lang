local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tracker") == nil then
		local Tracker = script.Tracker:Clone()
		Tracker.Parent = hit
		Tracker.Adornee = hit
		local function RefreshTracker()
			if Tracker ~= nil and Tracker.Parent ~= nil and Tracker.Value ~= nil then
				Tracker.Value.Text = MoneyLib.HandleMoney(hit.Cash.Value)
			end
		end
		RefreshTracker()
		hit.Cash.Changed:connect(RefreshTracker)
		script.Parent.Upgrade.Material = Enum.Material.Neon
		wait(0.1)
		script.Parent.Upgrade.Material = Enum.Material.SmoothPlastic
	end
end)