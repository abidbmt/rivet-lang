-- LastTalon's signal (lasttalon/signal 0.1.0, MIT), as its README: Signal.new(), :Connect,
-- :Fire, connection.disconnect(). It has no wait and no once. It requires lasttalon/linked-list.
return function(Packages)
	local Signal = require(Packages.LastTalon.Signal)
	return {
		make = function()
			return Signal.new()
		end,
		on = function(e, f)
			return e:Connect(f)
		end,
		off = function(_, c)
			c.disconnect()
		end,
		fire = function(e, ...)
			e:Fire(...)
		end,
	}
end
