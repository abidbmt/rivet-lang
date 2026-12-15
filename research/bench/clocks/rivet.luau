-- Rivet (clocks.rivet, as the compiler writes it at -O1): `after(n) until life`, a `spawn until
-- life` with `loop { await task.wait(n) }`, rivet.round's count_down, rivet.time's clock_to,
-- Moment.now() and a cooldown on a Moment, as game 22 (Clocktower) writes them.
return function(Packages)
	local r = require(Packages.Game["rivet-program"])
	return {
		after = r.after_one,
		every = r.every,
		cancel = r.cancel,
		count = r.count,
		text = r.text,
		now = r.now,
		cooldown = r.cooldown,
	}
end
