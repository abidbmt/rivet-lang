-- Data stores asked wrongly: every method with each of its values left out, nil or of another kind, and too much.
local DSS = game:GetService("DataStoreService")
for _, kind in { "StandardRead", "StandardWrite", "StandardList", "StandardRemove", "OrderedRead", "OrderedWrite", "OrderedList", "OrderedRemove" } do
	DSS:SetRateLimitForRequestType((Enum.DataStoreRequestType :: any)[kind], 10000, 0)
end
task.wait(1.2)
local name = if game.JobId == "rivet-stand-in" then "stored" else `stored{math.random(1, 1e9)}`
local plain: any, best: any, empty: any = DSS:GetDataStore(name), DSS:GetOrderedDataStore(name), DSS:GetOrderedDataStore(`{name}e`)
local function shown(v: any): string
	local t = typeof(v)
	if t == "Instance" and v.ClassName == "DataStoreKeyInfo" then
		return "info"
	elseif t == "Instance" and string.find(v.ClassName, "Pages") then
		local page = {}
		for _, one in v:GetCurrentPage() do
			table.insert(page, if type(one) == "table" then `{one.key}={one.value}` else one.ClassName)
		end
		return `{v.ClassName}[{table.concat(page, " ")}]{v.IsFinished}`
	elseif t == "table" then
		return "table"
	end
	-- A version is another one each time.
	return `{t} {string.gsub(string.gsub(tostring(v), "0x%x+", "0x"), "^%x+%.%x+%.%x+%.%x+$", "of a version")}`
end
local function ask(what: string, f)
	local r = table.pack(pcall(f))
	local out = {}
	for n = 2, r.n do
		out[n - 1] = shown(r[n])
	end
	local said = if r[1] then `{r.n - 1}: {table.concat(out, " | ")}` else `stops: {r[2]}`
	print((string.gsub(`{string.gsub(what, " = ", ": ")} = {said}`, name, "stored")))
end
for n, key in { "a", "b", "c", "d", "e" } do
	best:SetAsync(key, n)
	plain:SetAsync(key, n)
end
task.wait(3)
local WRONG: { { any } } = {
	{ "nil", nil }, { "empty text", "" }, { "text", "x" }, { "text of a number", "2" }, { "0", 0 }, { "-1", -1 }, { "2.5", 2.5 },
	{ "1e300", 1e300 }, { "nan", 0 / 0 }, { "inf", math.huge }, { "true", true }, { "an empty table", {} }, { "a list", { 1 } },
	{ "a map", { x = 1 } }, { "Workspace", workspace }, { "a vector", Vector3.one }, { "a function", function() end },
	{ "an enum's item", Enum.Material.Grass }, { "options", Instance.new("DataStoreSetOptions") }, { "51 letters", string.rep("k", 51) },
	{ "a buffer", buffer.create(2) },
}
local function same(v)
	return v
