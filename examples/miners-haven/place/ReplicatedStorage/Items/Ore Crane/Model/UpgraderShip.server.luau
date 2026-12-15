function tween(Object, Properties, Value, Time)
	Time = Time or 0.5

	local propertyGoals = {}
	
	local Table = (type(Value) == "table" and true) or false
	
	for i,Property in pairs(Properties) do
		propertyGoals[Property] = Table and Value[i] or Value
	end
	local tweenInfo = TweenInfo.new(
		Time,
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.Out
	)
	local tween = game:GetService("TweenService"):Create(Object,tweenInfo,propertyGoals)
	tween:Play()
end

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Crane") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Crane"
			hit.Cash.Value = math.floor(hit.Cash.Value *3)
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Steel blue")
		end
		if hit:FindFirstChild("Rope") == nil then
			local Rope = script.Parent.Crane.Rope:Clone()
			local Attach = script.Parent.Crane.PartAttach:Clone()
			Attach.Parent = hit
			Rope.Parent = hit
			Rope.Length = (script.Parent.Crane.Position - hit.Position).magnitude
			Rope.Attachment0 = script.Parent.Crane.Attachment
			Rope.Attachment1 = Attach
			tween(Rope,{"Length"},{1},1)
			wait(1)
			Rope:Destroy()
			Attach:Destroy()
		end
	end
end)