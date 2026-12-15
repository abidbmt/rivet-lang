-- TrueSignal (revvy02/truesignal 1.0.2, MIT, from Wally), as its doc comments: TrueSignal.new(),
-- :connect, :fire, :wait, connection:disconnect(). It has no once. It requires evaera/promise
-- 4.0.0 beside it, for its wait.
return function(Packages)
	local TrueSignal = require(Packages.TrueSignal.TrueSignal)
	return {
		make = function()
			return TrueSignal.new()
		end,
		on = function(e, f)
			return e:connect(f)
		end,
		off = function(_, c)
			c:disconnect()
		end,
		fire = function(e, ...)
			e:fire(...)
		end,
		wait = function(e)
			return e:wait()
		end,
	}
end
