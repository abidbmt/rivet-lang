-- What both halves use: ask.py puts it before each.
local S = {} :: any
local function made(class: string, name: string, parent: Instance?): any
	local one = Instance.new(class)
	one.Name = name
	one.Parent = parent
	return one
end

-- What a value is, so that two sides can be laid beside each other. A number keeps every digit.
local function shown(v: any, deep: number?): string
	local kind = typeof(v)
	if kind == "string" then
		return string.format("%q", #v > 60 and `{string.sub(v, 1, 20)}...{#v}` or v)
	elseif kind == "number" then
		return if v ~= v then "nan" else string.format("%.17g", v)
	elseif kind == "table" then
		if (deep or 0) > 3 then
			return "{...}"
		end
		local out = {}
		for k, x in v do
			table.insert(out, `[{shown(k, (deep or 0) + 1)}] = {shown(x, (deep or 0) + 1)}`)
		end
		table.sort(out)
		return `\{{table.concat(out, ", ")}\}{if getmetatable(v) ~= nil then " with a metatable" else ""}`
	elseif kind == "Instance" then
		return `Instance {v.ClassName} {v.Name}`
	elseif kind == "buffer" then
		return `buffer {buffer.len(v)} {string.format("%q", buffer.tostring(v))}`
	elseif kind == "function" or kind == "thread" or kind == "userdata" or kind == "SharedTable" or kind == "Random" then
		return kind
	elseif kind == "RaycastParams" or kind == "OverlapParams" then
		return `{kind} {#v.FilterDescendantsInstances} {tostring(v.FilterType)} {tostring(v.RespectCanCollide)} {v.CollisionGroup}`
	elseif kind == "TweenInfo" then
		return `TweenInfo {v.Time} {tostring(v.EasingStyle)} {tostring(v.EasingDirection)} {v.RepeatCount} {tostring(v.Reverses)} {v.DelayTime}`
	end
	return `{kind} {tostring(v)}`
end
S.shown = shown
function S.read(one: any, names: { string })
	local out = {}
	for _, name in names do
		local ok, v = pcall(function()
			return one[name]
		end)
		out[name] = if ok then shown(v) else `! {string.gsub(tostring(v), "^.-:%d+: ", "")}`
	end
	return out
end
