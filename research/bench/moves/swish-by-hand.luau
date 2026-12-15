-- By hand: one Sound in the axe, played each swing.
return function(ctx)
	local swish = Instance.new("Sound")
	swish.SoundId = ctx.SWISH
	swish.Parent = ctx.axe

	return function()
		swish:Play()
	end
end
