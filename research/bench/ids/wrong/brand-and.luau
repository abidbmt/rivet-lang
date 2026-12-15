--!strict
-- The slips, with Luau's brand idiom, a number and a table at once (jest-lua's `JSONString`, jecs's
-- `Entity` until 2025-08-29): a place id where a user id goes, a bare number where one goes, coins
-- added to gems, coins added to coins.
type UserId = number & { __brand: "UserId" }
type PlaceId = number & { __brand: "PlaceId" }
type Coins = number & { __brand: "Coins" }
type Gems = number & { __brand: "Gems" }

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
local total: Coins = Coins(5) + Coins(2)
return { mixed, total }
