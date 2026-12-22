--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from struct-operators.av at -O1. Edit the Anvil file, not this one.
local function anvil_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
end

local anvil_quote

do
	local escapes = {["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t", ['"'] = '\\"', ["\\"] = "\\\\", ["{"] = "\\{"}

	function anvil_quote(text: string): string
		local escaped = string.gsub(text, '[%c"\\{]', function(c: string): string
			return escapes[c] or string.format("\\%03d", string.byte(c))
		end)

		return `"{escaped}"`
	end
end

local anvil_value_none = {}
local anvil_value_weak = {__mode = "v"}

local anvil_value_up = setmetatable({}, {__mode = "k"})

local function anvil_value_key(v: any): any
	if v == nil then
		return anvil_value_none
	end

	local kind = type(v)

	if kind == "number" and v ~= v then
		return string.pack("<d", v)
	elseif kind == "vector" and v ~= v then
		return string.pack("<ddd", v.X, v.Y, v.Z)
	end

	return v
end

local function anvil_value_find(pool: any, made: any, ...: any): any
	local n = select("#", ...)

	local row = pool

	for i = 1, n do
		local key = anvil_value_key((select(i, ...)))

		local found = row[key]

		if found == nil then
			found = if i == n then made else setmetatable({}, anvil_value_weak)

			row[key] = found

			if row ~= pool then
				anvil_value_up[found] = row
			end
		end

		row = found
	end

	return row
end

local anvil_pool_Money = setmetatable({}, anvil_value_weak)

@native local function anvil_make_Money(v1: any): any
	local made = anvil_pool_Money[v1]

	if made == nil then
		made = anvil_value_find(anvil_pool_Money, {coins = v1}, v1)
	end

	return made
end

local Money_0 = anvil_make_Money(0)

local function anvil_show_Money(value: {any})
	return `Money(coins: {value.coins})`
end

local function anvil_show_Push(value: {any})
	return `Push(x: {value.x}, y: {value.y})`
end

local function anvil_show_Tier(value: number)
	if value == 0 then
		return "Low"
	elseif value == 1 then
		return "Mid"
	else
		return "High"
	end
end

local function anvil_show_Pair_string(value: {any})
	return "Pair(left: " .. anvil_quote(value.left) .. ", right: " .. anvil_quote(value.right) .. ")"
end

@native local function Money_add(self: {any}, other: {any})
	return anvil_make_Money(self.coins + other.coins)
end

local function Money_sub(self: {any}, other: {any})
	return anvil_make_Money(self.coins - other.coins)
end

local function Money_unm(self: {any})
	return anvil_make_Money(-self.coins)
end

local function Money_mul(self: {any}, times: number)
	return anvil_make_Money(self.coins * times)
end

local function Money_idiv(self: {any}, parts: number)
	return anvil_make_Money(self.coins // (if parts == 0 then anvil_nonzero(0, "//") else parts))
end

local function Money_mod(self: {any}, parts: number)
	return anvil_make_Money(self.coins % (if parts == 0 then anvil_nonzero(0, "%") else parts))
end

local function Push_add(self: {any}, other: {any})
	return {x = self.x + other.x, y = self.y + other.y}
end

local function Push_mul(self: {any}, by: number)
	return {x = self.x * by, y = self.y * by}
end

local function Push_div(self: {any}, by: number)
	return {x = self.x / by, y = self.y / by}
end

local function Push_pow(self: {any}, power: number)
	return {x = self.x ^ power, y = self.y ^ power}
end

local function Tier_add(self: number, steps: number)
	if steps <= 0 then
		return self
	end

	local next: number

	if self == 0 then
		next = 1
	else
		next = 2
	end

	return Tier_add(next, steps - 1)
end

local function Pair_add(self: {any}, other: {any})
	return {left = self.left, right = other.right}
end

local wage: {any} = anvil_make_Money(7)
local bonus: {any} = anvil_make_Money(3)
print(anvil_show_Money(Money_add(wage, bonus)))
print(anvil_show_Money(Money_sub(wage, bonus)))
print(anvil_show_Money(Money_unm(wage)))
print(anvil_show_Money(Money_add(Money_mul(wage, 2), bonus)))
print(anvil_show_Money(Money_idiv(wage, 2)))
print(anvil_show_Money(Money_mod(wage, 2)))
print(anvil_show_Money(Money_unm(Money_add(wage, bonus))))
local purse: {any} = anvil_make_Money(0)
purse = Money_add(purse, wage)
purse = Money_sub(purse, bonus)
purse = Money_mul(purse, 3)
print(anvil_show_Money(purse))
print(purse == anvil_make_Money(12))
local drift: {any} = {x = 1, y = 2}
drift = Push_add(drift, Push_mul({x = 0.5, y = 0}, 2))
print(anvil_show_Push(drift))
print(anvil_show_Push(Push_div(drift, 2)))
print(anvil_show_Push(Push_pow(drift, 2)))
print(anvil_show_Tier(Tier_add(0, 1)))
print(anvil_show_Tier(Tier_add(1, 5)))
local joined: {any} = Pair_add({left = "a", right = "b"}, {left = "c", right = "d"})
print(anvil_show_Pair_string(joined))

@native local function total(prices: {any})
	local sum: {any} = Money_0

	for _, price: {any} in prices do
		sum = Money_add(sum, price)
	end

	return sum
end

print(anvil_show_Money(total({wage, bonus, wage})))
return nil
