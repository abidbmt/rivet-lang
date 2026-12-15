-- SignalPlus (alexanderlindholt/signalplus 3.7.2, MIT), as its README: the module is a function
-- that makes a signal; :Connect, :Fire, :Wait, :Once, connection:Disconnect().
return function(Packages)
	local Signal = require(Packages.SignalPlus)
	return {
		make = function()
			return Signal()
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
