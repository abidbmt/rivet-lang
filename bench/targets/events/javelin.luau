-- lettuce-magician/Javelin (MIT): events named by strings, each handler in task.spawn with pcall.
--!mount Javelin=lettuce-magician_Javelin/src/init.lua
local Javelin = require(Packages.Javelin)
run("javelin", Javelin.new, function(event, f)
	return event:On("hit", f)
end, function(_, c)
	c:Off()
end, function(event, n)
	event:Emit("hit", n)
end)
