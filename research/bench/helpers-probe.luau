-- Pain 58: what HttpService:JSONEncode does with a save that holds itself, and sift's shuffle seed,
-- on Roblox: python3 tools/roblox-run.py research/bench/helpers-probe.luau
local HttpService = game:GetService("HttpService")
local save = { coins = 1250, name = "Ana" }
save.self = save
print(`Roblox {version()}`)
local ok, err = pcall(function()
	return HttpService:JSONEncode(save)
end)
print(`show | HttpService:JSONEncode | a cycle: {if ok then `{#err} characters` else `stops: {err}`}`)
local list = { 1, 2, 3 }
print(`shuffle | sift's seed: Random.new(os.time() * 3) twice in one second gives {Random.new(os.time() * 3):NextInteger(1, 1000000)} and {Random.new(os.time() * 3):NextInteger(1, 1000000)}`)
