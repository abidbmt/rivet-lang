-- The server's half of the questions in client.luau: what a player's side needs a server for. kit.luau stands before it.
-- The place is built on whatever lies in the private one, and the farm switches bodies off: so nobody had one once.
game:GetService("Players").CharacterAutoLoads = true
local Players, Replicated, Run = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")


local said: { [string]: { string } } = {}
local home = made("Folder", "Asked")
local go = made("RemoteFunction", "Go", home)
S.home = home
local halves: { [string]: (player: Player, ...any) -> ...any } = {}
S.halves = halves

go.OnServerInvoke = function(player: Player, what: string, ...: any)
	if what == "said" then
		local name, lines = ...
		said[name] = lines
		if S.keep then
			return S.keep(name, lines)
		end
		return true
	end
	return halves[what](player, ...)
end

-- 1. What is there when a client's program begins: things near and far, some of them far down in others.
local world = made("Folder", "AskedWorld")
for _, far in { 50, 300, 700, 1500, 4000 } do
	local part = made("Part", `At{far}`, world)
	part.Anchored, part.Position = true, Vector3.new(far, 5, 0)
end
local model, nest = made("Model", "Deep", world), nil
nest = model
for i = 1, 30 do
	nest = made("Folder", `Down{i}`, nest)
end
world.Parent = workspace

-- 2. An event that was fired before anybody listened.
local early = made("RemoteEvent", "Early", home)
Players.PlayerAdded:Connect(function(player)
	for i = 1, 3 do
		early:FireClient(player, i)
	end
end)

-- 3. Which comes first, a change or an event?
local race = made("RemoteEvent", "Race", home)
local raced = made("IntValue", "Raced", home)
halves.race = function(player, first: string, times: number)
	for i = 1, times do
		if first == "property first" then
			raced.Value = i
			race:FireClient(player, i)
		elseif first == "event first" then
			race:FireClient(player, i)
			raced.Value = i
		elseif first == "attribute first" then
			raced:SetAttribute("Now", i)
			race:FireClient(player, i)
		else
			local new = made("Folder", `New{i}`, home)
			race:FireClient(player, i, new)
			task.delay(2, new.Destroy, new)
		end
		task.wait(0.05)
	end
	return true
end

-- 4. How long calls take, and how far that differs.
local ticks = made("RemoteEvent", "Ticks", home)
halves.ticks = function(player, times: number)
	for i = 1, times do
		ticks:FireClient(player, i, workspace:GetServerTimeNow(), i % 3)
		Run.Heartbeat:Wait()
	end
	return true
end
halves.back = function(_, sent: number)
	return sent, workspace:GetServerTimeNow()
end

-- 5. What a value becomes on its way.
halves.took = function(_, ...)
	local out = {}
	for i = 1, select("#", ...) do
		out[i] = shown((select(i, ...)))
	end
	return `{select("#", ...)}: {table.concat(out, " | ")}`
end
halves.echo = function(_, ...)
	return ...
end

-- 6. A handler that stops with an error.
halves.stops = function(_, how: string)
	if how == "a string" then
		error("no such pet")
	elseif how == "level 0" then
		error("no such pet", 0)
	elseif how == "a table" then
		error({ code = 7 })
	elseif how == "nil" then
		error(nil)
	elseif how == "an index" then
		return (nil :: any).Name
	elseif how == "waits" then
		task.wait(0.2)
		error("no such pet, later", 0)
	end
	return how
end
local ask = made("RemoteFunction", "Ask", home)
halves.asks = function(player, how: string)
	return shown({ pcall(ask.InvokeClient, ask, player, how) })
end

-- 7. Things that the server takes away, moves and changes.
local stage = made("Folder", "Stage", workspace)
halves.things = function()
	local model = made("Model", "Gone", nil)
	local part = made("Part", "Inside", model)
	part.Anchored = true
	made("Attachment", "Deepest", part)
	model.Parent = stage
	local moves = made("Part", "Moves", nil)
	moves.Anchored = true
	moves.Parent = stage
	local value = made("IntValue", "Mine", stage)
	value.Value = 1
	made("Folder", "Other", stage)
	return true
end
halves.takes = function(_, what: string)
	local s: any = stage
	if what == "destroy" then
		s.Gone:Destroy()
	elseif what == "away" then
		s.Moves.Parent = game:GetService("ServerStorage")
	elseif what == "back" then
		(game:GetService("ServerStorage") :: any).Moves.Parent = stage
	elseif what == "other" then
		s.Moves.Parent = s.Other
	elseif what == "same" then
		s.Mine.Value = 1
	elseif what == "changes" then
		s.Mine.Value = 2
	elseif what == "there and back" then
		s.Mine.Value = 9
		s.Mine.Value = 2
	elseif what == "many" then
		for i = 10, 20 do
			s.Mine.Value = i
		end
	end
	return true
