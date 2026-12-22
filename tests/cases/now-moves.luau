--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from now-moves.av at -O1. Edit the Anvil file, not this one.
local gift: number? = nil
local now: number = workspace:GetServerTimeNow()
print(now < (gift or now))
local later: number = workspace:GetServerTimeNow()
print(later >= now)
print(later - now < 0.001)
local _toss: boolean = workspace:GetServerTimeNow() < (gift or workspace:GetServerTimeNow())
local _same: boolean = workspace:GetServerTimeNow() == workspace:GetServerTimeNow()
return nil
