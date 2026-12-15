-- spr: each door's CFrame given a spring toward its goal, critically damped at 1 Hz, which comes
-- to rest in about a second. A spring has no end time: it is held to the same second as a tween.
return function(ctx)
	local spr = require(ctx.Packages.spr)

	return function(doors, goals)
		for i, door in doors do
			spr.target(door, 1, 1, { CFrame = goals[i] })
		end
	end
end
