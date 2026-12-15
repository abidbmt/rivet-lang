# Game 27: Fairground

A fairground at four in the afternoon. Sweep up litter for coins, swing the hammer at the high striker when the dial's needle points straight up, trade coins for tickets at the window, and spend tickets on prizes. Coins, tickets, degrees and studs are each a type of their own, so the game can't add tickets to coins or hand the dial's degrees to the puck as studs.

## beside: What a swing wins
rivet: rules.rivet "pub fn height" "math.round(flew / 3) as Tickets"

Each number says what it counts, and Rivet keeps them apart: the needle's degrees divide into a plain share, the share scales the tower's studs, and studs become tickets only where `as` says how. In Luau all four are numbers, and a comment is the only thing that tells them apart:

```luau
local UP = 90       -- degrees
local TOWER = 24    -- studs
local BELL = 22     -- studs
local BELL_PAYS = 12 -- tickets

local function height(at)
	local off = math.abs(at - UP) / UP
	return TOWER * (1 - off)
end

local function ticketsWon(flew)
	if flew >= BELL then
		return BELL_PAYS
	end
	return math.round(flew / 3)
end
```

## beside: The ticket window
rivet: rules.rivet "pub fn exchange"

The window is where coins become tickets, so it is the one place the two meet: `coins // FARE` is how many lots, a plain number, and a lot of tickets is scaled by it. By hand, the coins and tickets are both ints, and nothing stops a swap of the two:

```luau
local FARE = 5 -- coins
local LOT = 2  -- tickets

local function exchange(coins)
	local lots = coins // FARE
	return LOT * lots, FARE * lots
end
```

## slip: Tickets paid in coins
fair.rivet: `    purse.tickets += won` → `    purse.tickets += purse.coins`

In Luau this runs: every swing gives the player as many tickets as they have coins, and nobody notices until the prizes are gone.

## slip: A plain number where tickets go
rules.rivet: `    math.round(flew / 3) as Tickets` → `    math.round(flew / 3)`

In Luau there is nothing to say: a number of studs, rounded, is returned as tickets. Rivet asks for the line that says it is.
