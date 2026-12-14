-- Pain 8: every logger in the collection, on one job: a shop logs that a player could not buy a
-- sword with 5 coins when it costs 9, at the logger's error level, and logs a debug line that a
-- live server should not show. Each is set up as its README sets it up, on a server outside
-- Studio. What each writes is caught from `print` and `warn` and printed, with whether the call
-- stopped the code and whether the text names the line that logged. Then the cost of a debug line
-- nobody sees, and of the error line written, with `print` and `warn` doing nothing. Built and run
-- by research/bench/logs.sh.

_G.UTIL_TARGET = "roblox"
local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name)
	return TS.import(Packages, Packages.node_modules["@rbxts"][name].out)
end

local out = print
local realWarn = warn
local caught = {}
local function catch(...)
	local parts = table.pack(...)
	for i = 1, parts.n do
		parts[i] = tostring(parts[i])
	end
	table.insert(caught, table.concat(parts, " ", 1, parts.n))
end
local function quiet() end

local item, coins, price = "sword", 5, 9

-- Each logger: { error() logs the failed buy and gives the line it logged on; debug() logs the
-- debug line }. Built inside, so a logger that prints while it starts is caught.
local loggers = {}
local function add(name, build)
	table.insert(loggers, { name, build })
end

add("by hand, warn", function()
	return function(at)
		if at then at.line = debug.info(1, "l") + 1 end
		warn(`could not buy {item}: {coins} coins, needs {price}`)
	end, function()
		local DEBUG = false
		if DEBUG then
			print(`buying {item}`)
		end
	end
end)

add("Peek", function()
	local P = rbxts("peek")
	local logger = P.Peek.new()
	return function(at)
		if at then at.line = debug.info(1, "l") + 1 end
		logger:error(`could not buy {item}: {coins} coins, needs {price}`)
	end, function()
		logger:debug(`buying {item}`)
	end
end)

add("logger (@rbxts/logger)", function()
	local Logger = require(Packages.node_modules["@rbxts"].logger.src)
	return function(at)
		if at then at.line = debug.info(1, "l") + 1 end
		Logger.error("could not buy {Item}: {Coins} coins, needs {Price}", item, coins, price)
	end, function()
		Logger.debug("buying {Item}", item)
	end
end)

add("Logger (Crecentez)", function()
	local Logger = require(Packages.CrecentezLogger)
	local log = Logger.new("Shop")
	return function(at)
		if at then at.line = debug.info(1, "l") + 1 end
		log:Error("could not buy", item, coins, price)
	end, function()
		log:Debug("buying", item)
	end
end)

add("Logger (Crecentez), Warn", function()
	local Logger = require(Packages.CrecentezLogger)
	local log = Logger.new("Shop")
	return function(at)
		if at then at.line = debug.info(1, "l") + 1 end
		log:Warn("could not buy", item, coins, price)
	end, nil
end)

add("rLog", function()
	local R = rbxts("rlog")
	local logger = R.RLog.new()
	return function(at)
		if at then at.line = debug.info(1, "l") + 1 end
		logger:error("could not buy", { item = item, coins = coins, price = price })
	end, function()
		logger:debug("buying", { item = item })
	end
end)

add("Log (rbxts-sleitnick-log)", function()
	local Log = require(Packages.node_modules["@rbxts"]["rbxts-sleitnick-log"].out).Log
	local logger = Log.new()
	return function(at)
		if at then at.line = debug.info(1, "l") + 1 end
		logger:AtError():Log(`could not buy {item}`, { coins = coins, price = price })
	end, function()
		logger:AtDebug():Log(`buying {item}`)
	end
end)

add("ez-log", function()
	local E = rbxts("ez-log")
	local logger = E.Logger.new(E.OutputStream.RobloxConsole, { E.timestampTag })
	return function(at)
		if at then at.line = debug.info(1, "l") + 1 end
		logger:fatal(`could not buy {item}: {coins} coins, needs {price}`)
	end, function()
		logger:info(`buying {item}`)
	end
end)

add("ez-log, warn", function()
	local E = rbxts("ez-log")
	local logger = E.Logger.new(E.OutputStream.RobloxConsole, { E.timestampTag })
	return function(at)
		if at then at.line = debug.info(1, "l") + 1 end
		logger:warn(`could not buy {item}: {coins} coins, needs {price}`)
	end, nil
end)

add("Log (@rbxts/log)", function()
	local L = rbxts("log")
	local Log = L.default
	Log.SetLogger(L.Logger:configure():WriteTo(Log.RobloxOutput()):Create())
	return function(at)
		if at then at.line = debug.info(1, "l") + 1 end
		Log.Error("could not buy {Item}: {Coins} coins, needs {Price}", item, coins, price)
	end, function()
		Log.Debug("buying {Item}", item)
	end
end)

local function oneLine(text)
	text = string.gsub(text, "\n", " / ")
	text = string.gsub(text, "0x%x+", "0x...")
	return text
end

-- Runs f with print and warn caught: what was written, whether f stopped, and what it gave back
-- or stopped with.
local function written(f, ...)
	table.clear(caught)
	print, warn = catch, catch
	local results = table.pack(pcall(f, ...))
	print, warn = out, realWarn
	local text = table.concat(caught, " / ")
	return text, table.unpack(results, 1, results.n)
end

local built = {}
for _, logger in loggers do
	local startText, ok, logError, logDebug = written(function()
		return logger[2]()
	end)
	if not ok then
		out(`builds | {logger[1]} | no | {oneLine(string.sub(tostring(logError), 1, 200))}`)
		continue
	end
	if startText ~= "" then
		out(`while it starts | {logger[1]} | wrote: {oneLine(string.sub(startText, 1, 200))}`)
	end
	table.insert(built, { name = logger[1], error = logError, debug = logDebug })
end

for _, logger in built do
	local at = {}
	local text, ok, stop = written(logger.error, at)
	local stopped = if ok then "goes on" else `stops the code: {oneLine(string.sub(tostring(stop), 1, 160))}`
	local said = text .. " " .. tostring(stop)
	local names = string.find(said, `:{at.line}[^%d]`) or string.find(said, `line {at.line}[^%d]`) or string.find(said, `:{at.line}$`)
	out(`an error logged | {logger.name} | wrote: {if text == "" then "nothing" else oneLine(string.sub(text, 1, 240))}; {stopped}; the call's line: {if names then "yes" else "no"}`)
	if logger.debug then
		local dtext = written(logger.debug)
		out(`a debug line | {logger.name} | {if dtext == "" then "not written" else `wrote: {oneLine(string.sub(dtext, 1, 160))}`}`)
	end
end

local n = 10000
local hidden, shown = {}, {}
for _, logger in built do
	if logger.debug then
		local f = logger.debug
		table.insert(hidden, { logger.name, function(times)
			print, warn = quiet, quiet
			for _ = 1, times do
				f()
			end
			print, warn = out, realWarn
		end })
	end
	local f = logger.error
	table.insert(shown, { logger.name, function(times)
		print, warn = quiet, quiet
		for _ = 1, times do
			pcall(f)
		end
		print, warn = out, realWarn
	end })
end
__bench("a debug line, as the logger is set up", n, 9, hidden)
__bench("the error line, written to nothing", n, 9, shown)
