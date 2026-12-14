-- Pain 8: every library in the collection that hands an error back as a value, on one job: buy
-- an item for its price out of a player's coins, and buy two, passing the first failure up. At the
-- top a failure counts as 0 coins left. Traces:
--   "a failure passed up": the second buy fails; what the top gets, as text.
--   "unwrap a failure": the top takes the value out without looking; how it stops, and whose line
--     the stop names.
-- A failure nobody looks at is a check before the run: Rivet's compiler, luau-analyze and
-- TypeScript, in results.sh. "by hand" is plain Luau, in its two usual ways: a second return for
-- the error, and error() caught by pcall. Rivet's is what results.rivet compiles to at -O1, mounted
-- as RivetResults. Built and run by research/bench/results.sh.

-- Lines before this one belong to the libraries: a stop says whose line it names.
local FIRST_LINE = debug.info(1, "l")
local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name)
	return TS.import(Packages, Packages.node_modules["@rbxts"][name].out)
end

-- Each library: spend(n, b) -> number, the job n times with the second price b; failure() -> any,
-- what the top gets from a failure; unwrap() -> any, the value taken out of a failure.
local libraries = {}
local function add(name, build)
	table.insert(libraries, { name, build })
end

add("by hand, a second return", function()
	local function buy(coins, price)
		if price > coins then
			return nil, "need more coins"
		end
		return coins - price
	end
	local function buyTwo(coins, a, b)
		local left, err = buy(coins, a)
		if left == nil then
			return nil, err
		end
		return buy(left, b)
	end
	return function(n, b)
		local total = 0
		for _ = 1, n do
			total += buyTwo(10, 3, b) or 0
		end
		return total
	end, function()
		local _, err = buyTwo(10, 3, 9)
		return err
	end, function()
		return assert(buyTwo(10, 3, 9))
	end
end)

add("by hand, error and pcall", function()
	local function buy(coins, price)
		if price > coins then
			error("need more coins")
		end
		return coins - price
	end
	local function buyTwo(coins, a, b)
		return buy(buy(coins, a), b)
	end
	return function(n, b)
		local total = 0
		for _ = 1, n do
			local ok, left = pcall(buyTwo, 10, 3, b)
			total += if ok then left else 0
		end
		return total
	end, function()
		local _, err = pcall(buyTwo, 10, 3, 9)
		return err
	end, function()
		return buyTwo(10, 3, 9)
	end
end)

add("Rivet", function()
	local rivet = require(Packages.RivetResults)
	return rivet.spend, function()
		return rivet.why(9)
	end, nil
end)

add("Result (util.luau)", function()
	local Result = require(Packages.UtilResult)
	local function buy(coins, price)
		if price > coins then
			return Result.Err("need more coins")
		end
		return Result.Ok(coins - price)
	end
	local function buyTwo(coins, a, b)
		local left = buy(coins, a)
		if left:isErr() then
			return left
		end
		return buy(left:unwrap(), b)
	end
	return function(n, b)
		local total = 0
		for _ = 1, n do
			total += buyTwo(10, 3, b):unwrapOr(0)
		end
		return total
	end, function()
		return buyTwo(10, 3, 9):unwrapErr()
	end, function()
		return buyTwo(10, 3, 9):unwrap()
	end
end)

add("Resulty", function()
	local Resulty = require(Packages.Resulty)
	local function buy(coins, price)
		if price > coins then
			return Resulty.Err("need more coins")
		end
		return Resulty.Ok(coins - price)
	end
	local function buyTwo(coins, a, b)
		local left = buy(coins, a)
		if left:isErr() then
			return left
		end
		return buy(left:unwrap(), b)
	end
	return function(n, b)
		local total = 0
		for _ = 1, n do
			total += buyTwo(10, 3, b):unwrapOr(0)
		end
		return total
	end, function()
		return buyTwo(10, 3, 9):err()
	end, function()
		return buyTwo(10, 3, 9):unwrap()
	end
end)

-- roblox-ts writes `Result.err(x)` on a class as `Result:err(x)`, and `r.isErr()` as `r:isErr()`.
add("Result (rust-classes)", function()
	local Result = rbxts("rust-classes").Result
	local function buy(coins, price)
		if price > coins then
			return Result:err("need more coins")
		end
		return Result:ok(coins - price)
	end
	local function buyTwo(coins, a, b)
		local left = buy(coins, a)
		if left:isErr() then
			return left
		end
		return buy(left:unwrap(), b)
	end
	return function(n, b)
		local total = 0
		for _ = 1, n do
			total += buyTwo(10, 3, b):unwrapOr(0)
		end
		return total
	end, function()
		return buyTwo(10, 3, 9):unwrapErr()
	end, function()
		return buyTwo(10, 3, 9):unwrap()
	end
end)

