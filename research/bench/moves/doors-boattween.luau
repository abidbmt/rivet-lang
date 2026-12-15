-- BoatTween (boatbomber's, as BoatTween-ts ships it, under the name BoatTween): a tween a door,
-- on Heartbeat.
return function(ctx)
	local BoatTween = require(ctx.Packages.BoatTween).BoatTween

	return function(doors, goals)
		for i, door in doors do
			BoatTween:Create(door, {
				Time = 1,
				EasingStyle = "Quad",
				EasingDirection = "Out",
				StepType = "Heartbeat",
				Goal = { CFrame = goals[i] },
			}):Play()
		end
	end
end
