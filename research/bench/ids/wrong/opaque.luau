--!strict
-- The slips, with an id that is a table to the checker alone (jecs's `Entity<T> = { __T: T }`
-- since 2025-08-29, Alloy's `{ read __newtype_UserId: number }`): a place id where a user id
-- goes, a bare number where one goes, coins added to gems, coins added to coins.
type UserId = { read __newtype_UserId: number }
type PlaceId = { read __newtype_PlaceId: number }
type Coins = { read __newtype_Coins: number }
type Gems = { read __newtype_Gems: number }

local function UserId(n: number): UserId
	return n :: any
end
local function PlaceId(n: number): PlaceId
	return n :: any
end
local function Coins(n: number): Coins
	return n :: any
end
local function Gems(n: number): Gems
	return n :: any
end
local function ban(id: UserId): UserId
	return id
end

ban(UserId(1))
ban(PlaceId(1818))
ban(1818)
local mixed = Coins(5) + Gems(2)
local total = Coins(5) + Coins(2)
return { mixed, total }
