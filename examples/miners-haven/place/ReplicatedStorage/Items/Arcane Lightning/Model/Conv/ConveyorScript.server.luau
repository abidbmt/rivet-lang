for i=1,3 do
	script.Parent.Velocity = script.Parent.CFrame.lookVector*(1 + script.Parent.Parent.Charge.Value)
	wait(0.1)
end
while 2 > 1 do
	script.Parent.Velocity = script.Parent.CFrame.lookVector*(1 + script.Parent.Parent.Charge.Value)
	wait(10)
end
script.Parent.Parent.Charge.Changed:connect(function()
	script.Parent.Velocity = script.Parent.CFrame.lookVector*(1 + script.Parent.Parent.Charge.Value)
end)