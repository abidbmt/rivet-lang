-- Data stores, asked of Rivet's stand-in server and of a real one: `python3 tests/standin/check.py` asks both.
-- Roblox's answers of 0.751 are beside this file. Of these the stand-in may also say that it doesn't know (README.md).
-- An answer on a line of its own, with no line breaks in it and no addresses.
local put = print
local function print(k: string, ...)
	local t = table.pack(...)
	for i = 1, t.n do
		t[i] = string.gsub(string.gsub(tostring(t[i]), "\n", " / "), "0x%x+", "0x")
	end
	put(if t.n == 0 then k else `{if string.sub(k, -1) == "=" then k else k .. " ="} {table.concat(t, " ")}`)
end
do
local out = {}
local function show(v) if type(v) == "number" then return string.format("%.17g", v) elseif typeof(v) == "Instance" then return v.ClassName end; return tostring(v) end
local function ask(k, f) local r = table.pack(pcall(f)); local t = {}; for i = 2, r.n do t[i - 1] = show(r[i]) end; table.insert(out, `{k} = {if r[1] then "" else "stops: "}{table.concat(t, " ")}`) end
local HS = game:GetService("HttpService")
local DS = game:GetService("DataStoreService")
local store, sorted = DS:GetDataStore("odd corners 2"), DS:GetOrderedDataStore("odd corners 2")
ask("missing", function() return select("#", store:GetAsync("nobody")), store:GetAsync("nobody") end)
ask("missing, removed", function() return select("#", store:RemoveAsync("nobody")), store:RemoveAsync("nobody") end)
ask("missing, updated", function() return select("#", store:UpdateAsync("nobody", function(v, i) return nil end)) end)
ask("what an update is given", function() local a, b, n; store:UpdateAsync("nobody", function(...) n = select("#", ...); a, b = ...; return nil end); return n, a, b end)
ask("update fails", function() return select("#", store:UpdateAsync("x", function() error("no") end)) end)
ask("update waits", function() return select("#", store:UpdateAsync("x", function() task.wait(); return 1 end)) end)
for _, by in { 0.4, 0.5, 1.5, -0.5, -0.4, 2.5, 0 } do ask(`one and {by}`, function() store:SetAsync("n", 1); return store:IncrementAsync("n", by) end) end
ask("1.5 and 1", function() store:SetAsync("n", 1.5); return store:IncrementAsync("n", 1) end)
ask("none and 1", function() store:RemoveAsync("n"); return store:IncrementAsync("n") end)
ask("a text of a number and 1", function() store:SetAsync("n", "5"); return store:IncrementAsync("n") end)
ask("nested", function() store:SetAsync("t", { a = { b = { Vector3.new() } } }) end)
ask("update nested", function() store:UpdateAsync("t", function() return { a = Vector3.new() } end) end)
ask("a thread in a table", function() store:SetAsync("t", { coroutine.running(), 1 } :: any); return HS:JSONEncode(store:GetAsync("t")) end)
ask("a type", function() store:SetAsync("t", { typeof } :: any); return HS:JSONEncode(store:GetAsync("t")) end)
for name, make in { UDim2 = function() return UDim2.new() end, UDim = function() return UDim.new() end, Vector2 = function() return Vector2.new() end, BrickColor = function() return BrickColor.new(1) end, NumberRange = function() return NumberRange.new(1) end, Random = function() return Random.new() end, DateTime = function() return DateTime.now() end, TweenInfo = function() return TweenInfo.new() end, Ray = function() return Ray.new(Vector3.zero, Vector3.zero) end, NumberSequence = function() return NumberSequence.new(1) end, Rect = function() return Rect.new() end, Enum = function() return Enum.Material end, Instance = function() return game end } :: { [string]: () -> any } do ask(`save a {name}`, function() store:SetAsync("t", make()) end) end
ask("a table with a metatable", function() store:SetAsync("t", setmetatable({ 1 }, {})); return HS:JSONEncode(store:GetAsync("t")) end)
ask("a list with a hole far on", function() return HS:JSONEncode({ [1] = 1, [20] = 2 }) end)
ask("a list from 2", function() return HS:JSONEncode({ [2] = 1, [3] = 2 }) end)
ask("a list from 0", function() return HS:JSONEncode({ [0] = 1, [1] = 2 }) end)
ask("a list with one below", function() return HS:JSONEncode({ 1, 2, [-1] = 5 }) end)
ask("a list with a half", function() return HS:JSONEncode({ 1, 2, [2.5] = 5 }) end)
ask("a list with yes", function() return HS:JSONEncode({ 1, 2, [true] = 5 }) end)
ask("holes at the start", function() return HS:JSONEncode({ nil, 2, 3 }) end)
ask("numbers as names", function() return HS:JSONEncode({ [5] = 1, [-3] = 2 }) end)
ask("numbers as names, large", function() return HS:JSONEncode({ [1e10] = 1 }), HS:JSONEncode({ [1e20] = 1 }), HS:JSONEncode({ [-1.5] = 1 }) end)
ask("minus nothing", function() return HS:JSONEncode({ -0 }), HS:JSONEncode({ 0 * -1 }) end)
ask("a table with a metatable, JSON", function() return HS:JSONEncode(setmetatable({ 1 }, {})), HS:JSONEncode(setmetatable({ a = 1 }, { __index = { b = 2 } })) end)
ask("one table twice", function() local t = { 1 }; return HS:JSONEncode({ t, t }) end)
ask("read a buffer", function() local b = HS:JSONDecode('{"m":null,"t":"buffer","base64":"AAECAwQ="}'); return typeof(b), if typeof(b) == "buffer" then buffer.len(b) else HS:JSONEncode(b) end)
ask("read what looks like one", function() local b = HS:JSONDecode('{"t":"numeric","v":"inf"}'); return typeof(b) end)
ask("read what looks like one, other", function() local b = HS:JSONDecode('{"m":null,"t":"numeric","v":"5"}'); return typeof(b), HS:JSONEncode(b) end)
ask("read nothing", function() return HS:JSONDecode("") end)
ask("read a number twice named", function() return HS:JSONEncode(HS:JSONDecode('{"a":1,"a":2}')) end)
ask("read long", function() return string.format("%.17g", HS:JSONDecode("[0.1234567890123456789012345]")[1]), string.format("%.17g", HS:JSONDecode("[123456789012345678901234567890]")[1]), string.format("%.17g", HS:JSONDecode("[1.7976931348623157e308]")[1]), string.format("%.17g", HS:JSONDecode("[4.35]")[1]), string.format("%.17g", HS:JSONDecode("[2.2250738585072011e-308]")[1]) end)
ask("read deep", function() return #HS:JSONEncode(HS:JSONDecode(string.rep("[", 150) .. string.rep("]", 150))) end)
ask("sorted value", function() sorted:SetAsync("a", 5); return sorted:GetAsync("a"), select("#", sorted:GetAsync("a")), select("#", sorted:GetAsync("nobody")) end)
ask("sorted half added", function() return sorted:IncrementAsync("a", 1.5) end)
ask("sorted yes", function() sorted:SetAsync("a", true :: any) end)
ask("sorted table", function() sorted:SetAsync("a", {} :: any) end)
ask("sorted updated with a half", function() return sorted:UpdateAsync("a", function() return 1.5 end) end)
ask("sorted large", function() sorted:SetAsync("a", 2 ^ 60); return sorted:GetAsync("a") end)
ask("users of another kind", function() store:SetAsync("u", 1, { "x" } :: any) end)
ask("a scope", function() local s = DS:GetDataStore("odd corners 2", "s"); s:SetAsync("k", 1); return store:GetAsync("s/k"), DS:GetDataStore("odd corners 2", "global"):GetAsync("t") ~= nil end)
ask("an empty scope", function() return DS:GetDataStore("odd corners 2", "") end)
ask("a list's order", function() store:SetAsync("t", { 1, 2, 3, a = 1 } :: any); return HS:JSONEncode(store:GetAsync("t")) end)
ask("number keys back", function() store:SetAsync("t", { [5] = 1, [7] = 2 } :: any); local t = store:GetAsync("t"); return typeof(next(t)), t["5"], t[5] end)
print(table.concat(out, "\n"))
end
do
local s = game:GetService("DataStoreService"):GetDataStore("odd corners"); s:SetAsync("ki", 5, { 12 }); local v, k = s:GetAsync("ki")
for _, key in { "Name", "ClassName", "Parent", "Version", "CreatedTime", "UpdatedTime", "Archivable", "Hello" } do print("key info, " .. key, pcall(function() local x = (k :: any)[key]; return typeof(x), if key == "Name" or key == "ClassName" or key == "Parent" or key == "Hello" then x else 0 end)) end
print("key info, more", pcall(function() return k:IsA("Instance"), k:GetFullName(), #k:GetUserIds(), next(k:GetMetadata()) == nil, k.Changed ~= nil end))
print("a store", pcall(function() return s.Name, s.ClassName, s.Parent, typeof(s), tostring(s), s:IsA("GlobalDataStore"), s:GetFullName() end))
print("a sorted store", pcall(function() local o = game:GetService("DataStoreService"):GetOrderedDataStore("odd corners"); return o.Name, o.ClassName, typeof(o), tostring(o) end))
print("no field of key info", pcall(function() return k.Hello end)); print("no field of a store", pcall(function() return s.Hello end)); print("version set", pcall(function() k.Version = "x" end)); print("no method of a store", pcall(function() s:Hello() end))
end
