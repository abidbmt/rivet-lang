# Game 18: Cinder

A hot cinder in a courtyard ring. Whoever holds it passes it to the nearest player within 12 studs, never straight back. When its hidden fuse burns out, the holder is singed and out, and the last one standing wins. Its tests play two and three players off Roblox, on Rivet's stand-in server, so `rivet test` and CI run them all in a fraction of a second.

## beside: A test with three players, off Roblox
rivet: round.rivet "when the fuse burns out the holder is singed"

`rivet test ../examples/cinder` runs it on the stand-in server, a Roblox server Rivet writes in Luau: the players join, the clock jumps by frames, and the saves stay in memory. `--roblox` runs it on a real server too, and fails if the two disagree. The game's Luau leaves tests out, so Rivet writes none here. By hand, a test that needs players runs only in Studio or on a live server, so the round's timing is checked by playing it with three clients and a stopwatch, or the code under test takes stand-in tables.

```luau
-- Round.spec.luau, with TestEZ. Players, characters and saves are stand-ins, and the clock is faked.
it("when the fuse burns out the holder is singed, and the rest play on", function()
	local ana = Fake.player("Ana", Vector3.new(0, 3, 0))
	local bo = Fake.player("Bo", Vector3.new(5, 3, 0))
	local cy = Fake.player("Cy", Vector3.new(0, 3, 5))
	Clock.fake() -- task.wait and os.clock replaced for the round module
	Round.begin({ ana, bo, cy })
	Round.light(ana, 5)
	Clock.advance(3)
	expect(Round.state.flaring).to.equal(true)
	expect(Round.state.holder).to.equal("Ana")
	Clock.advance(2.5)
	expect(Round.headline()).to.equal("Ana is singed!")
	expect(#Round.state.out).to.equal(1)
	expect(Round.state.out[1]).to.equal("Ana")
	expect(#Round.state.playing).to.equal(2)
	expect(Sent.last(ana, "Tell")).to.equal("The cinder flared in your hands!")
	expect(Profiles.dataOf(ana).singed).to.equal(1)
	expect(Profiles.dataOf(bo).coins).to.equal(SURVIVED)
	expect(Profiles.dataOf(cy).flares).to.equal(1)
	Clock.advance(BREATHER + 0.5)
	expect(Round.state.stage).to.equal("Burning")
end)
```

## beside: Where a pass goes
rivet: rules.rivet "pub fn pass_to" to "Pass.TooFar(name: nearest.name"

Plain values in, an enum out, so its tests run with no server at all. Each answer carries what the holder is told.

```luau
local function passTo(near: { { name: string, studs: number } }, gave: string?)
	local best, back

	for _, n in near do
		if n.name == gave then
			back = n
			continue
		end

		if best == nil or n.studs < best.studs then
			best = n
		end
	end

	if best and best.studs <= REACH then
		return { kind = "To", name = best.name }
	end

	if back and back.studs <= REACH then
		return { kind = "OnlyBack", name = back.name }
	end

	local nearest = best or back

	if nearest == nil then
		return { kind = "Nobody" }
	end

	return { kind = "TooFar", name = nearest.name, studs = math.round(nearest.studs) }
end
```

## slip: A save that may not be loaded
round.rivet: `    expect(Keeper.of(ana)!.singed == 1)` → `    expect(Keeper.of(ana).singed == 1)`

In Luau, a test that reads a save not yet loaded stops with "attempt to index nil", and on a live server the same line stops a round.

## slip: A pass the message forgets
rules.rivet: `        Nobody => "Nobody else is in the ring"` → ``

In Luau an `if` chain over `kind` falls through, and the holder is told nothing when they are alone.

## slip: A join that doesn't wait
round.rivet: `    let cy = await join("Cy", at: Vector3(30, 3, 0))` → `    let cy = join("Cy", at: Vector3(30, 3, 0))`

In Luau, the test goes on before the player is in, and fails some runs and passes others.
