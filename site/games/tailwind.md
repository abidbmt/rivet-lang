# Large game: Tailwind

A flight simulator over three islands: fly a trainer, an airliner or a jet between airports for pay, graded by how you land. The pilot's client flies the aircraft at 240 steps a second, and the server follows every flight through its phases, from what it sees, with an enum that lists each phase's moves.

## beside: A flight's phases, followed by the server
rivet: watch.rivet "pub fn follow"

Each arm of the `match` knows which phase it is in, so a move its phase doesn't list is an error before the game runs. By hand, the phases are tables with a `kind` string, and a table of moves is checked as the game runs, only on the flights that make the wrong move.

```luau
type Phase =
	{ kind: "Parked" }
	| { kind: "Taxiing", from: Vector3 }
	| { kind: "Flying", since: number, tookOff: Vector3, sink: number }
	| { kind: "Landing", down: Sample, sink: number, bounces: number }
	| { kind: "Wrecked" }

-- Where each phase may go, checked as the game runs.
local MOVES = {
	Parked = { Parked = true, Taxiing = true, Wrecked = true },
	Taxiing = { Taxiing = true, Parked = true, Flying = true, Wrecked = true },
	Flying = { Flying = true, Landing = true, Wrecked = true },
	Landing = { Landing = true, Taxiing = true, Flying = true, Wrecked = true },
	Wrecked = {},
}

local function move(watch: Watch, to: Phase)
	if not MOVES[watch.phase.kind][to.kind] then
		error(`a flight can't go from {watch.phase.kind} to {to.kind}`)
	end

	watch.phase = to
end

local function follow(watch: Watch, sample: Sample): Happened
	local speed = Vector3.new(sample.velocity.X, 0, sample.velocity.Z).Magnitude
	local aloft = sample.wheelsUp > AIRBORNE
	local sinking = -sample.velocity.Y
	local phase = watch.phase

	if phase.kind == "Parked" then
		if speed > ROLLING then
			move(watch, { kind = "Taxiing", from = sample.at })
		end
	elseif phase.kind == "Taxiing" then
		if aloft then
			move(watch, { kind = "Flying", since = sample.now, tookOff = sample.at, sink = sinking })
			return { kind = "TookOff", at = phase.from }
		end

		if speed < ROLLING then
			move(watch, { kind = "Parked" })
			return { kind = "Stopped", at = sample.at }
		end
	elseif phase.kind == "Flying" then
		if aloft then
			move(watch, { kind = "Flying", since = phase.since, tookOff = phase.tookOff, sink = sinking })
		else
			move(watch, { kind = "Landing", down = sample, sink = math.max(phase.sink, sinking), bounces = 0 })
		end
	elseif phase.kind == "Landing" then
		if aloft then
			move(watch, { kind = "Landing", down = phase.down, sink = phase.sink, bounces = phase.bounces + 1 })
		elseif speed < SLOWED then
			move(watch, { kind = "Taxiing", from = sample.at })
			return { kind = "Landed", at = phase.down, sink = phase.sink, bounces = phase.bounces }
		end
	end

	return { kind = "Nothing" }
end
```

## slip: A touchdown that skips the landing
watch.rivet: `                watch.phase = .Landing(down: sample, sink: math.max(sink, sinking), bounces: 0)` → `                watch.phase = .Parked`

In Luau, `move` stops the server's watch with "a flight can't go from Flying to Parked", on the first flight that touches down, and that aircraft's landing is never judged.

## slip: Feet shown as knots
cockpit.rivet: `        airspeed: knots(flight.airspeed),` → `        airspeed: feet(flight.airspeed),`

In Luau both are numbers, and the airspeed tape reads 3.28 times the metres a second, not 1.94: about 70% fast, so pilots fly their approach slow and stall.
