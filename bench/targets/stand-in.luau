-- STAND-IN, off Roblox only. Luau's own vector stands in for Roblox's Vector3, which is that vector
-- type on Roblox, and Roblox's profiler marks, which some libraries call, do nothing.
local Vector3 = { new = vector.create }
local debug = setmetatable({ profilebegin = function(_: string) end, profileend = function() end }, { __index = debug })
-- roblox-ts's RuntimeLib asks RunService whether the game runs, and on what side.
local game = { GetService = function(_, _name: string) return { IsRunning = function() return false end, IsClient = function() return false end, IsStudio = function() return false end, IsServer = function() return true end } end, IsLoaded = function() return true end }
-- roblox-ts's RuntimeLib keeps itself in _G, which the Luau command line freezes.
local _G = setmetatable({}, { __index = _G })
-- Roblox calls its Vector3 "Vector3", where Luau's command line says "vector".
local typeof = function(value: any): string
	local kind = typeof(value)
	return if kind == "vector" then "Vector3" else kind
end
-- Some serializers build a table of axis-aligned CFrames as they load; no job here sends one.
local CFrame = {
	Angles = function(x: number, y: number, z: number)
		return setmetatable({ x, y, z }, { __index = { ToOrientation = function(self) return self[1], self[2], self[3] end } })
	end,
}
-- Some serializers list Roblox's enums as they load; no job here sends one.
local Enum = { GetEnums = function() return {} end }
-- Some libraries keep task.spawn as they load; a spawned thread runs at once.
local task = {
	spawn = function(f, ...)
		local thread = if type(f) == "thread" then f else coroutine.create(f)
		coroutine.resume(thread, ...)
		return thread
	end,
}
-- Anvil's threads warn when a handler runs long, as Roblox's warn does; here it says nothing.
local function warn(...) end
