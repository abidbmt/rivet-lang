-- ClientCast 1.8.5 (@rbxts/clientcast, ISC), on the server with no owner: `ClientCast.new(blade,
-- params)` casts between each DmgPoint's place in the last frame and this one,
-- `HumanoidCollided`, `Start` and `Stop`. Its client half, the LocalScript ClientHandler, is not
-- in the bundle (a task runs no client), so an empty Folder of that name is what it clones. Its
-- Signal runs a handler only while `getfenv(handler).script` is in the game, and a Luau execution
-- task has no `script`, so the handler's environment names one (STAND-IN: in a game, the Script
-- that connects it).
return function(world, Packages)
	local handler = Instance.new("Folder")
	handler.Name = "ClientHandler"
	handler.Parent = Packages.ClientCast
	local ClientCast = require(Packages.ClientCast)
	return {
		swing = function(blade, swinger, hit)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { swinger }
			local caster = ClientCast.new(blade, params)
			local function collided(result, humanoid)
				hit(humanoid.Parent)
			end
			setfenv(collided, setmetatable({ script = workspace }, { __index = getfenv(1) }))
			caster.HumanoidCollided:Connect(collided)
			return {
				start = function()
					caster:Start()
				end,
				stop = function()
					caster:Stop()
				end,
			}
		end,
	}
end
