-- The cursor of a box that takes text: where a letter of several bytes lets it stand, what is told as the focus goes from one
-- box to the next, and which boxes can have it.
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
	return b
end
local function of(b)
	return `'{b.Text}'`, b.CursorPosition, b.SelectionStart, b:IsFocused(), U:GetFocusedTextBox()
end
U.TextBoxFocused:Connect(function(...) note("service TextBoxFocused", ...) end)
U.TextBoxFocusReleased:Connect(function(...) note("service TextBoxFocusReleased", ...) end)

for i, text in { "aé", "👍🏽x", "e\u{301}", "한글", "", "a\nb", "<b>x</b>" } do
	local b = box("t" .. i, text, true)
	b.RichText = i == 7
	b:CaptureFocus()
	say("text " .. i, of(b))
	b.CursorPosition = 3
	say("text " .. i .. " at 3", of(b))
	b:ReleaseFocus()
	b:Destroy()
end
table.clear(log)
-- clear with a cursor elsewhere
local a, b = box("a", "old one"), box("b", "stays", true)
a.CursorPosition = 4
a.SelectionStart = 2
say("before", of(a))
a:CaptureFocus()
say("cleared", of(a))
told("cleared")
a.Text = "typed"
a.CursorPosition = 4
a.SelectionStart = 2
say("selected", of(a))
a:ReleaseFocus()
say("released", of(a))
told("released")
b.CursorPosition = 3
b.SelectionStart = 2
b:CaptureFocus()
say("b captured with a selection", of(b))
told("b captured")
a.ClearTextOnFocus = false
a:CaptureFocus()
say("b afterwards", of(b))
a.CursorPosition = 2
local held = a:Clone()
say("copy", held.CursorPosition, held.SelectionStart, held:IsFocused())
a.CursorPosition = -1
told("a without a cursor")
b:CaptureFocus()
told("b takes it from a without a cursor")
a.CursorPosition = 2
say("a sets its cursor while b has it, a", of(a))
say("b then", of(b))
told("a sets its cursor")
b:ReleaseFocus()
say("a when b is released", of(a))
told("b is released")
-- the text changes
b:CaptureFocus()
b.Text = "a longer text"
say("longer", of(b))
b.CursorPosition = 10
b.SelectionStart = 12
b.Text = "ab"
say("shorter", of(b))
b.Text = "abcdef"
say("longer again", of(b))
b.CursorPosition = -7
say("cursor -7", of(b))
b:CaptureFocus()
b.SelectionStart = -7
say("selection -7", of(b))
b.SelectionStart = 0
say("selection 0", of(b))
b.CursorPosition = 2.7 :: any
say("cursor 2.7", of(b))
b.ClearTextOnFocus = true
say("clear switched on", of(b))
b:ReleaseFocus()
table.clear(log)
-- the next one clears its text
b.ClearTextOnFocus = false
b:CaptureFocus()
a.Text = "typed"
a.ClearTextOnFocus = true
told("before the next one clears its text")
a:CaptureFocus()
told("the next one clears its text")
a:ReleaseFocus()
told("cleared and released")
-- a box whose cursor stayed where it was when the next one took the focus
a.ClearTextOnFocus = false
a.Text = "abcdef"
a:CaptureFocus()
a.CursorPosition = 5
a.SelectionStart = 2
b:CaptureFocus()
say("left with a cursor", of(a))
table.clear(log)
a.Text = "abc"
say("left with a cursor, shorter", of(a))
told("left with a cursor, shorter")
a.Text = "abcdefghi"
say("left with a cursor, longer", of(a))
told("left with a cursor, longer")
a.Text = "aéi"
a.CursorPosition = 4
a.SelectionStart = 3
say("a letter of two bytes", of(a))
a.Text = "aéi" .. string.char(204, 129) .. "🇩🇪x"
for at = 1, #a.Text + 2 do
	a.CursorPosition = at
	a.SelectionStart = at
	say("it stands, set to " .. at, a.CursorPosition, a.SelectionStart)
end
a:CaptureFocus()
a.Text = "👨‍👩‍👧x"
told("a family")
for at = 1, #a.Text + 2 do
	a.CursorPosition = at
	say("in a family, set to " .. at, a.CursorPosition, a.SelectionStart)
end
a.Text = "abcdef"
a.CursorPosition = 7
told("before it grows shorter")
a.Text = "xyz"
say("shorter with the cursor alone", of(a))
told("shorter with the cursor alone")
a.CursorPosition = 2
table.clear(log)
a.Text = "xy"
say("shorter, the cursor before the end", of(a))
told("shorter, the cursor before the end")
a.Text = "abcdef"
a.CursorPosition = 3
table.clear(log)
a.Text = "aéb"
say("in the middle of the new text's letter", of(a))
told("in the middle of the new text's letter")
a.Text = "a\r\nb"
a.CursorPosition = 3
say("between the two of a line's end", of(a))
a:ReleaseFocus()
table.clear(log)
-- where
local model = Instance.new("Folder")
for _, w in { workspace, game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("Lighting") } do
	local x = box("x", "in " .. w.Name, true, w)
	table.clear(log)
	x:CaptureFocus()
	say("in " .. w.Name, of(x))
	told("in " .. w.Name)
	x:ReleaseFocus()
	x:Destroy()
	told("gone")
end
local x = box("x", "in a folder", true, model)
table.clear(log)
x:CaptureFocus()
say("in a folder that is nowhere", of(x))
told("in a folder that is nowhere")
model.Parent = workspace
say("the folder comes in", of(x))
x:ReleaseFocus()
say("the folder comes in, released", of(x))
told("the folder comes in")
b.CursorPosition = -1
b.ClearTextOnFocus = false
b:CaptureFocus()
told("b")
local out = box("out", "outside", true, model)
model.Parent = nil
table.clear(log)
out:CaptureFocus()
say("one outside captures, b", of(b))
told("one outside captures")
b:ReleaseFocus()
b:CaptureFocus()
table.clear(log)
local y = b:Clone()
b.Parent = model
say("moved out", of(b))
b.Parent = gui
b:CaptureFocus()
table.clear(log)
b.Parent = workspace
say("moved within the game", of(b))
told("moved within the game")
b.TextEditable = false
say("not editable while focused", of(b))
told("not editable")
gui:Destroy()
print("the service has =", U:GetFocusedTextBox())
