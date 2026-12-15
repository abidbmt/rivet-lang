-- Javelin (lettuce-magician, 1.0.2, MIT), as its README: one Javelin holds events by name,
-- :On(name, f), :Emit(name, ...), :Once, connection:Off(). A connection's :Await polls once a frame
-- for up to 5 seconds, so it is asked, not timed: 10,000 waits would take 10,000 frames.
return function(Packages)
	local Javelin = require(Packages.Javelin)
	return {
		make = function()
			return Javelin.new()
		end,
		on = function(e, f)
			return e:On("gathered", f)
		end,
		off = function(_, c)
			c:Off()
		end,
		fire = function(e, ...)
			e:Emit("gathered", ...)
		end,
		once = function(e, f)
			return e:Once("gathered", f)
		end,
		ask_wait = function(e)
			return e:Once("gathered", function() end):Await()
		end,
	}
end
