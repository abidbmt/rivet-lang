-- By hand: a copy of the Sound each swing, removed by Debris once it has played.
local Debris = game:GetService("Debris")

return function(ctx)
	local swish = Instance.new("Sound")
	swish.SoundId = ctx.SWISH

	return function()
		local copy = swish:Clone()
		copy.Parent = ctx.axe
		copy:Play()
		Debris:AddItem(copy, 0.7)
	end
end
