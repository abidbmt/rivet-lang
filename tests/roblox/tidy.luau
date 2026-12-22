-- Tidy, a Studio plugin written in Anvil, on a real Roblox server. A server
-- isn't Studio: Selection, ChangeHistoryService and `plugin` need Studio's
-- plugin capability there, so this file stands in for the three, and the
-- plugin's own Luau runs as Studio runs it, with real parts in the Workspace.
-- tests/roblox/run.py builds and runs it.
local real = game

for _, d in workspace:GetChildren() do
	if d.Name == "TidyPart" then
		d:Destroy()
	end
end

local picked = {}
local Selection = {
	Get = function()
		return table.clone(picked)
	end,
}
local recordings = {}
local ChangeHistoryService = {
	TryBeginRecording = function(_, name)
		table.insert(recordings, "begin " .. name)
		return name .. "!"
	end,
	FinishRecording = function(_, id, operation)
		table.insert(recordings, `finish {id} {operation.Name}`)
	end,
}
local game = {
	GetService = function(_, name)
		if name == "Selection" then
			return Selection
		elseif name == "ChangeHistoryService" then
			return ChangeHistoryService
		end
		return real:GetService(name)
	end,
}

local buttons = {}
local plugin = {
	GridSize = 4,
	CreateToolbar = function(_, name)
		return {
			Name = name,
			CreateButton = function(_, id, tip, icon, text)
				local clicked = Instance.new("BindableEvent")
				local button = { Name = id, Text = text, Click = clicked.Event }
				buttons[text] = clicked
				return button
			end,
		}
	end,
}

local function program(game, Instance, expose)
{{PROGRAM}}
end

program(game, Instance, function() end)

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end

check("the toolbar has its two buttons", buttons["Line up"] ~= nil and buttons["Snap"] ~= nil)

local function part(x, y, z)
	local p = Instance.new("Part")
	p.Name = "TidyPart"
	p.Anchored = true
	p.Position = Vector3.new(x, y, z)
	p.Parent = workspace
	return p
end
local a, b, c = part(0, 10, 0), part(1, 15, 0), part(10, 10, 4)
picked = { a, Instance.new("Folder"), b, c }

buttons["Line up"]:Fire()
task.wait(0.1)
check("Line up spaces three parts evenly", b.Position == Vector3.new(5, 10, 2))
check("the first and last stay", a.Position == Vector3.new(0, 10, 0) and c.Position == Vector3.new(10, 10, 4))
check("Line up is one step to undo", recordings[1] == "begin Line up" and recordings[2] == "finish Line up! Commit")

b.Position = Vector3.new(5.3, 9.1, 2.6)
picked = { b }
buttons["Snap"]:Fire()
task.wait(0.1)
check("Snap moves a part onto the grid", b.Position == Vector3.new(4, 8, 4))
check("Snap is one step to undo", recordings[3] == "begin Snap" and recordings[4] == "finish Snap! Commit")

for _, p in { a, b, c } do
	p:Destroy()
end
print(if failed == 0 then "all passed" else `{failed} failed`)
