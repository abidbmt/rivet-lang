-- By hand: Roblox's Animator, the slash loaded once into a track, played each swing.
return function(ctx)
	local chop = Instance.new("Animation")
	chop.AnimationId = `rbxassetid://{ctx.CHOP}`
	local track = ctx.animator:LoadAnimation(chop)
	track.Priority = Enum.AnimationPriority.Action

	return function()
		track:Play(0.1)
	end
end
