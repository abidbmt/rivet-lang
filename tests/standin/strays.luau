-- What a script asks with too little, or of the wrong thing: `debug`, `Debris`, and where a ScrollingFrame is held.
local function told(v: any): string
	local text = if type(v) == "table" then `\{{#v}\}` else `{typeof(v)} {tostring(v)}`
	return (string.gsub(string.gsub(string.gsub(text, "0x%x+", "0x"), "TaskScript", "Script"), "%./task%.luau", "Script"))
end
local function ask(name: string, f, ...)
	local r = table.pack(pcall(f, ...))
	local out = {}
	for n = 2, r.n do
		table.insert(out, told(r[n]))
	end
	print(`{name} = {if r[1] then "" else "stops: "}{table.concat(out, ", ")}`)
end
local GIVEN: { { any } } = {
	{ "nothing" }, { "nil", nil }, { "5", 5 }, { "0", 0 }, { "-1", -1 }, { "1.5", 1.5 }, { "a text", "s" }, { "an empty text", "" }, { "true", true }, { "a table", {} },
	{ "print", print }, { "a function", function() end }, { "a part", Instance.new("Part") }, { "a thread", coroutine.create(function() end) }, { "a long text", string.rep("x", 300) },
}
for _, name in { "profilebegin", "profileend", "setmemorycategory", "resetmemorycategory", "getmemorycategory", "traceback", "info", "dumpcodesize", "dumpheap", "loadmodule", "getupvalue", "getlocal", "sethook", "getinfo" } do
	local f = (debug :: any)[name]
	ask(`debug.{name}`, function() return type(f) end)
	if type(f) ~= "function" or name == "dumpheap" or name == "dumpcodesize" then
		continue
	end
	for _, g in GIVEN do
		ask(`debug.{name}({g[1]})`, function()
			if g[1] == "nothing" then
				return f()
			elseif name == "traceback" then
				return type(f(g[2]))
			end
			return f(g[2])
		end)
	end
end
for _, g in GIVEN do
	ask(`debug.info(print, {g[1]})`, function()
		if g[1] == "nothing" then
			return debug.info(print, nil :: any)
		end
		return debug.info(print, g[2])
	end)
	ask(`debug.info(1, {g[1]})`, function() return debug.info(1, g[2]) end)
	ask(`debug.traceback("x", {g[1]})`, function() return type(debug.traceback("x", g[2])) end)
end
for _, letters in { "s", "l", "n", "a", "f", "sl", "x", "ss", "slnaf", "S", "s " } do
	ask(`debug.info(print, "{letters}")`, function() return debug.info(print, letters) end)
	ask(`debug.info(of ours, "{letters}")`, function() return select("#", debug.info(ask, letters)) end)
end
-- `Debris`: what it takes away, and after how long.
local Debris: any = game:GetService("Debris")
local kept: { [string]: Instance } = {}
for _, class in { "Part", "Folder", "Model", "Humanoid", "Sound" } do
	kept[class] = Instance.new(class :: any)
end
local gone = Instance.new("Part")
gone:Destroy()
local loose = Instance.new("Part")
kept.Part.Parent, kept.Folder.Parent = workspace, workspace
local OF: { { any } } = {
	{ "Workspace", workspace }, { "Terrain", workspace.Terrain }, { "Lighting", game:GetService("Lighting") }, { "game", game }, { "the camera", workspace.CurrentCamera },
	{ "StarterPlayerScripts", game:GetService("StarterPlayer").StarterPlayerScripts }, { "a part", kept.Part }, { "a folder", kept.Folder }, { "one that is gone", gone }, { "a loose part", loose },
	{ "nil", nil }, { "5", 5 }, { "a text", "x" }, { "a table", {} },
}
for _, one in OF do
	ask(`AddItem({one[1]}, 0)`, function() return Debris:AddItem(one[2], 0) end)
	ask(`AddItem({one[1]}, -1)`, function() return Debris:AddItem(one[2], -1) end)
end
ask("AddItem()", function() return Debris:AddItem() end)
for _, after in { "nil", nil, "x", "0.05", 0 / 0, math.huge, true, {}, 1e300 } :: { any } do
	local p = Instance.new("Part")
	p.Parent = workspace
	p.Anchored = true
	ask(`AddItem after {told(after)}`, function() return Debris:AddItem(p, after) end)
	kept[`after {told(after)}`] = p
end
task.wait(0.4)
for _, one in OF do
	if typeof(one[2]) == "Instance" then
		ask(`{one[1]} afterwards`, function() return tostring(one[2].Parent) end)
	end
end
for name, p in kept do
	if string.find(name, "^after") then
		ask(`{name}: still there`, function() return p.Parent ~= nil end)
	end
