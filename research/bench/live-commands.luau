-- Pain 55: every command console in the collection that runs without a player's screen, on one
-- job: an admin types `setscore 3 2` and the server sets the score, after it checks who typed it.
-- Each library is set up as its README sets up one admin command with two number arguments, and
-- runs the line through the path its server takes: the text parsed, the typer checked, the
-- arguments made numbers, the command run. Then the same line from a player who is not an admin,
-- and `setscore three 2`. The typer is a table with a UserId, a Name and Players as its Parent,
-- since a Luau execution task has no players. Built and run by research/bench/live-commands.sh.

_G.UTIL_TARGET = "roblox"
local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name)
	return TS.import(Packages, Packages.node_modules["@rbxts"][name].out)
end

local Players = game:GetService("Players")
local admin = { UserId = 1, Name = "Ana", ClassName = "Player", Parent = Players }
local stranger = { UserId = 2, Name = "Bo", ClassName = "Player", Parent = Players }
local score = 0
local LINE, WRONG = "setscore 3 2", "setscore three 2"

local function result(label, name, text)
	print(`{label} | {name} | {text}`)
end

-- A Luau execution task is not a running game: Centurion lets anyone run anything then.
result("RunService:IsRunning()", "the server", tostring(game:GetService("RunService"):IsRunning()))

-- Each library: build() -> run(typer, text), which gives what the typer is told.
local libraries = {}
local function add(name, build)
	table.insert(libraries, { name, build })
end

add("by hand: split, a table of commands, a list of admins", function()
	local ADMINS = { [1] = true }
	local commands = {
		setscore = function(home: number, away: number)
			score = home + away
		end,
	}
	return function(typer, text)
		if not ADMINS[typer.UserId] then
			return "not allowed"
		end
		local words = string.split(text, " ")
		local command = commands[words[1]]
		if command == nil then
			return `no command {words[1]}`
		end
		local home, away = tonumber(words[2]), tonumber(words[3])
		if home == nil or away == nil then
			return "setscore <home> <away>"
		end
		command(home, away)
		return "done"
	end
end)

local function cmdr(module)
	return function()
		local Cmdr = require(module)
		Cmdr.Registry:RegisterHook("BeforeRun", function(context)
			if context.Executor.UserId ~= admin.UserId then
				return "You don't have permission to run this command"
			end
			return nil
		end)
		Cmdr.Registry:RegisterCommandObject({
			Name = "setscore",
			Description = "Sets the score.",
			Group = "Admin",
			Args = {
				{ Type = "number", Name = "home", Description = "Home team's score" },
				{ Type = "number", Name = "away", Description = "Away team's score" },
			},
			Run = function(_, home, away)
				score = home + away
				return "done"
			end,
		})
		return function(typer, text)
			return Cmdr.Dispatcher:EvaluateAndRun(text, typer)
		end
	end
end
add("Cmdr (evaera)", cmdr(Packages.Cmdr))
add("Cmdr (sasial-dev, @rbxts/cmdr)", cmdr(Packages.CmdrSasial))

add("Centurion", function()
	local centurion = require(Packages.Centurion)
	centurion.create_role("admin", { permissions = { "score" } })
	centurion.set_roles(admin, { "admin" })
	centurion.register_command("setscore", {
		description = "Sets the score",
		permissions = { "score" },
		arguments = function()
			return centurion.args.number("home"), centurion.args.number("away")
		end,
		callback = function(_, home: number, away: number)
			score = home + away
			return "done"
		end,
	})
	return function(typer, text)
		local tokens = centurion.parse_text(text, " ").tokens
		local args = table.create(#tokens - 1)
		for i = 2, #tokens do
			args[i - 1] = tokens[i].text
		end
		local ctx = centurion.execute_command(typer, tokens[1].text, args, text)
		return ctx.response and ctx.response.message or "no reply"
	end
end)

add("Konsole", function()
	local Konsole = require(Packages.Konsole)
	Konsole.host()
	Konsole.setRank(admin.UserId, "admin")
	Konsole.define({
		name = "setscore",
		rank = 100,
		description = "Sets the score.",
		server = "setScoreServer",
		args = {
			{ name = "home", type = "number", required = true },
			{ name = "away", type = "number", required = true },
		},
	})
	Konsole.implement("setScoreServer", function(_, home, away)
		score = home + away
		return "done"
	end)
	local Dispatch = require(Packages.Konsole.core.shared.dispatch)
	-- Konsole knows a player by their Instance or by a UserId; the bench has no Instance.
	return function(typer, text)
		local outcome = Dispatch.execute(text, typer.UserId)
		return typeof(outcome) == "table" and (outcome.message or outcome.reason or outcome.kind) or outcome
	end
end)

add("command (zyrakia, @rbxts/command)", function()
	local lib = rbxts("command")
	local Number = {
		parse = function(_, value)
			return tonumber(value)
		end,
	}
	local parser = lib.CommandParser.new("")
	local commander = lib.Commander.new()
	commander.canExecute = function(_, sender)
		return sender.UserId == admin.UserId
	end
	commander:registerCommand({ identifier = "setscore" }, function(_, args)
		local home, away = args:shift(Number), args:shift(Number)
		if home == nil or away == nil then
			return false
		end
		score = home + away
		return true
	end)
	return function(typer, text)
		local line = parser:disect(text)
		return commander:executeName(typer, line.name, line.args)
	end
end)

add("conch, its language on the client", function()
	local language = require(Packages.ConchLanguage)
	local vm = language.create_vm()
	language.set_command(vm, "setscore", function(home, away)
		score = home + away
		return "done"
	end)
	return function(_, text)
		local out = language.run(vm, text)
		return if out.ok then "ran" else table.concat(out.why, "; ")
	end
end)

local N, RUNS = 2000, 5
local function time(run, typer, text)
	local runs = table.create(RUNS)
	for r = 1, RUNS do
		local t = os.clock()
		for _ = 1, N do
			run(typer, text)
		end
		runs[r] = (os.clock() - t) / N * 1e6
	end
	table.sort(runs)
	return runs[(RUNS + 1) // 2]
end

local function show(v)
	if typeof(v) == "table" then
		local parts = {}
		for k, x in v do
			table.insert(parts, `{k}={x}`)
		end
		table.sort(parts)
		return "{" .. table.concat(parts, ", ") .. "}"
	end
	return tostring(v)
end

for _, entry in libraries do
	local name, build = entry[1], entry[2]
	if __only and name ~= __only then
		continue
	end
	local ok, run = pcall(build)
	if not ok then
		result("loads", name, `no: {run}`)
		continue
	end
	for _, case in { { "the admin's line", admin, LINE }, { "a stranger's line", stranger, LINE }, { "a word for a number", admin, WRONG } } do
		score = 0
		local okRun, told = pcall(run, case[2], case[3])
		result(case[1], name, (okRun and `told {show(told)}` or `stops: {told}`) .. `; the score is {score}`)
	end
	local okTime, us = pcall(time, run, admin, LINE)
	result("the admin's line, us", name, okTime and string.format("%.2f", us) or `stops: {us}`)
end
