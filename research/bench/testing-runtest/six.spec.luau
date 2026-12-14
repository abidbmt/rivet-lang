-- The six tests of research/bench/testing.luau, in runtest's words, on Lune.
local runtest = require("@runtest/")
local task = require("@lune/task")

local spec = runtest.test.spec.init(...)

local function add(a, b)
	return a + b
end

spec.test("adds", function(t)
	t:expect_exactly_equal(add(2, 3), 5)
end)
spec.test("fails on purpose", function(t)
	t:expect_exactly_equal(add(2, 2), 5)
end)
spec.test("throws", function()
	error("boom")
end)
spec.test("waits", function(t)
	task.wait(0.05)
	t:expect_exactly_equal(add(1, 1), 2)
end)
spec.test("compares tables", function(t)
	t:expect_equal({ 1, { 2 } }, { 1, { 2 } }, 0)
end)
spec.test("makes a Part", function(t)
	local part = Instance.new("Part")
	part.Anchored = true
	t:expect_exactly_equal(part.Anchored, true)
	part:Destroy()
end)

return spec.done()
