-- Nevermore: SoundUtils.playFromIdInParent, a new Sound each call, destroyed after it has played.
return function(ctx)
	local SoundUtils = require(ctx.Packages.Nevermore.sounds.Shared.SoundUtils)

	return function()
		SoundUtils.playFromIdInParent(ctx.SWISH, ctx.axe)
	end
end
