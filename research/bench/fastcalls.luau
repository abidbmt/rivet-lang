-- A `type` and a `typeof` call, timed in a file that assigns neither and in one that assigns both
-- in code that never runs. Luau compiles a call to a built-in function as a fast call only when the
-- file assigns nothing to its name. Built and run by research/bench/fastcalls.sh, which adds the
-- assignment for the second run.
local label = ...
local values = { 1, "a", true, {} }
local n = 1_000_000

local function round()
	local count = 0
	local start = os.clock()
	for i = 1, n do
		local v = values[i % 4 + 1]
		if type(v) == "table" then
			count += 1
		end
		if typeof(v) == "string" then
			count += 1
		end
	end
	return (os.clock() - start) / n * 1e6, count
end

local times = {}
for _ = 1, 9 do
	table.insert(times, (round()))
end
table.sort(times)
print(string.format("type and typeof, a pair | %s | %.4f us", label or "the file assigns neither", times[5]))
