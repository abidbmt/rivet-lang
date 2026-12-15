-- LuauSignal (ffrostfall/luausignal 0.8.0-rc.3, MIT), as its README: signal(), :connect gives the
-- function that disconnects, :fire, :wait, :once.
return function(Packages)
	local signal = require(Packages.LuauSignal)
	return {
		make = function()
			return signal()
		end,
		on = function(e, f)
			return e:connect(f)
		end,
		off = function(_, disconnect)
			disconnect()
		end,
		fire = function(e, ...)
			e:fire(...)
		end,
		wait = function(e)
			return e:wait()
		end,
		once = function(e, f)
			return e:once(f)
		end,
	}
end
