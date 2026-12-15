-- By hand: Roblox's BindableEvent, as its Creator Docs page uses it. Roblox copies what is fired
-- and, with deferred signals, runs the handlers after the fire, at the next resumption point.
return function()
	return {
		make = function()
			return Instance.new("BindableEvent")
		end,
		on = function(e, f)
			return e.Event:Connect(f)
		end,
		off = function(_, c)
			c:Disconnect()
		end,
		fire = function(e, ...)
			e:Fire(...)
		end,
		wait = function(e)
			return e.Event:Wait()
		end,
		once = function(e, f)
			return e.Event:Once(f)
		end,
	}
end
