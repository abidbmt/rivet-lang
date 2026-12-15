--!strict
-- By hand, a BindableEvent: game 21's `gathered`, typed as far as Roblox's types go.
-- events-checks.py makes two slips in copies.
local gathered = Instance.new("BindableEvent")
local total = 0

gathered.Event:Connect(function(bee, flower, nectar)
	total += nectar
end)

gathered:Fire(Instance.new("Model"), Instance.new("Part"), 5)
