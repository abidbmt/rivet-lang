-- What stops where a name is called that is no function, with a colon and with a point; what `debug.info` says of Roblox's own
-- functions; and what a store says to options that it can't use.
local p = part(V(0, 500, 0)); p.Name = "P"
local kid = new("Folder", p, "Kid")
local P, B = p :: any, Instance.new("BindableFunction") :: any
local one, at, wide, red, says = Vector3.one :: any, CFrame.new() :: any, UDim2.new() :: any, Color3.new() :: any, p.Changed :: any
local wood, tween, luck, woods = Enum.Material.Wood :: any, TweenInfo.new() :: any, Random.new() :: any, Enum.Material :: any
local heard = p.Changed:Connect(function() end) :: any
local function stops(k: string, f: any)
	p.Parent = workspace
	ask(k, f)
end
stops("P:Parent()", function() P:Parent() end)
stops("P:Kid()", function() P:Kid() end)
stops("P:Touched()", function() P:Touched() end)
stops("P:Anchored()", function() P:Anchored() end)
stops("P:Size()", function() P:Size() end)
stops("P:AssemblyRootPart()", function() P:AssemblyRootPart() end)
stops("B:OnInvoke()", function() B:OnInvoke() end)
stops("P:Nope()", function() P:Nope() end)
stops("P:Material()", function() P:Material() end)
stops("P:Mass()", function() P:Mass() end)
stops("P:Name(1, 2)", function() P:Name(1, 2) end)
stops("P:Security()", function() P:Security() end)
stops("one:X()", function() one:X() end)
stops("one:Unit()", function() one:Unit() end)
stops("one:Nope()", function() one:Nope() end)
stops("at:X()", function() at:X() end)
stops("at:Position()", function() at:Position() end)
stops("at:Nope()", function() at:Nope() end)
stops("wide:X()", function() wide:X() end)
stops("wide:Nope()", function() wide:Nope() end)
stops("red:R()", function() red:R() end)
stops("red:Nope()", function() red:Nope() end)
stops("says:Nope()", function() says:Nope() end)
stops("says:connect(f)", function() says:connect(function() end) end)
stops("wood:Name()", function() wood:Name() end)
stops("wood:Nope()", function() wood:Nope() end)
stops("woods:Wood()", function() woods:Wood() end)
stops("woods:Nope()", function() woods:Nope() end)
stops("tween:Time()", function() tween:Time() end)
stops("tween:Nope()", function() tween:Nope() end)
stops("luck:Nope()", function() luck:Nope() end)
stops("heard:Connected()", function() heard:Connected() end)
stops("heard:Nope()", function() heard:Nope() end)
stops("(game :: any):Players()", function() (game :: any):Players() end)
stops("(game :: any):Workspace()", function() (game :: any):Workspace() end)
stops("(workspace :: any):Gravity()", function() (workspace :: any):Gravity() end)
stops("(Enum :: any):Material()", function() (Enum :: any):Material() end)
stops("(Enum :: any):Nope()", function() (Enum :: any):Nope() end)
stops("P.Name()", function() P.Name() end)
stops("P.Kid()", function() P.Kid() end)
stops("P.Touched()", function() P.Touched() end)
stops("one.X()", function() one.X() end)
stops("at.Position()", function() at.Position() end)
stops("wood.Name()", function() wood.Name() end)
stops("(nil :: any):Foo()", function() (nil :: any):Foo() end)
stops("('a' :: any):Foo()", function() ("a" :: any):Foo() end)
stops("(5 :: any):Foo()", function() (5 :: any):Foo() end)
stops("({} :: any):Foo()", function() ({} :: any):Foo() end)
stops("P.Kid:Nope()", function() P.Kid:Nope() end)
stops("P.Nope:Kid()", function() P.Nope:Kid() end)
stops("P:WaitForChild('Kid'):Name()", function() P:WaitForChild("Kid"):Name() end)
stops("a name in between", function() local q = P; local x = q.Name; x() end)
stops("return P:Kid()", function() return P:Kid() end)
stops("P:Kid() with more", function() return 1, P:Kid(1, 2, 3) end)
stops("P:Kid():Name()", function() P:Kid():Name() end)
-- One of each kind of value, with a member that is no function.
stops("Vector2:X()", function() local v = Vector2.one :: any; v:X() end)
stops("Vector2:Nope()", function() local v = Vector2.one :: any; v:Nope() end)
stops("Vector2int16:X()", function() local v = Vector2int16.new() :: any; v:X() end)
stops("Vector2int16:Nope()", function() local v = Vector2int16.new() :: any; v:Nope() end)
stops("Vector3int16:X()", function() local v = Vector3int16.new() :: any; v:X() end)
stops("Vector3int16:Nope()", function() local v = Vector3int16.new() :: any; v:Nope() end)
stops("UDim:Scale()", function() local v = UDim.new() :: any; v:Scale() end)
stops("UDim:Nope()", function() local v = UDim.new() :: any; v:Nope() end)
stops("UDim2:Width()", function() local v = UDim2.new() :: any; v:Width() end)
stops("UDim2:Nope()", function() local v = UDim2.new() :: any; v:Nope() end)
stops("Rect:Min()", function() local v = Rect.new() :: any; v:Min() end)
stops("Rect:Nope()", function() local v = Rect.new() :: any; v:Nope() end)
stops("Ray:Origin()", function() local v = Ray.new(Vector3.one, Vector3.one) :: any; v:Origin() end)
stops("Ray:Nope()", function() local v = Ray.new(Vector3.one, Vector3.one) :: any; v:Nope() end)
stops("Region3:Size()", function() local v = Region3.new(Vector3.zero, Vector3.one) :: any; v:Size() end)
stops("Region3:Nope()", function() local v = Region3.new(Vector3.zero, Vector3.one) :: any; v:Nope() end)
stops("Region3int16:Min()", function() local v = Region3int16.new(Vector3int16.new(), Vector3int16.new(1, 1, 1)) :: any; v:Min() end)
stops("Region3int16:Nope()", function() local v = Region3int16.new(Vector3int16.new(), Vector3int16.new(1, 1, 1)) :: any; v:Nope() end)
stops("NumberSequence:Keypoints()", function() local v = NumberSequence.new(1) :: any; v:Keypoints() end)
stops("NumberSequence:Nope()", function() local v = NumberSequence.new(1) :: any; v:Nope() end)
stops("ColorSequence:Keypoints()", function() local v = ColorSequence.new(Color3.new()) :: any; v:Keypoints() end)
stops("ColorSequence:Nope()", function() local v = ColorSequence.new(Color3.new()) :: any; v:Nope() end)
stops("NumberRange:Min()", function() local v = NumberRange.new(1) :: any; v:Min() end)
stops("NumberRange:Nope()", function() local v = NumberRange.new(1) :: any; v:Nope() end)
stops("NumberSequenceKeypoint:Time()", function() local v = NumberSequenceKeypoint.new(0, 1) :: any; v:Time() end)
stops("NumberSequenceKeypoint:Nope()", function() local v = NumberSequenceKeypoint.new(0, 1) :: any; v:Nope() end)
stops("ColorSequenceKeypoint:Time()", function() local v = ColorSequenceKeypoint.new(0, Color3.new()) :: any; v:Time() end)
stops("ColorSequenceKeypoint:Nope()", function() local v = ColorSequenceKeypoint.new(0, Color3.new()) :: any; v:Nope() end)
stops("BrickColor:Name()", function() local v = BrickColor.new("Really red") :: any; v:Name() end)
stops("BrickColor:Nope()", function() local v = BrickColor.new("Really red") :: any; v:Nope() end)
stops("PhysicalProperties:Density()", function() local v = PhysicalProperties.new(1, 1, 1) :: any; v:Density() end)
stops("PhysicalProperties:Nope()", function() local v = PhysicalProperties.new(1, 1, 1) :: any; v:Nope() end)
stops("Font:Family()", function() local v = Font.new("rbxasset://fonts/families/Arimo.json") :: any; v:Family() end)
stops("Font:Nope()", function() local v = Font.new("rbxasset://fonts/families/Arimo.json") :: any; v:Nope() end)
stops("DateTime:UnixTimestamp()", function() local v = DateTime.now() :: any; v:UnixTimestamp() end)
stops("DateTime:Nope()", function() local v = DateTime.now() :: any; v:Nope() end)
stops("RaycastParams:FilterType()", function() local v = RaycastParams.new() :: any; v:FilterType() end)
stops("RaycastParams:Nope()", function() local v = RaycastParams.new() :: any; v:Nope() end)
stops("OverlapParams:MaxParts()", function() local v = OverlapParams.new() :: any; v:MaxParts() end)
stops("OverlapParams:Nope()", function() local v = OverlapParams.new() :: any; v:Nope() end)
stops("Axes:X()", function() local v = Axes.new() :: any; v:X() end)
stops("Axes:Nope()", function() local v = Axes.new() :: any; v:Nope() end)
stops("Faces:Top()", function() local v = Faces.new() :: any; v:Top() end)
stops("Faces:Nope()", function() local v = Faces.new() :: any; v:Nope() end)
stops("PathWaypoint:Position()", function() local v = PathWaypoint.new(Vector3.one) :: any; v:Position() end)
stops("PathWaypoint:Nope()", function() local v = PathWaypoint.new(Vector3.one) :: any; v:Nope() end)
stops("TweenInfo:Time()", function() local v = TweenInfo.new() :: any; v:Time() end)
stops("TweenInfo:Nope()", function() local v = TweenInfo.new() :: any; v:Nope() end)
stops("Color3:R()", function() local v = Color3.new() :: any; v:R() end)
stops("Color3:Nope()", function() local v = Color3.new() :: any; v:Nope() end)
stops("CFrame:LookVector()", function() local v = CFrame.new() :: any; v:LookVector() end)
stops("CFrame:Nope()", function() local v = CFrame.new() :: any; v:Nope() end)
stops("Vector3:x()", function() local v = Vector3.one :: any; v:x() end)
stops("Vector3:Nope()", function() local v = Vector3.one :: any; v:Nope() end)
stops("CatalogSearchParams:SearchKeyword()", function() local v = CatalogSearchParams.new() :: any; v:SearchKeyword() end)
stops("CatalogSearchParams:Nope()", function() local v = CatalogSearchParams.new() :: any; v:Nope() end)
stops("Content:Uri()", function() local v = Content.fromUri("rbxassetid://1") :: any; v:Uri() end)
stops("Content:Nope()", function() local v = Content.fromUri("rbxassetid://1") :: any; v:Nope() end)
stops("RotationCurveKey:Time()", function() local v = RotationCurveKey.new(0, CFrame.new(), Enum.KeyInterpolationMode.Cubic) :: any; v:Time() end)
stops("RotationCurveKey:Nope()", function() local v = RotationCurveKey.new(0, CFrame.new(), Enum.KeyInterpolationMode.Cubic) :: any; v:Nope() end)
stops("FloatCurveKey:Time()", function() local v = FloatCurveKey.new(0, 1, Enum.KeyInterpolationMode.Cubic) :: any; v:Time() end)
stops("FloatCurveKey:Nope()", function() local v = FloatCurveKey.new(0, 1, Enum.KeyInterpolationMode.Cubic) :: any; v:Nope() end)
stops("Random:Clone()", function() local v = Random.new() :: any; v:Clone() end)
stops("Random:Nope()", function() local v = Random.new() :: any; v:Nope() end)
stops("DockWidgetPluginGuiInfo:InitialEnabled()", function() local v = DockWidgetPluginGuiInfo.new() :: any; v:InitialEnabled() end)
stops("DockWidgetPluginGuiInfo:Nope()", function() local v = DockWidgetPluginGuiInfo.new() :: any; v:Nope() end)
stops("RaycastResult:Instance()", function() p.Parent = workspace; local v = workspace:Raycast(V(0, 510, 0), V(0, -20, 0)) :: any; v:Instance() end)
-- A child with the name that a method has under its small first letter.
for _, n in { "getPropertyChangedSignal", "Destroy", "Foo", "findFirstChild" } do
	new("Folder", kid, n)
