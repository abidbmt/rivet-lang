--!strict
-- The slips, with Lute's Duration as its definitions type it: milliseconds where seconds go, a
-- number where a duration goes, a duration where a number of seconds goes, a duration added to a
-- number.
local time = require("./lute-time")

local function cooldown(d: time.Duration): time.Duration
	return d
end
local function wait_seconds(seconds: number): number
	return seconds
end

local delayMs = 250
cooldown(time.duration.seconds(delayMs))
cooldown(delayMs)
wait_seconds(time.duration.seconds(2))
local sum = time.duration.seconds(1) + 250
return sum
