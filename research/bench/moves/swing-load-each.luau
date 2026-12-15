-- By hand, the common slip: the slash loaded again each swing, a new track every time.
return function(ctx)
	local chop = Instance.new("Animation")
	chop.AnimationId = `rbxassetid://{ctx.CHOP}`

	return function()
		local track = ctx.animator:LoadAnimation(chop)
		track.Priority = Enum.AnimationPriority.Action
		track:Play(0.1)
	end
end
