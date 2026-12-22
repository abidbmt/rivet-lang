-- The world the hits benches share: bodies, test players, the frame's cost, and the output lines.
-- Bodies are Roblox's own R15 characters (Players:CreateHumanoidModelFromDescription), moved by
-- code, since a Luau execution task runs no physics. Everything is built high above the test
-- place's own parts, at y = 500.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local world = {}
world.Y = 500

local template: Model? = nil
local made = 0

-- A body standing with its feet at `feet` (a point on the ground under its root).
function world.body(feet: Vector3): Model
	if template == nil then
		local model = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = part.Name == "HumanoidRootPart"
			end
		end
		template = model
	end
	made += 1
	local model = (template :: Model):Clone()
	model.Name = `Body{made}`
	model.Parent = workspace
	world.stand(model, feet)
	return model
end

-- How far a body's root is above its feet.
function world.lift(model: Model): number
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	return humanoid.HipHeight + root.Size.Y / 2
end

function world.stand(model: Model, feet: Vector3, facing: Vector3?)
	local at = feet + Vector3.new(0, world.lift(model), 0)
	if facing then
		model:PivotTo(CFrame.lookAt(at, at + facing))
	else
		model:PivotTo(CFrame.new(at))
	end
end

-- An anchored part that is only an area: nothing collides with it. Queries find it, as Roblox's
-- own default has it, unless `rays_pass`.
function world.area(cframe: CFrame, size: Vector3, name: string?, rays_pass: boolean?): Part
	local part = Instance.new("Part")
	part.Name = name or "Area"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = not rays_pass
	part.CanTouch = true
	part.Size = size
	part.CFrame = cframe
	part.Transparency = 0.5
	part.Parent = workspace
	return part
end

-- A solid part: a wall, a floor.
function world.solid(cframe: CFrame, size: Vector3, name: string?): Part
	local part = Instance.new("Part")
	part.Name = name or "Solid"
	part.Anchored = true
	part.Size = size
	part.CFrame = cframe
	part.Parent = workspace
	return part
end

-- Test players for code that tracks players alone: a Players with GetPlayers and
-- GetPlayerFromCharacter, and players that have a Character and can play.
local list = {}
local of = {}
local function signal()
	local handlers = {}
	return {
		Connect = function(_, f)
			table.insert(handlers, f)
			return {
				Connected = true,
				Disconnect = function(self)
					self.Connected = false
					local i = table.find(handlers, f)
					if i then
						table.remove(handlers, i)
					end
				end,
			}
		end,
		Once = function(self, f)
			local connection
			connection = self:Connect(function(...)
				connection:Disconnect()
				f(...)
			end)
			return connection
		end,
		Fire = function(_, ...)
			for _, f in table.clone(handlers) do
				task.spawn(f, ...)
			end
		end,
	}
end
local players = {
	ClassName = "Players",
	Name = "Players",
	LocalPlayer = nil,
	PlayerAdded = signal(),
	PlayerRemoving = signal(),
}
function players:GetPlayers()
	return table.clone(list)
end
function players:GetPlayerFromCharacter(model)
	return of[model]
end
function players:IsA(class)
	return class == "Players" or class == "Instance"
end
world.players = players

function world.player(model: Model): any
	local player = {
		ClassName = "Player",
		Name = model.Name,
		UserId = #list + 1,
		Character = model,
		CharacterAdded = signal(),
		CharacterRemoving = signal(),
		Parent = players,
		-- Loaded, with nothing in front of the game: Anvil counts a player who can play.
		Presence = Enum.PlayerPresence.Connected,
	}
	function player:IsA(class)
		return class == "Player" or class == "Instance"
	end
	function player:GetAttribute()
		return nil
	end
	table.insert(list, player)
	of[model] = player
	players.PlayerAdded:Fire(player)
	return player
end