end

-- 8. The character moves on its player's side: what does the server see, and when?
halves.walked = function(player, seconds: number)
	local root = (player.Character :: any).HumanoidRootPart
	local rows, last, frames, changed = {}, root.Position, 0, 0
	local connection = root:GetPropertyChangedSignal("Position"):Connect(function()
		changed += 1
	end)
	local start = os.clock()
	while os.clock() - start < seconds do
		Run.Heartbeat:Wait()
		frames += 1
		if root.Position ~= last then
			last = root.Position
			table.insert(rows, { workspace:GetServerTimeNow(), last.X, last.Y, last.Z })
		end
	end
	connection:Disconnect()
	return frames, changed, rows
end

-- 9. A death and what comes after, as the server hears it.
halves.dies = function(player)
	local lines, start = {}, os.clock()
	local function heard(what: string)
		table.insert(lines, `{string.format("%.1f", os.clock() - start)} {what}`)
	end
	local kept = {
		player.CharacterRemoving:Connect(function(c)
			heard(`CharacterRemoving, Character {if player.Character == c then "still set" else shown(player.Character)}, Parent {shown(c.Parent)}`)
		end),
		player.CharacterAdded:Connect(function(c)
			heard(`CharacterAdded, Character {if player.Character == c then "set" else shown(player.Character)}, Parent {shown(c.Parent)}, root {shown(c:FindFirstChild("HumanoidRootPart"))}, humanoid {shown(c:FindFirstChildOfClass("Humanoid"))}`)
		end),
		player.CharacterAppearanceLoaded:Connect(function()
			heard("CharacterAppearanceLoaded")
		end),
	}
	local human = (player.Character :: any):FindFirstChildOfClass("Humanoid")
	human.Died:Connect(function()
		heard(`Died, health {human.Health}, state {tostring(human:GetState())}`)
	end)
	human.Health = 0
	task.wait(Players.RespawnTime + 2)
	for _, one in kept do
		one:Disconnect()
	end
	return lines
end
halves.spawns = function(player)
	local before = player.Character
	local start = os.clock()
	player:LoadCharacterAsync()
	return `LoadCharacterAsync came back after {string.format("%.1f", os.clock() - start)} s, another character: {player.Character ~= before}, old one's Parent {shown(before and before.Parent)}`
end

-- 10. A part that falls, moved by the player's side.
halves.falls = function(player, high: number)
	local part = made("Part", "Falls", nil)
	part.Size, part.CanCollide, part.Position = Vector3.new(2, 2, 2), false, Vector3.new(0, high, 40)
	part.Parent = stage
	local ok, why = pcall(function()
		part:SetNetworkOwner(player)
	end)
	return part, ok, why
end

-- 11. What a class has when it is new, and what a service says, on this side.
halves.new = function(_, class: string, names: { string })
	local ok, one = pcall(Instance.new, class)
	if not ok then
		return nil, one
	end
	return S.read(one, names)
end
halves.service = function(player, name: string, names: { string })
	local one = if name == "LocalPlayer" then player elseif name == "Humanoid" then (player.Character :: any):FindFirstChildOfClass("Humanoid") else game:GetService(name)
	return S.read(one, names)
end
-- 12. A prompt near by, and one behind a wall.
local pressed = {}
halves.prompts = function(player)
	local at = (player.Character :: any).HumanoidRootPart.Position
	for i, one in { { "Near", Vector3.new(6, 0, 0) }, { "Walled", Vector3.new(-6, 0, 0) }, { "Far", Vector3.new(0, 0, 60) } } do
		local part = made("Part", one[1], nil)
		part.Anchored, part.Size, part.Position, part.CanCollide = true, Vector3.one, at + one[2], false
		local prompt = made("ProximityPrompt", "Prompt", part)
		prompt.HoldDuration, prompt.ActionText = if i == 1 then 0.5 else 0, one[1]
		for _, name in { "Triggered", "TriggerEnded", "PromptButtonHoldBegan", "PromptButtonHoldEnded" } do
			prompt[name]:Connect(function()
				table.insert(pressed, `{one[1]} {name}`)
			end)
		end
		part.Parent = stage
	end
	local wall = made("Part", "Wall", nil)
	wall.Anchored, wall.Size, wall.Position = true, Vector3.new(1, 12, 12), at + Vector3.new(-3, 0, 0)
	wall.Parent = stage
	return true
end
halves.pressed = function()
	local out = pressed
	pressed = {}
	return out
end