end
ask("MaxItems", function() return Debris.MaxItems end)
ask("SetLegacyMaxItems", function() return Debris:SetLegacyMaxItems(true) end)
ask("addItem", function() return Debris.addItem ~= nil end)
-- A ScrollingFrame, in nothing and in a gui, and what it holds of a place outside its canvas.
local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")
for where, parent in { nowhere = false, gui = gui } :: { [string]: any } do
	for what, canvas in { ["no canvas"] = UDim2.new(), ["a small one"] = UDim2.fromOffset(50, 50), ["a large one"] = UDim2.fromOffset(500, 900), ["by scale"] = UDim2.fromScale(3, 3) } do
		for _, at in { Vector2.new(100, 200), Vector2.new(-5, -5), Vector2.new(1e6, 1e6), Vector2.new(0.4, 0.6), Vector2.new(10, 0), Vector2.zero } do
			local s = Instance.new("ScrollingFrame")
			s.Size = UDim2.fromOffset(200, 300)
			s.CanvasSize = canvas
			if parent then
				s.Parent = parent
			end
			ask(`{where}, {what}, at {at}`, function()
				s.CanvasPosition = at
				local first = s.CanvasPosition
				s.CanvasSize = UDim2.fromOffset(210, 310)
				local second = s.CanvasPosition
				s.Size = UDim2.fromOffset(400, 400)
				local third = s.CanvasPosition
				task.wait()
				return first, second, third, s.CanvasPosition, s.AbsoluteCanvasSize, s.AbsoluteWindowSize
			end)
			s:Destroy()
		end
	end
end
-- The ground's slots, and its colour from a text.
local ground: any = workspace.Terrain
for _, slot in { -1, 0, 1, 2, 9, 63, 64, 1.5 } do
	ask(`slot {slot} reset`, function() return ground:ResetMaterialSlot(slot) end)
	ask(`slot {slot} set`, function() return ground:SetMaterialSlot(slot, Enum.Material.Rock, "", Color3.new(1, 1, 1)) end)
end
for _, text in { "1, 2, 3", "0.5, 0.25, 0", "x", "1, 0", "#204060" } do
	ask(`grass by the text {text}`, function()
		ground:SetMaterialColor(Enum.Material.Grass, text)
		return ground:GetMaterialColor(Enum.Material.Grass)
	end)
end
-- Which callbacks a server may set.
for _, where in { "nowhere", "TextChatService", "Workspace" } do
	for _, key in { "OnIncomingMessage", "ShouldDeliverCallback" } do
		ask(`a channel in {where} hears {key}`, function()
			local c: any = Instance.new("TextChannel")
			c.Parent = if where == "nowhere" then nil else (game:GetService(where :: any) :: any)
			c[key] = function() end
		end)
	end
end
for _, key in { "OnIncomingMessage", "OnBubbleAdded", "OnChatWindowAdded" } do
	ask(`the chat hears {key}`, function() (game:GetService("TextChatService") :: any)[key] = function() end end)
end
ask("the cursor of a gamepad", function() (game:GetService("GamepadService") :: any).GamepadCursorEnabled = true end)
-- Which keys have a picture.
ask("pictures of keys", function()
	local all = {}
	for _, key in Enum.KeyCode:GetEnumItems() do
		local image = game:GetService("UserInputService"):GetImageForKeyCode(key)
		if image ~= "" then
			table.insert(all, `{key.Name}={image}`)
		end
	end
	table.sort(all)
	return table.concat(all, " ")
end)
-- In which order parts are found that came in together: one that was moved itself is before what is in it, and in a model
-- each is after what is in it.
for _, inside in { "Part", "Model", "Folder" } do
	ask(`found in {inside}`, function()
		local function part(name: string, up: Instance?, x: number)
			local new = Instance.new("Part")
			new.Name, new.Anchored, new.Size, new.Position = name, true, Vector3.one / 5, Vector3.new(2004 + x, 1004, 2004)
			new.Parent = up
			return new
		end
		local top: any = if inside == "Part" then part("top", nil, 0) else Instance.new(inside :: any)
		local first = part("a", top, 0.3)
		part("b", first, 0.6)
		part("c", top, 0.9)
		workspace:GetPartBoundsInBox(CFrame.new(0, -9000, 0), Vector3.one)
		top.Parent = workspace
		local names = {}
		for _, found in workspace:GetPartBoundsInBox(CFrame.new(2004, 1004, 2004), Vector3.new(6, 1, 1)) do
			table.insert(names, found.Name)
		end
		top:Destroy()
		return table.concat(names, " ")
	end)
end
