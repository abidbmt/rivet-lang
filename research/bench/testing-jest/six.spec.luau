-- The six tests of research/bench/testing.luau, in Jest's words, for jest-portable on Lute.
local J = require("@jest/globals")
local describe, it, expect = J.describe, J.it, J.expect
local task = require("@std/task")

local function add(a, b)
	return a + b
end

describe("suite", function()
	it("adds", function()
		expect(add(2, 3)).toBe(5)
	end)
	it("fails on purpose", function()
		expect(add(2, 2)).toBe(5)
	end)
	it("throws", function()
		error("boom")
	end)
	it("waits", function()
		task.wait(0.05)
		expect(add(1, 1)).toBe(2)
	end)
	it("compares tables", function()
		expect({ 1, { 2 } }).toEqual({ 1, { 2 } })
	end)
	it("makes a Part", function()
		local part = Instance.new("Part")
		part.Anchored = true
		expect(part.Anchored).toBe(true)
		part:Destroy()
	end)
end)
