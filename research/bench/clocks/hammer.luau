-- hammer's interval (Mark-Marks/hammer, MIT), as its doc comment: `local throttle =
-- hammer.interval(n)`, then `if not throttle() then return end`. A cooldown only.
return function(Packages)
	local interval = require(Packages.HammerInterval)
	return {
		cooldown = function(seconds, f)
			local throttle = interval(seconds)
			return function()
				if not throttle() then
					return
				end
				f()
			end
		end,
	}
end
