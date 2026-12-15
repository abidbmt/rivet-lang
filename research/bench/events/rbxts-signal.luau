-- @rbxts/signal 1.1.1 (Validark, ISC by its package.json), from Luau as roblox-ts compiles its
-- README's `new Signal()`: a BindableEvent that fires a function giving the values, so a table
-- passes as it is; Signal.new(), :Connect, :Fire, :Wait, :Once, connection:Disconnect().
return function(Packages)
	local Signal = require(game:GetService("ReplicatedStorage").node_modules["@rbxts"].signal)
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
