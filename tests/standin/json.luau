-- Tables as text and back, and what a store takes, asked of Rivet's stand-in server and of a real one: `python3 tests/standin/check.py` asks both.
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
local function show(v)
	if type(v) == "number" then return string.format("%.17g", v) elseif typeof(v) == "Instance" then return v.Name end
	return tostring(v)
end
local function ask(k, f)
	local r = table.pack(pcall(f)); local t = {}
	for i = 2, r.n do t[i - 1] = show(r[i]) end
	table.insert(out, `{k} = {if r[1] then "" else "stops: "}{table.concat(t, " ")}`)
end
local HS = game:GetService("HttpService")
local function dig(list) local s = HS:JSONEncode(list); return s end
local r = Random.new(7)
for k = 1, 12 do
	ask(`numbers {k}`, function()
		local t = {}
		for i = 1, 40 do
			local n = r:NextNumber()
			t[i] = if k <= 4 then n elseif k == 5 then n * 1000 elseif k == 6 then n * 1e10 elseif k == 7 then n * 1e-5 elseif k == 8 then n * 10 ^ r:NextInteger(-300, 300) elseif k == 9 then vector.create(n * 100, 0, 0).x elseif k == 10 then math.floor(n * 1e6) / 1000 elseif k == 11 then -n * 1e18 else n * 1e22
		end
		return dig(t)
	end)
