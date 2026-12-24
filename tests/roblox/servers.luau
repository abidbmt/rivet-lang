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

-- Each remote's values as the program packs them: its server's packing and
-- checked reading, and its client's.
-- An `@latest` remote's next number, by its name: a check numbers what it
-- sends, as the server does.
local wire_pack, wire_checked, wire_unpack, wire_latest = {}, {}, {}, {}
{{WIRE}}
-- The values a remote named `name` is given, as they go over the wire.
local function wire_in(name, ...)
	local pack = wire_pack[name]
	if select("#", ...) == 0 then
		return ...
	elseif pack == nil and (wire_checked[name] or wire_unpack[name]) then
		error(`nothing in the program packs {name}'s values: pack them by hand and use fire_raw`, 2)
	elseif pack == nil then
		return ...
	end
	local ok, b, x = pcall(pack, ...)
	if not ok then
		error(`the check sends {name} a value it can't pack: {b}`, 2)
	end
	if wire_latest[name] then
		wire_latest[name] = (wire_latest[name] + 1) % 65536
		buffer.writeu16(b, 0, wire_latest[name])
	end
	return b, x
end
-- What goes over the wire for a remote named `name`, as its values again.
local function wire_out(name, ...)
	if select("#", ...) == 0 then
		return ...
	end
	-- An `@latest` remote's RemoteEvent carries the same values.
	name = string.gsub(name, "!$", "")
	if wire_unpack[name] then
		return wire_unpack[name](...)
	elseif wire_checked[name] then
		local got = table.pack(wire_checked[name](...))
		return table.unpack(got, 2, got.n)
	end
	return ...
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
			if class ~= "RemoteEvent" and class ~= "UnreliableRemoteEvent" then
				-- A check may stand in for some of an Instance's events, which
				-- a script can't fire: `fakes_for(class, inst)` gives them.
				local inst = RealInstance.new(class)
				return wrap(inst, s.fakes_for and s.fakes_for(class, inst))
			end
			local r = { handlers = {}, sent = {}, unreliable = class == "UnreliableRemoteEvent" }
			r.OnServerEvent = { Connect = function(_, f) table.insert(r.handlers, f) end }
			-- What a client remote sends is kept as its values, and given as
			-- sent to `s.on_fire`, when a check sets it.
			function r.FireClient(_, p, ...)
				table.insert(r.sent, { p, wire_out(r.Name, ...) })
				if s.on_fire then
					s.on_fire(r, p, ...)
				end
			end
			function r.FireAllClients(_, ...)
				table.insert(r.sent, { false, wire_out(r.Name, ...) })
				if s.on_fire then
					s.on_fire(r, false, ...)
				end
			end
			table.insert(remotes, r)
			return r
		end,
	}
	function s.player(id, name)
		local root = RealInstance.new("Folder")
		root.Name = name
		-- Loaded already, so `on Players.entered` runs as it joins.
		local p = {
			UserId = id,
			Name = name,
			DisplayName = name,
			Parent = nil,
			Character = nil,
			Presence = Enum.PlayerPresence.Connected,
			root = root,
			gone = {},
		}
		function p.FindFirstChild(_, n)
			return root:FindFirstChild(n)
		end
		-- Rivet lets a player go when their save can't be had; the check
		-- calls `leave` itself.
		function p.Kick(self, why)
			self.kicked = why
		end
		p.Destroying = {
			Connect = function(_, f)
				p.gone[f] = true
				return { Disconnect = function() p.gone[f] = nil end }
			end,
		}
		-- A character's coming and going, which `Players.spawned` and
		-- `player.life` hear; a check sets `Character` before `join`, or
		-- fires them itself.
		local function signal()
			local heard = {}
			return {
				Connect = function(_, f)
					heard[f] = true
					return { Disconnect = function() heard[f] = nil end }
				end,
				fire = function(...)
					for f in table.clone(heard) do
						task.spawn(f, ...)
					end
				end,
			}
		end
		p.CharacterAdded = signal()
		p.CharacterRemoving = signal()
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
		-- Roblox destroys a Player 5 seconds after PlayerRemoving's handlers
		-- run; here at the end of this moment, as a deferred signal fires.
		for f in table.clone(p.gone) do
			task.defer(f)
		end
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
	-- A client calls a server remote, with its values packed as a client
	-- packs them.
	function s.fire(name, p, ...)
		s.fire_raw(name, p, wire_in(name, ...))
	end
	-- What a cheat's client may send instead.
	function s.fire_raw(name, p, ...)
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
