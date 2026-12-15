-- lightsignal (@rbxts/lightsignal 0.2.0, GPL-3.0-or-later; codeberg.org/wiam/lightsignal), as its
-- README: lightsignal.new(), :connect gives the function back, :disconnect(f), :fire, :wait,
-- :once. A signal holds its functions as a table's keys.
return function(Packages)
	local lightsignal = require(game:GetService("ReplicatedStorage").node_modules["@rbxts"].lightsignal.src)
	return {
		make = function()
			return lightsignal.new()
		end,
		on = function(e, f)
			return e:connect(f)
		end,
		off = function(e, f)
			e:disconnect(f)
		end,
		fire = function(e, ...)
			e:fire(...)
		end,
		wait = function(e)
			return e:wait()
		end,
		once = function(e, f)
			e:once(f)
		end,
	}
end
