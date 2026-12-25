-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_pool_Spot = setmetatable({}, rivet_value_weak)

local function rivet_make_Spot(v1: any, v2: any): any
	local row = rivet_pool_Spot[v1]
	local made = row and row[v2]

	if made == nil then
		made = rivet_value_find(rivet_pool_Spot, {row = v1, col = v2}, v1, v2)
	end

	return made
end

local Goal_Walking = table.freeze({"Walking"})
local tile: {any} = {3, 4, "Ana"}
local x: number = tile[1]
local y: number = tile[2]
print(x + y)
local col: number = tile[1]
local who: string = tile[3]
print(`{col} {who}`)
local x_to_cost: {any} = {rivet_make_Spot(1, 2), rivet_make_Spot(5, 6), 9}
local row_c: {any} = x_to_cost[1]
local row: number = row_c.row
local c: number = row_c.col
local to: {any} = x_to_cost[2]
local cost: number = x_to_cost[3]
print(`{row} {c} {to.row} {cost}`)
local x_n = {tile, 2}
local owner_: {any} = x_n[1]
local owner: string = owner_[3]
local n: number = x_n[2]
print(`{owner} {n}`)
local tiles: {any} = {{1, 2, "nobody"}, {5, 6, "nobody"}}
local sum: number = 0

for _, tx_ty: {any} in tiles do
	local tx: number = tx_ty[1]
	local ty: number = tx_ty[2]
	sum += tx * ty
end

print(sum)

@native local function find_tile(want: number)
	local _1 = nil

	for _, t: {any} in tiles do
		if t[1] == want then
			_1 = t
			break
		end
	end

	return _1
end

local found_y_: {any}? = find_tile(5)

if found_y_ ~= nil then
	local found_y: number = found_y_[2]
	print(found_y)
end

local missing_: {any}? = find_tile(9)

if missing_ ~= nil then
	local missing: number = missing_[2]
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
		local name: string = name_[3]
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
	local x: number = x_x[1]
	print(`ok {x}`)
else
	local why = found[2]
	print(why)
end
