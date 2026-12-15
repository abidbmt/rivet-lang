--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from struct-parts.rivet at -O1. Edit the Rivet file, not this one.
local rivet_pool_Spot = setmetatable({}, {__mode = "v"})

local function rivet_make_Spot(v1: any, v2: any): any
	local key = string.pack("<dd", v1 + 0, v2 + 0)
	local made = rivet_pool_Spot[key]

	if made == nil then
		made = {row = v1, col = v2}
		rivet_pool_Spot[key] = made
	end

	return made
end

local rivet_err = table.freeze({})

local function rivet_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == rivet_err

	if err ~= (type(b) == "table" and b[1] == rivet_err) then
		return false
	end

	if err then
		return a[2] == b[2]
	end

	return a == b
end

local Goal_Walking = table.freeze({"Walking"})
local tile: {any} = {x = 3, y = 4, owner = "Ana"}
local x: number = tile.x
local y: number = tile.y
print(x + y)
local col: number = tile.x
local who: string = tile.owner
print(`{col} {who}`)
local x_to_cost: {any} = {from = rivet_make_Spot(1, 2), to = rivet_make_Spot(5, 6), cost = 9}
local row_c: {any} = x_to_cost.from
local row: number = row_c.row
local c: number = row_c.col
local to: {any} = x_to_cost.to
local cost: number = x_to_cost.cost
print(`{row} {c} {to.row} {cost}`)
local x_n = {tile, 2}
local owner_: {any} = x_n[1]
local owner: string = owner_.owner
local n: number = x_n[2]
print(`{owner} {n}`)
local tiles: {any} = {{x = 1, y = 2, owner = "nobody"}, {x = 5, y = 6, owner = "nobody"}}
local sum: number = 0

for _, tx_ty: {any} in tiles do
	local tx: number = tx_ty.x
	local ty: number = tx_ty.y
	sum += tx * ty
end

print(sum)

local function find_tile(want: number)
	local _1 = nil

	for _, t: {any} in tiles do
		if t.x == want then
			_1 = t
			break
		end
	end

	return _1
end

local found_y_: {any}? = find_tile(5)

if found_y_ ~= nil then
	local found_y: number = found_y_.y
	print(found_y)
end

local missing_: {any}? = find_tile(9)

if missing_ ~= nil then
	local missing: number = missing_.y
	print(missing)
else
	print("none")
end

local goals: {any} = {{"Hitting", tile, 2.5}, {"Stunned", 1}, Goal_Walking}

for _, goal: {any} in goals do
	local _2 = goal[1]

	if _2 == "Hitting" and goal[3] > 3 then
		print("late")
	elseif _2 == "Hitting" then
		local name_, t = goal[2], goal[3]
		local name: string = name_.owner
		print(`{name} at {t}`)
	elseif _2 == "Stunned" then
		local e = goal[2]
		print(`stunned {e}`)
	else
		print("walking")
	end
end

local found = tile

if not (type(found) == "table" and found[1] == rivet_err) then
	local x_x = found
	local x: number = x_x.x
	print(`ok {x}`)
else
	local why = found[2]
	print(why)
end

return nil
