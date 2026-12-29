--!nocheck
-- The server's half of `still.client.luau`: stops the game where it is, and lets it go on. What Roblox itself moves is held
-- fast meanwhile.
local ask = Instance.new("RemoteEvent")
ask.Name = "StillStops"
ask.Parent = game:GetService("ReplicatedStorage")
local held = {}
ask.OnServerEvent:Connect(function(_, now)
	workspace:SetAttribute("Stopped", now)
	for _, one in held do
		one.Anchored = false
	end
	held = {}
	for _, one in if now then workspace:GetDescendants() else {} do
		if one:IsA("BasePart") and not one.Anchored then
			one.Anchored = true
			table.insert(held, one)
		end
	end
end)
