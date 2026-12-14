-- Runs six.spec.luau and prints what runtest found; then times specs of 50 and 200 tests that
-- each check one number against a spec of one such test: runtest loads the spec afresh for every
-- test, so the difference over 49 or 199 is what a test costs, in a spec of that size.
local runtest = require("@runtest/")
local name = "runtest (Lune)"

local six = runtest.run.spec("./specs/six.spec.luau", "six"):test()
local right = six.amount_pass == 4 and six.amount_fail + six.amount_error == 2
print(`suite | {name} | {six.amount_pass} passed, {six.amount_fail + six.amount_error} failed | {if right then "right" else "wrong: 4 and 2 is right"}`)
for test_name, completed in six.tests do
	if completed.result ~= "PASS" then
		local log = string.gsub(string.gsub(completed.log or "", "\27%[[%d;]*m", ""), "%s+", " ")
		print(`said | {name} | {test_name} | {completed.result}: {string.sub(log, 1, 300)}`)
	end
end

local function median(file)
	local times = {}
	for _ = 1, 5 do
		local started = os.clock()
		runtest.run.spec(file, file):test()
		table.insert(times, os.clock() - started)
	end
	table.sort(times)
	return times[3]
end
local one, fifty, many = median("./specs/one.spec.luau"), median("./specs/fifty.spec.luau"), median("./specs/many.spec.luau")
print(string.format("per test | %s | %.0f us in a spec of 50 tests, the spec loaded afresh for each test", name, (fifty - one) / 49 * 1e6))
print(string.format("per test | %s | %.0f us in a spec of 200 tests", name, (many - one) / 199 * 1e6))