end
ask("steps", function() local t = {}; for i = -24, 24 do table.insert(t, 10 ^ i) end; return dig(t) end)
ask("steps 1.5", function() local t = {}; for i = -10, 24 do table.insert(t, 1.5 * 10 ^ i) end; return dig(t) end)
ask("whole", function() return dig({ 2 ^ 31, 2 ^ 32, 2 ^ 53, 2 ^ 53 + 2, 2 ^ 63, 2 ^ 64, 2 ^ 70, -2 ^ 63, 1e19, 12345678901234567890, 100, 1e5, 123456789 }) end)
ask("small", function() return dig({ 5e-324, 2.2250738585072014e-308, 1.7976931348623157e308, 0.1 + 0.2, 0.7 + 0.1, 1 / 3, 2 / 3, 1.1 * 3 }) end)
ask("nan", function() return dig({ 0 / 0 }) end)
ask("nan back", function() local v = HS:JSONDecode(dig({ 0 / 0, math.huge })); return type(v[1]), v[1], v[2] end)
ask("keys", function() return HS:JSONEncode({ b = 1, a = 2, c = 3, z = 4, ["1"] = 5, A = 6 }) end)
ask("many keys", function() local t = {}; for i = 1, 30 do t[`k{i}`] = i end; return HS:JSONEncode(t) end)
ask("letters", function() return HS:JSONEncode({ "ä€😀", "\127", "\1", "/", "<>&'", "\u{2028}" }) end)
ask("bad letters", function() return HS:JSONEncode({ "\255" }) end)
ask("holes", function() return HS:JSONEncode({ [1] = 1, [2] = 2, [4] = 4 }) end)
ask("holes 2", function() return HS:JSONEncode({ 1, nil, 3 }) end)
ask("mixed", function() return HS:JSONEncode({ 1, 2, a = 3 }) end)
ask("a number as key", function() return HS:JSONEncode({ [5] = 1 }) end)
ask("a number as key 0.5", function() return HS:JSONEncode({ [0.5] = 1 }) end)
ask("yes as key", function() return HS:JSONEncode({ [true] = 1 }) end)
ask("on its own", function() return HS:JSONEncode(5 :: any), HS:JSONEncode("x" :: any), HS:JSONEncode(nil :: any), HS:JSONEncode(true :: any) end)
ask("types", function() return HS:JSONEncode({ CFrame.new(), workspace, Color3.new(), UDim2.new(), BrickColor.new(1), Enum.Material.Wood, buffer.create(2), task.wait, coroutine.running() }) end)
ask("a loop", function() local t = {}; t.a = { t }; return HS:JSONEncode(t) end)
ask("deep", function() local t: any = {}; for _ = 1, 200 do t = { t } end; return #HS:JSONEncode(t) end)
ask("null read", function() local v = HS:JSONDecode("[null,1,null]"); return #v, v[1], v[2], v[3] end)
ask("null in a map", function() local v = HS:JSONDecode('{"a":null,"b":1}'); local n = 0; for _ in v do n += 1 end; return n, v.a end)
for _, s in { "1e400", "-1e400", "[1.0]", "[01]", "[+1]", "[.5]", "[1.]", "[1e5]", "[0x10]", "[NaN]", "[Infinity]", "{a:1}", "[1 2]", "[\"\\u00e4\"]", "[\"\\ud83d\\ude00\"]", "[\"\\ud83d\"]", "[\"\\x\"]", "[\"\t\"]", "[\"\n\"]", " [1] ", "[1] x", "{\"a\":1,}", "[true,false]", "tru", "[1,,2]", "{\"\":1}", "[-0]", "[12345678901234567890]", "[1e-400]" } do
	ask(`read {(string.gsub(s, "[%c\128-\255]", function(c) return "~" .. string.byte(c) end))}`, function() local v = HS:JSONDecode(s); return type(v), if type(v) == "table" then HS:JSONEncode(v) else v end)
end
-- Stores
local DS = game:GetService("DataStoreService")
local store = DS:GetDataStore("odd corners")
local function saves(k, v) ask(k, function() store:SetAsync("odd", v); local got = store:GetAsync("odd"); return typeof(got), if type(got) == "table" then HS:JSONEncode(got) else got end) end
saves("save a place", CFrame.new(1, 2, 3)); saves("save a vector", Vector3.new(1, 2, 3)); saves("save a thing", workspace); saves("save a function", function() end)
saves("save a vector in a table", { at = Vector3.new(1, 2, 3) }); saves("save a thing in a table", { workspace }); saves("save an item", Enum.Material.Wood)
saves("save not a number", 0 / 0); saves("save without end", math.huge); saves("save a hole", { 1, nil, 3 }); saves("save holes", { [1] = 1, [2] = 2, [4] = 4 }); saves("save mixed", { 1, 2, a = 3 }); saves("save a number key", { [5] = 1 })
saves("save bad letters", "\255"); saves("save nothing", nil); saves("save an empty table", {}); saves("save yes", true); ask("save a buffer", function() store:SetAsync("odd", buffer.fromstring("abc")); return buffer.tostring(store:GetAsync("odd")) end); saves("save a loop", (function() local t = {}; (t :: any).a = t; return t end)())
saves("save a text key 0.5", { [0.5] = 1 }); saves("save yes as key", { [true] = 1 }); saves("save a thread", coroutine.running()); saves("save a color", Color3.new(1, 0, 0))
ask("key of 51", function() store:SetAsync(string.rep("k", 51), 1) end); ask("key of 50", function() return store:GetAsync(string.rep("k", 50)) end); ask("empty key", function() store:SetAsync("", 1) end); ask("saved under a number", function() store:SetAsync(5 :: any, 1); return store:GetAsync("5") end)
ask("no key", function() store:SetAsync(nil :: any, 1) end)
ask("5 MB", function() store:SetAsync("odd", string.rep("x", 4194305)) end)
ask("store of 51", function() DS:GetDataStore(string.rep("k", 51)) end); ask("store of none", function() DS:GetDataStore("") end); ask("scope of 51", function() DS:GetDataStore("a", string.rep("k", 51)) end)
ask("update gives none", function() return store:UpdateAsync("odd", function() return nil end) end)
ask("update gives a place", function() return store:UpdateAsync("odd", function() return CFrame.new() end) end)
ask("update waits", function() return store:UpdateAsync("odd", function() task.wait(); return 1 end) end)
ask("update fails", function() return store:UpdateAsync("odd", function() error("no") end) end)
ask("add to a text", function() store:SetAsync("odd2", "text"); return store:IncrementAsync("odd2", 1) end)
ask("add half", function() store:SetAsync("odd2", 1); return store:IncrementAsync("odd2", 0.5) end)
ask("ordered of a text", function() DS:GetOrderedDataStore("odd corners"):SetAsync("a", "x" :: any) end); ask("ordered of a half", function() DS:GetOrderedDataStore("odd corners"):SetAsync("a", 1.5) end); ask("ordered below 0", function() DS:GetOrderedDataStore("odd corners"):SetAsync("a", -5); return DS:GetOrderedDataStore("odd corners"):GetAsync("a") end)
print(table.concat(out, "\n"))
end
do
local HS = game:GetService("HttpService")
local out = {}
local r = Random.new(5)
local kinds = {
	function() return string.format("%.17g", r:NextNumber()) end,
	function() return string.format("%.16g", r:NextNumber() * 1000) end,
	function() return string.format("%.17g", r:NextNumber() * 10 ^ r:NextInteger(-300, 300)) end,
	function() return string.format("%.20f", r:NextNumber()) end,
	function() return string.format("%d%d", r:NextInteger(1, 999999999), r:NextInteger(1, 2 ^ 40)) end,
	function() return string.format("%d.%d", r:NextInteger(1, 999999999), r:NextInteger(1, 2 ^ 40)) end,
	function() return string.format("%d%de%d", r:NextInteger(1, 999999999), r:NextInteger(1, 2 ^ 40), r:NextInteger(-40, 40)) end,
	function() return string.format("-%.17g", vector.create(r:NextNumber() * 99, 0, 0).x) end,
	function() return string.format("%.3f", r:NextNumber() * 100) end,
	function() return string.format("0.00%.16de-%d", r:NextInteger(1, 2 ^ 53), r:NextInteger(290, 320)) end,
}
local off = 0
for k, f in kinds do
	local t = {}
	for n = 1, 60 do
		local s = f(); local ok, v = pcall(function() return HS:JSONDecode(`[{s}]`)[1] end)
		t[n] = if ok then string.format("%.17g", v) else "stops"
		if ok and v ~= tonumber(s) then off += 1 end
	end
	table.insert(out, `read {k} = {table.concat(t, " ")}`)
end
table.insert(out, `not as tonumber = {off}`)
local back = 0
for _ = 1, 20000 do local x = r:NextNumber() * 100; if HS:JSONDecode(HS:JSONEncode({ x }))[1] ~= x then back += 1 end end
table.insert(out, `of 20,000 another number comes back = {back}`)
back = 0
for _ = 1, 20000 do local x = vector.create(r:NextNumber() * 100, 0, 0).x; if HS:JSONDecode(HS:JSONEncode({ x }))[1] ~= x then back += 1 end end
table.insert(out, `of 20,000 of 32 bits = {back}`)
back = 0
local DS = game:GetService("DataStoreService"):GetDataStore("odd corners 3")
local list = {}; for k = 1, 5000 do list[k] = r:NextNumber() * 100 end
DS:SetAsync("t", list); local got = DS:GetAsync("t"); for k, x in list do if got[k] ~= x then back += 1 end end
table.insert(out, `of 5,000 saved = {back}`)
print(table.concat(out, "\n"))
end
