-- Aloha's Timer (thegalaxydev/Aloha, MIT): Timer.new(time, interval, interval_callback,
-- end_callback), timer:Stop(). Once is a timer of that length with an end callback.
return function(Packages)
	local Timer = require(Packages.AlohaTimer)
	return {
		after = function(seconds, f)
			return Timer.new(seconds, seconds, nil, f)
		end,
		every = function(seconds, f)
			return Timer.new(math.huge, seconds, function()
				f()
			end)
		end,
		cancel = function(timer)
			timer:Stop()
		end,
	}
end
