-- sleitnick/timer 2.0.0 (RbxUtil, MIT), as its README: Timer.new(interval), timer.Tick:Connect,
-- timer:Start(), timer:Destroy(). A repeat only; it drifts unless AllowDrift is false. Its clock is
-- time(), which in a Luau execution task stays 0 (RunService is not running), so a timer on it never
-- ticks there; the bench sets TimeFunction, which its docs offer, to os.clock.
return function(Packages)
	local Timer = require(Packages.SleitnickTimer.Timer)
	return {
		every = function(seconds, f)
			local timer = Timer.new(seconds)
			timer.TimeFunction = os.clock -- bench: time() stays 0 in a Luau execution task
			timer.Tick:Connect(f)
			timer:Start()
			return timer
		end,
		cancel = function(timer)
			timer:Destroy()
		end,
	}
end
