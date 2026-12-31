-- A book whose pages a `UIPageLayout` turns: which page is the current one, as pages are hidden, renamed and taken out.
local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")
local f = Instance.new("Frame")
f.Parent = gui
local l = Instance.new("UIPageLayout")
local function say(name)
	print(name .. " = " .. tostring(l.CurrentPage))
end
local function try(name, what, ...)
	local fine, why = pcall(l[what], l, ...)
	print(name .. " = " .. tostring(fine) .. " " .. tostring(why) .. " | " .. tostring(l.CurrentPage))
end
say("in nothing")
l:Next()
say("next in nothing")
l.Parent = f
say("without a page")
local p = {}
for i = 1, 4 do
	p[i] = Instance.new("Frame")
	p[i].Name = "p" .. i
	p[i].Parent = f
	if i < 3 then
		say("with " .. i)
	end
end
l:Next()
say("next, which slides")
l.Animated = false
l:Previous()
l:Previous()
say("before the first")
p[2].Visible = false
l:Next()
say("next past a hidden one")
try("jump to a hidden one", "JumpTo", p[2])
l:JumpToIndex(1)
say("index 1")
p[2].Visible = true
l:JumpTo(p[2])
say("jump")
p[2].Visible = false
say("the current one hidden")
l:Next()
say("next from a hidden one")
l:Previous()
say("previous from a hidden one")
try("jump to nothing", "JumpTo", nil)
try("jump to another screen's", "JumpTo", gui)
local far = Instance.new("Frame")
far.Name = "far"
far.Parent = gui
try("jump to one elsewhere", "JumpTo", far)
try("jump to the layout", "JumpTo", l)
try("index -3", "JumpToIndex", -3)
try("index 1.2", "JumpToIndex", 1.2)
try("index 1.7", "JumpToIndex", 1.7)
try("index 50", "JumpToIndex", 50)
l:Next()
say("past the last")
l.Circular = true
l:Next()
say("round")
l:Previous()
say("round the other way")
l.Circular = false
p[2].Visible = true
l:JumpTo(p[3])
local a = Instance.new("Frame")
a.Name = "a"
a.Parent = f
say("one before it")
l:Previous()
l:Previous()
l:Previous()
say("to that")
l:JumpTo(p[3])
p[3].Parent = nil
say("taken out")
l:JumpTo(p[4])
p[4].Name = "0"
l:Next()
say("renamed to the front, then next")
l.SortOrder = Enum.SortOrder.LayoutOrder
p[1].LayoutOrder = 3
l:Next()
say("by its order")
p[4]:Destroy()
say("destroyed")
l.Parent = nil
say("the layout taken out")
l:Next()
say("next there")
l.Parent = f
say("back in")
do -- two of them
	local g = Instance.new("Frame")
	g.Name = "g"
	g.Parent = gui
	local one, two = Instance.new("UIPageLayout"), Instance.new("UIPageLayout")
	for i = 1, 3 do
		local q = Instance.new("Frame")
		q.Name = "q" .. i
		q.Parent = g
	end
	local grid = Instance.new("UIGridLayout")
	grid.Parent = g
	one.Parent = g
	local function both(name)
		print(name .. " = " .. tostring(one.CurrentPage) .. " " .. tostring(two.CurrentPage))
	end
	both("behind a grid")
	grid:Destroy()
	both("the grid gone")
	two.Parent = g
	both("two of them")
	two.Animated = false
	two:Next()
	both("the second turned")
	one.Animated = false
	one:Next()
	both("the first turned")
	one.Parent = nil
	both("the first taken out")
	one.Parent = g
	both("the first back in")
end
