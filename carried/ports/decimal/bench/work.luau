-- The bench's work on the original, line for line as work.rivet does it. Run from tests/ports/decimal.
local decimal = require("../original/decimal")

local ROUNDS = 2000

local function ledger(rate: number, fee: number): number
	local amounts = {}
	for i = 1, 200 do
		table.insert(amounts, i * 1237 % 500000 - 100000)
	end
	local check = 0
	for _ = 1, ROUNDS do
		local total = decimal.sum(amounts)
		for _, amount in amounts do
			local converted = decimal.multiply(amount, rate)
			local cut = decimal.percentage(converted, fee)
			check = decimal.add(check, decimal.subtract(converted, cut) % 1000)
			check = decimal.add(check, decimal.compare(amount, total))
		end
		check = check % 1000000007
	end
	return check
end

local function texts(): number
	local check = 0
	for i = 1, ROUNDS * 20 do
		local amount = decimal.parse(`{i}.{i % 100}`)
		check = (check + #decimal.format(amount) + amount % 7) % 1000000007
	end
	return check
end

local started = os.clock()
local a = ledger(decimal.parse_rate("5.1859338271045"), decimal.parse_percent("2.5"))
local between = os.clock()
local b = texts()
local ended = os.clock()
print(`ledger {a} texts {b}`)
print(`time {between - started} {ended - between}`)
