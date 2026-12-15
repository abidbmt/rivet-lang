-- ffrostflame/LuauSignal (MIT): a list of functions, run on a reused thread; connect gives the
-- function that disconnects.
--!mount luausignal=ffrostflame_LuauSignal/src/init.luau
local signal = require(Packages.luausignal)
run("luausignal", signal, function(event, f)
	return event:connect(f)
end, function(_, off)
	off()
end, function(event, n)
	event:fire(n)
end)
