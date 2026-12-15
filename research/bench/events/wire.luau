-- Wire (elentium/wire 0.0.4, Apache-2.0), as its README: an event is a number, Wire.signal();
-- Wire.connect(id, f), Wire.fire(id, ...), Wire.await(id), Wire.once(id, f),
-- connection:disconnect().
return function(Packages)
	local Wire = require(Packages.Wire)
	return {
		make = function()
			return Wire.signal()
		end,
		on = function(e, f)
			return Wire.connect(e, f)
		end,
		off = function(_, c)
			c:disconnect()
		end,
		fire = function(e, ...)
			Wire.fire(e, ...)
		end,
		wait = function(e)
			return Wire.await(e)
		end,
		once = function(e, f)
			return Wire.once(e, f)
		end,
	}
end