add("Result (oxalate)", function()
	local oxalate = rbxts("oxalate")
	local Ok, Err = oxalate.Ok, oxalate.Err
	local function buy(coins, price)
		if price > coins then
			return Err("need more coins")
		end
		return Ok(coins - price)
	end
	local function buyTwo(coins, a, b)
		local left = buy(coins, a)
		if left:is_err() then
			return left
		end
		return buy(left:unwrap(), b)
	end
	return function(n, b)
		local total = 0
		for _ = 1, n do
			total += buyTwo(10, 3, b):unwrap_or_default(0)
		end
		return total
	end, function()
		return buyTwo(10, 3, 9):unwrap_err()
	end, function()
		return buyTwo(10, 3, 9):unwrap()
	end
end)

add("Result (@rbxts/result)", function()
	local R = rbxts("result")
	local Ok, Err = R.Ok, R.Err
	local function buy(coins, price)
		if price > coins then
			return Err.new("need more coins")
		end
		return Ok.new(coins - price)
	end
	local function buyTwo(coins, a, b)
		local left = buy(coins, a)
		if left:is_err() then
			return left
		end
		return buy(left:unwrap_ok(), b)
	end
	return function(n, b)
		local total = 0
		for _ = 1, n do
			total += buyTwo(10, 3, b):unwrap_or(0)
		end
		return total
	end, function()
		return buyTwo(10, 3, 9):unwrap_err()
	end, function()
		return buyTwo(10, 3, 9):unwrap_ok()
	end
end)

add("Result (fp-source)", function()
	local Result = rbxts("fp-source").Result
	local function buy(coins, price)
		if price > coins then
			return Result.err("need more coins")
		end
		return Result.ok(coins - price)
	end
	local function buyTwo(coins, a, b)
		return Result.flatMap(buy(coins, a), function(left)
			return buy(left, b)
		end)
	end
	return function(n, b)
		local total = 0
		for _ = 1, n do
			total += Result.unwrapOr(buyTwo(10, 3, b), 0)
		end
		return total
	end, function()
		return Result.unwrapErr(buyTwo(10, 3, 9))
	end, function()
		return Result.unwrap(buyTwo(10, 3, 9))
	end
end)

-- createTry runs a function on its own thread and hands its error to onError.
local function tryWith(try)
	local function buy(coins, price)
		if price > coins then
			error("need more coins")
		end
		return coins - price
	end
	local function buyTwo(coins, a, b)
		return buy(buy(coins, a), b)
	end
	local safe = try.createTry({
		onYield = function()
			error("yielded")
		end,
		onError = function(err)
			return 0, err
		end,
	})
	return function(n, b)
		local total = 0
		for _ = 1, n do
			total += safe(buyTwo, nil, 10, 3, b)
		end
		return total
	end, function()
		local _, err = safe(buyTwo, nil, 10, 3, 9)
		return err
	end, nil
end

add("try (@rbxts/try)", function()
	return tryWith(require(Packages.node_modules["@rbxts"].try.out))
end)

add("try (@rbxts/try), with pack where it looks", function()
	return tryWith(require(Packages.TryWithPack.out))
end)

local built = {}
for _, lib in libraries do
	local ok, spend, failure, unwrap = pcall(lib[2])
	if not ok then
		print(`builds | {lib[1]} | no | {string.gsub(string.sub(tostring(spend), 1, 200), "^.-:%d+: ", "")}`)
		continue
	end
	table.insert(built, { name = lib[1], spend = spend, failure = failure, unwrap = unwrap })
end

local function stop(f)
	local ok, result = pcall(f)
	if ok then
		return `goes on, returns {tostring(result)}`
	end
	local text = if type(result) == "string" then result else `a {type(result)}, not a string: {tostring(result)}`
	local line = tonumber(string.match(text, ":(%d+): "))
	local whose = if line == nil then "names no line" elseif line >= FIRST_LINE then "names the bench's line" else "names the library's line"
	text = string.gsub(text, "^.-:%d+: ", "")
	text = string.gsub(text, "0x%x+", "0x...")
	return `stops, {whose}: {string.sub(text, 1, 160)}`
end

for _, lib in built do
	local ok, left = pcall(lib.spend, 1, 4)
	local ok2, none = pcall(lib.spend, 1, 9)
	print(`right | {lib.name} | {if ok and ok2 and left == 3 and none == 0 then "right" else `wrong: {left}, {none}`}`)
	local ok3, failure = pcall(lib.failure)
	local text = if not ok3 then `stops: {failure}` else tostring(failure)
	local line = string.match(text, ":(%d+): ")
	text = string.gsub(text, "^.-:(%d+): ", "")
	print(`a failure passed up | {lib.name} | {text}{if line then `, with a line: {if tonumber(line) >= FIRST_LINE then "the bench's" else "the library's"}` else ", with no line"}`)
	if lib.unwrap then
		print(`unwrap a failure | {lib.name} | {stop(lib.unwrap)}`)
	end
end

local n = 10000
local passing, failing = {}, {}
for _, lib in built do
	local spend = lib.spend
	table.insert(passing, { lib.name, function(times)
		spend(times, 4)
	end })
	table.insert(failing, { lib.name, function(times)
		spend(times, 9)
	end })
end
__bench("buy two, both bought", n, 9, passing)
__bench("buy two, the second fails", n, 9, failing)