end
local K = kid :: any
stops("the child's name with a colon", function() return typeof(K:getPropertyChangedSignal("Name")) end)
stops("the child's name with a point", function() return typeof(K.getPropertyChangedSignal) end)
stops("the child's name as it is with a point", function() return typeof(K.Destroy) end)
stops("the child's name with a colon, finding", function() return K:findFirstChild("Foo") end)
stops("a child called with a colon", function() return K:Foo() end)
-- Roblox's own functions.
for n, f in
	{
		getfenv = getfenv, setfenv = setfenv, require = require, print = print, warn = warn, wait = task.wait, Destroy = game.Destroy, new = Instance.new, typeof = typeof, vector = Vector3.new,
		pcall = pcall, Angles = CFrame.Angles, time = time, tick = tick, floor = math.floor, insert = table.insert, Clone = game.Clone, FindFirstChild = game.FindFirstChild, rgb = Color3.fromRGB,
	} :: { [string]: any }
do
	ask(`debug.info of {n}`, function() return debug.info(f, "slna") end)
end
-- Where a call stands, told from inside.
local function lines(t: string) return (string.gsub(t, "[%w./]+:(%d+)", "%1")) end
ask("a traceback", function() return lines(debug.traceback("msg")) end)
ask("a traceback of a thread", function() local t; task.spawn(function() t = debug.traceback("inside") end); return lines(t) end)
ask("a traceback of an error", function() return lines(select(2, xpcall(function() error("deep") end, function(m) return debug.traceback(m) end)) :: any) end)
ask("script", function() return script, getfenv().script end)
-- Stores.
local D = game:GetService("DataStoreService") :: any
local s = D:GetDataStore("called")
local function options(k: string, make: () -> any)
	ask(`GetDataStore with {k}`, function() return D:GetDataStore("called", "", make()) end)
	ask(`SetAsync with {k}`, function() return s:SetAsync("k", 1, {}, make()) end)
	ask(`IncrementAsync with {k}`, function() return s:IncrementAsync("n", 1, {}, make()) end)
	ask(`GetAsync with {k}`, function() return s:GetAsync("k", make()) end)
