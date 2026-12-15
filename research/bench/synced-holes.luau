-- On Roblox only: a table with holes, as Replion sends one row of a list, once Roblox has copied
-- it. A BindableFunction copies its values by the same rules Roblox's pages give for remotes
-- ("avoid nil values for any index"). Run by research/bench/synced.sh.
local copy = Instance.new("BindableFunction")
copy.OnInvoke = function(value)
	return value
end

local function show(value: any): string
	if type(value) ~= "table" then
		return if type(value) == "string" then string.format("%q", value) else tostring(value)
	end
	local keys = {}
	for k in value do
		table.insert(keys, k)
	end
	table.sort(keys, function(a, b)
		return tostring(a) < tostring(b)
	end)
	local parts = {}
	for _, k in keys do
		local key = if type(k) == "string" then string.format("[%q]", k) else `[{k}]`
		table.insert(parts, `{key} = {show(value[k])}`)
	end
	return "{" .. table.concat(parts, ", ") .. "}"
end

local cases = {
	{ board = { [4] = { count = 6, worth = 420 } } },
	{ board = { ["4"] = { count = 6, worth = 420 } } },
	{ board = { [1] = "a", [3] = "c" } },
	{ board = { [2] = "b" } },
}
for _, case in cases do
	print(`holes | {show(case)} | {show(copy:Invoke(case))}`)
end
