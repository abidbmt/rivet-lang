local lib = require(game.ReplicatedStorage.Lib)

while true do
	task.wait(2)
	local ore = Instance.new("Part")
	ore.Size = Vector3.new(1, 1, 1)
	ore.CFrame = script.Parent.Drop.CFrame
	ore:SetAttribute("Cash", lib.worth(2))
	ore.Parent = workspace
end
