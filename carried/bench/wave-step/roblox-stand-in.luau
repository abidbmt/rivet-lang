-- A stand-in for the Roblox names stage 1's game uses (sketch/stages/1-wave-step/step.rivet), so that
-- its Luau runs on Luau's command-line tool. It is the control flow frame's stand-in
-- (sketch/04-flow/frame/slice/luau/roblox.luau), cut to what this game calls, with the game's
-- services reached through `game:GetService` and Roblox's `Random` in place of the frame's `rand`.
-- On Roblox a Vector3 is Luau's `vector` (release 650, platform/log.md): here `Vector3.new` makes a
-- `vector`, and `.X` and `.Z` read as on Roblox. A signal calls its handlers at once when fired, and
-- an error in one is printed and the signal goes on, as Roblox prints it and fires the next time. The
-- remote's `FireAllClients` prints what it sends. `time()` is the round's clock, which play.luau
-- moves. `Random.new(seed):NextInteger(a, b)` is a fixed sequence for each seed, so every run is the
-- same; it is not Roblox's sequence.
local Vector3 = { new = function(x, y, z) return vector.create(x, y, z) end }

local Signal = {}
Signal.__index = Signal
local function newSignal() return setmetatable({ handlers = {} }, Signal) end
function Signal:Connect(f) table.insert(self.handlers, f) end
function Signal:Fire(...)
	for _, f in self.handlers do
		local ok, e = pcall(f, ...)
		if not ok then print("  error: " .. tostring(e)) end
	end
end

local over = false
-- [P] Branch P of how a game reaches a child (sketch/stages/2-wave-round/child/p/): a stand-in instance
-- answers FindFirstChild, WaitForChild, IsA and GetFullName, reading its children from its own keys, as
-- Roblox reads them from the tree. Each class's class above it, as Roblox's API dump 0.749 has it.
local _p_above = {
	Part = "FormFactorPart", FormFactorPart = "BasePart", MeshPart = "TriangleMeshPart", TriangleMeshPart = "BasePart",
	BasePart = "PVInstance", Model = "PVInstance", PVInstance = "Instance", Folder = "Instance",
	RemoteEvent = "BaseRemoteEvent", BaseRemoteEvent = "Instance", Sound = "Instance", Humanoid = "Instance",
	ModuleScript = "LuaSourceContainer", Script = "BaseScript", BaseScript = "LuaSourceContainer",
	LuaSourceContainer = "Instance", IntValue = "ValueBase", NumberValue = "ValueBase", StringValue = "ValueBase",
	ValueBase = "Instance", Attachment = "Instance",
}
local _p_methods = {}
function _p_methods.FindFirstChild(self, name)
	local c = rawget(self, name)
	if type(c) == "table" and rawget(c, "ClassName") ~= nil then return c end
	return nil
end
_p_methods.WaitForChild = _p_methods.FindFirstChild
function _p_methods.IsA(self, class)
	local k = rawget(self, "ClassName")
	while k ~= nil do
		if k == class then return true end
		k = _p_above[k]
	end
	return false
end
function _p_methods.GetFullName(self) return rawget(self, "_p_full") or "?" end
local function _p_instance(class, full, t)
	t = t or {}
	rawset(t, "ClassName", class)
	rawset(t, "_p_full", full)
	return setmetatable(t, { __index = _p_methods })
end

local services = {
	RunService = { Heartbeat = newSignal() },
	ReplicatedStorage = { Remotes = { Message = {
		FireAllClients = function(_, text)
			print("  to all: " .. text)
			if string.sub(text, 1, 8) == "The base" then over = true end
		end,
	} } },
}
_p_instance("ReplicatedStorage", "ReplicatedStorage", services.ReplicatedStorage)
_p_instance("Folder", "ReplicatedStorage.Remotes", services.ReplicatedStorage.Remotes)
_p_instance("RemoteEvent", "ReplicatedStorage.Remotes.Message", services.ReplicatedStorage.Remotes.Message)
local game = { GetService = function(_, name) return services[name] end }

local clock = 0
local function time() return clock end

local Random = {}
Random.__index = Random
function Random.new(seed) return setmetatable({ seed = seed }, Random) end
function Random:NextInteger(a, b)
	self.seed = (self.seed * 1103515245 + 12345) % 2147483648
	return a + self.seed * (b - a + 1) // 2147483648
end
