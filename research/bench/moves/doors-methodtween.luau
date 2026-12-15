-- MethodTween: a door's PivotTo tweened from where it is to its goal, as its README does.
return function(ctx)
	local MethodTween = require(ctx.Packages.MethodTween)
	local info = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	return function(doors, goals)
		for i, door in doors do
			MethodTween.new(door, info, { PivotTo = { door:GetPivot(), goals[i] } }):Play()
		end
	end
end
