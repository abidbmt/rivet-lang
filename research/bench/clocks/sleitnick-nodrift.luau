-- sleitnick/timer 2.0.0 (RbxUtil, MIT) with timer.AllowDrift = false, which its docs offer for a
-- timer that keeps its schedule; TimeFunction is os.clock, as in sleitnick.luau.
return function(Packages)
	local Timer = require(Packages.SleitnickTimer.Timer)
	return {
		every = function(seconds, f)
			local timer = Timer.new(seconds)
			timer.TimeFunction = os.clock -- bench: time() stays 0 in a Luau execution task
			timer.AllowDrift = false
			timer.Tick:Connect(f)
			timer:Start()
			return timer
		end,
		cancel = function(timer)
			timer:Destroy()
		end,
	}
end
