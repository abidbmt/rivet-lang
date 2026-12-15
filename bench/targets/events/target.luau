-- By hand: the handlers in a list, oldest first, each called in a pcall so that a stop in one ends
-- it alone, as a stop in a Roblox event's handler does. A change makes a new list, so a call goes
-- over the list as it was when it began.
run("target", function()
	return { list = {} }
end, function(event, f)
	local list = table.clone(event.list)
	table.insert(list, f)
	event.list = list
	return f
end, function(event, f)
	local list = table.clone(event.list)
	table.remove(list, table.find(list, f))
	event.list = list
end, function(event, n)
	local list = event.list
	for i = 1, #list do
		local ok, message = pcall(list[i], n)
		if not ok then
			task.spawn(error, message, 0)
		end
	end
end)
