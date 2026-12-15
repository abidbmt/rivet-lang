-- Nevermore: AnimationUtils.playAnimation, which finds the track it loaded before, or loads one.
return function(ctx)
	local AnimationUtils = require(ctx.Packages.Nevermore.animations.Shared.AnimationUtils)

	return function()
		AnimationUtils.playAnimation(ctx.character, ctx.CHOP, 0.1, nil, nil, Enum.AnimationPriority.Action)
	end
end
