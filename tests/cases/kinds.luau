--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from kinds.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
end

local function rivet_map_len(map: { [any]: any }): number
	local n = 0

	for _ in map do
		n += 1
	end

	return n
end

local function pay(purse: number, price: number)
	return purse - price
end

local function gems_for(coins: number)
	return coins // 10
end

local stall: {any} = {height = 2.5, price = 25}
local purse: number = 100
purse = pay(purse, stall.price)
purse += 5
purse = purse - stall.price * 2
local plain: number = purse
local share: number = purse / stall.price
local times: number = purse // rivet_nonzero(stall.price, "//")
local half: number = purse / 2
local third: number = purse // 3
local left: number = purse % rivet_nonzero(stall.price, "%")
local back: number = -purse
local most: number = math.max(purse, stall.price, 10)
local flat: number = math.abs(back)
print(`{purse} {plain} {share} {times} {half} {third} {left} {back} {most} {flat}`)
print(`{gems_for(purse)} {purse > 20} {purse == 30} {30 == purse} {purse ~= stall.price}`)
local tall: number = stall.height * 2 + stall.height / 2
local ratio: number = tall / stall.height
print(`{tall} {ratio} {tall >= 6}`)
print(`{"OPEN"}! {"OPEN" == "OPEN"}`)
local owners: {any} = {["OPEN"] = purse}
owners["SHUT"] = 0
print(`{owners["OPEN"] or 0} {rivet_map_len(owners)}`)
local rows: {any} = {1, 2, purse}
local sum: number = 0

for _, row: number in rows do
	sum += row
end

print(`{sum} {sum + 1}`)
return nil
