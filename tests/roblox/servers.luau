-- A stand-in server for one copy of a program: its own Players, with test
-- players that are tables, and its own Instance, whose RemoteEvents the test
-- fires itself. Other Instances are real, behind a table that turns test
-- players back into a real Folder wherever one is set as a Parent.
local RealInstance = Instance
local proxies = setmetatable({}, { __mode = "k" })
local function unwrap(v)
	if type(v) == "table" then
		return proxies[v] or v.root or v
	end
	return v
end
local function wrap(inst, fakes)
	local proxy = setmetatable({}, {
		__index = function(_, k)
			if fakes and fakes[k] ~= nil then
				return fakes[k]
			end
			local v = inst[k]
			if type(v) == "function" then
				return function(_, ...)
					local args = table.pack(...)
					for i = 1, args.n do
						args[i] = unwrap(args[i])
					end
					return v(inst, table.unpack(args, 1, args.n))
				end
			end
			return v
		end,
		__newindex = function(_, k, v)
			inst[k] = unwrap(v)
		end,
	})
	proxies[proxy] = inst
	return proxy
end

local function server()
	local added, removing, players, closers, remotes, notices = {}, {}, {}, {}, {}, {}
	local Players = {
		PlayerAdded = { Connect = function(_, f) table.insert(added, f) end },
		PlayerRemoving = { Connect = function(_, f) table.insert(removing, f) end },
		GetPlayers = function() return table.clone(players) end,
		GetPlayerByUserId = function(_, id)
			for _, p in players do
				if p.UserId == id then
					return p
				end
			end
			return nil
		end,
		GetPlayerFromCharacter = function(_, body)
			for _, p in players do
				if p.Character == body then
					return p
				end
			end
			return nil
		end,
	}
	-- A check may stand in for a service: `s.services[name]`.
	local s = { services = {} }
	s.game = setmetatable({
		GetService = function(_, name)
			if name == "Players" then
				return Players
			end
			if s.services[name] ~= nil then
				return s.services[name]
			end
			return real:GetService(name)
		end,
		BindToClose = function(_, f) table.insert(closers, f) end,
		-- No script can fire Roblox's restart notice; `s.notice` stands in.
		ServerRestartScheduled = { Connect = function(_, f) table.insert(notices, f) end },
	}, { __index = function(_, k) return real[k] end })
	s.Instance = {
		new = function(class)
			if class ~= "RemoteEvent" then
				-- A check may stand in for some of an Instance's events, which
				-- a script can't fire: `fakes_for(class, inst)` gives them.
				local inst = RealInstance.new(class)
				return wrap(inst, s.fakes_for and s.fakes_for(class, inst))
			end
			local r = { handlers = {}, sent = {} }
			r.OnServerEvent = { Connect = function(_, f) table.insert(r.handlers, f) end }
			function r.FireClient(_, p, ...)
				table.insert(r.sent, { p, ... })
			end
			function r.FireAllClients(_, ...)
				table.insert(r.sent, { false, ... })
			end
			table.insert(remotes, r)
			return r
		end,
	}
	function s.player(id, name)
		local root = RealInstance.new("Folder")
		root.Name = name
		local p = { UserId = id, Name = name, DisplayName = name, Parent = nil, Character = nil, root = root }
		function p.FindFirstChild(_, n)
			return root:FindFirstChild(n)
		end
		return p
	end
	function s.join(p)
		p.Parent = Players
		table.insert(players, p)
		for _, f in added do
			task.spawn(f, p)
		end
	end
	function s.leave(p)
		table.remove(players, table.find(players, p))
		for _, f in removing do
			f(p)
		end
		p.Parent = nil
	end
	function s.notice(at, source, attributes)
		for _, f in notices do
			f(at, source, attributes)
		end
	end
	function s.close()
		for _, f in closers do
			f()
		end
	end
	function s.remotes()
		return remotes
	end
	-- A client calls a server remote.
	function s.fire(name, p, ...)
		for _, r in remotes do
			if r.Name == name then
				for _, f in r.handlers do
					f(p, ...)
				end
			end
		end
	end
	-- Every table a client remote named `name` sent to p, merged in order:
	-- what a client copy holds after hearing them all.
	function s.merged(name, p)
		local out = {}
		for _, r in remotes do
			if r.Name == name then
				for _, sent in r.sent do
					if sent[1] == p and type(sent[2]) == "table" then
						for k, v in sent[2] do
							out[k] = v
						end
					end
				end
			end
		end
		return out
	end
	-- The last text a client remote named `name` sent to p.
	function s.last(name, p)
		for _, r in remotes do
			if r.Name == name then
				for i = #r.sent, 1, -1 do
					if r.sent[i][1] == p then
						return r.sent[i][2]
					end
				end
			end
		end
		return nil
	end
	return s
end
