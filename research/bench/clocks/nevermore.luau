-- Nevermore (MIT), through Nevermore's loader: cancellableDelay(seconds, f) gives the function
-- that cancels it; CountdownTextUtils.formatCountdown(seconds) for the text; DebounceTimer for a
-- cooldown (IsDone, Restart); and TimeSyncService's clock on a server, a MasterClock.
return function(Packages)
	local require = require(Packages.Nevermore.loader).load(Packages.Nevermore.loader) -- bench
	local cancellableDelay = require("cancellableDelay")
	local CountdownTextUtils = require("CountdownTextUtils")
	local DebounceTimer = require("DebounceTimer")
	local MasterClock = require("MasterClock")
	local clock = MasterClock.new(Instance.new("RemoteEvent"), Instance.new("RemoteFunction")):GetClockFunction()
	return {
		after = cancellableDelay,
		cancel = function(cancel)
			cancel()
		end,
		text = function(ends)
			return CountdownTextUtils.formatCountdown(ends - workspace:GetServerTimeNow())
		end,
		now = clock,
		cooldown = function(seconds, f)
			local timer = DebounceTimer.new(seconds)
			return function()
				if not timer:IsDone() then
					return
				end
				timer:Restart()
				f()
			end
		end,
	}
end