end
-- What is called, and what it takes.
for _, one in {
	{ "GetAsync", plain, { "a" } }, { "SetAsync", plain, { "a", 1 } }, { "IncrementAsync", plain, { "a", 1 } }, { "RemoveAsync", plain, { "z" } },
	{ "UpdateAsync", plain, { "a", same } }, { "GetSortedAsync", best, { true, 2, 1, 4 } },
	{ "GetAsync", best, { "a" } }, { "SetAsync", best, { "z", 1 } }, { "IncrementAsync", best, { "z", 1 } }, { "RemoveAsync", best, { "y" } },
	{ "UpdateAsync", best, { "z", same } }, { "GetSortedAsync", empty, { true, 2 } },
} :: { { any } } do
	local method, store, right = one[1], one[2], one[3]
	local of = if store == plain then "" elseif store == best then "best:" else "empty:"
	for at = 0, #right - 1 do
		ask(`{of}{method} with {at}`, function()
			return store[method](store, table.unpack(right, 1, at))
		end)
	end
	for at = 1, #right do
		for _, wrong in WRONG do
			ask(`{of}{method} with {wrong[1]} as {at}`, function()
				local given = table.move(right, 1, #right, 1, {})
				given[at] = wrong[2]
				return store[method](store, table.unpack(given, 1, #right))
			end)
		end
	end
	ask(`{of}{method} with too much`, function()
		return store[method](store, table.unpack({ table.unpack(right) }, 1, #right), nil, nil, nil, 1, 2, 3)
	end)
end
for _, case in {
	{ true, 5, 4, 2 }, { true, 5, 2.5 }, { true, 5, 1, 2.5 }, { true, 2.5 }, { true, 2.4 }, { true, 0.5 }, { true, 100 }, { true, 100.4 },
	{ true, 101 }, { false, 2 }, { false, 5, 2, 3 }, { true, 5, 3, 3 }, { true, 5, -5 }, { true, 5, nil, 2 }, { true, 5, 1e15 }, { true, "2" },
	{ "true", 2 }, { "false", 2 }, { 0, 2 }, { 1, 2 }, { true, 5, "2", "3" }, { true, 5, 2, "x" }, { true, 5, 1e300 }, { true, 5, -1e300, 1e300 },
} :: { { any } } do
	local n = if #case < 4 and case[4] ~= nil then 4 else math.max(#case, 2)
	local told = {}
	for at = 1, n do
		told[at] = if type(case[at]) == "string" then `text {case[at]}` else tostring(case[at])
	end
	ask(`best({table.concat(told, ", ")})`, function()
		return best:GetSortedAsync(table.unpack(case, 1, n))
	end)
end
-- What a function that changes a value gives back.
for what, f in {
	["nothing"] = function() end,
	["nil"] = function() return nil end,
	["the same"] = function(v) return v end,
	["two"] = function(v) return v, { 5 } end,
	["a wrong list"] = function(v) return v, "x" end,
	["people and more"] = function(v) return v, { 5 }, { x = 1 } end,
	["wrong more"] = function(v) return v, { 5 }, "x" end,
	["false"] = function() return false end,
	["a function"] = function() return print end,
	["an Instance"] = function() return workspace end,
	["it waits"] = function(v) task.wait() return v end,
	["it stops"] = function() error("no") end,
	["it takes"] = function(...) return `{select("#", ...)} {typeof((select(2, ...)))}` end,
} :: { [string]: any } do
	ask(`UpdateAsync: {what}`, function()
		return plain:UpdateAsync("b", f)
	end)
	ask(`UpdateAsync of none: {what}`, function()
		return plain:UpdateAsync(`none {what}`, f)
	end)
	ask(`best:UpdateAsync: {what}`, function()
		return best:UpdateAsync("z", f)
	end)
end
-- How many values each gives.
for what, f in {
	["GetAsync of none"] = function() return plain:GetAsync("nobody") end,
	["GetAsync"] = function() return plain:GetAsync("c") end,
	["SetAsync"] = function() return plain:SetAsync("c", 7) end,
	["SetAsync the older way"] = function() return plain:SetAsync("c", 7, { 5 }) end,
	["SetAsync of nil"] = function() return plain:SetAsync("c", nil) end,
	["RemoveAsync"] = function() return plain:RemoveAsync("c") end,
	["RemoveAsync of none"] = function() return plain:RemoveAsync("nobody") end,
	["IncrementAsync of none"] = function() return plain:IncrementAsync("new") end,
	["best:GetAsync"] = function() return best:GetAsync("c") end,
	["best:GetAsync of none"] = function() return best:GetAsync("nobody") end,
	["best:SetAsync"] = function() return best:SetAsync("c", 7) end,
	["best:SetAsync 2.5"] = function() return best:SetAsync("c", 2.5) end,
	["best:SetAsync -3"] = function() return best:SetAsync("c", -3) end,
	["best:SetAsync text"] = function() return best:SetAsync("c", "7") end,
	["best:RemoveAsync"] = function() return best:RemoveAsync("c") end,
	["best:IncrementAsync"] = function() return best:IncrementAsync("new", 3) end,
	["best:IncrementAsync 1.5"] = function() return best:IncrementAsync("new", 1.5) end,
	["OnUpdate"] = function() return typeof(plain:OnUpdate("c", print)) end,
	["GetGlobalDataStore"] = function() return DSS:GetGlobalDataStore().ClassName end,
} do
	ask(`gives: {what}`, f)
end
-- The list again right after a change: one that was asked shortly before is still the older one.
ask("the list right after a change", function()
	local function first(size: number): string
		-- Not whose: two keys have 5 here, and either may come first.
		return tostring(best:GetSortedAsync(false, size):GetCurrentPage()[1].value)
	end
	task.wait(4) -- what was written before is in every list by then
	first(1)
	best:SetAsync("a", 50)
	local again, other = first(1), first(2)
	task.wait(4)
	return again, other, first(1)
end)
-- Which list counts as the same one, and for how long: a second from when it was asked.
for what, f in {
	["the same"] = function() return best:GetSortedAsync(false, 3) end,
	["another size"] = function() return best:GetSortedAsync(false, 4) end,
	["with an end"] = function() return best:GetSortedAsync(false, 3, 1) end,
	["the same a second later"] = function() task.wait(1.2) return best:GetSortedAsync(false, 3) end,
	["the same asked by a number"] = function() return best:GetSortedAsync(0, 3.2) end,
} :: { [string]: any } do
	ask(`asked again: {what}`, function()
		best:GetSortedAsync(false, 3)
		local value = 100 + best:GetAsync("a")
		best:SetAsync("a", value)
		local new = f():GetCurrentPage()[1].value == value
		task.wait(1.5)
		return new
	end)
end
-- Which numbers a sorted store keeps, and what it adds.
for _, x in { 2 ^ 31, 2 ^ 53, 1e16, 1e18, 2 ^ 63, -2 ^ 63, 1e19, 1e20, 9.99e20, 1e21, -1e19, -1e21, -0, 0 / 0, math.huge } do
	ask(`best keeps {x}`, function()
		best:SetAsync("n", x)
		return best:GetAsync("n") == x
	end)
end
for _, x in { 2.5, 2.4999, -2.5, -0.5, 0.5, 2 ^ 31 - 1, 2 ^ 31, -2 ^ 31, "2.5", "2", " 3 ", "3x", "0x10", "1e2", "+4", "-4", "", true, false } :: { any } do
	for of, store in { best = best, plain = plain } do
		ask(`{of} and {typeof(x)} {x}`, function()
			store:SetAsync("n", 0)
			return (store:IncrementAsync("n", x))
		end)
	end
	ask(`{typeof(x)} {x} requests`, function()
		return DSS:SetRateLimitForRequestType(Enum.DataStoreRequestType.StandardRead, x, 10000)
	end)
	ask(`a page of {typeof(x)} {x}`, function()
		return #best:GetSortedAsync(true, x):GetCurrentPage()
	end)
end
for _, x in { "true", "True", "TRUE", "false", "yes", "1", "0", " true" } do
	ask(`up as "{x}"`, function()
		return best:GetSortedAsync(x, 1):GetCurrentPage()[1].key
	end)
end
for _, x in { 2 ^ 53, 2 ^ 63, 1e300, -1e300, 1e19, -1e19 } do
	ask(`from {x}`, function()
		return #best:GetSortedAsync(true, 100, x):GetCurrentPage()
	end)
	ask(`up to {x}`, function()
		return #best:GetSortedAsync(true, 100, nil, x):GetCurrentPage()
	end)
end
-- Whose it is, and what more there is to know.
local many = {}
for n = 1, 40 do
	many[`name{n}`] = n
end
for _, g in {
	{ "5", 5 }, { "a text", "x" }, { "true", true }, { "false", false }, { "an empty table", {} }, { "a map", { a = 1 } }, { "a list", { 1 } },
	{ "five", { 1, 2, 3, 4, 5 } }, { "a list with a text", { "x" } }, { "a list with a half", { 1.5 } }, { "Workspace", workspace }, { "a function", print },
	{ "a map in a map", { a = { b = 1 } } }, { "a map with a part", { a = workspace } }, { "400 letters", { a = string.rep("x", 400) } }, { "40 names", many },
	{ "a long name", { [string.rep("k", 60)] = 1 } }, { "300 letters", { a = string.rep("x", 292) } }, { "301 letters", { a = string.rep("x", 293) } },
	{ "a vector", Vector3.one }, { "a list with a name", { 1, a = 2 } },
} :: { { any } } do
	for _, what in { "users", "more" } do
		ask(`UpdateAsync, {what}: {g[1]}`, function()
			local _, info = plain:UpdateAsync("a", function(v)
				if what == "users" then
					return v, g[2]
				end
				return v, nil, g[2]
			end)
			return string.sub(game:GetService("HttpService"):JSONEncode({ info:GetUserIds(), info:GetMetadata() }), 1, 60)
		end)
	end
	ask(`SetAsync, users: {g[1]}`, function()
		plain:SetAsync("n", 1, g[2])
		return true
	end)
	ask(`IncrementAsync, users: {g[1]}`, function()
		plain:IncrementAsync("n", 1, g[2])
		return true
	end)
end
-- Called with a dot, and what a store and its pages are.
for what, f in {
	["nothing"] = function() return plain.GetAsync() end,
	["a text"] = function() return plain.GetAsync("a") end,
	["Workspace"] = function() return plain.GetAsync(workspace, "a") end,
	["the other kind"] = function() return plain.GetAsync(best, "a") end,
	["a page"] = function() return best:GetSortedAsync(true, 2).GetCurrentPage() end,
	["another page"] = function() return best:GetSortedAsync(true, 2).GetCurrentPage(best) end,
	["a store's Parent"] = function() return plain.Parent end,
	["pages"] = function()
		local p = best:GetSortedAsync(true, 2)
		return typeof(p), p.ClassName, p.Name, tostring(p.Parent), p:IsA("Pages"), p:IsA("DataStorePages"), p:GetFullName()
	end,
	["a wrong word"] = function() return best:GetSortedAsync(true, 2).Finished end,
	["a word set"] = function() best:GetSortedAsync(true, 2).IsFinished = true end,
	["on to none"] = function() best:GetSortedAsync(true, 100):AdvanceToNextPageAsync() end,
	["the same page"] = function() local p = best:GetSortedAsync(true, 2) return p:GetCurrentPage() == p:GetCurrentPage() end,
} :: { [string]: any } do
	ask(`called: {what}`, f)
end
-- What any key becomes.
do
	local odd: { any } = {
		true, false, {}, { 1 }, workspace, Instance.new("Folder"), Vector3.new(1, 2.5, 0.1), Vector2.new(1.5, 2), print, Enum.Material.Grass, Enum.Material,
		buffer.create(3), Color3.new(0.1, 0.5, 1), CFrame.new(1, 2, 3), 0.1, 5, 1e300, UDim2.new(0.1, 2, 0.3, 4), workspace.Changed, NumberRange.new(1, 2),
		BrickColor.new("Bright red"), Ray.new(Vector3.zero, Vector3.xAxis), coroutine.create(print),
	}
	local names = {
		"true", "false", "{}", "{}", "Instance", "Instance", "1, 2.5, 0.100000001", "1.5, 2", "function", "Grass", "nil", "buffer { Size = 3 }", "0.1, 0.5, 1",
		"1, 2, 3, 1, 0, 0, 0, 1, 0, 0, 0, 1", "0.10000000000000000555", "5", "1.0000000000000000525e+300", "{0.100000001, 2}, {0.300000012, 4}", "EventInstance",
		"1 2 ", "Bright red", "{0, 0, 0}, {1, 0, 0}", "nil",
	}
	for n, key in odd do
		ask(`the key of {typeof(key)} {n} is "{names[n]}"`, function()
			plain:SetAsync(key, n)
			return plain:GetAsync(names[n]) == n
		end)
	end
end
