-- 200 tests that each check one number; the time between the first and the last is printed.
local J = require("@jest/globals")
local describe, it, expect, beforeAll, afterAll = J.describe, J.it, J.expect, J.beforeAll, J.afterAll

local MANY = 200
local started
describe("many", function()
	beforeAll(function()
		started = os.clock()
	end)
	for i = 1, MANY do
		it(`t{i}`, function()
			expect(i).toBe(i)
		end)
	end
	afterAll(function()
		print(string.format("per test | jest-portable (Jest Roblox 3.20.0) | %.2f us", (os.clock() - started) / MANY * 1e6))
	end)
end)
