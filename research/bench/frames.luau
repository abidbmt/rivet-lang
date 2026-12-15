-- STAND-IN for Roblox's physics step, in a Luau execution task, for research/bench's hits
-- benches (hits.sh). A Luau execution task runs no physics: PreSimulation, PostSimulation and
-- Stepped never fire there, while Heartbeat does (measured on Roblox 0.751.0.7511587,
-- 2026-12-15). A live server fires PostSimulation once a frame just before Heartbeat ("Following
-- this phase, the engine triggers the Heartbeat event", Roblox's RunService page). Several
-- libraries step on those three, so in the mounts bundle.py's `--game` names, `game:GetService`
-- asks `__bench_game`: its RunService gives Heartbeat for the three, and for RenderStepped, which
-- fires only on a client, for a client's library whose hits the bench checks on the server; and
-- everything else is Roblox's own. Its Players is Roblox's, or, while the bench sets `__bench_players`, the bench's
-- test players, for code that tracks players alone. `game` itself stays Roblox's
-- (`x:IsDescendantOf(game)` must get the real one).
__bench_game = (function(real)
	local run = real:GetService("RunService")
	local function bound(object, key)
		local value = object[key]
		if type(value) == "function" then
			return function(_, ...)
				return value(object, ...)
			end
		end
		return value
	end
	local stepped = {
		Connect = function(_, f)
			return run.Heartbeat:Connect(function(dt)
				f(os.clock(), dt)
			end)
		end,
		Once = function(_, f)
			return run.Heartbeat:Once(function(dt)
				f(os.clock(), dt)
			end)
		end,
		Wait = function()
			local dt = run.Heartbeat:Wait()
			return os.clock(), dt
		end,
	}
	local service = setmetatable({}, {
		__index = function(_, key)
			if key == "PreSimulation" or key == "PostSimulation" or key == "RenderStepped" then
				return run.Heartbeat
			elseif key == "Stepped" then
				return stepped
			end
			return bound(run, key)
		end,
	})
	local function get(_, name)
		if name == "RunService" then
			return service
		elseif name == "Players" and __bench_players then
			return __bench_players
		end
		return real:GetService(name)
	end
	return setmetatable({}, {
		__index = function(_, key)
			if key == "GetService" or key == "FindService" then
				return get
			elseif key == "Players" and __bench_players then
				return __bench_players
			end
			return bound(real, key)
		end,
	})
end)(game)
