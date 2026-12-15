-- sleitnick/signal 2.0.3 (RbxUtil, MIT),,
-- as its README: Signal.new(), :Connect, :Fire, :Wait, :Once,
-- connection:Disconnect().
return function(Packages)
	local Signal = require(Packages.SleitnickSignal)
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
