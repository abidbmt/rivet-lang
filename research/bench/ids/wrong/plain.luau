--!strict
-- The slips, by hand: milliseconds where seconds go, a place id where a user id goes, coins added
-- to gems, degrees where radians go.
local function cooldown(seconds: number): number
	return seconds
end
local function ban(userId: number): number
	return userId
end
local function turn(radians: number): number
	return radians
end

local delayMs = 250
local placeId = 1818
local coins, gems = 5, 2
cooldown(delayMs)
ban(placeId)
local total: number = coins + gems
turn(90)
return total
