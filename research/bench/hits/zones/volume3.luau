-- volume3 1.0.5 (@rbxts/volume3, IrishFix/rbxts-volume3, MIT; compiled by roblox-ts, called from
-- Luau), as its README: a box volume of the part's CFrame and size, PartQueryMode Box and
-- ModelQueryMode Any, each body made aware, `ModelEntered` and `ModelLeft`, BeginListening (it
-- steps on PostSimulation, frames.luau). Loaded through the roblox-ts runtime, as compiled
-- roblox-ts loads it.
return function(world, Packages)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TS = require(ReplicatedStorage.rbxts_include.RuntimeLib)
	local Volume3 = TS.import(Packages, ReplicatedStorage.node_modules["@rbxts"].volume3.out).Volume3
	return {
		watch = function(part, bodies, came, went)
			local volume = Volume3:FromBox(part.CFrame, part.Size)
			volume:SetPartQueryMode(Volume3.PartQueryMode.Box)
			volume:SetModelQueryMode(Volume3.ModelQueryMode.Any)
			local a = volume.ModelEntered:Connect(came)
			local b = volume.ModelLeft:Connect(went)
			for _, body in bodies do
				volume:TryMakeAware(body)
			end
			volume:BeginListening()
			return function()
				volume:StopListening()
				a:Disconnect()
				b:Disconnect()
			end
		end,
	}
end
