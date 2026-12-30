-- Of what a `ScrollingFrame`'s `CanvasSize` takes its shares on a server: of the room of what is around it (2026-12-30).
local function f(class: string, parent: any, size: UDim2): any
	local x = Instance.new(class) :: any
	x.Size = size; x.Parent = parent
	return x
end
local function go(name: string, list: any)
	for _, canvas in { UDim2.new(0, 0, 2, 0), UDim2.new(1, 0, 1, 0), UDim2.new(3, 20, 0.5, 700) } do
		ask(`{name}, {canvas}`, function()
			list.CanvasSize = canvas
			list.CanvasPosition = Vector2.new(5000, 5000)
			local far = list.CanvasPosition
			list.CanvasPosition = Vector2.zero
			return far
		end)
	end
end
local sg = Instance.new("ScreenGui")
local px, S = UDim2.fromOffset, UDim2.fromScale
go("alone", f("ScrollingFrame", nil, px(100, 50)))
go("in a screen of nobody", f("ScrollingFrame", sg, px(100, 50)))
go("in a frame", f("ScrollingFrame", f("Frame", sg, px(300, 200)), px(100, 50)))
go("in a frame alone", f("ScrollingFrame", f("Frame", nil, px(300, 200)), px(100, 50)))
go("in two frames", f("ScrollingFrame", f("Frame", f("Frame", sg, px(300, 200)), S(0.5, 0.5)), px(100, 50)))
go("by share", f("ScrollingFrame", f("Frame", sg, px(300, 200)), S(0.5, 0.5)))
go("in a folder", f("ScrollingFrame", (function() local d = Instance.new("Folder"); d.Parent = f("Frame", sg, px(300, 200)); return d end)(), px(100, 50)))
local scaled = f("Frame", sg, px(300, 200)); local by = Instance.new("UIScale"); by.Scale = 2; by.Parent = scaled
go("in a frame made larger", f("ScrollingFrame", scaled, px(100, 50)))
local padded = f("Frame", sg, px(300, 200)); local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 40); pad.PaddingTop = UDim.new(0, 30); pad.Parent = padded
go("in a frame with room round it", f("ScrollingFrame", padded, px(100, 50)))
local in_world = Instance.new("ScreenGui"); in_world.Parent = game:GetService("StarterGui")
go("in StarterGui", f("ScrollingFrame", f("Frame", in_world, px(300, 200)), px(100, 50)))
go("in StarterGui itself", f("ScrollingFrame", in_world, px(100, 50)))
local list = f("ScrollingFrame", f("ScrollingFrame", f("Frame", sg, px(300, 200)), px(200, 100)), px(100, 50))
go("in another list", list)
