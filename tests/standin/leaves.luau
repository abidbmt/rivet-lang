-- A box that has the focus, and what happens to it when the box or what it lies in goes elsewhere.
local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")
local U = game:GetService("UserInputService")
local log = {}
local function note(...)
	local out = { ... }
	for i = 1, select("#", ...) do out[i] = tostring(out[i]) end
	table.insert(log, table.concat(out, " "))
end
local function say(name, ...)
	local out = { ... }
	for i = 1, select("#", ...) do out[i] = tostring(out[i]) end
	print(name .. " = " .. table.concat(out, " | "))
end
local function told(name)
	task.wait()
	task.wait()
	local keep = {}
	for _, l in log do
		if not l:find("TextBounds") and not l:find("TextFits") and not l:find("OpenType") then table.insert(keep, l) end
	end
	print(name .. " hears = " .. table.concat(keep, ", "))
	table.clear(log)
end
local function box(name, text, keep, where)
	local b = Instance.new("TextBox")
	b.Name = name
	b.Text = text
	b.ClearTextOnFocus = not keep
	b.Parent = if where == nil then gui else where
	b.Focused:Connect(function(...) note(name, "Focused", ...) end)
	b.FocusLost:Connect(function(...) note(name, "FocusLost", select("#", ...), ...) end)
	for _, what in { "Text", "ContentText", "CursorPosition", "SelectionStart", "Parent" } do
		b:GetPropertyChangedSignal(what):Connect(function() note(name, what) end)
	end
	b.AncestryChanged:Connect(function(x) note(name, "AncestryChanged", x, b:IsFocused()) end)
	return b
end
local function of(b)
	return `'{b.Text}'`, b.CursorPosition, b.SelectionStart, b:IsFocused(), U:GetFocusedTextBox()
end
U.TextBoxFocused:Connect(function(...) note("service TextBoxFocused", ...) end)
U.TextBoxFocusReleased:Connect(function(...) note("service TextBoxFocusReleased", ...) end)
local frame = Instance.new("Frame")
frame.Parent = gui
local a = box("a", "text", true, frame)
a:CaptureFocus()
told("a")
frame.Parent = nil
say("frame out", of(a))
told("frame out")
frame.Parent = gui
a:CaptureFocus()
told("a")
gui.Parent = workspace
say("gui moved within the game", of(a))
told("gui moved within the game")
a:CaptureFocus()
told("a")
local frame2 = Instance.new("Frame", gui)
frame.Parent = frame2
say("frame moved within the gui", of(a))
told("frame moved within the gui")
a:CaptureFocus()
told("a")
a.Parent = frame2
say("a moved within the gui", of(a))
told("a moved within the gui")
a:CaptureFocus()
told("a")
a.Parent = frame2
say("the same parent", of(a))
told("the same parent")
a:ReleaseFocus()
a.CursorPosition = 3
say("cursor from nowhere", of(a))
a.CursorPosition = -1
say("and back", of(a))
a.SelectionStart = 2
say("only a selection", of(a))
a.SelectionStart = -1
told("cursor")
local n = box("n", "clears", false, Instance.new("Folder"))
n:CaptureFocus()
say("outside, clears", of(n))
told("outside")
n:ReleaseFocus(true)
say("outside, released", of(n))
told("outside, released")
n.CursorPosition = -1
n.CursorPosition = 1
say("outside, a cursor from nowhere", of(n))
told("outside, a cursor")
n.Parent = gui
say("it comes in with a cursor", of(n))
told("it comes in")
n:ReleaseFocus(true)
told("it comes in, released")
local fresh = box("fresh", "abc", true)
fresh.CursorPosition = 3
say("a fresh one gets another cursor", of(fresh))
fresh.CursorPosition = -1
fresh.CursorPosition = 2
say("a fresh one from nowhere", of(fresh))
fresh.Parent = nil
say("a fresh one from nowhere, out", of(fresh))
told("fresh")
a:CaptureFocus()
a:Destroy()
told("a destroyed")
gui:Destroy()