end
options("a Part", function() return Instance.new("Part") end)
options("a text", function() return "x" end)
options("a table", function() return {} end)
options("a number", function() return 5 end)
ask("GetDataStore with SetOptions", function() return D:GetDataStore("called", "", Instance.new("DataStoreSetOptions")) end)
ask("SetAsync with GetOptions", function() return s:SetAsync("k", 1, {}, Instance.new("DataStoreGetOptions")) end)
ask("GetAsync with SetOptions", function() return s:GetAsync("k", Instance.new("DataStoreSetOptions")) end)
ask("SetRateLimitForRequestType()", function() return D:SetRateLimitForRequestType() end)
ask("SetRateLimitForRequestType(one)", function() return D:SetRateLimitForRequestType(Enum.DataStoreRequestType.GetAsync) end)
-- The names of versions, the times in them left out.
ask("versions", function()
	local key, out = "v" .. tostring(math.random(1, 1e9)), {}
	local function say(v: any) table.insert(out, (string.gsub(tostring(v), string.rep("%x", 16), "T"))) end
	local first
	for n = 1, 10 do first = first or s:SetAsync(key, n) end
	say(first); say(s:SetAsync(key, 11))
	local _, i = s:GetAsync(key); say(i.Version); say(string.sub(i.Version, 1, 16) == string.sub(first, 1, 16))
	local v, r = s:RemoveAsync(key); say(v); say(r.Version); say(select("#", s:RemoveAsync(key)))
	local again = s:SetAsync(key, 5); say(again); say(string.sub(again, 1, 16) == string.sub(first, 1, 16)); s:RemoveAsync(key)
	return table.concat(out, " ")
end)
ask("versions of a sorted store", function()
	local o, key = D:GetOrderedDataStore("called") :: any, "v" .. tostring(math.random(1, 1e9))
	local out = { select("#", o:SetAsync(key, 1)), select("#", o:RemoveAsync(key)), select("#", o:RemoveAsync(key)) }
	return table.concat(out, " ")
end)
-- Which argument is missed first.
for n, f in
	{
		["Vector2:Cross"] = function() return (Vector2.one :: any):Cross() end, ["Vector2.Cross"] = function() return (Vector2.one :: any).Cross() end, ["Vector2.Cross one"] = function() return (Vector2.one :: any).Cross(Vector2.one) end,
		["Vector2:Lerp"] = function() return (Vector2.one :: any):Lerp() end, ["Vector2:Lerp one"] = function() return (Vector2.one :: any):Lerp(Vector2.one) end, ["Vector2:Lerp nil"] = function() return (Vector2.one :: any):Lerp(nil, 1) end,
		["Vector3:Lerp"] = function() return one:Lerp() end, ["Vector3:Lerp one"] = function() return one:Lerp(one) end, ["CFrame:Lerp"] = function() return at:Lerp() end, ["CFrame:Lerp one"] = function() return at:Lerp(at) end,
		["CFrame:Lerp nil"] = function() return at:Lerp(nil, 1) end, ["UDim2:Lerp"] = function() return wide:Lerp() end, ["Color3:Lerp"] = function() return red:Lerp() end, ["BulkMoveTo"] = function() return (workspace :: any):BulkMoveTo() end,
	} :: { [string]: any }
