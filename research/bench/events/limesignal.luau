-- LimeSignal (caveful_games/limesignal 0.2.0, MIT, a fork of LemonSignal), as its README:
-- limesignal.Signal.new(), :connect, :fire, :wait, :once, connection:disconnect(). It requires
-- caveful_games/threadpool 0.1.9 from pesde, laid out as pesde lays it out (roblox_packages).
return function(Packages)
	local limesignal = require(Packages.Lime.src.lib)
	return {
		make = function()
			return limesignal.Signal.new()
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
		once = function(e, f)
			return e:once(f)
		end,
	}
end
