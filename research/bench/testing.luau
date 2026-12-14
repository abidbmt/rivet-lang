-- Pain 28: every test framework in the collection that runs as Luau, on the same six tests.
--   "adds" passes; "fails on purpose" compares 4 with 5; "throws" calls error("boom"); "waits"
--   yields with task.wait before it checks; "compares tables" checks { 1, { 2 } } against a copy,
--   which needs a deep comparison; "makes a Part" makes an Instance and reads it back.
-- A framework that does it right reports 4 passed and 2 failed. Each framework runs the six in its
-- own words: its own `it` and its own matchers. Where it has no deep comparison, its plain one is
-- used, and "compares tables" fails. Then the framework runs 200 tests that each check one number,
-- with printing turned off, and the time per test is printed.
-- "by hand" is a loop of pcalls with an `if a ~= b then error()`: the bar.
-- ONLY names the frameworks to run, by commas; a bundle for Roblox bakes it in as __only.
-- Built and run by research/bench/testing.sh, one framework a run.

local FIRST_LINE = debug.info(1, "l")
local ONLY = ... or __only
local function chosen(name)
	return not ONLY or ONLY == "" or table.find(string.split(ONLY, ","), name) ~= nil
end
local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name)
	return TS.import(Packages, Packages.node_modules["@rbxts"][name].out)
end

local function add(a, b)
	return a + b
end

-- The six, each a function of the framework's eq(actual, expected) and deep(actual, expected).
local LINE = {}
local SIX = {
	{ "adds", function(eq) eq(add(2, 3), 5) end },
	{ "fails on purpose", function(eq) LINE.fails = debug.info(1, "l"); eq(add(2, 2), 5) end },
	{ "throws", function() LINE.throws = debug.info(1, "l"); error("boom") end },
	{ "waits", function(eq) task.wait(0.05); eq(add(1, 1), 2) end },
	{ "compares tables", function(_, deep) deep({ 1, { 2 } }, { 1, { 2 } }) end },
	{ "makes a Part", function(eq)
		local part = Instance.new("Part")
		part.Anchored = true
		eq(part.Anchored, true)
		part:Destroy()
	end },
}
local MANY = 200

-- What a framework prints goes here while it runs; nothing reaches the output.
local said = {}
local realPrint, realWarn = print, warn
local function quiet(keep)
	local function take(...)
		if keep then
			local parts = table.pack(...)
			for i = 1, parts.n do parts[i] = tostring(parts[i]) end
			table.insert(said, table.concat(parts, " "))
		end
	end
	print, warn = take, take
end
local function loud()
	print, warn = realPrint, realWarn
end

-- Runs f to its end, letting its waits pass: off Roblox the stand-in's clock is moved on.
local function toEnd(f)
	local done, result, err = false, nil, nil
	task.spawn(function()
		local ok, value = pcall(f)
		if ok then result = value else err = value end
		done = true
	end)
	local frames = 0
	while not done and frames < 600 do
		frames += 1
		if __standin then __flush(1 / 60) else task.wait() end
	end
	if not done then error("did not finish in 600 frames") end
	if err ~= nil then error(err, 0) end
	return result
end

-- Each framework: suite() returns { passed, failed, messages = { [name] = text } }; many(n)
-- runs n one-check tests.
local frameworks = {}
local order = {}
local function framework(name, f)
	frameworks[name] = f
	table.insert(order, name)
end

framework("by hand", function()
	local function eq(a, b)
		if a ~= b then error(`expected {b}, got {a}`, 2) end
	end
	local function deep(a, b)
		local function same(x, y)
			if type(x) ~= "table" or type(y) ~= "table" then return x == y end
			for k, v in x do if not same(v, y[k]) then return false end end
			for k in y do if x[k] == nil then return false end end
			return true
		end
		if not same(a, b) then error("tables differ", 2) end
	end
	local function run(tests)
		local passed, failed, messages = 0, 0, {}
		for _, t in tests do
			local ok, err = pcall(t[2], eq, deep)
			if ok then passed += 1 else failed += 1; messages[t[1]] = tostring(err) end
		end
		return { passed = passed, failed = failed, messages = messages }
	end
	return {
		suite = function() return run(SIX) end,
		many = function(n)
			local tests = {}
			for i = 1, n do tests[i] = { `t{i}`, function(e) e(i, i) end } end
			run(tests)
		end,
	}
end)

