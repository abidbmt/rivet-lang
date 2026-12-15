-- rbx-better-signal (@rbxts/rbx-better-signal 2.1.0, MIT by its package.json), from Luau as
-- roblox-ts compiles its README's `new Signal()`: Signal.new(), :Connect, :Fire, :Wait, :Once,
-- connection:Disconnect(). Its Janitor is optional and left out.
return function(Packages)
	local Signal = require(game:GetService("ReplicatedStorage").node_modules["@rbxts"]["rbx-better-signal"].out)
	return {
		make = function()
			return Signal.new()
		end,
		on = function(e, f)
			return e:Connect(f)
		end,
		off = function(_, c)
			c:Disconnect()
		end,
		fire = function(e, ...)
			e:Fire(...)
		end,
		wait = function(e)
			return e:Wait()
		end,
		once = function(e, f)
			return e:Once(f)
		end,
	}
end
