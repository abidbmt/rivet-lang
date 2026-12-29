-- Texts with marks, fonts, and names and attributes that are too long, asked of Rivet's stand-in server and of a real one: `python3 tests/standin/check.py` asks both.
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
local HS = game:GetService("HttpService")
local t = {}
for _, s in { "[null,1,null]", "[null,1]", "[1,null,3]", "[null,null,1,null]", "[1,null,null,null]", "[1,2,null,4]", "[null,1,null,null,null]", "[null,null,null,1,null]" } do table.insert(t, #HS:JSONDecode(s)) end
print("json = " .. table.concat(t, " "))
local i = Instance.new("Folder")
for _, n in { 50, 51, 100, 101 } do print(`name of {n} =`, pcall(function() i:SetAttribute(string.rep("a", n), 1) end)) end
for _, n in { 50, 51, 100, 101, 300 } do print(`text of {n} =`, pcall(function() i:SetAttribute("a", string.rep("a", n)) end)) end
print("umlauts", pcall(function() i:SetAttribute("a", string.rep("ä", 40)) end))
print("in the world", pcall(function() i.Parent = workspace; i:SetAttribute("b", string.rep("a", 51)) end))
print("settings", pcall(function() return workspace.NextGenerationReplication end))
for _, n in { "RBXa", "RBX", "rbxa", "RBX_a", "aRBX", "a b", "a/b", "a.b", "a-b", "1a", "_a" } do print("name " .. n, pcall(function() i:SetAttribute(n, 1); return i:GetAttribute(n) end)) end
print("read RBXa", pcall(function() return i:GetAttribute("RBXa") end), pcall(function() return i:GetAttribute("") end), pcall(function() return i:GetAttribute("a!") end), pcall(function() return i:GetAttribute(string.rep("a", 101)) end))
for _, m in { "FindFirstChild", "FindFirstChildOfClass", "FindFirstChildWhichIsA", "FindFirstAncestor", "IsA", "IsDescendantOf", "GetAttribute", "SetAttribute", "AddTag", "HasTag", "GetPropertyChangedSignal", "PivotTo" } do print("none for " .. m, pcall(function() return (workspace :: any)[m](workspace) end)) end
print("none for GetService", pcall(function() return (game :: any):GetService() end)); print("none for new", pcall((Instance :: any).new)); print("5 for new", pcall((Instance :: any).new, 5)); print("5 for FindFirstChild", pcall(function() return workspace:FindFirstChild(5 :: any) end)); print("part for FindFirstChild", pcall(function() return workspace:FindFirstChild(workspace :: any) end)); print("no parent", pcall((Instance :: any).new, "Part", 5)); print("GetService a class", pcall(function() return game:GetService("Part") end)); print("signal", pcall(function() return workspace:GetPropertyChangedSignal("Hello") end)); print("signal of a method", pcall(function() return workspace:GetPropertyChangedSignal("Raycast") end))
end
do
print("a letter that is none", pcall(function() local x = Instance.new("StringValue"); x.Value = "\255"; return #x.Value end)); print("a name with nothing", pcall(function() local x = Instance.new("StringValue"); x.Name = ""; return x.Name end)); print("a name cut in a letter", pcall(function() local x = Instance.new("StringValue"); x.Name = "a" .. string.rep("ä", 60); return #x.Name, utf8.len(x.Name) end))
print("a name that is none", pcall(function() local x = Instance.new("StringValue"); x.Name = "\255"; return #x.Name end))
end
do
print("signals", tostring(workspace.Changed), tostring(workspace:GetPropertyChangedSignal("Name")), tostring(Instance.new("BindableEvent").Event)); print("random", tostring(Random.new(1)), tostring(TweenInfo.new()), tostring(RaycastParams.new()), tostring(OverlapParams.new()), tostring(DateTime.fromUnixTimestamp(5)))
local i = Instance.new("Folder"); print("not", pcall(function() i.Name = string.rep("ä", 30) .. "b"; return i.Name end))
print("a method kept", pcall(function() local f = i.GetFullName; return f(i), i.GetFullName == i.GetFullName end))
print("ContentText", pcall(function() local t = Instance.new("TextLabel"); t.Text = "<b>a</b>"; local a = t.ContentText; t.RichText = true; return a, t.ContentText, t.TextWrapped, t.FontFace.Family, t.Font end))
print("fonts", pcall(function() local t = Instance.new("TextLabel"); local out = {}; for _, f in { "Arial", "GothamBold", "SourceSansItalic", "BuilderSans", "Legacy", "Unknown", "Code" } do pcall(function() t.Font = (Enum.Font :: any)[f] end); table.insert(out, `{t.Font.Name} {t.FontFace.Family} {t.FontFace.Weight.Name} {t.FontFace.Style.Name}`) end; t.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold); table.insert(out, t.Font.Name); t.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Thin); table.insert(out, t.Font.Name); return table.concat(out, " / ") end))
end
do
local function t(text, rich) local l = Instance.new("TextLabel"); l.RichText = rich ~= false; l.Text = text; return `{l.ContentText}|` end
print("rich plain", t("<b>a</b>", false))
for k, s in { "<b>a</b>", "a<br/>b", "a &lt; b &amp; c &gt; &quot;d&quot; &apos;e&apos;", "<b>open", "a</b>", "<hello>a</hello>", "<font color=\"rgb(1,2,3)\">x</font> y", "a < b", "a <b", "<!-- no -->z", "&nbsp;x", "a & b", "<b><i>x</b></i>", "<uc>abc</uc>", "<sc>abc</sc>", "<font size='40'>x</font>", "", "<b></b>", "a\n<b>b</b>\n", "<stroke color=\"#00A2FF\" joins=\"miter\" thickness=\"2\" transparency=\"0.25\">won</stroke>", "<B>a</B>", "<b >a</b >", "&#65;b", "<br />x", "<mark>q</mark>", "<uppercase>qa</uppercase>", "<smallcaps>qa</smallcaps>", "<font color='nope'>a</font>", "<font nope='1'>a</font>" } do print("rich " .. k, t(s)) end
print("font to face", pcall(function() local l = Instance.new("TextLabel"); local out = {}; for _, f in Enum.Font:GetEnumItems() do if f ~= Enum.Font.Unknown then l.Font = f; if l.FontFace ~= Font.fromEnum(f) then table.insert(out, `{f.Name} {l.FontFace}`) end end end; return #out, table.concat(out, " / ") end))
print("unknown font", pcall(function() local l = Instance.new("TextLabel"); l.Font = Enum.Font.Arial; l.Font = Enum.Font.Unknown; return l.Font, l.FontFace end))
print("face to font", pcall(function() local l = Instance.new("TextLabel"); local out = {}; for _, f in { Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic), Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Italic), Font.fromId(123), Font.new("rbxasset://fonts/families/Nope.json"), Font.fromName("Arial") } do l.FontFace = f; table.insert(out, `{l.Font.Name} {l.FontFace}`) end; return table.concat(out, " / ") end))
print("size", pcall(function() local l = Instance.new("TextLabel"); local out = {}; for _, n in { 0, 1, 8, 13, 14, 14.6, 100, 101, -3 } do l.TextSize = n; table.insert(out, l.TextSize) end; return table.concat(out, " ") end))
print("box", pcall(function() local l = Instance.new("TextBox"); l.Text = "a\nb"; local a = l.Text; l.MultiLine = true; l.Text = "a\nb"; return a, l.Text, l.ContentText, l.CursorPosition, l.SelectionStart end))
end
