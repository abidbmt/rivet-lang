-- Vetra 7.0.0 (Vel136/Vetra, MIT), "a projectile engine for Roblox", as its quick start: one
-- serial solver (`Vetra.new()`; `newParallel` needs Actors), `OnHit` connected once (a nil result
-- when a shot ends without meeting anything), a behavior for each kind of shot from
-- `BehaviorBuilder` (Physics: MaxDistance 300, Gravity, RaycastParams leaving out the shooter),
-- a `BulletContext` for each shot carrying its landing in `UserData`, `Fire`. It steps on
-- PreSimulation (frames.luau). Its repository requires a Signal and a pool, Fluix, from its
-- author's game (ReplicatedStorage.Shared.Modules.Utilities), which it doesn't hold; the two
-- files beside this one stand in for them, where Vetra looks.
return function(world, Packages)
	local utilities = game:GetService("ReplicatedStorage")
	for _, name in { "Shared", "Modules", "Utilities" } do
		local folder = utilities:FindFirstChild(name) or Instance.new("Folder")
		folder.Name = name
		folder.Parent = utilities
		utilities = folder
	end
	local signal = Packages.Game.shots["vetra-signal"]
	signal.Name = "Signal"
	signal.Parent = utilities
	local fluix = Packages.Game.shots["vetra-fluix"]
	fluix.Name = "Fluix"
	fluix.Parent = utilities
	local Vetra = require(Packages.Vetra)
	local solver = Vetra.new()
	solver:GetSignals().OnHit:Connect(function(context, result)
		local landed = context.UserData.landed
		if result then
			landed(result.Instance, result.Position, world.body_of(result.Instance))
		else
			landed(nil, nil, nil)
		end
	end)
	local behaviors = {}
	return {
		fire = function(from, speed, gravity, shooter, landed)
			local key = `{gravity}`
			local behavior = behaviors[shooter] and behaviors[shooter][key]
			if not behavior then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { shooter }
				behavior = Vetra.BehaviorBuilder.new()
					:Physics()
					:MaxDistance(300)
					:Gravity(Vector3.new(0, -gravity, 0))
					:RaycastParams(params)
					:Done()
					:Build()
				behaviors[shooter] = behaviors[shooter] or {}
				behaviors[shooter][key] = behavior
			end
			solver:Fire(
				Vetra.BulletContext.new({
					Origin = from,
					Direction = speed.Unit,
					Speed = speed.Magnitude,
					UserData = { landed = landed },
				}),
				behavior
			)
		end,
	}
end