-- A matcher library with no runner of its own: the loop of pcalls above runs its checks.
framework("expect (@rbxts)", function()
	local expect = rbxts("expect").expect
	local function eq(a, b) expect(a).to:eq(b) end
	local function deep(a, b) expect(a).to:deepEqual(b) end
	local function run(tests)
		local passed, failed, messages = 0, 0, {}
		for _, t in tests do
			local ok, err = pcall(t[2], eq, deep)
			if ok then passed += 1 else failed += 1; messages[t[1]] = tostring(err) end
		end
		return { passed = passed, failed = failed, messages = messages }
	end
	return {
		suite = function() return run(SIX) end,
		many = function(n)
			local tests = {}
			for i = 1, n do tests[i] = { `t{i}`, function(e) e(i, i) end } end
			run(tests)
		end,
	}
end)

framework("TestEZ (Roblox)", function()
	local TestEZ = require(Packages.TestEZ)
	local function plan(register)
		-- A spec gets its own environment, as a ModuleScript would; TestEZ puts describe, it and
		-- expect into it.
		local spec = function() register() end
		setfenv(spec, setmetatable({}, { __index = getfenv(1) }))
		return TestEZ.TestPlanner.createPlan({ { method = spec, path = { "suite" }, pathStringForSorting = "suite" } })
	end
	local function results(r)
		local passed, failed, messages = 0, 0, {}
		r:visitAllNodes(function(node)
			if node.planNode.type ~= TestEZ.TestEnum.NodeType.It then return end
			if node.status == TestEZ.TestEnum.TestStatus.Success then passed += 1
			elseif node.status == TestEZ.TestEnum.TestStatus.Failure then
				failed += 1
				messages[node.planNode.phrase] = table.concat(node.errors, "\n")
			end
		end)
		return { passed = passed, failed = failed, messages = messages }
	end
	return {
		suite = function()
			local p = plan(function()
				local env = getfenv(2)
				for _, t in SIX do
					env.it(t[1], function()
						t[2](function(a, b) env.expect(a).to.equal(b) end, function(a, b) env.expect(a).to.equal(b) end)
					end)
				end
			end)
			return results(TestEZ.TestRunner.runPlan(p))
		end,
		many = function(n)
			local p = plan(function()
				local env = getfenv(2)
				for i = 1, n do env.it(`t{i}`, function() env.expect(i).to.equal(i) end) end
			end)
			TestEZ.TestRunner.runPlan(p)
		end,
	}
end)

framework("midori", function()
	local root = Packages.midori
	local createPlan = require(root.createPlan)
	local runPlan = require(root.runPlan)
	local function tree(callback)
		return { name = "suite", modulePath = "suite", callback = callback, children = {} }
	end
	local CONFIG = { showTimeoutWarning = true, timeoutWarningDelay = 15, concurrent = false }
	return {
		suite = function()
			local results = runPlan(createPlan(tree(function(x)
				for _, t in SIX do
					x.test(t[1], function() t[2](x.assertEqual, x.assertEqual) end)
				end
			end)), CONFIG)
			local messages = {}
			for _, t in results.node.tests do
				if t.success == false then messages[t.name] = t.message end
			end
			return { passed = results.successCount, failed = results.failureCount, messages = messages }
		end,
		many = function(n)
			runPlan(createPlan(tree(function(x)
				for i = 1, n do x.test(`t{i}`, function() x.assertEqual(i, i) end) end
			end)), CONFIG)
		end,
	}
end)

