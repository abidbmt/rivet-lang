-- By hand, the usual way, as most games in the collection write it: a thread with a task.wait
-- loop for a repeat, a for loop of task.wait(1) for a count down, minutes and seconds rounded
-- down for the text, and a debounce flag that a task.delay clears for a cooldown.
return function()
	return {
		after = task.delay,
		every = function(seconds, f)
			return task.spawn(function()
				while true do
					task.wait(seconds)
					f()
				end
			end)
		end,
		cancel = task.cancel,
		count = function(seconds, shown)
			return task.spawn(function()
				for left = seconds, 0, -1 do
					shown(left)
					if left > 0 then
						task.wait(1)
					end
				end
			end)
		end,
		text = function(ends)
			local left = ends - workspace:GetServerTimeNow()
			return string.format("%d:%02d", math.floor(left / 60), math.floor(left % 60))
		end,
		cooldown = function(seconds, f)
			local busy = false
			return function()
				if busy then
					return
				end
				busy = true
				f()
				task.delay(seconds, function()
					busy = false
				end)
			end
		end,
	}
end
