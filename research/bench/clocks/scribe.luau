-- Scribe's Clock (ericplane/Scribe, MIT), the seam its tests swap: Clock.ServerNow().
return function(Packages)
	local Clock = require(Packages.ScribeClock)
	return {
		now = function()
			return Clock.ServerNow()
		end,
	}
end
