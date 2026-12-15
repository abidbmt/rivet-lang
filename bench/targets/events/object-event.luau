-- ddavness/roblox-object-event (MIT): RBXScriptSignal's shape, each handler in a new task.
--!mount ObjectEvent=ddavness_roblox-object-event/init.lua
local ObjectEvent = require(Packages.ObjectEvent)
run("object-event", ObjectEvent.new, function(event, f)
	return event:Connect(f)
end, function(_, c)
	c:Disconnect()
end, function(event, n)
	event:Fire(n)
end)
