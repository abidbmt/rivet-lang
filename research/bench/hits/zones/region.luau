-- region 0.0.3 (@rbxts/region, jheinem1/region, MIT; compiled by roblox-ts, called from Luau): a
-- BasePartRegion from the part; for each body a thread that waits for its root to enter
-- (`enteredRegion`, a Promise that checks after each `wait(0.1)`), then to leave, and again. The
-- step is given, as its default with the meter's mark. Loaded through the roblox-ts runtime, as
-- compiled roblox-ts loads it.
return function(world, Packages)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TS = require(ReplicatedStorage.rbxts_include.RuntimeLib)
	local Region = TS.import(Packages, ReplicatedStorage.node_modules["@rbxts"].region.out).BasePartRegion
	return {
		watch = function(part, bodies, came, went)
			local region = Region:fromPart(part)
			-- region's own step, `wait(0.1)`, marking where the frame's work starts for the meter
			local step = TS.async(function()
				local waited = wait(0.1)
				world.early()
				return waited
			end)
			local live = true
			local waiting = {}
			for _, body in bodies do
				task.spawn(function()
					local root = body:WaitForChild("HumanoidRootPart")
					while live do
						local entered = region:enteredRegion(root, nil, step)
						waiting[body] = entered
						if not entered:await() or not live then
							return
						end
						came(body)
						local left = region:leftRegion(root, nil, step)
						waiting[body] = left
						if not left:await() or not live then
							return
						end
						went(body)
					end
				end)
			end
			return function()
				live = false
				for _, promise in waiting do
					promise:cancel()
				end
			end
		end,
	}
end
