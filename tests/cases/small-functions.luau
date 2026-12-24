-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Ways_renew

local function Ways_fresh(self: {any})
	if #self.torn > 0 then
		Ways_renew(self)
	end
end

function Ways_renew(self: {any})
	local self_torn: {any} = self.torn
	self.count += #self_torn
	table.clear(self_torn)
end

local function Ways_inside(self: {any}, x: number)
	return x >= 0 and x < self.wide
end

local function Ways_part(self: {any}, x: number)
	return if x >= 0 and x < self.wide then x / self.wide else -1
end

local function Pile_full(self: {any})
	return #self.items >= self.most
end

local function Pile_put(self: {any}, item)
	if not Pile_full(self) then
		table.insert(self.items, item)
	end
end

local function Fox_angry(self: {any})
	return self.mood == "Angry"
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

local ways: {any} = {torn = {}, wide = 4, count = 0}

if #ways.torn > 0 then
	Ways_fresh(ways)
end

table.insert(ways.torn, 3)
table.insert(ways.torn, 4)

if #ways.torn > 0 then
	Ways_fresh(ways)
end

print(`{ways.count} {#ways.torn}`)

for i = 3, 5 do
	print(`{i >= 0 and i < ways.wide} {if i >= 0 and i < ways.wide then i / ways.wide else -1} {(i * 2.5 + math.pi) % 6 - math.pi}`)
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
local fox: {any} = {ways = ways, mood = "Calm", mood_1 = false}
fox.mood, fox.mood_1 = "Angry", "Ana"
print(`{fox.mood == "Angry"} {2 >= 0 and 2 < fox.ways.wide}`)
local pile: {any} = {items = {}, most = 2}

for _, name: string in {"a", "b", "c"} do
	Pile_put(pile, name)
end

print(`{Pile_full(pile)} {table.concat(pile.items, " ")}`)

local function _2(x: number)
	return x >= 0 and x < ways.wide
end

local function _3(x: number)
	return Ways_inside(ways, x + 2)
end

local tests: {any} = {_2, _3}
print(`{tests[1](3)} {tests[2](3)}`)
print(over(7, 2))
print(over(7, #ways.torn))
