-- By hand: Roblox's TweenService, a tween a door, made and played. Roblox's engine moves them.
local TweenService = game:GetService("TweenService")

return function(ctx)
	local info = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	return function(doors, goals)
		for i, door in doors do
			TweenService:Create(door, info, { CFrame = goals[i] }):Play()
		end
	end
end
