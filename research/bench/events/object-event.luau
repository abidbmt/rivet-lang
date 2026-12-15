-- object-event (ddavness/object-event 1.1.0, MIT), from Luau as roblox-ts compiles its README's
-- `new ObjectEvent()`: ObjectEvent.new(), :Connect, :Fire, :Wait, connection:Disconnect(). It has
-- no once.
return function(Packages)
	local ObjectEvent = require(Packages.ObjectEvent)
	return {
		make = function()
			return ObjectEvent.new()
		end,
		on = function(e, f)
			return e:Connect(f)
		end,
		off = function(_, c)
			c:Disconnect()
		end,
		fire = function(e, ...)
			e:Fire(...)
		end,
		wait = function(e)
			return e:Wait()
		end,
	}
end
