-- hidden-signal (@rbxts/hidden-signal 1.0.0, ISC by its package.json; names no repository), as its
-- types: new Signal(), :Connect, :Wait, :Once, connection:Disconnect(), and fireSignal(signal, ...)
-- beside it, so that only the module that holds fireSignal can fire.
return function(Packages)
	local hidden = require(game:GetService("ReplicatedStorage").node_modules["@rbxts"]["hidden-signal"].out)
	local Signal, fireSignal = hidden.Signal, hidden.fireSignal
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
			fireSignal(e, ...)
		end,
		wait = function(e)
			return e:Wait()
		end,
		once = function(e, f)
			return e:Once(f)
		end,
	}
end
