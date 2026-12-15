-- red-blox's Signal (red-blox/signal 2.0.2, MIT), as its README: Signal() makes one; :Connect
-- gives the function that disconnects; :Fire, :Wait, :Once. Each handler runs through red-blox's
-- Spawn, a reused thread.
return function(Packages)
	local Signal = require(Packages.RedBlox.Signal)
	return {
		make = function()
			return Signal()
		end,
		on = function(e, f)
			return e:Connect(f)
		end,
		off = function(_, disconnect)
			disconnect()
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
