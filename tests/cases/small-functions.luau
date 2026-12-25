-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Ways_renew

local function Ways_fresh(self: {any})
	if #self[1] > 0 then
		Ways_renew(self)
	end
end

function Ways_renew(self: {any})
	local self_torn: {any} = self[1]
	self[3] += #self_torn
	table.clear(self_torn)
end

local function Ways_inside(self: {any}, x: number)
	return x >= 0 and x < self[2]
end

local function Ways_part(self: {any}, x: number)
	return if x >= 0 and x < self[2] then x / self[2] else -1
end

local function Pile_full(self: {any})
	return #self[1] >= self[2]
end

local function Pile_put(self: {any}, item)
	if not Pile_full(self) then
		table.insert(self[1], item)
	end
end

local function Fox_angry(self: {any})
	return self[1] == "Angry"
end

local function short(turn: number)
	return (turn + math.pi) % 6 - math.pi
end

local function less(a: number, b: number)
	return a - b
end

local function same(a: number)
	return a
end

local function over(a: number, b: number)
	return a // (if b == 0 then rivet_nonzero(0, "//") else b)
end

local turns: number = 0

local function next()
	turns += 1
	return turns
end

local ways: {any} = {{}, 4, 0}

if #ways[1] > 0 then
	Ways_fresh(ways)
end

table.insert(ways[1], 3)
table.insert(ways[1], 4)

if #ways[1] > 0 then
	Ways_fresh(ways)
end

print(`{ways[3]} {#ways[1]}`)

for i = 3, 5 do
	print(`{i >= 0 and i < ways[2]} {if i >= 0 and i < ways[2] then i / ways[2] else -1} {(i * 2.5 + math.pi) % 6 - math.pi}`)
end

print(8)
print(2 * (turns + 7 - 3))
print(1)
print(less(next(), next()))
local _1 = turns
print(_1 + next())
print(less(next(), 1) * less(1, next()))
local kept: number = 5
local before: number = kept - 1
kept = 9
print(`{before} {kept - 1}`)
local fox: {any} = {"Calm", false, ways}
fox[1], fox[2] = "Angry", "Ana"
print(`{fox[1] == "Angry"} {2 >= 0 and 2 < fox[3][2]}`)
local pile: {any} = {{}, 2}

for _, name: string in {"a", "b", "c"} do
	Pile_put(pile, name)
end

print(`{Pile_full(pile)} {table.concat(pile[1], " ")}`)

local function _2(x: number)
	return x >= 0 and x < ways[2]
end

local function _3(x: number)
	return Ways_inside(ways, x + 2)
end

local tests: {any} = {_2, _3}
print(`{tests[1](3)} {tests[2](3)}`)
print(over(7, 2))
print(over(7, #ways[1]))