do
	ask(`{n}()`, f)
end
-- What the game says of itself, and who lies in the chat.
ask("the game", function() return game.CreatorId ~= 0, game.CreatorType, game.PlaceId ~= 0, game.GameId ~= 0, game.JobId ~= "" end)
for _, c in game:GetService("TextChatService"):GetChildren() do
	ask(`chat {c.Name}`, function() return c end)
end
-- What always lies in a service: not copied, not moved, and one of them can be destroyed.
for _, c in
	{
		"TextChatService ChatWindowConfiguration", "TextChatService ChatInputBarConfiguration", "TextChatService BubbleChatConfiguration", "TextChatService ChannelTabsConfiguration",
		"StarterPlayer StarterPlayerScripts", "StarterPlayer StarterCharacterScripts",
	}
do
	local home = game:GetService(string.match(c, "^%a+") :: any) :: any
	local i = home:FindFirstChildOfClass(string.match(c, "%a+$") :: any) :: any
	ask(`{c} new`, function() return Instance.new(i.ClassName) end)
	ask(`{c} copied`, function() return i:Clone() end)
	ask(`{c} copied without what is in it`, function() return Instance.fromExisting(i) end)
	ask(`{c} moved`, function() i.Parent = workspace end)
	ask(`{c} moved to nil`, function() i.Parent = nil end)
	ask(`{c} moved to where it is`, function() i.Parent = home; return i.Parent end)
	ask(`{c} destroyed`, function() i:Destroy(); return i.Parent end)
	ask(`{c} moved back`, function() i.Parent = home end)
end
-- A number that is none.
for n, v in { yes = true, text = "0.5", word = "x", none = false } :: { [string]: any } do
	ask(`Vector2:Lerp {n}`, function() return (Vector2.one :: any):Lerp(Vector2.zero, v) end)
	ask(`Vector3:Lerp {n}`, function() return (Vector3.one :: any):Lerp(Vector3.zero, v) end)
end
