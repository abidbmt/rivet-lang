-- @rbxts/goodsignal (1.0.0, ISC by its package.json; names no repository), GoodSignal for
-- roblox-ts, from Luau as roblox-ts compiles `new Signal()`: Signal.new(), :Connect, :Fire, :Wait,
-- :Once, connection:Disconnect().
return function(Packages)
	local Signal = require(game:GetService("ReplicatedStorage").node_modules["@rbxts"].goodsignal.src)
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
