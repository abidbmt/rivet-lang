# Large game: Fray

Melee and action, the kind of Chivalry 2 and Mount & Blade. Two sides of 40 fight across a field of ruins: players join a side and bots fill the rest. Pick a sword, a greataxe, a spear or daggers; swing light blows in a combo, wind up a heavy blow that breaks a block, parry just before a blow lands, feint and dodge. Each fall costs your side one of its 200 reinforcements.

## beside: A weapon's moves, once, for both sides
rivet: moves.rivet "pub let SWORD"

The server sweeps each blade from these numbers and each client draws the same numbers, so a hit is timed to what players see with no animation event. Each `Move` is checked as Rivet compiles: a missing field or a misspelt one is an error, and the arc's ends are `Degrees`, the kind Rivet gives Roblox's angles in degrees. By hand, the table is a module both sides require, and a move missing a field is `nil` until a swing does arithmetic on it:

```luau
-- ReplicatedStorage/Moves.luau
local Moves = {}

Moves.Sword = {
	lights = {
		{ name = "slash", plane = "Flat", wind = 0.3, swing = 0.18, recover = 0.3, from = 75, to = -75, reach = 6, damage = 22, stamina = 8, stagger = 0.5 },
		{ name = "backhand", plane = "Flat", wind = 0.28, swing = 0.18, recover = 0.3, from = -75, to = 75, reach = 6, damage = 22, stamina = 8, stagger = 0.5 },
		{ name = "cleave", plane = "Down", wind = 0.34, swing = 0.16, recover = 0.32, from = 75, to = -25, reach = 6, damage = 28, stamina = 10, stagger = 0.55 },
		{ name = "lunge", plane = "Thrust", wind = 0.3, swing = 0.14, recover = 0.4, from = 0, to = 0, reach = 6.8, near = 1.5, damage = 30, stamina = 10, stagger = 0.6, knock = 42 },
	},
	heavy = { name = "great slash", plane = "Flat", wind = 0.65, swing = 0.24, recover = 0.5, from = 100, to = -100, reach = 6.5, damage = 45, stamina = 20, stagger = 0.8, knock = 30, breaks = true },
	blade = 3.6,
	grip = 0.6,
	walk = 15,
	guard = 0.6,
}

return Moves
```

## beside: A fighter's stance, and the moves it allows
rivet: fighters.rivet "pub enum Stance"

A stagger is a case with its end, so each hit sets a later end and a combo holds its victim. Each line names the stances it can go to, and a move it doesn't allow stops with its Rivet line. While the game was written this stopped three mistakes, each in a test. By hand, a stance is a string and an end time beside it, and every change checks by hand:

```luau
local ALLOWED = {
	Ready = { Attacking = true, Blocking = true, Dodging = true, Staggered = true, Down = true },
	Attacking = { Attacking = true, Ready = true, Blocking = true, Dodging = true, Staggered = true, Down = true },
	Blocking = { Ready = true, Attacking = true, Dodging = true, Staggered = true, Down = true },
	Dodging = { Ready = true, Staggered = true, Down = true },
	Staggered = { Staggered = true, Ready = true, Down = true },
	Down = {},
}

local function setStance(fighter, stance: string, fields)
	if not ALLOWED[fighter.stance][stance] then
		error(`{fighter.stance} can't go to {stance}`)
	end

	fighter.stance = stance
	fighter.stanceSince = fields.since
	fighter.staggerEnds = fields.ends
	fighter.move = fields.move
	fighter.heavy = fields.heavy
end
```

## beside: A swing swept as an arc, where its targets stood when the attacker swung
rivet: combat.rivet "fn sweep(f: Fighter"

Each step asks which fighters' angles the blade passed since the last step, so a swing of 3 steps hits what one of 12 does. A player's swing is judged where its targets stood the player's ping ago, at most a quarter of a second. Every fighter is a row of `Fighter`, a bot no Instance at all. By hand, a fighter is a table in a list, removed by swapping, and the struck list is a set kept by hand:

```luau
local function sweep(f, move, before: number, into: number, now: number)
	local lag = 0

	if f.player then
		lag = math.min(f.player:GetNetworkPing() + DRAW_DELAY, 0.25)
	end

	local step = stepAgo(now, lag)
	local found = near(f.at, move.reach + BODY + 4)

	for _, target in found do
		if target.side == f.side or target.stance == "Down" or f.struck[target] then
			continue
		end

		if passes(move, before, into, seenFrom(f.at, f.face, stood(target, step))) then
			f.struck[target] = true
			land(f, target, move, now)

			if f.stance ~= "Attacking" then
				return
			end
		end
	end

	if move.plane == "Flat" then
		local middle = f.at + Vector3.new(0, MIDDLE, 0)
		local tip = middle + toward(f.face, bladeAngle(move, into)) * (move.reach - 0.5)

		if walled(middle, tip) then
			table.insert(news, { kind = "Struck", wire = f.wire, by = f.wire, how = "Glanced", amount = 0 })
			stagger(f, GLANCE, now)
		end
	end
end
```

## beside: 80 bots in 730 bytes, 20 times a second
rivet: fighters.rivet "pub struct Spot"

Rivet packs a `Spot` from what its fields can hold: the wire and each coordinate in two bytes, the facing, `% 256`, in one. `@latest` sends it unreliably, so a late one is dropped, not queued. By hand, each byte is written and read at its offset, the same on both sides, and a field added on one side and not the other reads garbage:

```luau
local SPOT = 9

local function packSpots(when: number, spots): buffer
	local out = buffer.create(10 + #spots * SPOT)
	buffer.writef64(out, 0, when)
	buffer.writeu16(out, 8, #spots)

	for i, spot in spots do
		local at = 10 + (i - 1) * SPOT
		buffer.writeu16(out, at, spot.wire)
		buffer.writei16(out, at + 2, spot.x)
		buffer.writei16(out, at + 4, spot.y)
		buffer.writei16(out, at + 6, spot.z)
		buffer.writeu8(out, at + 8, spot.face)
	end

	return out
end

local function unpackSpots(b: buffer)
	local when = buffer.readf64(b, 0)
	local spots = {}

	for i = 1, buffer.readu16(b, 8) do
		local at = 10 + (i - 1) * SPOT
		spots[i] = {
			wire = buffer.readu16(b, at),
			x = buffer.readi16(b, at + 2),
			y = buffer.readi16(b, at + 4),
			z = buffer.readi16(b, at + 6),
			face = buffer.readu8(b, at + 8),
		}
	end

	return when, spots
end
```

## slip: A move missing its stagger
moves.rivet: `        Move(name: "slash", plane: .Flat, wind: 0.3, swing: 0.18, recover: 0.3, from: 75, to: -75, reach: 6, damage: 22, stamina: 8, stagger: 0.5),` → `        Move(name: "slash", plane: .Flat, wind: 0.3, swing: 0.18, recover: 0.3, from: 75, to: -75, reach: 6, damage: 22, stamina: 8),`

In Luau, the slash's `stagger` is nil, and the first slash that lands stops with "attempt to perform arithmetic on a nil value".

## slip: Radians where degrees go
combat.rivet: `toward(f.face, blade_angle(m, into))` → `toward(blade_angle(m, into), f.face)`

In Luau, both are numbers: the wall check looks the wrong way, and blades glance off walls they never reach while passing through the ones they do.
