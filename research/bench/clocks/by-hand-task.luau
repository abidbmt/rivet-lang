-- By hand, careful, with Roblox's task library: task.delay for once, task.cancel to stop, and a
-- repeat on a thread that keeps its schedule (each wait to the next slot, a slot missed is skipped,
-- never run late in a burst). The round text rounds up, so a 3:00 round shows 3:00 first; a
-- cooldown keeps the moment it is ready.
return function()
	local function every(seconds, f)
		return task.spawn(function()
			local next = os.clock() + seconds
			while true do
				task.wait(next - os.clock())
				next += seconds
				local now = os.clock()
				if next <= now then
					next += (math.floor((now - next) / seconds) + 1) * seconds
				end
				f()
			end
		end)
	end
	return {
		after = task.delay,
		every = every,
		cancel = task.cancel,
		count = function(seconds, shown)
			return task.spawn(function()
				local start = os.clock()
				for left = seconds, 1, -1 do
					shown(left)
					task.wait(start + (seconds - left + 1) - os.clock())
				end
				shown(0)
			end)
		end,
		text = function(ends)
			local left = math.max(math.ceil(ends - workspace:GetServerTimeNow() - 1e-6), 0)
			if left >= 3600 then
				return string.format("%d:%02d:%02d", left // 3600, left // 60 % 60, left % 60)
			end
			return string.format("%d:%02d", left // 60, left % 60)
		end,
		cooldown = function(seconds, f)
			local ready = 0
			return function()
				local now = os.clock()
				if now < ready then
					return
				end
				ready = now + seconds
				f()
			end
		end,
	}
end
