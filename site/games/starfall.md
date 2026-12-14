# Game 12: Starfall

Night on a meadow, and stars fall. Each lands with a flash and throws out stardust motes; walk near them and they fly to you. Bank them at the well. Stars and motes are entity structs: thousands of them, stepped every frame.

## beside: Every star, every frame
rivet: sky.rivet "fn step_stars"

`entity struct Star` keeps each field in a list of its own, the layout fast Luau uses, and `Star.remove(star)` inside its own loop is safe. The game reads as if each star were one value. By hand, the fast layout is a list per field and a swap with the last on every removal.

```luau
-- One list per field, kept in step by hand.
local starPart: { Part } = {}
local starAt: { Vector3 } = {}
local starSpeed: { Vector3 } = {}
local starSize: { number } = {}
local stars = 0

local function stepStars(dt: number, sky: Folder)
	local i = 1

	while i <= stars do
		local at = starAt[i] + starSpeed[i] * dt

		if at.Y > GROUND then
			starAt[i] = at
			starPart[i].Position = at
			i += 1
			continue
		end

		local size = starSize[i]
		starPart[i]:Destroy()

		-- Star i goes: the last one moves into its place, in every list.
		starPart[i], starAt[i], starSpeed[i], starSize[i] = starPart[stars], starAt[stars], starSpeed[stars], starSize[stars]
		starPart[stars], starAt[stars], starSpeed[stars], starSize[stars] = nil, nil, nil, nil
		stars -= 1
		land(Vector3.new(at.X, GROUND, at.Z), size, sky)
	end
end
```

## slip: A star removed from the motes
sky.rivet: `        Star.remove(star)` → `        Mote.remove(star)`

In Luau, with a list per field, removing index `i` from the wrong lists moves another mote's data under this one, and the bug shows up frames later as dust in the wrong place.

## slip: A field left out
sky.rivet: `Mote.add(at: at, speed: speed, part: part)` → `Mote.add(at: at, part: part)`

In Luau, the speed list gets a hole, and `#moteSpeed` is no longer the count of motes.

## slip: A part that may not be there
sky.rivet: `        let part = mote.part ?? continue` → `        let part = mote.part`

In Luau, a mote past the limit of parts has none, and `part.Position` stops the step for everyone.
