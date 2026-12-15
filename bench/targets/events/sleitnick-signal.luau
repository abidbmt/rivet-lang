-- sleitnick/signal 2.0.3 (MIT), GoodSignal's design: a linked list of handlers, newest first, each
-- run on a reused thread. The copy tests/cases/kits installed with `rivet add`.
--!mount Signal=./../../../tests/cases/kits/packages/_Index/sleitnick_signal@2.0.3/init.luau
local Signal = require(Packages.Signal)
run("sleitnick-signal", Signal.new, function(event, f)
	return event:Connect(f)
end, function(_, c)
	c:Disconnect()
end, function(event, n)
	event:Fire(n)
end)
