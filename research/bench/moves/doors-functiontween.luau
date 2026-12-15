-- FunctionTween: a function of t a door, moving the door, run on Heartbeat as its README's second
-- example runs one on a RunService event (without one, it runs on a TweenService tween of a
-- NumberValue, in Roblox's engine).
local RunService = game:GetService("RunService")

return function(ctx)
	local FunctionTween = require(ctx.Packages.FunctionTween)
	local info = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	return function(doors, goals)
		for i, door in doors do
			local closed, open = door.CFrame, goals[i]
			local tween = FunctionTween.new(function(t)
				door.CFrame = closed:Lerp(open, t)
			end, info, RunService.Heartbeat)
			tween.Play(0, 1)
		end
	end
end
