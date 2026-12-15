--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from bench.rivet at -O1. Edit the Rivet file, not this one.
local enemies = {at = {}, speed = {}}
local steps: number = 0

@native local function spawn_enemies(n: number)
	for i = 1, n do
		do
			local _1 = 1 + i % 3
			local _2 = #enemies.at + 1
			enemies.at[_2] = 0
			enemies.speed[_2] = _1
		end
	end
end

@native local function step(dt: number)
	do
		local enemies_at: {number}, enemies_speed: {number} = enemies.at, enemies.speed

		for e = 1, #enemies_at do
			enemies_at[e] += enemies_speed[e] * dt
		end
	end

	steps += 1
end

@native local function farthest()
	local most: number = 0

	do
		local enemies_at: {number} = enemies.at

		for e = 1, #enemies_at do
			most = math.max(most, enemies_at[e])
		end
	end

	return most
end

spawn_enemies(3)
step(1)
print(farthest())
return nil