framework("frktest", function()
	local frktest = require(Packages.frktest.frktest)
	local test, check = frktest.test, frktest.assert.check
	local messages, current = {}, nil
	test.on_test_enter(function(t) current = t.name end)
	-- A failed check and an error each come with the place frktest says they happened.
	local function at(l)
		return if l then `{l.file}:{l.line}: ` else ""
	end
	frktest.assert.on_check_failed(function(f)
		messages[current] = messages[current] or at(f.location) .. tostring(f.message)
	end)
	test.on_test_error(function(e)
		messages[current] = messages[current] or at(e.location) .. tostring(e.error)
	end)
	local passed, failed = 0, 0
	test.on_test_leave(function(t)
		if t.failed then failed += 1 else passed += 1 end
	end)
	local function run(register)
		test.reset()
		register()
		test.load_suites()
		passed, failed = 0, 0
		test.run_tests()
		return passed, failed
	end
	-- test.reset() keeps every suite it was given, so the timed tests go first and pile up, and the
	-- six run after them: their counts are the last run's less the timed tests.
	local given = 0
	return {
		grows = true,
		suite = function()
			table.clear(messages)
			local p, f = run(function()
				test.suite("suite", function()
					for _, t in SIX do
						test.case(t[1], function() t[2](check.equal, check.table.equal) end)
					end
				end)
			end)
			return { passed = p - given, failed = f, messages = messages }
		end,
		many = function(n)
			given += n
			run(function()
				test.suite("many", function()
					for i = 1, n do test.case(`t{i}`, function() check.equal(i, i) end) end
				end)
			end)
		end,
	}
end)

framework("Specium", function()
	local Specium = require(Packages.Specium)
	local function run(suite)
		local report, result = Specium.run(suite)
		return report, result
	end
	return {
		suite = function()
			local report, result = run(Specium.suite("suite", function(ctx)
				for _, t in SIX do
					ctx.it(t[1], function()
						t[2](function(a, b) Specium.expect(a).toBe(b) end, function(a, b) Specium.expect(a).toEqual(b) end)
					end)
				end
			end))
			return { passed = result.passed, failed = result.failed, messages = { report = report } }
		end,
		many = function(n)
			run(Specium.suite("many", function(ctx)
				for i = 1, n do ctx.it(`t{i}`, function() Specium.expect(i).toBe(i) end) end
			end))
		end,
	}
end)

framework("Lest", function()
	local Lest = require(Packages.Lest)
	local function run(register)
		Lest.reset()
		register()
		local messages = {}
		local passed, failed = Lest.run(function(event)
			if event.kind == "test_fail" then
				local f = event.failure
				messages[event.name] = if type(f) == "table" then tostring(f.message) .. (if f.stack then "\n" .. tostring(f.stack) else "") else tostring(f)
			end
		end)
		return passed, failed, messages
	end
	return {
		suite = function()
			local passed, failed, messages = run(function()
				for _, t in SIX do
					Lest.it(t[1], function()
						t[2](function(a, b) Lest.expect(a).toBe(b) end, function(a, b) Lest.expect(a).toEqual(b) end)
					end)
				end
			end)
			return { passed = passed, failed = failed, messages = messages }
		end,
		many = function(n)
			run(function()
				for i = 1, n do Lest.it(`t{i}`, function() Lest.expect(i).toBe(i) end) end
			end)
		end,
	}
end)

