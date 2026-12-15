for i=1,3 do
	if script.Parent.Parent.Count.Value > 0 then
		script.Parent.Velocity = script.Parent.CFrame.lookVector*40
		script.Parent.Material = Enum.Material.SmoothPlastic
	else
		script.Parent.Velocity = script.Parent.CFrame.lookVector*8
		script.Parent.Material = Enum.Material.Wood
	end
	wait(0.1)
end
while 2 > 1 do
	if script.Parent.Parent.Count.Value > 0 then
		script.Parent.Velocity = script.Parent.CFrame.lookVector*40
		script.Parent.Material = Enum.Material.SmoothPlastic
	else
		script.Parent.Velocity = script.Parent.CFrame.lookVector*8
		script.Parent.Material = Enum.Material.Wood
	end
	wait(10)
end