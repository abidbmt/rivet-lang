-- Rivet (ids.rivet, as the compiler writes it at -O1): `type Seconds: number`, `type Studs: number`,
-- `type Degrees: number` and `type UserId: int`, kinds that the compiler checks and then writes as
-- the number they are. A slip in one doesn't compile (ids.sh shows what `rivet check` says).
return function(Packages)
	local r = require(Packages.Game["rivet-program"])
	return {
		time = {
			make = r.make_time,
			add = r.add_time,
			less = r.less_time,
			ms = r.ms,
			seconds = r.seconds,
		},
		length = {
			studs = r.studs,
			metres = r.metres,
			mph = r.mph,
			add = r.add_length,
		},
		angle = {
			radians = r.radians,
		},
		id = {
			user = r.user,
			same = r.same,
		},
	}
end
