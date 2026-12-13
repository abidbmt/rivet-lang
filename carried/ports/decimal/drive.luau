-- The original decimal driven with the cases its own tests check (original/tests.luau), each printed
-- rather than asserted, so that the Rivet port's run can be compared line by line (decimal.rivet's
-- driver prints the same lines). Cases that the Rivet port refuses to compile are in
-- decimal-refused.rivet; cases in the band from 2^52 to 2^53 are printed by both and differ (README).
-- Run: luau drive.luau, from this folder, with original/decimal.luau beside it.

local decimal = require("./original/decimal")

local function show(what: string, run: () -> any)
	local ok, value = pcall(run)
	if ok then
		print(`{what}: {value}`)
	else
		print(`{what}: error {value}`)
	end
end

local function cents(text: string)
	show(`parse {text}`, function()
		return decimal.parse(text)
	end)
end

print("-- parse")
for _, text in { "123.45", "123", "0.5", "-12.30", "+1.00", "1.234", "", ".5", "5.", "1,50", "abc", "1.2.3", "--1", " 1.00", "1e3" } do
	cents(text)
end
show("parse -0.00 is +0", function()
	return 1 / decimal.parse("-0.00") == math.huge
end)
print("-- format")
for _, amount in { 12345, 5, 50, 0, -5, -12345, 99999999 } do
	show(`format {amount}`, function()
		return decimal.format(amount)
	end)
end
for _, text in { "0.00", "0.01", "1442.69", "-1250.00", "999999.99", "1000000.00" } do
	show(`round trip {text}`, function()
		return decimal.format(decimal.parse(text))
	end)
end
print("-- rates")
for _, text in { "5.12345678901234", "5.1859338271045", "5", "5.123456789012345", "5,19", "45.03599627370496" } do
	show(`parse_rate {text}`, function()
		return decimal.parse_rate(text)
	end)
end
for _, text in { "5.1859338271045", "5.19772", "5", "5.1" } do
	show(`format_rate {text}`, function()
		return decimal.format_rate(decimal.parse_rate(text))
	end)
end
print("-- add, subtract, compare, sum")
show("1442.69 - 1250.00", function()
	return decimal.format(decimal.subtract(decimal.parse("1442.69"), decimal.parse("1250.00")))
end)
show("10.00 - 10.01", function()
	return decimal.format(decimal.subtract(decimal.parse("10.00"), decimal.parse("10.01")))
end)
show("0.10 + 0.20", function()
	return decimal.format(decimal.add(decimal.parse("0.10"), decimal.parse("0.20")))
end)
show("ten times 0.10", function()
	local total = 0
	for _ = 1, 10 do
		total = decimal.add(total, decimal.parse("0.10"))
	end
	return decimal.format(total)
end)
show("compare 1.00 2.00", function()
	return decimal.compare(decimal.parse("1.00"), decimal.parse("2.00"))
end)
show("compare 2.00 1.00", function()
	return decimal.compare(decimal.parse("2.00"), decimal.parse("1.00"))
end)
show("compare 2.00 2.0", function()
	return decimal.compare(decimal.parse("2.00"), decimal.parse("2.0"))
end)
show("sum of three", function()
	return decimal.format(decimal.sum({ decimal.parse("1442.69"), decimal.parse("-1250.00"), decimal.parse("0.31") }))
end)
show("sum of none", function()
	return decimal.sum({})
end)
print("-- multiply")
local function converted(amount: string, rate: string)
	show(`{amount} x {rate}`, function()
		return decimal.format(decimal.multiply(decimal.parse(amount), decimal.parse_rate(rate)))
	end)
end
for _, pair in {
	{ "250.00", "5.19772" }, { "150.00", "5.11286915" }, { "1000.00", "5.00" },
	{ "0.05", "0.5" }, { "0.07", "0.5" }, { "0.01", "0.5" },
	{ "-0.05", "0.5" }, { "0.05", "-0.5" }, { "-0.05", "-0.5" },
	{ "1000000.00", "5.1859338271045" }, { "1000000.00", "5.12345678901234" }, { "999999.99", "5.1859338271045" },
	{ "1000000.00", "5.00000000000001" },
	{ "123.45", "1" }, { "123.45", "0" }, { "0.00", "5.19772" },
} do
	converted(pair[1], pair[2])
end
show("-1 cent x 0.1 is +0", function()
	local result = decimal.multiply(-1, decimal.parse_rate("0.1"))
	return result == 0 and 1 / result == math.huge
end)
for _, rate in { "0.16666666666667", "0.16666666666666" } do
	show(`3 cents x {rate}`, function()
		return decimal.multiply(3, decimal.parse_rate(rate))
	end)
end
for _, rate in { "0.5", "0.49999999999999" } do
	show(`1 cent x {rate}`, function()
		return decimal.multiply(1, decimal.parse_rate(rate))
	end)
end
show("99999999999999 x 1.00000000000001", function()
	return decimal.multiply(99999999999999, decimal.parse_rate("1.00000000000001"))
end)
show("4503599627370495 x 5", function()
	return decimal.multiply(4503599627370495, decimal.parse_rate("5"))
end)
print("-- percentage")
local function percent(amount: string, of: string)
	show(`{of}% of {amount}`, function()
		return decimal.format(decimal.percentage(decimal.parse(amount), decimal.parse_percent(of)))
	end)
end
for _, pair in {
	{ "1000.00", "10" }, { "250.00", "12.5" }, { "200.00", "100" },
	{ "0.05", "10" }, { "19.99", "15" }, { "0.04", "10" },
	{ "-0.05", "10" }, { "19.99", "-15" },
	{ "1000000.00", "0.5" }, { "1000000.00", "33.333333333333" },
} do
	percent(pair[1], pair[2])
end
show("parse_percent 1.0000000000001", function()
	return decimal.parse_percent("1.0000000000001")
end)
print("-- the band from 2^52 to 2^53, where the original is exact and Rivet's int is not")
for _, text in { "45035996273704.96", "45035996273704.97", "90071992547409.91", "90071992547409.92" } do
	cents(text)
end
for _, text in { "90.07199254740991", "90.07199254740992" } do
	show(`parse_rate {text}`, function()
		return decimal.parse_rate(text)
	end)
end
for _, text in { "9007.199254740991", "9007.199254740992" } do
	show(`parse_percent {text}`, function()
		return decimal.parse_percent(text)
	end)
end
show("format 4503599627370496", function()
	return decimal.format(4503599627370496)
end)
show("4503599627370496 + 1", function()
	return decimal.add(4503599627370496, 1)
end)
show("-4503599627370496 - 1", function()
	return decimal.subtract(-4503599627370496, 1)
end)
show("9007199254740991 + 1", function()
	return decimal.add(9007199254740991, 1)
end)
show("1 cent x 45.03599627370496", function()
	return decimal.multiply(1, decimal.parse_rate("45.03599627370496"))
end)
