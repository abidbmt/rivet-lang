-- By hand, careful, on RunService.Heartbeat: a connection a timer, checked each frame against the
-- moment it is due; a repeat keeps its schedule and skips a slot it missed; a count down shows the
-- seconds left, rounded up, each time they change.
local RunService = game:GetService("RunService")
return function()
	return {
		after = function(seconds, f)
			local at = os.clock() + seconds
			local c
			c = RunService.Heartbeat:Connect(function()
				if os.clock() >= at then
					c:Disconnect()
					f()
				end
			end)
			return c
		end,
		every = function(seconds, f)
			local next = os.clock() + seconds
			return RunService.Heartbeat:Connect(function()
				local now = os.clock()
				if now >= next then
					next += seconds
					if next <= now then
						next += (math.floor((now - next) / seconds) + 1) * seconds
					end
					f()
				end
			end)
		end,
		cancel = function(c)
			c:Disconnect()
		end,
		count = function(seconds, shown)
			local ends = os.clock() + seconds
			local last
			local c
			c = RunService.Heartbeat:Connect(function()
				local left = math.max(math.ceil(ends - os.clock() - 1e-6), 0)
				if left ~= last then
					last = left
					if left == 0 then
						c:Disconnect()
					end
					shown(left)
				end
			end)
			return c
		end,
	}
end