framework("zest", function()
	local Zest = require(Packages.node_modules["@rbxts"].zest.src)
	local function run(register)
		local suite = Zest.Suite.new()
		suite:collectTests(register)
		return suite:run()
	end
	local function eq(a, b) Zest.expect(a):toBe(b) end
	return {
		suite = function()
			local result = run(function()
				for _, t in SIX do Zest.it(t[1], function() t[2](eq, eq) end) end
			end)
			local messages = {}
			for test, r in result.individual do
				if r.kind == "fail" then
					local e = r.error
					messages[test.labels[#test.labels]] = if e.code then `line {e.code.line}: {e.code.snippet}: {e.message}` else tostring(e.message)
				end
			end
			return { passed = result.pass, failed = result.fail, messages = messages }
		end,
		many = function(n)
			run(function()
				for i = 1, n do Zest.it(`t{i}`, function() eq(i, i) end) end
			end)
		end,
	}
end)

framework("tester (@rbxts)", function()
	_G.test_env = true
	local tester = rbxts("tester")
	-- tester keeps every test it was ever given in one list and runs them all, so the timed tests
	-- go first and pile up: run k holds 200 * k tests. The six are added after them.
	local given = 0
	return {
		grows = true,
		suite = function()
			for _, t in SIX do
				tester.test(t[1], function()
					t[2](function(a, b) tester.expect(a):toBe(b) end, function(a, b) tester.expect(a):toEqual(b) end)
				end)
			end
			table.clear(said)
			quiet(true)
			local ok = pcall(tester.runTests)
			loud()
			local passed, failed, messages = 0, 0, {}
			for _, line in said do
				for _, t in SIX do
					if string.find(line, "✓ " .. t[1], 1, true) then passed += 1 end
					local why = string.match(line, "✗ " .. t[1] .. ": (.*)")
					if why then failed += 1; messages[t[1]] = why end
				end
			end
			return { passed = passed, failed = failed, messages = messages, note = if ok then nil else "runTests throws when a test fails" }
		end,
		many = function(n)
			for i = 1, n do given += 1; local k = given; tester.test(`t{k}`, function() tester.expect(k):toBe(k) end) end
			tester.runTests()
		end,
	}
end)

framework("rbxts-jest (@rbxts)", function()
	local jest = rbxts("rbxts-jest")
	-- Like tester, one list for every test ever given: the timed tests go first and pile up.
	local given = 0
	return {
		grows = true,
		suite = function()
			for _, t in SIX do
				jest.test(t[1], function()
					t[2](function(a, b) jest.expect(a):toBe(b) end, function(a, b) jest.expect(a):toBe(b) end)
				end)
			end
			table.clear(said)
			quiet(true)
			pcall(jest.runTests)
			loud()
			local passed, failed, messages = 0, 0, {}
			for _, line in said do
				for _, t in SIX do
					if string.find(line, `Ran "{t[1]}"`, 1, true) then passed += 1 end
					local why = string.match(line, `^"{t[1]}" failed: (.*)`)
					if why then failed += 1; messages[t[1]] = why end
				end
			end
			return { passed = passed, failed = failed, messages = messages }
		end,
		many = function(n)
			for i = 1, n do given += 1; local k = given; jest.test(`t{k}`, function() jest.expect(k):toBe(k) end) end
			jest.runTests()
		end,
	}
end)

framework("porcupine (@rbxts)", function()
	local P = TS.import(Packages, Packages.node_modules["@rbxts"].porcupine.out.porcupine)
	local function eq(a, b) assert(a == b) end
	return {
		suite = function()
			table.clear(said)
			quiet(true)
			P.RunTests({ function()
				P.describe("suite", function()
					for _, t in SIX do P.it(t[1], function() t[2](eq, eq) end) end
				end)
			end })
			loud()
			local text = table.concat(said, "\n")
			local passed, total = string.match(text, "suite %((%d+)/(%d+)%)")
			return {
				passed = tonumber(passed),
				failed = if total then tonumber(total) - tonumber(passed) else nil,
				messages = { report = text },
			}
		end,
		many = function(n)
			P.RunTests({ function()
				P.describe("many", function()
					for i = 1, n do P.it(`t{i}`, function() eq(i, i) end) end
				end)
			end })
		end,
	}
end)

framework("lunit (@rbxts)", function()
	local lunit = rbxts("lunit")
	local Assert = lunit.Assert
	local function class(methods)
		local c = {}
		c.__index = c
		c.new = function() return setmetatable({}, c) end
		for name, f in methods do
			c[name] = f
			lunit.Test(c, name)
		end
		return c
	end
	local function run(c)
		local runner = lunit.TestRunner:fromClasses({ c })
		return runner:run():expect()
	end
	return {
		suite = function()
			local methods = {}
			for _, t in SIX do
				methods[t[1]] = function()
					t[2](function(a, b) Assert:equal(a, b) end, function(a, b) Assert:deepEqual(a, b) end)
				end
			end
			table.clear(said)
			quiet(true)
			local ok, result = pcall(run, class(methods))
			loud()
			if not ok then error(result, 0) end
			local messages = {}
			for _, classResult in result.tests do
				for _, case in classResult.tests do
					if not case.passed and not case.skipped then messages[case.label] = tostring(case.errorMessage) end
				end
			end
			return { passed = result.numTestsPassed, failed = result.numTestsFailed, messages = messages }
		end,
		many = function(n)
			local methods = {}
			for i = 1, n do methods[`t{i}`] = function() Assert:equal(i, i) end end
			run(class(methods))
		end,
	}
end)

framework("runit (@rbxts)", function()
	local TestRunner = rbxts("runit").TestRunner or require(Packages.node_modules["@rbxts"].runit.out["test-runner"])
	local runit = rbxts("runit")
	local Assert, Fact = runit.Assert, runit.Fact
	local function class(methods)
		local c = setmetatable({}, { __tostring = function() return "Suite" end })
		c.__index = c
		c.new = function() return setmetatable({}, c) end
		for name, f in methods do
			c[name] = f
			Fact(c, name, nil)
		end
		return c
	end
	local function run(c)
		local runner = TestRunner.new()
		runner:addClass(c)
		local text
		runner:run({ reporter = function(r) text = r end, colors = false }):expect()
		return text
	end
	return {
		suite = function()
			local methods = {}
			for _, t in SIX do
				methods[t[1]] = function()
					t[2](function(a, b) Assert:equal(b, a) end, function(a, b) Assert:equal(b, a) end)
				end
			end
			local text = run(class(methods)) or ""
			local passed, failed = 0, 0
			for _, t in SIX do
				if string.find(text, "[+] " .. t[1] .. " (", 1, true) then passed += 1 end
				if string.find(text, "[×] " .. t[1] .. " (", 1, true) then failed += 1 end
			end
			return { passed = passed, failed = failed, messages = { report = text } }
		end,
		many = function(n)
			local methods = {}
			for i = 1, n do methods[`t{i}`] = function() Assert:equal(i, i) end end
			run(class(methods))
		end,
	}
end)

local LAST_LINE = debug.info(1, "l")

-- The first line a message names, as "file:N" or "line N", if it is a line of this file: the line
-- of the check that failed, or of the matcher call that made the check.
local function namedLine(text)
	text = string.gsub(tostring(text or ""), "line (%d+)", ":%1")
	for n in string.gmatch(text, ":(%d+)") do
		n = tonumber(n)
		return if n >= FIRST_LINE and n <= LAST_LINE then n else nil
	end
	return nil
end

local function oneLine(s, n)
	return (string.gsub(string.sub(tostring(s or ""), 1, n or 300), "%s+", " "))
end

-- Times f.many: 5 runs of MANY one-check tests, printing turned off; the median per test.
local function timeMany(name, f)
	quiet(false)
	local times = {}
	local okMany, err = true, nil
	for round = 1, 5 do
		local t0 = __clock()
		okMany, err = pcall(toEnd, function() f.many(MANY) end)
		-- A framework whose tests pile up ran MANY * round of them this time.
		table.insert(times, (__clock() - t0) / (if f.grows then round else 1))
		if not okMany then break end
	end
	loud()
	table.sort(times)
	if okMany then
		print(string.format("per test | %s | %.2f us", name, times[3] / MANY * 1e6))
	else
		print(`per test | {name} | stopped | {oneLine(err, 200)}`)
	end
end

for _, name in order do
	if not chosen(name) then continue end
	local ok, f = pcall(frameworks[name])
	if not ok then
		print(`loads | {name} | no | {oneLine(f, 200)}`)
		continue
	end
	-- Where tests pile up, the timed ones go first, so the six run after them.
	if f.grows then timeMany(name, f) end
	local ran, result = pcall(toEnd, f.suite)
	if not ran then
		print(`suite | {name} | stopped | {oneLine(result, 200)}`)
	else
		print(`suite | {name} | {result.passed} passed, {result.failed} failed | {if result.passed == 4 and result.failed == 2 then "right" else "wrong: 4 and 2 is right"}{if result.note then " | " .. result.note else ""}`)
		for case, text in result.messages do
			print(`said | {name} | {case} | {oneLine(text, if case == "report" then 900 else 300)}`)
		end
		-- Does the failure of "fails on purpose" name a line of the test file? In a report, the
		-- text after the last mention of the test.
		local text = result.messages["fails on purpose"]
		if text == nil and result.messages.report then
			local report, at = result.messages.report, nil
			local from = 1
			while true do
				local found = string.find(report, "fails on purpose", from, true)
				if not found then break end
				at, from = found, found + 1
			end
			text = if at then string.sub(report, at + #"fails on purpose", at + 300) else nil
			-- up to the next test the report names
			for _, t in SIX do
				local next = text and string.find(text, t[1], 1, true)
				if next then text = string.sub(text, 1, next - 1) end
			end
		end
		local n = namedLine(text)
		print(`line | {name} | fails on purpose: {if n then `names line {n} of the test file` else "names no line of the test file"}`)
	end
	if f.many and not f.grows then timeMany(name, f) end
end
