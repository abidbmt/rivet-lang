-- Pain 55: whether a structured line writes a number as Luau's own text does, and what `{{` writes.
-- Anvil's `print` and `warn` would hand Roblox their values as they are only if it does.
--   python3 tools/roblox-run.py research/bench/live-numbers.luau > research/bench/live-numbers.out

local LogService = game:GetService("LogService")
local got = {}
local c = LogService.MessageOut:Connect(function(message)
	if string.sub(message, 1, 6) == "probe-" then
		table.insert(got, message)
	end
end)
local values = { 0.1 + 0.2, 1e15, 1e20, 1 / 3, -0.0, 5, 2 ^ 53, 0 / 0, math.huge, 12.5 }
for i, v in values do
	LogService:Info("probe-n {v}", { v = v })
end
LogService:Info("probe-b {{literal}} {v}", { v = 1 })
task.wait()
task.wait()
c:Disconnect()
for i, v in values do
	print(`number | tostring {tostring(v)} | interpolated {v} | Roblox {got[i]}`)
end
print(`braces | {got[#values + 1]}`)
