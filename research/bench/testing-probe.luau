-- What Jest Lua needs to load a test file, and what HttpService:JSONEncode does with values a data
-- store cannot hold, asked of Roblox itself in a Luau execution task:
--   python3 tools/roblox-run.py research/bench/testing-probe.luau > research/bench/testing-probe.out
print("probe | loadstring |", pcall(function() return loadstring("return 1")() end))
print("probe | debug.loadmodule |", pcall(function() return (debug :: any).loadmodule(Instance.new("ModuleScript")) end))
local m = Instance.new("ModuleScript")
print("probe | set ModuleScript.Source |", pcall(function() m.Source = "return 1" end))
local H = game:GetService("HttpService")
print("probe | JSONEncode, a Vector3 in a table |", pcall(function() return H:JSONEncode({ at = Vector3.new(1, 2, 3) }) end))
print("probe | JSONEncode, NaN in a table |", pcall(function() return H:JSONEncode({ x = 0 / 0 }) end))