-- A test player leaves: out of the list, PlayerRemoving fired, their character destroyed.
function world.leave(player: any)
	local i = table.find(list, player)
	if i then
		table.remove(list, i)
	end
	players.PlayerRemoving:Fire(player)
	if player.Character then
		of[player.Character] = nil
		player.Character:Destroy()
		player.Character = nil
	end
	player.Parent = nil
end

-- The Model with a Humanoid that holds a part, however deep, or nil.
function world.body_of(part: Instance?): Model?
	local model = if part then part:FindFirstAncestorOfClass("Model") else nil
	while model and not model:FindFirstChildOfClass("Humanoid") do
		model = model:FindFirstAncestorOfClass("Model")
	end
	return model
end

function world.player_of(model: Model): any
	return of[model]
end

-- Lines the merge reads: a probe's answer, or a time in µs.
function world.probe(name: string, what: string, answer: any)
	print(`probe | {name} | {what} | {answer}`)
end
function world.timed(name: string, what: string, us: number)
	print(string.format("time | %s | %s | %.4f us", name, what, us))
end

function world.median(list: { number }): number
	if #list == 0 then
		return 0
	end
	local sorted = table.clone(list)
	table.sort(sorted)
	local n = #sorted
	if n % 2 == 1 then
		return sorted[(n + 1) / 2]
	end
	return (sorted[n / 2] + sorted[n / 2 + 1]) / 2
end

function world.mean(list: { number }): number
	local sum = 0
	for _, x in list do
		sum += x
	end
	return if #list > 0 then sum / #list else 0
end

-- A frame's work, from the first Heartbeat handler to the end of the deferred threads that the
-- frame's handlers queued. Heartbeat runs the newest handler first (measured, 0.751), so `last`,
-- connected as the bench starts, runs after every library's handler, and `first`, connected again
-- at the end of each frame, before them all, even those a library connects as it runs (FastCast
-- connects one for each shot). A handler's `task.defer` runs before the defer `last` queues. A frame
-- `first` did not start (the one `world.frames` is called in) is not counted. A server frame resumes
-- the threads `wait()` woke, then `task.wait()`'s, then `task.delay`'s, then Heartbeat's handlers
-- (measured, 0.751), so a version whose work runs in a thread `wait` woke calls `world.early()` as
-- it wakes, and its frame starts there.
local marks = {
	started = nil :: number?,
	early = nil :: number?,
	frames = nil :: { number }?,
	after = nil :: (() -> ())?,
}

function world.early()
	if not marks.early then
		marks.early = os.clock()
	end
end

RunService.Heartbeat:Connect(function()
	local started = marks.started
	if started and marks.early then
		started = math.min(started, marks.early)
	end
	marks.started = nil
	marks.early = nil
	if marks.frames and started then
		local frames = marks.frames
		task.defer(function()
			table.insert(frames, (os.clock() - started) * 1e6)
			if marks.after then
				marks.after()
			end
		end)
	end
end)

-- µs of each of `count` frames, while `move` runs at the start of each.
function world.frames(count: number, move: ((number) -> ())?): { number }
	local frames = {}
	local n = 0
	local first, mover
	-- `move` runs first in each frame, before it is measured: the libraries see each move in the
	-- frame it is made.
	local function connect()
		first = RunService.Heartbeat:Connect(function()
			marks.started = os.clock()
		end)
		mover = RunService.Heartbeat:Connect(function()
			n += 1
			if move then
				move(n)
			end
		end)
	end
	connect()
	marks.after = function()
		first:Disconnect()
		mover:Disconnect()
		if #frames < count then
			connect()
		end
	end
	marks.frames = frames
	while #frames < count do
		RunService.Heartbeat:Wait()
	end
	marks.frames = nil
	marks.after = nil
	first:Disconnect()
	mover:Disconnect()
	return frames
end

function world.run(count: number, each: (number) -> ())
	local n = 0
	local done = false
	local connection
	connection = RunService.Heartbeat:Connect(function()
		n += 1
		if n > count then
			connection:Disconnect()
			done = true
			return
		end
		each(n)
	end)
	while not done do
		RunService.Heartbeat:Wait()
	end
end

return world
