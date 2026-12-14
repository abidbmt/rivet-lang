--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from tests.rivet at -O1. Edit the Rivet file, not this one.
local red_points: number = 0
local blue_points: number = 0
local shots: {any} = {}

local function pick_team(red: number, blue: number)
	return if red > blue then "Blue" else "Red"
end

local function point(team: string)
	if team == "Red" then
		red_points += 1
	else
		blue_points += 1
	end
end

local function fire(team: string, from: vector)
	table.insert(shots, {from = from, team = team, speed = 60})
end

local function spent(shot: {any}, now: vector)
	return vector.magnitude(now - shot.from) > 120
end

local function leader()
	if red_points > blue_points then
		return "Red"
	end

	if blue_points > red_points then
		return "Blue"
	end

	return nil
end

print("the game runs; its tests do not")
return nil
