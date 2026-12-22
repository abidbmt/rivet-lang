-- Anvil (clocks.av, as the compiler writes it at -O1): `after(n) until life`, `every(n) until
-- life`, anvil.round's count_down, anvil.time's clock_to, Moment.now() and a cooldown on a Moment,
-- as game 22 (Clocktower) writes them.
return function(Packages)
	local r = require(Packages.Game["anvil-program"])
	return {
		after = r.after_one,
		every = r.repeating,
		cancel = r.cancel,
		count = r.count,
		text = r.text,
		now = r.now,
		cooldown = r.cooldown,
	}
end
