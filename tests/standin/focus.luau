-- A box that takes text: who has the focus, what it does to the text and the cursor, and what is told, in which order.
-- A server's scripts may ask all of this too, and get the answers that a player's get.
local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")
local U = game:GetService("UserInputService")
local log = {}
local function note(...)
	local out = { ... }
	for i = 1, select("#", ...) do
		out[i] = tostring(out[i])
	end
	table.insert(log, table.concat(out, " "))
end
local function say(name, ...)
	local out = { ... }
	for i = 1, select("#", ...) do
		out[i] = tostring(out[i])
	end
	print(name .. " = " .. table.concat(out, " | "))
end
local function told(name)
	task.wait()
	task.wait()
	print(name .. " hears = " .. table.concat(log, ", "))
	table.clear(log)
end
local function box(name, text, keep)
	local b = Instance.new("TextBox")
	b.Name = name
	b.Text = text
	b.ClearTextOnFocus = not keep
	b.Parent = gui
	b.Focused:Connect(function(...)
		note(name, "Focused", ...)
	end)
	b.FocusLost:Connect(function(...)
		note(name, "FocusLost", select("#", ...), ...)
	end)
	for _, what in { "Text", "ContentText", "CursorPosition", "SelectionStart", "Parent" } do
		b:GetPropertyChangedSignal(what):Connect(function()
			note(name, what)
		end)
	end
	return b
end
local function of(b)
	return `'{b.Text}'`, b.CursorPosition, b.SelectionStart, b:IsFocused(), U:GetFocusedTextBox()
end
local function try(name, f)
	say(name, pcall(f))
end
U.TextBoxFocused:Connect(function(...)
	note("service TextBoxFocused", ...)
end)
U.TextBoxFocusReleased:Connect(function(...)
	note("service TextBoxFocusReleased", ...)
end)

local a, b = box("a", "old"), box("b", "stays", true)
task.wait()
table.clear(log)
say("nobody", of(a))
say("captures", select("#", a:CaptureFocus()), of(a))
told("captures")
say("captured a moment ago", of(a))
a:CaptureFocus()
say("captured twice", of(a))
told("captured twice")
a.Text = "typed"
say("text set while it is focused", of(a))
told("text set")
a:CaptureFocus()
say("captured again with a text", of(a))
told("captured again")

b:CaptureFocus()
say("the next takes it, the first", of(a))
say("the next takes it, the next", of(b))
told("the next takes it")
b:ReleaseFocus()
say("released", select("#", b:ReleaseFocus()), of(b))
told("released")
b:ReleaseFocus()
b:ReleaseFocus(true)
told("released when nobody has it")
b:CaptureFocus()
b:ReleaseFocus(true)
told("captured and released at once")
b:CaptureFocus()
told("b again")
a:ReleaseFocus(true)
say("another is released", of(b))
told("another is released")
b:ReleaseFocus(true)
told("released with enter")
a:CaptureFocus()
a:ReleaseFocus(true)
a:CaptureFocus()
told("captured, released, captured")
a:ReleaseFocus(false)
told("a released")

-- the cursor
b:CaptureFocus()
b.CursorPosition = 2
say("the cursor is set", of(b))
b.SelectionStart = 4
say("a selection", of(b))
b.CursorPosition = 90
say("the cursor beyond the end", of(b))
b.SelectionStart = 90
say("the selection beyond the end", of(b))
b.SelectionStart = -1
say("no selection", of(b))
b.CursorPosition = 3
b.Text = "a much longer text"
say("a longer text", of(b))
b.Text = "ab"
say("a shorter text", of(b))
b.CursorPosition = 0
say("the cursor at 0", of(b))
b.CursorPosition = -1
say("no cursor", of(b))
told("no cursor")
b:CaptureFocus()
say("captured without a cursor", of(b))
told("captured without a cursor")
b:ReleaseFocus()
say("released at last", of(b))
told("released at last")
b.CursorPosition = 2
say("a cursor without focus", of(b))
b.SelectionStart = 1
say("a selection without focus", of(b))
b.CursorPosition = -1
b.SelectionStart = -1
told("without focus")

-- boxes that can't be seen or written into
local c = box("c", "seen", true)
c.TextEditable = false
c:CaptureFocus()
say("not editable", of(c))
told("not editable")
c:ReleaseFocus()
c.TextEditable = true
c.Visible = false
c:CaptureFocus()
say("not visible", of(c))
told("not visible")
c.Visible = true
c:CaptureFocus()
c.Visible = false
say("hidden while focused", of(c))
told("hidden while focused")
say("hidden, a moment later", of(c))
c.Visible = true
c:CaptureFocus()
gui.Enabled = false
told("its screen is switched off")
say("its screen is off", of(c))
c:ReleaseFocus()
c:CaptureFocus()
say("captured while its screen is off", of(c))
c:ReleaseFocus()
gui.Enabled = true
table.clear(log)
c.Active, c.Interactable = false, false
c:CaptureFocus()
say("neither active nor interactable", of(c))
told("neither active nor interactable")
say("its state while it isn't interactable", c.GuiState)
c:ReleaseFocus()
c.Interactable = true
say("its state once it is again", c.GuiState)

local d = box("d", "nowhere", true)
d.Parent = nil
table.clear(log)
d:CaptureFocus()
say("without a parent", of(d))
told("without a parent")
d:ReleaseFocus()
d.Parent = gui
d:CaptureFocus()
told("d")
d.Parent = nil
say("its parent is gone", of(d))
told("its parent is gone")
say("its parent is gone, a moment later", of(d))
d.Parent = gui
say("its parent is back", of(d))
d:CaptureFocus()
told("d again")
d:Destroy()
say("destroyed", d:IsFocused(), U:GetFocusedTextBox())
told("destroyed")
say("destroyed, a moment later", d:IsFocused(), U:GetFocusedTextBox())
d:CaptureFocus()
say("captured after it was destroyed", d:IsFocused(), U:GetFocusedTextBox())
a:CaptureFocus()
gui.Parent = nil
say("its screen is gone", of(a))
told("its screen is gone")
say("its screen is gone, a moment later", of(a))
gui.Parent = game:GetService("StarterGui")
a:ReleaseFocus()
table.clear(log)

-- what is passed wrongly
try("released with a text", function()
	a:CaptureFocus()
	return a:ReleaseFocus("yes" :: any)
end)
told("released with a text")
try("released with a number", function()
	a:CaptureFocus()
	return a:ReleaseFocus(0 :: any)
end)
told("released with a number")
try("captured with more", function()
	return (a :: any):CaptureFocus(1, 2)
end)
a:ReleaseFocus()
try("a frame captures", function()
	return (Instance.new("Frame") :: any):CaptureFocus()
end)
try("a label is focused", function()
	return (Instance.new("TextLabel") :: any):IsFocused()
end)
try("Focused is fired", function()
	return (a.Focused :: any):Fire()
end)
local copy = a:Clone()
copy.Parent = gui
a:CaptureFocus()
local held = a:Clone()
say("a copy of the focused one", held:IsFocused(), held.CursorPosition, held.SelectionStart, held.Text)
a:ReleaseFocus()
gui:Destroy()
