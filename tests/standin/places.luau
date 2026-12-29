do -- Which errors have their place in the file before them, what a zero does to a text, and what a hat's handle gets.
-- Found on 2026-12-29 by asking the 38 files again and keeping the places, which `check.py` cuts off.
local function caught(f: any): string
	local _, e = pcall(f)
	local at = string.match(tostring(e), "^[^%s]+:%d+: ")
	return if at ~= nil then "placed: " .. string.sub(tostring(e), #at + 1) else "bare: " .. tostring(e)
end
for name, f in {
	member = function() return (workspace :: any).Nope end, set = function() (workspace :: any).Nope = 1 end,
	dot = function() (workspace :: any).GetChildren() end, missing = function() (workspace :: any):FindFirstChild() end,
	service = function() game:GetService("Nope" :: any) end, make = function() Instance.new("Nope" :: any) end,
	locked = function() (workspace :: any).Parent = nil end, readonly = function() (workspace :: any).ClassName = "x" end,
	kind = function() (workspace :: any).Parent = 5 end, item = function() return (Enum :: any).Material.Nope end,
	enum = function() return (Enum :: any).Nope end, given = function() Instance.new("Part").Material = "yes" :: any end,
	json = function() game:GetService("HttpService"):JSONDecode("{") end, hex = function() Color3.fromHex("zz") end,
	color = function() return (Color3.new() :: any).Nope end, field = function() return (CFrame.new() :: any).Nope end,
	number = function() Vector3.new({} :: any) end, sum = function() return (CFrame.new() :: any) * 5 end,
	plus = function() return (CFrame.new() :: any) + 5 end, look = function() (CFrame :: any).lookAt() end,
	compare = function() return (workspace :: any) < workspace end, own = function() error("mine") end,
	bare = function() error("mine", 0) end, none = function() local n: any = nil; return n.x end,
	shuffle = function() Random.new(1):Shuffle({ 1, nil, 3 } :: any) end, attribute = function() workspace:SetAttribute("a b", 1) end,
	yields = function() table.sort({ 1, 2 }, function() task.wait(); return true end) end,
} :: { [string]: any } do
	ask(`error {name}`, function() return caught(f) end)
end
ask("thread", function() return coroutine.resume(coroutine.create(function() return (workspace :: any).Nope end)) end)
ask("handler", function() return xpcall(function() return (workspace :: any).Nope end, function(m) return "heard " .. m end) end)
ask("again", function() local _, e = pcall(function() return (workspace :: any).Nope end); return caught(function() error(e, 0) end) end)
ask("two", function()
	local _, a = pcall(function() return (workspace :: any).Nope end); local _, b = pcall(function() return (workspace :: any).Other end)
	return a, b, a == b
end)

ask("zero in Value", function() local v = Instance.new("StringValue"); v.Value = "a\0b"; return #v.Value end)
ask("zero in Name", function() local v = Instance.new("Folder"); v.Name = "a\0b"; return #v.Name end)
ask("zero in Text", function() local v = Instance.new("TextLabel"); v.Text = "a\0b"; return #v.Text end)
ask("zero first", function() local v = Instance.new("StringValue"); v.Value = "\0b"; return #v.Value end)
ask("zero in an attribute", function() local v = Instance.new("Folder"); v:SetAttribute("a", "a\0b"); return #(v:GetAttribute("a") :: any) end)
ask("zero in a tag", function() local v = Instance.new("Folder"); v:AddTag("a\0b"); return #v:GetTags()[1], v:HasTag("a\0b"), v:HasTag("a") end)
ask("zero fired", function() local v = Instance.new("BindableEvent"); local n; v.Event:Connect(function(x) n = #x end); v:Fire("a\0b"); task.wait(); return n end)

for _, how in { "in the world", "outside", "in the world later" } do
	ask(`hat {how}`, function()
		local m = Instance.new("Model"); new("Humanoid", m)
		for _, n in { "HumanoidRootPart", "Head" } do part(V(0, 3000, 0), nil, m, n) end
		new("Attachment", (m :: any).Head, "HatAttachment")
		if how == "in the world" then m.Parent = workspace end
		local a = Instance.new("Accessory"); local h = part(V(0, 3010, 0), nil, a, "Handle"); new("Attachment", h, "HatAttachment")
		local l = {}
		h.ChildAdded:Connect(function(k) table.insert(l, "+" .. k.Name) end); h.ChildRemoved:Connect(function(k) table.insert(l, "-" .. k.Name) end)
		a.Parent = m; task.wait()
		if how == "in the world later" then m.Parent = workspace; task.wait() end
		table.insert(l, "off"); a.Parent = workspace; task.wait()
		local e = {}; for _, k in h:GetChildren() do table.insert(e, k.Name) end
		m:Destroy(); a:Destroy()
		return table.concat(l, " "), table.concat(e, " ")
	end)
end

for name, f in {
	read = function() return (V(1, 2, 3) :: any).Nope end, write = function() (V(1, 2, 3) :: any).Nope = 1 end,
	field = function() (V(1, 2, 3) :: any).X = 1 end, number = function() return (V(1, 2, 3) :: any)[1] end,
	call = function() (V(1, 2, 3) :: any):Nope() end, sum = function() return (V(1, 2, 3) :: any) + 1 end,
	less = function() return (V(1, 2, 3) :: any) < V(1, 2, 3) end, joined = function() return "a" .. (V(1, 2, 3) :: any) end,
	length = function() return #(V(1, 2, 3) :: any) end, called = function() (V(1, 2, 3) :: any)() end,
	flat = function() return (Vector2.new(1, 2) :: any).Nope end, set = function() (Vector2.new(1, 2) :: any).Nope = 1 end,
	child = function() return (workspace :: any) .. "a" end, count = function() return #(workspace :: any) end,
	run = function() (workspace :: any)() end, minus = function() return -(workspace :: any) end,
	text = function() return ("a" :: any).Nope.x end, method = function() (workspace :: any):Nope() end,
	event = function() return (workspace :: any).ChildAdded.Nope end, listen = function() (workspace :: any).ChildAdded:Nope() end,
} :: { [string]: any } do
	ask(`error of a vector and others: {name}`, function() return caught(f) end)
end
ask("resume", function() return pcall(coroutine.resume, 5 :: any) end)
ask("resume nothing", function() return caught(function() (coroutine.resume :: any)() end) end)
ask("wrap", function() return caught(coroutine.wrap(function() return (workspace :: any).Nope end)) end)
ask("close", function() local t = coroutine.create(function() (workspace :: any).Nope = 1 end); coroutine.resume(t); return coroutine.close(t) end)
end