-- 14. What hangs together: a car of four parts whose body stands still.
halves.weld = function(_, how: string)
	local car: any = stage:FindFirstChild("Car")
	if how == "build" then
		car = made("Model", "Car", nil)
		for i, one in { { "Body", 0, 0 }, { "Wheel", 4, 0 }, { "Door", 0, 3 }, { "Arm", -4, 0 } } do
			local part = made("Part", one[1], car)
			part.Size, part.CanCollide, part.Anchored = Vector3.new(2, 1, 1), false, i == 1
			part.CFrame = CFrame.new(20 + one[2] :: number, 40, one[3] :: number)
		end
		car.PrimaryPart = car.Body
		local constraint = made("WeldConstraint", "Constraint", nil)
		constraint.Part0, constraint.Part1, constraint.Parent = car.Body, car.Wheel, car.Body
		local weld = made("Weld", "Holds", nil)
		weld.C0, weld.Part0, weld.Part1, weld.Parent = CFrame.new(0, 0, 3), car.Body, car.Door, car.Body
		local motor = made("Motor6D", "Swings", nil)
		motor.C0, motor.Part0, motor.Part1, motor.Parent = CFrame.new(-4, 0, 0), car.Body, car.Arm, car.Body
		car.Parent = stage
	elseif how == "body CFrame" then
		car.Body.CFrame += Vector3.new(10, 0, 0)
	elseif how == "body turned" then
		car.Body.CFrame *= CFrame.Angles(0, math.pi / 2, 0)
	elseif how == "pivot" then
		car:PivotTo(CFrame.new(20, 45, 0))
	elseif how == "wheel moved" then
		car.Wheel.CFrame += Vector3.new(0, 2, 0)
	elseif how == "door C0" then
		car.Body.Holds.C0 = CFrame.new(0, 2, 3)
	elseif how == "arm Transform" then
		car.Body.Swings.Transform = CFrame.new(0, 1, 0)
	elseif how == "body PivotTo and back" then
		local was = car:GetPivot()
		car:PivotTo(was + Vector3.new(0, 30, 0))
		car:PivotTo(was)
	elseif how == "BulkMoveTo" then
		workspace:BulkMoveTo({ car.Body }, { car.Body.CFrame + Vector3.new(0, 0, 7) })
	end
	local out = {}
	for _, name in { "Body", "Wheel", "Door", "Arm" } do
		local p = car[name].Position
		table.insert(out, string.format("%s %.3f %.3f %.3f", string.lower(name), p.X, p.Y, p.Z))
	end
	return table.concat(out, ", ")
end

-- 15. Things that the server makes near and far while streaming is on.
halves.comes = function(_, at: Vector3)
	for _, far in { 30, 400, 1500, 4000 } do
		for _, mode in { "Default", "Atomic", "Persistent" } do
			local model_ = made("Model", `{mode}{far}`, nil)
			model_.ModelStreamingMode = (Enum.ModelStreamingMode :: any)[mode]
			for i = 1, 3 do
				local part = made("Part", `P{i}`, model_)
				part.Anchored, part.Position = true, at + Vector3.new(far, 5 * i, 0)
			end
			model_.Parent = stage
		end
	end
	return true
end
halves.goes = function(_, at: Vector3)
	for _, mode in { "Default", "Atomic", "Persistent" } do
		(stage :: any)[`{mode}30`]:PivotTo(CFrame.new(at + Vector3.new(6000, 5, 0)))
	end
	return true
end

-- 13. A player leaves: who hears it in which order, what is still there, and what still arrives.
local last = made("RemoteEvent", "Last", home)
local count, arrived_after = 0, 0
local left = false
last.OnServerEvent:Connect(function(_, n)
	if left then
		arrived_after += 1
	else
		count = n
	end
end)
local leaving = {}
for i = 1, 3 do
	Players.PlayerRemoving:Connect(function(player)
		local there = table.find(Players:GetPlayers(), player) ~= nil
		table.insert(leaving, `handler {i}: in GetPlayers {there}, Parent {shown(player.Parent)}, Character {shown(player.Character)}, calls heard {count > 0}`)
	end)
end
Players.PlayerRemoving:Connect(function(player)
	table.insert(leaving, "handler 4")
	left = true
	task.wait(1)
	table.insert(leaving, `after a second: Parent {shown(player.Parent)}, Character {shown(player.Character)}, calls that came after {arrived_after}`)
	if S.keep then
		S.keep("leaving", leaving)
	end
end)
Players.ChildRemoved:Connect(function(child)
	if child:IsA("Player") then
		table.insert(leaving, `ChildRemoved: in GetPlayers {table.find(Players:GetPlayers(), child) ~= nil}`)
	end
end)

home.Parent = Replicated

