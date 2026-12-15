# Game 5: Garden

Each player gets a plot, plants seeds, and comes back later to harvest. Plants keep growing while you are away, because the garden is saved, plants, spots and colours with it.

## beside: A save that holds vectors, colours and enums
rivet: main.rivet "saved struct Garden"

A data store holds JSON, which has no Vector3, Color3 or enum. Rivet knows every field's type, so it turns each to JSON and back, checks what it loads, and gives a field that doesn't fit its default. By hand, each type is converted both ways, and every value loaded is checked.

```luau
local SEEDS = { Carrot = true, Pumpkin = true, Sunflower = true }

local TEMPLATE = {
	coins = 10,
	seeds = { Carrot = 5 },
	chosen = "Carrot",
	plants = {},
	harvested = 0,
	color = { 110, 75, 45 },
}

local function isNumbers(t, n: number): boolean
	if type(t) ~= "table" then
		return false
	end

	for i = 1, n do
		if type(t[i]) ~= "number" or t[i] ~= t[i] then
			return false
		end
	end

	return true
end

local function encode(garden)
	local plants = {}

	for _, plant in garden.plants do
		local s = plant.spot
		table.insert(plants, { seed = plant.seed, spot = { s.X, s.Y, s.Z }, planted = plant.planted })
	end

	local c = garden.color

	return {
		coins = garden.coins,
		seeds = garden.seeds,
		chosen = garden.chosen,
		plants = plants,
		harvested = garden.harvested,
		color = { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) },
	}
end

local function decode(data)
	local garden = {
		coins = if type(data.coins) == "number" then data.coins else TEMPLATE.coins,
		seeds = {},
		chosen = if SEEDS[data.chosen] then data.chosen else TEMPLATE.chosen,
		plants = {},
		harvested = if type(data.harvested) == "number" then data.harvested else 0,
		color = Color3.fromRGB(110, 75, 45),
	}

	if type(data.seeds) == "table" then
		for seed, count in data.seeds do
			if SEEDS[seed] and type(count) == "number" then
				garden.seeds[seed] = count
			end
		end
	end

	if type(data.plants) == "table" then
		for _, p in data.plants do
			if type(p) == "table" and SEEDS[p.seed] and isNumbers(p.spot, 3) and type(p.planted) == "number" then
				table.insert(garden.plants, { seed = p.seed, spot = Vector3.new(p.spot[1], p.spot[2], p.spot[3]), planted = p.planted })
			end
		end
	end

	if isNumbers(data.color, 3) then
		garden.color = Color3.fromRGB(data.color[1], data.color[2], data.color[3])
	end

	return garden
end

-- ... and the session lock, retries and saves around them, as in game 4.
```

## slip: A seed that doesn't exist
main.rivet: `seeds: [Seed: int] = [.Carrot: 5]` → `seeds: [Seed: int] = [.Carot: 5]`

In Luau, the key is a string, `"Carot"`, and every new player starts with five seeds they can never plant.

## slip: A case left out
main.rivet: `        Sunflower => 70` → ``

In Luau, a ripe sunflower sells for `nil`, and `coins += nil` stops the harvest.

## slip: A number where a whole number is saved
main.rivet: `    garden.coins += plant.seed.worth()` → `    garden.coins += plant.seed.worth() * 1.5`

In Luau, coins become 7.5, and the half coin is saved and shown with no word.
