local Mouse

script.Parent.Equipped:connect(function(Moose)
	Mouse = Moose
end)

local Debounce = true

script.Parent.Activated:connect(function()
	if Mouse and Debounce then
		Debounce = false
		script.Parent.Launch:InvokeServer(Mouse.Hit.p)
		Debounce = true
	end
end)