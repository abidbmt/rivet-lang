--!optimize 2
--!nocheck
-- Each player's side of a test, beside the stand-in server (`server.luau`):
-- the client's program, run for each player who joins, in a world of their
-- own, with a network between the two.
--
-- A player's world is made from what the server sends, as Roblox makes it:
-- each frame, what changed in the services Roblox replicates goes to every
-- side, and one who joins late gets all of it as it is then. Nothing else
-- crosses: a table is copied, an Instance becomes the other side's own copy
-- or nil, a function is nil, and what a client changes stays with it. Code
-- that reaches an Instance of another side stops the test (`server.luau`).
--
-- The network has a delay each way of half the ping, and up to a fifth of the
-- ping more (jitter). What is lost is sent again, unless it went by an
-- UnreliableRemoteEvent. With a pause, the line stops now and then. Remote calls keep the order they were sent in, over
-- every RemoteEvent together, but a call and a change to an Instance may
-- arrive either way round; unreliable calls may pass each other and be lost.
-- Roblox's page on remotes says so (read 2026-12-24:
-- https://create.roblox.com/docs/scripting/events/remote). The numbers come
-- from seeds of this file, never from `math.random`, so a run is the same
-- every time, and the server's numbers are what they are with no side on.
--
-- What Roblox doesn't say, and this file had to choose, is listed in
-- `questions.md` beside it, to be asked of a real client.

return function(S, options)
	local I = S.inside
	local FRAME, server, rec, methods = I.FRAME, I.server, I.rec, I.methods
	local make, set, set_parent, event, fire, gap = I.make, I.set, I.set_parent, I.event, I.fire, I.gap
	local run_deferred = I.run_deferred
	I.own_sources[debug.info(1, "s")] = true

	local ping, loss, pause = options.ping, options.loss, options.pause
	local perfect = ping == 0 and loss == 0 and pause == 0
	local jitter = ping / 5

	-- The services Roblox shows a client, with what is in them.
	local SHOWN = {
		"Workspace", "Players", "Lighting", "ReplicatedFirst", "ReplicatedStorage", "StarterGui",
		"StarterPack", "StarterPlayer", "Teams", "SoundService",
	}
	if I.class("ProximityPromptService") ~= nil then
		methods.GetService(S.game, "ProximityPromptService")
		table.insert(SHOWN, "ProximityPromptService")
	end

	local sides = {} -- each player's side that runs, in the order they joined
	local side_of = {} -- by the test player
	local joined, without = 0, 0
	local notes = {}

	-----------------------------------------------------------------------
	-- The network
	-----------------------------------------------------------------------

	local seeds = 0
	-- Numbers from 0 to 1, the same every run (Lehmer's generator).
	local function numbers(seed: number?)
		if seed == nil then
			seeds += 1
		end
		local state = ((seed or seeds) * 7368787) % 2147483647
		return function(): number
			state = state * 16807 % 2147483647
			return state / 2147483647
		end
	end

	-- A player's line stops now and then, as a home's Wi-Fi does: for `pause`
	-- seconds nothing arrives on either end, and then all of it at once. The
	-- first time comes in the first five seconds, and from one to the next it
	-- is 5 to 15 seconds, for each player others. Gives when what would arrive
	-- at `at` does, and how many times it had stopped by then.
	local function line(player: number)
		local next = numbers(1000 + player)
		local stops = { I.frame() + math.ceil((1 + next() * 4) / FRAME) }
		return function(at: number): (number, number)
			if pause == 0 then
				return at, 0
			end
			while stops[#stops] <= at do
				table.insert(stops, stops[#stops] + math.ceil((5 + next() * 10) / FRAME))
			end
			for n = #stops - 1, 1, -1 do
				if at >= stops[n] then
					return math.max(at, stops[n] + math.ceil(pause / FRAME)), n
				end
			end
			return at, 0
		end
	end

	-- Numbers from a text, where texts that are nearly the same give others.
	local function numbers_of(text: string)
		local h = 0
		for n = 1, #text do
			h = bit32.bxor(bit32.lrotate(h, 5), string.byte(text, n)) * 40503 % 4294967296
		end
		for _, by in { 15, 13, 16 } do
			h = bit32.bxor(h, bit32.rshift(h, by)) * 49157 % 4294967296
		end
		return numbers(h % 2147483646 + 1)
	end

	-- Any number would do. With this one the examples of `bad-connections.md`
	-- lose something worth seeing.
	local LOT = 881

	-- One way, one kind of call, on a player's line. A reliable lane keeps its
	-- order, and what goes in one frame goes together. Which messages get lost
	-- is drawn for each frame by itself, and for each remote where each goes by
	-- itself, from `$RIVET_LUCK`: that a game sends more changes nothing for the
	-- others.
	local function lane(way: string, player: number, reliable: boolean, through)
		local draws, drawn_at = {}, -1
		local function next_of(item): () -> number
			local now = I.frame()
			if drawn_at ~= now then
				drawn_at = now
				table.clear(draws)
			end
			local name = if reliable then "" else rec[item.r].props.Name
			if draws[name] == nil then
				draws[name] = numbers_of(`{way} {player} {name} {now} {(S.luck or 1) + LOT}`)
			end
			return draws[name]
		end
		return { reliable = reliable, through = through, next_of = next_of, items = {}, last = 0, sent_at = -1 }
	end

	local function send(l, item)
		local now = I.frame()
		if l.reliable and l.sent_at == now then
			item.at = l.last
			table.insert(l.items, item)
			return true
		end
		local delay = 0
		if not perfect then
			local next = l.next_of(item)
			delay = ping / 2 + next() * jitter
			while next() < loss do
				if not l.reliable then
					return false
				end
				-- Missed after a round trip, and sent again.
				delay += ping + 2 * FRAME
			end
		end
		local at = l.through(now + math.ceil(delay / FRAME - 1e-9))
		if l.reliable then
			at = math.max(at, l.last)
			l.last, l.sent_at = at, now
		end
		item.at = at
		table.insert(l.items, item)
		return true
	end

	-- What has arrived by now, in the order it did.
	local function arrived(l)
		local now, out, left = I.frame(), {}, {}
		for _, item in l.items do
			table.insert(if item.at <= now then out else left, item)
		end
		if #out > 0 then
			l.items = left
			if not l.reliable then
				for n, item in out do
					item.n = n
				end
				table.sort(out, function(a, b)
					return if a.at == b.at then a.n < b.n else a.at < b.at
				end)
			end
		end
		return out
	end

	-----------------------------------------------------------------------
	-- Values on the way
	-----------------------------------------------------------------------

	-- An Instance, a player or a remote on the way: `to` its place on the
	-- side it left. An `InstanceHandle` is one too, `handle`, which lands as
	-- a handle that finds the side's own once it is there. `new` is an
	-- Instance the server made in the frame it sent it in: a real client gets
	-- nil in its place (asked of one, 2026-12-24).
	local AWAY = {}
	local known = {} -- each of the server's Instances the sides were sent
	local calling = false -- whether what leaves is the server's call

	-- A copy of a value as it leaves, or of a buffer or table as it lands.
	-- A table goes as it goes through a BindableEvent, whose rules the page on remotes names too: a list keeps nothing
	-- else, other keys become text, and none holds itself.
	-- What comes as nil there, asked of the app on 31 December (`tests/player/`, "values"). A `TweenInfo` comes whole.
	local NOTHING = { RaycastParams = true, OverlapParams = true, RBXScriptSignal = true, RBXScriptConnection = true }
	-- A frame that stretches comes with sides of one. One whose sides lean was never asked about, and comes as it is
	-- (`questions.md`).
	local function straight(v)
		local x, y, z = v.XVector, v.YVector, v.ZVector
		if math.max(math.abs(vector.dot(x, y)), math.abs(vector.dot(y, z)), math.abs(vector.dot(z, x))) > 1e-4 then
			return v
		end
		local off = math.max(math.abs(vector.magnitude(x) - 1), math.abs(vector.magnitude(y) - 1), math.abs(vector.magnitude(z) - 1))
		return if off > 1e-4 then v:Orthonormalize() else v
	end
	local function carry(v, within: { [any]: true }?)
		local t = type(v)
		if t == "userdata" then
			if rec[v] ~= nil then
				return setmetatable({ to = v, new = calling and not known[v] }, AWAY)
			end
			return if S.typeof(v) == "CFrame" then straight(v) else nil
		elseif t ~= "table" and t ~= "buffer" and t ~= "function" and t ~= "thread" then
			return v
		elseif S.NOWHERE[S.typeof(v)] or NOTHING[S.typeof(v)] then
			return nil
		elseif S.typeof(v) == "Random" then
			gap("can't say with which numbers a Random goes on that came through a remote")
		elseif t == "table" then
			local meta = getmetatable(v)
			if meta == I.handle_meta then
				local i = if rawget(v, "find") ~= nil then v:Get() else rawget(v, "instance")
				return setmetatable({ to = i, handle = true }, AWAY)
			end
			if type(meta) == "table" and rawget(meta, "rivet_own") then
				return v -- a Color3, an enum's item: nothing changes one
			end
			local above: { [any]: true } = within or {}
			if above[v] then
				I.fail("tables cannot be cyclic")
			end
			above[v] = true
			local out = table.create(rawlen(v)) -- a hole in a list stays one, there and back
			if rawlen(v) > 0 then
				for k = 1, rawlen(v) do
					out[k] = carry(v[k], above)
				end
			else
				for k, x in v do
					out[S.key_of(k)] = carry(x, above)
				end
			end
			above[v] = nil
			return out
		elseif t == "buffer" then
			local b = buffer.create(buffer.len(v))
			buffer.copy(b, 0, v)
			return b
		elseif t == "function" or t == "thread" then
			return nil
		end
		return v
	end

	-- The value where it lands: `find` gives that side's own Instance.
	local function land(v, find)
		local t = type(v)
		if t == "table" then
			local meta = getmetatable(v)
			if meta == AWAY then
				if v.handle then
					return I.handle_of(v.to, find)
				end
				return if v.new then nil else find(v.to)
			elseif meta ~= nil then
				return v
			end
			local out = table.create(rawlen(v))
			for k, x in v do
				out[k] = land(x, find)
			end
			return out
		elseif t == "buffer" then
			return carry(v)
		end
		return v
	end

	local function carry_all(...)
		local values = table.pack(...)
		for k = 1, values.n do
			values[k] = carry(values[k])
		end
		return values
	end

	local function land_all(values, find)
		local out = table.create(values.n)
		for k = 1, values.n do
			out[k] = land(values[k], find)
		end
		return table.unpack(out, 1, values.n)
	end

	-----------------------------------------------------------------------
	-- What the server shows: its changes, a frame at a time
	-----------------------------------------------------------------------

	local dirty = {} -- what changed since the last frame, in order
	local shown = {} -- what holds them: the services shown, and each player
	-- What a test player's own fields say to every client.
	local FIELDS = { "Character", "Team", "TeamColor", "Neutral", "DisplayName", "Presence", "GameplayPaused", "FrustumStreaming" }
	table.move(S.AS_ALL, 1, #S.AS_ALL, #FIELDS + 1, FIELDS)
	local people = {} -- each player the sides know, with what they were sent

	local function on_show(i): boolean
		local p = i
		while p ~= nil do
			if shown[p] then
				return true
			end
			p = rec[p].parent
		end
		return false
	end

	-- What a side is told of an Instance: its properties as they are, those
	-- that name an Instance apart, since each side has its own.
	local function told(i, only: { [string]: boolean }?)
		local r = rec[i]
		local props, refs = {}, nil
		for key, v in r.props do
			if key == "CurrentCamera" or key == "Terrain" and r.class.name == "Workspace" then
				continue -- each side has its own
			elseif only == nil or only[key] then
				if type(v) == "userdata" and rec[v] ~= nil then
					refs = refs or {}
					table.insert(refs, { key, v })
				else
					props[key] = v
				end
			end
		end
		return props, refs
	end

	local function add(ops, i)
		-- Who plays comes by `person`, the player whose side it is as `Players.LocalPlayer`.
		if known[i] or i == rec[server.services.Workspace].props.CurrentCamera or rec[i].class.name == "Player" then
			return
		end
		known[i] = true
		local r = rec[i]
		local props, refs = told(i)
		local attrs = {}
		for name, v in r.attrs do
			attrs[name] = carry(v)
		end
		table.insert(ops, {
			kind = "new", i = i, class = r.class.name, parent = r.parent, props = props, refs = refs,
			attrs = attrs, tags = methods.GetTags(i), fixed = r.fixed,
		})
		for _, k in r.kids do
			add(ops, k)
		end
	end

	local function forget(i)
		if known[i] and not shown[i] then
			known[i] = nil
			for _, k in rec[i].kids do
				forget(k)
			end
		end
	end

	local function person(p, ops)
		local was = people[p]
		if was == nil then
			was = {}
			people[p] = was
			shown[p], known[p] = true, true
			table.insert(ops, {
				kind = "player", i = p,
				props = { Name = p.Name, DisplayName = p.DisplayName, UserId = p.UserId, LocaleId = p.LocaleId },
			})
			for name, v in rec[p].attrs do
				table.insert(ops, { kind = "attribute", i = p, name = name, value = carry(v) })
			end
			for _, k in rec[p].kids do
				if rec[k].class.name == "PlayerGui" then
					known[k] = true
					table.insert(ops, { kind = "screens", i = k, of = p })
					for _, screen in rec[k].kids do
						add(ops, screen)
					end
				else
					add(ops, k)
				end
			end
		end
	end

	local function fields(p, ops)
		local was = people[p]
		for _, key in FIELDS do
			local now = rec[p].props[key]
			if now == I.NIL then
				now = nil
			end
			if was[key] ~= now then
				was[key] = now
				table.insert(ops, { kind = "field", i = p, key = key, value = carry(now) })
			end
		end
	end

	local function touch(i, r, key: string)
		local d = r.touched
		if d == nil then
			d = {}
			r.touched = d
			table.insert(dirty, i)
		end
		if not d[key] then
			d[key] = true
			table.insert(d, key)
		end
	end

	-- What changed this frame, as every side is sent it.
	local function changes(list)
		local ops = {}
		for _, p in list do
			if people[p] == nil then
				person(p, ops)
			end
		end
		local all = dirty
		dirty = {}
		for _, i in all do
			local r = rec[i]
			local d = r.touched
			r.touched = nil
			local shows = shown[i] or (d.Parent == nil and known[i]) or on_show(i)
			if shows and not known[i] then
				-- From the highest that is new, so each has its parent.
				local top = i
				while not known[rec[top].parent] do
					top = rec[top].parent
				end
				add(ops, top)
			elseif known[i] and not shows then
				table.insert(ops, { kind = "gone", i = i, destroyed = r.locked })
				forget(i)
			elseif shows then
				local only, any = {}, false
				for _, key in ipairs(d) do
					local first = string.sub(key, 1, 1)
					if key == "Parent" then
						table.insert(ops, { kind = "move", i = i, parent = r.parent })
					elseif first == "@" then
						local name = string.sub(key, 2)
						table.insert(ops, { kind = "attribute", i = i, name = name, value = carry(r.attrs[name]) })
					elseif first == "#" then
						local tag = string.sub(key, 2)
						table.insert(ops, { kind = "tag", i = i, tag = tag, on = r.tags[tag] == true })
					elseif r.class.name ~= "Player" then -- whose own go by `FIELDS`
						only[key], any = true, true
					end
				end
				if any then
					local props, refs = told(i, only)
					table.insert(ops, { kind = "set", i = i, props = props, refs = refs })
				end
			end
		end
		for _, p in list do
			fields(p, ops)
		end
		return ops
	end

	-- Everything the server shows as it is now, for the first side, or for
	-- one who joins the others late.
	local function everything(list)
		known, people = {}, {}
		for _, i in dirty do
			rec[i].touched = nil
		end
		dirty = {}
		local ops = {}
		local standing = { server.services.Workspace.Terrain }
		for _, name in SHOWN do
			table.insert(standing, server.services[name])
		end
		for _, service in standing do
			shown[service], known[service] = true, true
			local props, refs = told(service)
			table.insert(ops, { kind = "set", i = service, props = props, refs = refs })
			for name, v in rec[service].attrs do
				table.insert(ops, { kind = "attribute", i = service, name = name, value = carry(v) })
			end
			for _, k in rec[service].kids do
				add(ops, k)
			end
		end
		for _, p in list do
			person(p, ops)
		end
		for _, p in list do
			fields(p, ops)
		end
		return ops
	end

	-----------------------------------------------------------------------
	-- A player's world
	-----------------------------------------------------------------------

	-- The side's own copy of one of the server's Instances, or nil.
	local function finder(side)
		return function(i)
			return side.twin[i]
		end
	end

	-- Sets a property that names an Instance the side may not have yet.
	local function refer(side, i, key: string, to)
		local there = side.twin[to]
		if there ~= nil then
			set(i, rec[i], key, there)
		else
			side.unmet[to] = side.unmet[to] or {}
			table.insert(side.unmet[to], { i, key })
		end
	end

	local function met(side, server_i, i)
		side.twin[server_i] = i
		side.origin[i] = server_i
		local list = side.unmet[server_i]
		if list ~= nil then
			side.unmet[server_i] = nil
			for _, u in list do
				set(u[1], rec[u[1]], u[2], i)
			end
		end
	end

	local function set_attribute(side, i, name: string, v)
		if getmetatable(v) == AWAY then
			v = I.handle_of(v.to, finder(side))
		end
		methods.SetAttribute(i, name, v)
	end

	local apply = {}
	function apply.new(side, op)
		local parent = side.twin[op.parent]
		if parent == nil or side.twin[op.i] ~= nil or rec[parent].locked and rec[parent].parent == nil then
			return
		end
		-- One that was away and comes back is the same as before, and as the server has it: what this side had set of it is
		-- gone (the app, 31 December, `tests/player/`, "things").
		local again = side.away[op.i]
		side.away[op.i] = nil
		if again ~= nil and rec[again].locked then
			again = nil
		end
		local i = again or make(op.class, nil, true)
		local r = rec[i]
		if again ~= nil then
			table.clear(r.props)
			for name in table.clone(r.attrs) do
				if op.attrs[name] == nil then
					methods.SetAttribute(i, name, nil)
				end
			end
			for _, tag in methods.GetTags(i) do
				if table.find(op.tags, tag) == nil then
					I.remove_tag(i, tag)
				end
			end
		end
		for key, v in op.props do
			r.props[key] = v
		end
		if S.stir ~= nil then
			S.stir(r)
		end
		for name, v in op.attrs do
			set_attribute(side, i, name, v)
		end
		for _, tag in op.tags do
			I.add_tag(i, tag)
		end
		r.bare, r.stands = rec[op.i].bare, rec[op.i].stands
		met(side, op.i, i)
		if op.refs then
			for _, ref in op.refs do
				refer(side, i, ref[1], ref[2])
			end
		end
		set_parent(i, parent)
		r.fixed = op.fixed
	end
	function apply.set(side, op)
		local i = side.twin[op.i]
		if i == nil then
			return
		end
		local r = rec[i]
		for key, v in op.props do
			-- As the server keeps it: worked out there already.
			if r.props[key] ~= v then
				local was = I.as_it_was(i, r, key)
				r.props[key] = v
				S.values.clear(r, key)
				if S.stir ~= nil then
			S.stir(r)
		end
				if r.near ~= nil then
					S.near.moved(r)
				end
				if S.grid.on and S.grid.told[key] and r.class.is.BasePart then
					S.grid.changed(i, r, key)
				end
				local said = if v == I.NIL then nil else v
				I.changed(i, key, was)
				if key == "MaxHealth" and I.is_a(r.class, "Humanoid") then
					fire(i, "HealthChanged", I.get(i, r, "Health"))
				elseif key == "Health" and I.is_a(r.class, "Humanoid") then
					fire(i, "HealthChanged", said)
					local died = r.signals.Died
					if said <= 0 and died ~= nil and #died["\0list"] > 0 and S.on_gap ~= nil then
						fire(i, "Died")
					elseif said <= 0 and died ~= nil and #died["\0list"] > 0 then
						side.gap = side.gap or { "runs no physics, so it can't fire `Humanoid.Died`", "" }
					end
				end
			end
		end
		if op.refs then
			for _, ref in op.refs do
				refer(side, i, ref[1], ref[2])
			end
		end
	end
	function apply.attribute(side, op)
		local i = side.twin[op.i]
		if i ~= nil then
			set_attribute(side, i, op.name, op.value)
		end
	end
	function apply.tag(side, op)
		local i = side.twin[op.i]
		if i ~= nil then
			(if op.on then I.add_tag else I.remove_tag)(i, op.tag)
		end
	end
	function apply.move(side, op)
		local i, parent = side.twin[op.i], side.twin[op.parent]
		if i ~= nil and parent ~= nil and not rec[i].locked then
			set_parent(i, parent)
		end
	end
	-- The side's copies in one of its copies, and that one itself.
	local function copies_in(side, i, list)
		table.insert(list, i)
		for _, k in rec[i].kids do
			if side.origin[k] ~= nil then
				copies_in(side, k, list)
			end
		end
		return list
	end
	-- Takes a copy away with all in it. They are listed first, as destroying it
	-- takes them out of it.
	local function drop(side, i, destroyed: boolean)
		local copies = copies_in(side, i, {})
		if destroyed then
			methods.Destroy(i)
		elseif not rec[i].locked then
			set_parent(i, nil)
		end
		for _, copy in copies do
			local server_i = side.origin[copy]
			if server_i ~= nil then
				side.twin[server_i] = nil
				side.origin[copy] = nil
				side.away[server_i] = if destroyed then nil else copy
			end
		end
	end
	function apply.gone(side, op)
		local i = side.twin[op.i]
		if i ~= nil then
			drop(side, i, op.destroyed)
		end
	end
	-- The player's own screens, which nobody else sees.
	function apply.screens(side, op)
		if op.of == side.p then
			met(side, op.i, methods.FindFirstChildOfClass(side.player, "PlayerGui"))
		end
	end
	function apply.player(side, op)
		local i = side.player
		if op.i ~= side.p then
			i = make("Player", nil, true)
		end
		for key, v in op.props do
			rec[i].props[key] = v
		end
		met(side, op.i, i)
		set_parent(i, side.services.Players)
		if i ~= side.player then
			fire(side.services.Players, "PlayerAdded", i)
		end
	end
	-- A new body brings new screens: Roblox takes away each that it copied from `StarterGui`, and each other one that resets
	-- on a spawn, and copies them again. One that says `ResetOnSpawn = false` comes once and stays. Nobody has a screen
	-- before their first body (create.roblox.com/docs, `LayerCollector.ResetOnSpawn` and `PlayerGui`, read 2026-12-30).
	local function new_screens(side)
		local gui = methods.FindFirstChildOfClass(side.player, "PlayerGui")
		if gui == nil then
			return
		end
		local function resets(i): boolean
			return not I.is_a(rec[i].class, "LayerCollector") or i.ResetOnSpawn
		end
		local again = side.copied ~= nil
		local copied = side.copied or {}
		side.copied = {}
		for _, k in if again then methods.GetChildren(gui) else {} do
			if resets(k) and (copied[k] or I.is_a(rec[k].class, "LayerCollector")) then
				methods.Destroy(k)
			end
		end
		for _, k in methods.GetChildren(side.services.StarterGui) do
			local copy = if again and not resets(k) then nil else methods.Clone(k)
			if copy ~= nil then
				side.copied[copy] = true
				set_parent(copy, gui)
			end
		end
	end
	function apply.field(side, op)
		local i = side.twin[op.i]
		if i == nil then
			return
		end
		local r = rec[i]
		local v = land(op.value, finder(side))
		if op.key == "Character" then
			local old = r.props.Character
			if old ~= nil and old ~= I.NIL then
				fire(i, "CharacterRemoving", old)
			end
			if v ~= nil then
				fire(i, "CharacterAdded", v)
			end
			set(i, r, "Character", v)
			if v ~= nil and i == side.player and side.started then
				new_screens(side)
			end
		elseif table.find(S.AS_ALL, op.key) ~= nil then
			r.props[op.key] = v -- some of them no script may set
			I.changed(i, op.key)
		else
			set(i, r, op.key, v)
		end
	end
	function apply.left(side, op)
		local i = side.twin[op.i]
		if i ~= nil then
			fire(side.services.Players, "PlayerRemoving", i)
			drop(side, i, true)
		end
	end

	-- A remote's call as the side hears it. A RemoteEvent keeps it until
	-- something listens; an UnreliableRemoteEvent drops it.
	local function hear(side, item)
		local i = side.twin[item.r]
		if i == nil then
			-- It overtook the remote itself.
			table.insert(side.early, item)
			return
		end
		local s = event(i, "OnClientEvent")
		for _, c in s["\0list"] do
			if c.Connected then
				s["\0fire"](land_all(item.values, finder(side)))
				return
			end
		end
		if item.reliable then
			s["\0held"] = s["\0held"] or {}
			table.insert(s["\0held"], table.pack(land_all(item.values, finder(side))))
		end
	end

	-----------------------------------------------------------------------
	-- What a client has that a server hasn't
	-----------------------------------------------------------------------

	-- A mouse's buttons by the names that an action's binding has for them.
	local MOUSE_KEYS = { MouseButton1 = "MouseLeftButton", MouseButton2 = "MouseRightButton", MouseButton3 = "MouseMiddleButton" }

	-- Events of Roblox's that this file fires, and those only a player at
	-- their screen causes, whom no test has.
	local DRIVEN = {}
	for _, name in {
		"MessageOut", "OnClientEvent", "PreRender", "RenderStepped", "PreAnimation", "PreSimulation", "PostSimulation",
		"Stepped", "Pressed", "Released", "StateChanged", "CharacterAdded", "CharacterRemoving",
		"InputBegan", "InputChanged", "InputEnded", "TouchTap", "TouchTapInWorld", "TouchStarted",
		"TouchMoved", "TouchEnded", "TouchLongPress", "TouchPan", "TouchPinch", "TouchRotate", "TouchSwipe",
		"JumpRequest", "LastInputTypeChanged", "GamepadConnected", "GamepadDisconnected", "TextBoxFocused",
		"TextBoxFocusReleased", "WindowFocused", "WindowFocusReleased", "MouseButton1Click",
		"MouseButton1Down", "MouseButton1Up", "MouseButton2Click", "MouseEnter", "MouseLeave", "MouseMoved",
		"MouseWheelForward", "MouseWheelBackward", "Focused", "FocusLost", 		"MenuOpened", "MenuClosed", "SelectionGained", "SelectionLost", "SelectionChanged", "Died", "PromptProductPurchaseFinished", "PromptGamePassPurchaseFinished",
	} do
		DRIVEN[name] = true
	end

	local Vector2, CFrame = S.Vector2, S.CFrame
	local Ray = S.Ray
	-- A mesh the game makes itself: where its corners are and how many faces it has, which is what Roblox refuses one by.
	-- Its limits, words and numbers were asked of a real server (0.751, 2026-12-25). A corner that no face uses counts for
	-- how wide it is, and one that is no number doesn't.
	local WIDEST, CORNERS, TRIANGLES = 2048, 60000, 20000
	local Content = I.Content

	local shapes = S.by_instance() -- what a mesh kept apart from its maker looks like
	local function shape_in(content)
		return shapes[content] or rec[content.Object].shape
	end
	local function reach_of(shape): (vector, vector)
		local x0, y0, z0, x1, y1, z1 = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
		for _, at in shape.corners do
			if at.x < x0 then x0 = at.x end
			if at.y < y0 then y0 = at.y end
			if at.z < z0 then z0 = at.z end
			if at.x > x1 then x1 = at.x end
			if at.y > y1 then y1 = at.y end
			if at.z > z1 then z1 = at.z end
		end
		if x0 > x1 or y0 > y1 or z0 > z1 then
			return vector.zero, vector.zero
		end
		return vector.create(x0, y0, z0), vector.create(x1, y1, z1)
	end
	-- An id says what it is of, as Roblox's do: a corner's first is 4294967297.
	local KINDS = {}
	for _, kind in S.Enum.MeshAttribute:GetEnumItems() do
		KINDS[kind.Value + 1] = kind.Name
	end
	local function add_to_mesh(shape, attr, value): number
		local count = (shape.counts[attr] or 0) + 1
		local id = (attr.Value + 1) * 2 ^ 32 + count
		if attr == S.Enum.MeshAttribute.Vertex then
			if count > CORNERS then
				I.fail("Vertex count above limit")
			end
			shape.corners[id] = value
		elseif attr == S.Enum.MeshAttribute.Face then
			if #value ~= 3 and #value ~= 4 then
				I.fail(`BatchAdd(Enum.MeshAttribute.Face, ...): element {count} must have 3 or 4 vertex ids, got {#value}`)
			end
			for _, corner in value do
				if shape.corners[corner] == nil then
					local kind = if type(corner) == "number" then KINDS[corner // 2 ^ 32] else nil
					I.fail(`Unexpected EditableMesh id type. Expected Vertex id, received {if kind ~= nil then `{kind} id` else "value that doesn't appear to be an id"}`)
				end
			end
			if shape.triangles + #value - 2 > TRIANGLES then
				I.fail("Triangle count above limit")
			end
			shape.triangles += #value - 2
		end
		shape.counts[attr] = count
		if attr == S.Enum.MeshAttribute.Face then
			shape.faces = shape.faces or {}
			shape.faces[id] = value
		elseif attr == S.Enum.MeshAttribute.Color then
			shape.tints = shape.tints or {}
			shape.tints[id] = value
		elseif attr == S.Enum.MeshAttribute.UV then
			shape.uvs = shape.uvs or {}
			shape.uvs[id] = value
		elseif attr == S.Enum.MeshAttribute.Normal then
			shape.ups = shape.ups or {}
			shape.ups[id] = value
		end
		return id
	end
	local function adds(attr: string)
		return function(i, value)
			return add_to_mesh(rec[i].shape, S.Enum.MeshAttribute[attr], value)
		end
	end
	local function nothing() end
	-- What `BatchAdd` calls the values of each kind, their type, what one is until it is set, and which argument it says.
	local BATCH = {
		Vertex = { "positions", "Vector3", vector.zero, -1 }, Normal = { "normals", "Vector3", vector.zero, -1 },
		UV = { "uvs", "Vector2", vector.zero, 4 }, Color = { "colors", "Color3", vector.zero, 5 }, Face = { "vertexIds" },
	} :: any
	local function tint_face(shape, face, list)
		if shape.tints ~= nil and shape.tints[list[1]] ~= nil then
			shape.face_tints = shape.face_tints or {}
			shape.face_tints[face] = list
		elseif shape.uvs ~= nil and shape.uvs[list[1]] ~= nil then
			shape.face_uvs = shape.face_uvs or {}
			shape.face_uvs[face] = list
		elseif shape.ups ~= nil and shape.ups[list[1]] ~= nil then
			shape.face_ups = shape.face_ups or {}
			shape.face_ups[face] = list
		end
	end
	local MESH = {
		AddVertex = adds("Vertex"), AddNormal = adds("Normal"), AddColor = adds("Color"), AddUV = adds("UV"),
		AddTriangle = function(i, a, b, c)
			for _, corner in { a, b, c } do
				if rec[i].shape.corners[corner] == nil then
					I.fail(`Unable to add new triangle, vertex id {corner} is invalid`)
				end
			end
			return add_to_mesh(rec[i].shape, S.Enum.MeshAttribute.Face, { a, b, c })
		end,
		-- It refuses in words of its own, and what is made before a wrong one stays (r-engine's `editable_mesh_batch`, from
		-- Studio's play mode).
		BatchAdd = function(i, ...)
			local n, attr, values, alphas = select("#", ...), ...
			if n < 2 then
				I.fail("BatchAdd: expects at least 2 arguments (attr, data)")
			elseif S.typeof(attr) ~= "EnumItem" or attr.EnumType ~= S.Enum.MeshAttribute then
				I.fail("Invalid value for enum 'MeshAttribute'")
			end
			local its = BATCH[attr.Name]
			local function refuse(why: string)
				I.fail(`BatchAdd({attr}, ...): {why}`)
			end
			if attr.Name == "Color" then
				if n ~= 3 then
					refuse("expects 2 arguments (colors, alphas)")
				elseif type(values) ~= "table" or type(alphas) ~= "table" then
					refuse(`{if type(values) ~= "table" then "colors" else "alphas"} must be an array`)
				elseif #values ~= #alphas then
					refuse("colors and alphas arrays must be the same length")
				end
			elseif n ~= 2 then
				refuse(`expects 1 argument ({its[1]})`)
			elseif type(values) ~= "table" then
				refuse(`{its[1]} must be {if attr.Name == "Face" then "a 2D array" else "an array"}`)
			end
			local ids = table.create(#values)
			if attr.Name == "Face" then
				for k, value in ipairs(values) do
					if type(value) ~= "table" then
						refuse(`element {k} must be an array of 3 or 4 vertex ids`)
					elseif #value ~= 3 and #value ~= 4 then
						refuse(`element {k} must have 3 or 4 vertex ids, got {#value}`)
					end
				end
			end
			for k = 1, #values do
				ids[k] = add_to_mesh(rec[i].shape, attr, if attr.Name == "Face" then values[k] else its[3])
			end
			if attr.Name ~= "Face" then
				for k = 1, #values do
					if S.typeof(values[k]) ~= its[2] and not (values[k] == nil and its[2] == "Vector3") then
						I.fail(`invalid argument #{its[4]} ({its[2]} expected, got {S.typeof(values[k])})`)
					elseif attr.Name == "Vertex" then
						rec[i].shape.corners[ids[k]] = values[k] or its[3]
					end
				end
			end
			return ids
		end,
		GetPosition = function(i, corner)
			return rec[i].shape.corners[corner]
		end,
		SetPosition = function(i, corner, at)
			rec[i].shape.corners[corner] = at
		end,
		GetSize = function(i)
			local least, most = reach_of(rec[i].shape)
			return most - least
		end,
		GetCenter = function(i)
			local least, most = reach_of(rec[i].shape)
			return (least + most) / 2
		end,
		-- How it looks, which nobody here sees.
		BatchSetFaceAttributes = function(i, faces, lists)
			for n, face in faces do
				tint_face(rec[i].shape, face, lists[n])
			end
		end,
		BatchSetVertexFaceAttributes = nothing, SetFaceColors = function(i, face, list)
			tint_face(rec[i].shape, face, list)
		end,
		SetFaceNormals = nothing, SetFaceUVs = nothing, SetNormal = nothing, ResetNormal = nothing,
		SetColor = nothing, SetColorAlpha = nothing, SetUV = nothing,
	}
	-- What `$RIVET_PLAYER` says of the machines that the players sit at.
	local MACHINE = S.machine or {}
	-- The screen a test player looks at, with Roblox's top bar over it.
	local NEAR = -0.10000000149011612 -- `NearPlaneZ` of the camera that draws, in Studio and at 1920 x 1080 (r-engine)
	local SCREEN, BAR = Vector2.new(table.unpack(MACHINE.screen or { 1280, 720 })), 58

	-- From half a stud ahead of the camera, as Roblox's (asked of 0.751,
	-- 2026-12-24). While a test presses an `Aim`, the ray goes to where the
	-- test said, and ends there after the 1,000 studs an `Aim` looks along.
	-- One that no picture was drawn with yet counts from the very top (r-engine's `camera_current_screen`).
	local function bar_over(camera): number
		return if I.get(camera, rec[camera], "ViewportSize") == SCREEN then BAR else 0
	end
	local function camera_ray(camera, x: number, y: number, depth: number?)
		local at, size = camera.CFrame, camera.ViewportSize
		local aimed = rec[camera].side.aimed
		if aimed ~= nil then
			return Ray.new(at.Position, (aimed - at.Position) / 1000)
		end
		local high = math.tan(math.rad(camera.FieldOfView) / 2)
		local through = at:VectorToWorldSpace(vector.create(
			(x / size.X * 2 - 1) * high * size.X / size.Y,
			(1 - y / size.Y * 2) * high,
			-1
		))
		local way = vector.normalize(through)
		return Ray.new(at.Position + through * 0.5 + way * (depth or 0), way)
	end
	local function on_screen(camera, point: vector)
		local size = camera.ViewportSize
		local high = math.tan(math.rad(camera.FieldOfView) / 2)
		local o = camera.CFrame:PointToObjectSpace(point)
		local depth = -o.z
		local x = (o.x / (depth * high * size.X / size.Y) + 1) / 2 * size.X
		local y = (1 - o.y / (depth * high)) / 2 * size.Y
		return x, y, depth, depth > 0 and x >= 0 and x <= size.X and y >= 0 and y <= size.Y
	end

	local function no_stores(_, name: string, scope: string?, options: any?)
		if options ~= nil and rec[options].class.name ~= "DataStoreOptions" then
			I.fail("510: Options instance not of type DataStoreOptions")
		end
		S.store_name(name, scope)
		I.fail("DataStore can't be accessed from client")
	end
	local CLASS_METHODS = {
		-- r-engine's `docs_datastore_limits`, from Studio.
		DataStoreService = {
			GetDataStore = no_stores, GetGlobalDataStore = function()
				I.fail("DataStore can't be accessed from client")
			end, GetOrderedDataStore = no_stores,
		},
		LogService = {
			GetLogHistory = function(i)
				local out = {}
				for k, entry in S.logs[rec[i].side].all do
					out[k] = { message = entry.message, messageType = S.Enum.MessageType[entry.messageType], timestamp = entry.timestamp }
				end
				return out
			end,
		},
		-- A line of the game's own in a player's chat. Whoever changes what comes in is asked at once, and it is told of with
		-- the next events (r-engine's `studio_text_chat_messages` and `docs_text_channel`, from Studio).
		TextChannel = {
			DisplaySystemMessage = function(i, text: string, metadata: string?)
				local service = rec[i].side.services.TextChatService
				if service ~= nil and rec[service].props.ChatVersion == S.Enum.ChatVersion.LegacyChatService then
					gap(`can't say what a text channel does while \`TextChatService.ChatVersion\` is the old chat`)
				end
				local m = make("TextChatMessage", nil, true)
				local props = rec[m].props
				props.Text, props.Metadata, props.TextChannel = text, metadata or "", i
				props.PrefixText, props.Translation, props.Status = "", "", S.Enum.TextChatMessageStatus.Success
				props.MessageId, props.Timestamp = methods.GenerateGUID(nil, false), S.DateTime.now()
				for _, asked in { service, i } do
					local f = if asked ~= nil then rec[asked].props.OnIncomingMessage else nil
					local how = if f ~= nil then f(m) else nil
					for _, key in if how ~= nil then { "Text", "PrefixText", "Translation" } else {} do
						if rec[how].props[key] ~= nil then
							props[key] = rec[how].props[key]
						end
					end
				end
				if service ~= nil then
					fire(service, "MessageReceived", m)
				end
				fire(i, "MessageReceived", m)
				return m
			end,
		},
		Camera = {
			ViewportPointToRay = camera_ray,
			ScreenPointToRay = function(camera, x: number, y: number, depth: number?)
				return camera_ray(camera, x, y + bar_over(camera), depth)
			end,
			WorldToViewportPoint = function(camera, point: vector)
				local x, y, depth, seen = on_screen(camera, point)
				return vector.create(x, y, depth), seen
			end,
			WorldToScreenPoint = function(camera, point: vector)
				local x, y, depth, seen = on_screen(camera, point)
				return vector.create(x, y - bar_over(camera), depth), seen
			end,
		},
		-- What Roblox's top bar covers, as a play test's client in Studio told it (r-engine's `topbar_inset`, 0.751).
		GuiService = {
			GetGuiInset = function()
				return Vector2.new(0, BAR), Vector2.new(0, 0)
			end,
			GetInsetArea = function(i, kind)
				local Which = S.Enum.ScreenInsets
				local buttons = rec[i].side.screen.buttons
				if kind == Which.TopbarSafeInsets and rec[i].side.screen.changed_top then
					gap(S.CHANGED_TOP)
				end
				return if kind == Which.CoreUISafeInsets then S.Rect.new(0, 0, SCREEN.X, SCREEN.Y - BAR)
					elseif kind == Which.TopbarSafeInsets then S.Rect.new(buttons, -BAR, SCREEN.X, 0)
					else S.Rect.new(0, -BAR, SCREEN.X, SCREEN.Y - BAR)
			end,
		},
		UserInputService = {
			-- The mouse rests in the middle of the screen until a test presses a button, and nothing is held.
			GetMouseLocation = function(i)
				local free = rec[i].props.MouseBehavior ~= S.Enum.MouseBehavior.LockCenter
				return if free then rec[i].side.pointer else Vector2.new(SCREEN.X / 2, SCREEN.Y / 2)
			end,
			-- How far it went since the last frame, and only while the game holds it (create.roblox.com/docs, read
			-- 2026-12-25). Random play moves it (`random.luau`).
			GetMouseDelta = function(i)
				local free = rec[i].props.MouseBehavior == S.Enum.MouseBehavior.Default
				return if free then Vector2.new(0, 0) else rec[i].side.mouse_went or Vector2.new(0, 0)
			end,
			-- What a test holds (`press`, `hold`, `release`). A gamepad's buttons have a question of their own.
			IsKeyDown = function(i, key)
				local down = rec[i].side.keys_down
				local held = down ~= nil and down[key.Name] == true
				if held and string.find(S.PAD_KEYS, ` {key.Name} `, 1, true) then
					gap("can't say whether `IsKeyDown` knows a gamepad's button")
				end
				return held
			end,
			IsMouseButtonPressed = function(i, button)
				local down = rec[i].side.keys_down
				local key = MOUSE_KEYS[button.Name]
				return down ~= nil and key ~= nil and down[key] == true
			end,
			GetFocusedTextBox = I.class_methods.UserInputService.GetFocusedTextBox,
			-- The space bar's name is a blank, as a player's Roblox showed it.
			GetStringForKeyCode = function(i, code, ...)
				return if code.Name == "Space" then " " else I.class_methods.UserInputService.GetStringForKeyCode(i, code, ...)
			end,
		},
		VRService = {
			GetUserCFrameEnabled = function()
				return false
			end,
			RecenterUserHeadCFrame = nothing,
		},
		HapticService = {
			IsMotorSupported = function()
				return false
			end,
			SetMotor = nothing,
		},
		RunService = {
			BindToRenderStep = function(i, name: string, order: number, f)
				local side = rec[i].side
				table.insert(side.bound, { name = name, order = order, f = f, n = #side.bound })
				table.sort(side.bound, function(a, b)
					return if a.order == b.order then a.n < b.n else a.order < b.order
				end)
			end,
			UnbindFromRenderStep = function(i, name: string)
				local bound, gone = rec[i].side.bound, 0
				for k = #bound, 1, -1 do
					if bound[k].name == name then
						table.remove(bound, k)
						gone += 1
					end
				end
				if gone > 1 then -- the words are from r-engine's record of Studio's play mode
					S.warn(`RunService:UnbindFromRenderStep removed different functions with same reference name {name} {gone} times.`)
				end
			end,
		},
		StarterGui = {
			-- The button of the chat stands in the top bar, and what is beside it moves when it goes.
			SetCoreGuiEnabled = function(i, kind)
				if kind == S.Enum.CoreGuiType.All or kind == S.Enum.CoreGuiType.Chat then
					local side = rec[i].side
					side.screen.changed_top = true
					rec[methods.GetService(side.game, "GuiService")].props.TopbarInset = nil
				end
			end,
		},
		-- A shape the game makes itself is `nil` on a device whose memory for them is used up, which every game has to be
		-- ready for. So the first player of a test gets a shape, the second none, the third one, and so on. And the first
		-- has room for 8 at one time, as Studio on a PC (asked of 0.751, 2026-12-25), so a game that makes all its shapes at
		-- once misses some. A picture that it makes itself, nothing here can draw.
		AssetService = {
			CreateEditableMesh = function(i)
				local side = rec[i].side
				if side.number % 2 == 0 then
					return nil
				end
				local held = {}
				for _, mesh in side.meshes do
					if not rec[mesh].locked then
						table.insert(held, mesh)
					end
				end
				side.meshes = held
				if #held >= 8 then
					return nil
				end
				local mesh = make("EditableMesh", nil, true)
				table.insert(held, mesh)
				rec[mesh].shape = { corners = {}, counts = {}, triangles = 0 }
				return mesh
			end,
			CreateDataModelContentAsync = function(_, content)
				if content.SourceType ~= S.Enum.ContentSourceType.Object then
					I.fail("The input content type is not supported by AssetService::CreateDataModelContentAsync yet!")
				elseif shape_in(content).triangles == 0 then
					I.fail("Error creating FileMeshData: Empty Result")
				end
				local kept = S.content()
				S.opaque[kept] = true
				shapes[kept] = table.clone(shape_in(content))
				shapes[kept].corners = table.clone(shapes[kept].corners)
				S.task.wait()
				return S.Enum.CreateContentResult.Success, kept
			end,
			CreateMeshPartAsync = function(_, content, options: any?)
				local shape = shape_in(content)
				if shape.triangles == 0 then
					I.fail("Invalid mesh. Cannot create a MeshPart from an empty mesh. Mesh has no faces.")
				end
				local least, most = reach_of(shape)
				local size = most - least
				if math.max(size.x, size.y, size.z) > WIDEST then
					I.fail(`Mesh extents size too large. Maximum is ({WIDEST}, {WIDEST}, {WIDEST}).`)
				end
				S.task.wait()
				local part = make("MeshPart", nil, true)
				rec[part].drawn_as = shape
				local least_size = vector.max(size, vector.create(0.001, 0.001, 0.001))
				set(part, rec[part], "Size", least_size)
				set(part, rec[part], "MeshSize", least_size, true)
				set(part, rec[part], "CollisionFidelity", S.Enum.CollisionFidelity.Default, true)
				for _, key in { "CollisionFidelity", "RenderFidelity", "FluidFidelity" } do
					if options ~= nil and options[key] ~= nil then
						set(part, rec[part], key, options[key], true)
					end
				end
				return part
			end,
		},
		EditableMesh = MESH,
	}
	local function fire_server(reliable: boolean)
		return function(i, ...)
			local side = rec[i].side
			local r = side.origin[i]
			if r == nil then
				S.all_sent(...) -- the client's own, which the server hasn't: what can't be sent stops there too
				return
			end
			-- What an `input struct` sends for a key is the test's to send
			-- (`press`, `hold`), as with no side on.
			if string.sub(rec[r].props.Name, 1, 6) == "input " then
				return
			end
			side.sent += 1
			local item = { r = r, own = side.pressed, copies = true, values = carry_all(...) }
			if not send(if reliable then side.up else side.up_quick, item) then
				side.lost += 1
			end
		end
	end
	-- What a game counts, only its server may send: a player's side goes on, and hears of it in the log alone.
	CLASS_METHODS.AnalyticsService = {}
	for name in I.class_methods.AnalyticsService do
		CLASS_METHODS.AnalyticsService[name] = function()
			I.say_warning("AnalyticsService can only be executed on the game server.", "MessageError")
		end
	end
	-- Which groups there are and which of them meet, only a server says (r-engine's recordings of Studio's play mode).
	local function only_there()
		fail("This API can only be used on the server!")
	end
	for _, of in { "PhysicsService", "Workspace", "WorldRoot" } do
		local own = CLASS_METHODS[of] or {}
		CLASS_METHODS[of] = own
		for _, name in { "RegisterCollisionGroup", "UnregisterCollisionGroup", "RenameCollisionGroup", "CollisionGroupSetCollidable" } do
			own[name] = only_there
		end
	end
	-- What Roblox's own scripts can be asked for on a screen: any other name stops (r-engine's `set_core_args`, from Studio's
	-- play mode; the names stand at create.roblox.com/docs, `StarterGui:SetCore`).
	local CORE = {}
	for name in string.gmatch("ChatActive PointsNotificationsActive BadgesNotificationsActive ResetButtonCallback ChatMakeSystemMessage \
ChatWindowSize ChatWindowPosition ChatBarDisabled SendNotification TopbarEnabled DevConsoleVisible DeveloperConsoleVisible \
PromptSendFriendRequest PromptUnfriend PromptBlockPlayer PromptUnblockPlayer AvatarContextMenuEnabled SetAvatarContextMenuEnabled \
AvatarContextMenuTarget AddAvatarContextMenuOption RemoveAvatarContextMenuOption AvatarContextMenuTheme CoreGuiChatConnections", "%w+") do
		CORE[name] = true
	end
	function CLASS_METHODS.StarterGui.SetCore(_, name: any, value: any)
		S.all_sent(value)
		if name == nil then
			fail("Argument 1 missing or nil")
		end
		name = I.types.take("string", name, 1)
		if not CORE[name] then
			fail(`SetCore: {name} has not been registered by the CoreScripts`)
		end
	end
	CLASS_METHODS.DataModel = {
		BindToClose = function()
			fail("BindToClose can only be called on the server.")
		end,
	}
	CLASS_METHODS.TextService = {
		FilterStringAsync = function()
			fail("Must only be called from server scripts")
		end,
	}
	-- One that isn't in the game takes any call and sends none.
	local function servers_own(name: string)
		return function(i, ...)
			S.all_sent(...)
			if I.in_game(i) then
				fail(`{name} can only be called from the server`)
			end
		end
	end
	for class, reliable in { RemoteEvent = true, UnreliableRemoteEvent = false } do
		CLASS_METHODS[class] = {
			FireServer = fire_server(reliable), FireClient = servers_own("FireClient"), FireAllClients = servers_own("FireAllClients"),
		}
	end

	-- What the client's program sees in place of Roblox's globals, each
	-- side's its own: a client's clock starts when it does, and its random
	-- numbers are not the server's.
	local function globals(side)
		local out = setmetatable({}, { __index = S })
		local function since()
			return (I.frame() - side.began) * FRAME
		end
		out.game, out.workspace = side.game, side.services.Workspace
		out.os = table.clone(S.os)
		out.os.clock = function()
			return 1000 * side.number + S.clock() - side.began * FRAME
		end
		out.time = since
		out.elapsedTime = since
		local next_number = numbers()
		-- What Luau's own `math.random` gives, from a state of its own: the same numbers after the same seed.
		out.math = table.clone(math)
		out.math.random, out.math.randomseed = rivet_native.dice(math.floor(next_number() * 2147483647))
		table.freeze(out.math)
		out.Random = setmetatable({
			new = function(seed: number?)
				return S.Random.new(seed or math.floor(next_number() * 2147483647))
			end,
		}, { __index = S.Random })
		out.Ray, out.Font, out.Content = Ray, S.Font, Content
		out._G, out.shared = {}, {}
		out.rivet_require = options.packages and options.packages(out) or function(name)
			gap(`can't find the package \`{name}\` for a player's side`)
		end
		return out
	end

	local function new_side(p)
		joined += 1
		local through = line(joined)
		local side = {
			name = p.Name, p = p, number = joined, services = rivet_native.for_the_world({}), tags = {}, tag_added = {}, tag_removed = {},
			waiting = {}, driven = DRIVEN, class_methods = CLASS_METHODS, server_time = 0, bound = {},
			twin = {}, origin = {}, away = S.by_instance(), unmet = {}, early = {}, meshes = {}, began = I.frame(),
			shown = lane("shown", joined, true, through), down = lane("down", joined, true, through),
			down_quick = lane("down", joined, false, through), up = lane("up", joined, true, through),
			up_quick = lane("up", joined, false, through), heard = 0, sent = 0, lost = 0,
			through = through,
		}
		S.logs[side] = { all = {}, new = {} }
		-- Roblox lets a client move its own player's body, and sends the
		-- server where it is. Here the test moves it, on the server: what the
		-- client does to it stays on its side, and the report says so.
		function side.moved(i)
			if side.started and side.own_body(i) then
				side.moved = nil
				table.insert(notes, `--rivet-side-- moved\t{side.name}`)
			end
		end
		-- Its own body, which stands where it was put even when the client lets
		-- it go: nobody presses a key to walk it.
		function side.own_body(i)
			local body = rec[side.player].props.Character
			return body ~= nil and body ~= I.NIL and methods.IsDescendantOf(i, body)
		end
		I.on(side, function()
			local game = I.new_game()
			for _, name in SHOWN do
				local service = methods.GetService(game, name)
				side.twin[server.services[name]] = service
				side.origin[service] = server.services[name]
			end
			local world = rec[side.services.Workspace].props
			local ground = rec[server.services.Workspace].props.Terrain
			side.twin[ground] = world.Terrain
			side.origin[world.Terrain] = ground
			local player = make("Player", nil, true)
			side.player = player
			rec[player].props.Name = rec[p].props.Name
			rec[player].props.UserId = rec[p].props.UserId
			make("PlayerGui", player, true)
			make("PlayerScripts", player, true)
			set_parent(player, side.services.Players)
			rec[side.services.Players].props.LocalPlayer = player
			local camera = world.CurrentCamera
			local props = rec[camera].props
			props.CameraType = S.Enum.CameraType.Custom
			props.CFrame = CFrame.new(0, 20, 20) * CFrame.Angles(-math.pi / 4, 0, 0)
			props.FieldOfView = 70
			props.HeadScale = 1
			props.ViewportSize, props.NearPlaneZ = SCREEN, NEAR
			side.screen = { size = SCREEN, insets = { 0, 0, 0, 0 }, top = BAR, buttons = 164 }
			side.pointer = Vector2.new(SCREEN.X / 2, SCREEN.Y / 2)
			local input = rec[methods.GetService(game, "UserInputService")].props
			input.PreferredInput = S.Enum.PreferredInput.KeyboardAndMouse
			input.MouseBehavior = S.Enum.MouseBehavior.Default
			input.MouseIconEnabled = true
			input.KeyboardEnabled, input.MouseEnabled = true, true
			input.TouchEnabled, input.GamepadEnabled, input.VREnabled = false, false, false
			rec[methods.GetService(game, "VRService")].props.VREnabled = false
			-- The app says `Large` of a whole screen of 2560 by 1440 (2026-12-29). Where between that and 720 it begins isn't known.
			rec[methods.GetService(game, "GuiService")].props.ViewportDisplaySize = S.Enum.DisplaySize[if SCREEN.Y > 1200 then "Large" else "Medium"]
			rec[methods.GetService(game, "GuiService")].props.ReducedMotionEnabled = MACHINE.calm == true
			rec[methods.GetService(game, "GuiService")].props.TopbarInset = S.Rect.new(side.screen.buttons, 0, SCREEN.X, BAR)
		end)
		return side
	end

	-- Roblox's own camera, while the game leaves it to Roblox: behind the
	-- player's head and over it, looking where their body does, or from their
	-- eyes in a game that locks it there.
	local function follow(side)
		local seen = rec[side.services.Workspace].props.CurrentCamera
		if seen == nil or seen == I.NIL then
			return
		end
		local camera = rec[seen].props
		if camera.CameraType ~= S.Enum.CameraType.Custom then
			return
		end
		local body = rec[side.player].props.Character
		if body == nil or body == I.NIL then
			return
		end
		local root = methods.FindFirstChild(body, "HumanoidRootPart")
		local at = root and rec[root].props.CFrame
		local first = rec[side.player].props.CameraMode == S.Enum.CameraMode.LockFirstPerson
		if at ~= nil and (at ~= side.followed or first ~= side.at_eyes) then
			side.followed, side.at_eyes = at, first
			local eyes = at * CFrame.new(0, 1.5, 0)
			if first then
				set(seen, rec[seen], "CFrame", eyes)
			else
				local to = at * CFrame.new(0, 4, 12.5)
				set(seen, rec[seen], "CFrame", CFrame.lookAt(to.Position, at.Position + vector.create(0, 1.5, 0)))
			end
		end
	end

	local function start(side)
		-- A player's own copy of what the game puts on every screen.
		local body = rec[side.player].props.Character
		if body ~= nil and body ~= I.NIL then
			new_screens(side)
		end
		side.started = true
		if type(options.client) == "string" then
			error(options.client, 0) -- its Luau can't be read
		elseif options.client ~= nil then
			follow(side)
			I.loading = true
			I.resume_on(side, coroutine.create(options.client), globals(side))
		end
	end

	-----------------------------------------------------------------------
	-- Each frame
	-----------------------------------------------------------------------

	local function stopped(side): boolean
		return side.gap ~= nil or side.gone == true
	end

	local function side_frame(side)
		for _, item in arrived(side.shown) do
			for _, op in item.ops do
				apply[op.kind](side, op)
			end
			if not side.started then
				start(side)
			end
		end
		if not side.started or stopped(side) then
			return
		end
		-- In random play a player's machine stands still now and then, as when a picture loads or its window is
		-- dragged: up to 5 seconds without a frame, and the next one has all their time.
		if S.stands_still then
			side.still = (side.still or 900) - 1
			if side.still <= 0 then
				if side.still == 0 then
					side.stills = (side.stills or 0) + 1
				end
				side.untold = (side.untold or 0) + FRAME
				if side.still <= -({ 30, 90, 300, 18 })[side.stills % 4 + 1] then
					side.still = 1500
				end
				return
			end
		end
		-- A machine with 30 frames a second: every second one of the server's, with the time of both.
		if MACHINE.every ~= nil and side.started and (I.frame() - side.began) % MACHINE.every ~= 0 then
			side.untold = (side.untold or 0) + FRAME
			return
		end
		S.early = true
		side.before_physics = true
		run_deferred()
		S.wake(side)
		follow(side)
		-- Roblox may tell a player's frame as 0 seconds long (platform/roblox.md). How often isn't known, so here it is
		-- a side's first three frames, and three more when what it drew first stands there. All lengths add up to the
		-- time that passed, as Roblox's do, so the next frame has theirs. A server's aren't 0.
		side.frames = (side.frames or 0) + 1
		side.untold = (side.untold or 0) + FRAME
		local dt = if side.frames <= 3 or side.frames > 30 and side.frames <= 33 then 0 else side.untold
		side.untold -= dt
		for _, b in table.clone(side.bound) do
			I.resume_on(side, coroutine.create(b.f), dt)
		end
		local signals = rec[side.services.RunService].signals
		local function now(name: string, ...)
			local s = signals[name]
			if s ~= nil and not stopped(side) then
				s["\0now"](...)
			end
		end
		-- What the two of a pair defer runs once both are through (r-engine's `frame_phases`, from Studio's play mode).
		if not stopped(side) then
			S.both_now(signals.RenderStepped, signals.PreRender, dt)
			side.pictures = (side.pictures or 0) + 1
		end
		run_deferred()
		-- Calls come in once the picture is on its way, before what moves by itself (the app, 31 December, `tests/player/`,
		-- "frame"): what a handler sets shows in the next one.
		local early = side.early
		side.early = {}
		for _, item in early do
			hear(side, item)
		end
		for _, item in arrived(side.down) do
			side.heard += 1
			hear(side, item)
		end
		for _, item in arrived(side.down_quick) do
			side.heard += 1
			hear(side, item)
		end
		run_deferred()
		side.mouse_went = nil
		-- A camera gets the size of the screen as the first picture is drawn with it.
		local camera = rec[side.services.Workspace].props.CurrentCamera
		if camera ~= nil and camera ~= I.NIL then
			for _, key in { "ViewportSize", "NearPlaneZ" } do
				local v = if key == "NearPlaneZ" then NEAR else SCREEN
				if I.get(camera, rec[camera], key) ~= v then
					set(camera, rec[camera], key, v)
				end
			end
		end
		run_deferred()
		S.tell_moved(side)
		S.pictured(side)
		run_deferred()
		now("PreAnimation", dt)
		run_deferred()
		if not stopped(side) then
			S.both_now(signals.Stepped, signals.PreSimulation, dt, (I.frame() - side.began) * FRAME)
		end
		run_deferred()
		side.before_physics = false
		now("PostSimulation", dt)
		run_deferred()
		S.with_camera(side)
		I.run_due(side)
		now("Heartbeat", dt)
		run_deferred()
		S.tell_log(side)
		run_deferred()
	end

	local sides_api = { all = sides }
	local reach = require("./reach")(S)
	sides_api.reach = reach
	-- What a press on a prompt tells of all prompts together, on both sides.
	for _, name in { "PromptTriggered", "PromptTriggerEnded", "PromptButtonHoldBegan", "PromptButtonHoldEnded" } do
		I.driven[name], DRIVEN[name] = true, true
	end
	local listed = {} -- the test's players, as it keeps them

	-- What the players' programs sent, as it reaches the server.
	function sides_api.arrive()
		for _, side in table.clone(sides) do
			for _, l in { side.up, side.up_quick } do
				for _, item in arrived(l) do
					local function find(i)
						-- A test names the server's Instances, and a player's
						-- program its own copies, also for a key a test pressed.
						local there = if item.copies then side.origin[i] else i
						return there
					end
					S.people().tell(item.r, "OnServerEvent", side.p, land_all(item.values, find))
				end
			end
		end
	end

	function sides_api.frame()
		if #sides == 0 then
			return
		end
		local ops = nil
		for _, side in sides do
			if side.shown_all then
				ops = ops or changes(listed)
				if #ops > 0 then
					send(side.shown, { ops = ops })
				end
			end
		end
		for _, side in sides do
			if not side.shown_all then
				side.shown_all = true
				send(side.shown, { ops = everything(listed) })
			end
		end
		for _, side in sides do
			if not stopped(side) then
				I.on(side, side_frame, side)
				run_deferred()
			end
		end
	end

	-----------------------------------------------------------------------
	-- What the test's players do (`runtime::PLAY`)
	-----------------------------------------------------------------------

	function sides_api.join(p, list)
		listed = list
		if #sides >= options.most then
			without += 1
			return
		end
		if #sides == 0 then
			I.watch(touch)
		end
		local side = new_side(p)
		table.insert(sides, side)
		side_of[p] = side
	end

	-- Who has left hears and sends nothing more, and what was on its way
	-- either way is lost.
	function sides_api.leave(p)
		local side = side_of[p]
		if side ~= nil then
			side.gone = true
			side_of[p] = nil
			table.remove(sides, table.find(sides, side))
			sides_api.tell(side)
			if #sides == 0 then
				I.watch(nil)
				for _, i in dirty do
					rec[i].touched = nil
				end
				dirty = {}
			end
		end
		if people[p] ~= nil then
			people[p] = nil
			for _, other in sides do
				if other.shown_all then
					send(other.shown, { ops = { { kind = "left", i = p } } })
				end
			end
			shown[p] = nil
			forget(p)
		end
	end

	function sides_api.call(r, p, ...)
		if #sides == 0 then
			return
		end
		calling = true
		local values = carry_all(...)
		calling = false
		for _, side in sides do
			if p == nil or side.p == p then
				local reliable = r.ClassName == "RemoteEvent"
				if not send(if reliable then side.down else side.down_quick, { r = r, values = values, reliable = reliable }) then
					side.lost += 1
				end
			end
		end
	end

	-- A server remote a test calls for a player: over the network when it
	-- has a delay or a loss; `false` when it is heard at once.
	function sides_api.from(p, r, ...)
		local side = side_of[p]
		if perfect or side == nil then
			return false
		end
		local reliable = r.ClassName == "RemoteEvent"
		send(if reliable then side.up else side.up_quick, { r = r, own = true, values = carry_all(...) })
		return true
	end

	-- Whether a call marked `mark` is still on its way to the server.
	local function on_way(side, mark: string): boolean
		for _, l in { side.up, side.up_quick } do
			for _, item in l.items do
				if item[mark] then
					return true
				end
			end
		end
		return false
	end

	-- Waits until the server has heard all a test sent for a player, and all
	-- that player's program sent at once for a key it pressed, so the test's
	-- next line finds it done.
	function sides_api.heard(p)
		local side = side_of[p]
		if side == nil or not coroutine.isyieldable() then
			return
		end
		while not side.gone and on_way(side, "own") do
			S.task.wait()
		end
	end

	-- Whether a player's program runs, or will once it has loaded.
	function sides_api.runs(p): boolean
		local side = side_of[p]
		return side ~= nil and not stopped(side)
	end

	-- A key goes down or up under a test's hand: Roblox knows it by `IsKeyDown` whatever the actions hear.
	function sides_api.holds(p, key: string, down: boolean)
		local side = side_of[p]
		if side ~= nil then
			side.keys_down = side.keys_down or {}
			side.keys_down[key] = down or nil
		end
	end

	-- Which of the actions that a key of a test's player moves hear it, by their names, `Keys.reload`: none that is off or
	-- in a context that is off, and none under a context that sinks the key (create.roblox.com/docs, `InputContext.Sink`,
	-- read 2026-12-30). Pressed by its name, an action hears it by any key of its own that gets through.
	function sides_api.through(p, names: { string }): { boolean }
		local side = side_of[p]
		local out = table.create(#names, true)
		if side == nil or not side.started or stopped(side) then
			return out
		end
		local writes = false
		I.on(side, function()
			writes = side.writes ~= nil and I.class_methods.TextBox.IsFocused(side.writes)
		end)
		if writes and #names > 0 then
			gap("can't say whether an action hears a key while its player writes in a `TextBox`")
		end
		I.on(side, function()
			local all, moved = {}, {}
			for i in side.actions or {} do
				if i.Enabled and methods.IsDescendantOf(i, side.game) then
					local context = rec[i].parent
					if context == nil or rec[context].class.name ~= "InputContext" then
						context = nil
					elseif not context.Enabled then
						continue
					end
					local keys = {}
					for _, k in rec[i].kids do
						if rec[k].class.name == "InputBinding" then
							for _, by in { "KeyCode", "Up", "Down", "Left", "Right" } do
								local code = k[by]
								if code ~= nil and code.Name ~= "Unknown" then
									keys[code] = true
								end
							end
						end
					end
					table.insert(all, { i = i, context = context, keys = keys })
				end
			end
			for n, name in names do
				local struct, action = string.match(name, "^(.-)%.(.+)$")
				local at = struct and methods.FindFirstChild(side.services.ReplicatedStorage, struct)
				at = at and methods.FindFirstChild(at, action)
				local mine
				for _, one in all do
					mine = if one.i == at then one else mine
				end
				if at ~= nil and mine == nil then
					out[n] = false
				end
				moved[n] = mine
			end
			for n, mine in moved do
				-- With several actions for one key, that key is what they share.
				local left = table.clone(mine.keys)
				for _, other in if #names > 1 then moved else {} do
					for key in left do
						if not other.keys[key] then
							left[key] = nil
						end
					end
				end
				local any = next(left) ~= nil
				for _, over in all do
					if mine.context ~= nil and over.context ~= nil and over.context.Sink and over.context.Priority > mine.context.Priority then
						for key in over.keys do
							left[key] = nil
						end
					end
				end
				if any and next(left) == nil then
					out[n] = false
				end
			end
		end)
		return out
	end

	-- A key a test presses, for the player's own program: what it does to
	-- an action, `Keys.reload`, and where a press of an `Aim` aims.
	-- With `quiet` the key only goes down or up, and no action hears it.
	function sides_api.input(p, named: string, value, aimed: vector?, quiet: boolean?)
		local side = side_of[p]
		local struct, name = string.match(named, "^(.-)%.(.+)$")
		if side == nil or not side.started or stopped(side) or struct == nil then
			return
		end
		I.on(side, function()
			local context = methods.FindFirstChild(side.services.ReplicatedStorage, struct)
			local action = context and methods.FindFirstChild(context, name)
			if not quiet and action ~= nil and rec[action].class.name == "InputAction" and rec[context].props.Enabled ~= false and rec[action].props.Enabled ~= false then
				side.pressed, side.aimed = true, aimed
				S.hands.act(action, value, true)
				side.pressed, side.aimed = nil, nil
			end
		end)
	end

	-- What Roblox gives a button's `Activated`: where the pointer was, counted from under the top bar.
	local function click(at)
		return setmetatable({
			Position = vector.create(at.X, at.Y - BAR, 0), Delta = vector.zero,
		}, { __type = "InputObject", rivet_own = true, __index = function(_, k)
			if k == "UserInputType" then
				return S.Enum.UserInputType.MouseButton1
			elseif k == "UserInputState" then
				return S.Enum.UserInputState.End
			end
			return gap(`has no \`InputObject.{k}\``)
		end })
	end
	sides_api.click = click

	-- Whether an Instance on a screen shows these words: its own, or those of a label on it.
	local function says(i, words: string): boolean
		if I.is_a(rec[i].class, "TextButton") or I.is_a(rec[i].class, "TextLabel") then
			local text = i.Text
			if text == words or i.RichText and string.gsub(text, "<[^>]->", "") == words then
				return true
			end
		end
		for _, k in rec[i].kids do
			if I.is_a(rec[k].class, "GuiObject") and k.Visible and not I.is_a(rec[k].class, "GuiButton") and says(k, words) then
				return true
			end
		end
		return false
	end

	-- The buttons a player's screen shows, first to last, and those that are switched off.
	local function buttons_on(side)
		local found, off = {}, {}
		local function look(i)
			local class = rec[i].class
			if I.is_a(class, "LayerCollector") and not i.Enabled or I.is_a(class, "GuiObject") and not i.Visible then
				return
			elseif I.is_a(class, "GuiButton") then
				table.insert(if i.Active and i.Interactable then found else off, i)
			end
			for _, k in rec[i].kids do
				look(k)
			end
		end
		local screen = methods.FindFirstChildOfClass(side.player, "PlayerGui")
		if screen ~= nil then
			look(screen)
		end
		return found, off
	end

	-- A press on what a player's screen shows with these words: a button, as a mouse presses it, or the nearest
	-- prompt, held for as long as it asks. Only what a player can reach (`reach.luau`): anything else fails the test,
	-- and says why.
	function sides_api.press(p, words: string)
		local side = side_of[p]
		if side == nil or not side.started or stopped(side) then
			return
		end
		local buttons, prompts, near, seen = {}, {}, {}, {}
		local reached, why, why_not, unsure
		local bodiless = false
		local function spot(): (vector?, vector?)
			local body = rec[p].props.Character
			local function at(name: string): vector?
				local part = body ~= nil and body ~= I.NIL and methods.FindFirstChild(body, name)
				return if part then part.Position else nil
			end
			return at("HumanoidRootPart"), at("Head")
		end
		local here, head = spot()
		I.on(side, function()
			local on, off = buttons_on(side)
			for _, i in off do
				if says(i, words) then
					why_not = `is switched off: \`{if i.Active then "Interactable" else "Active"}\` is false`
				end
			end
			for _, i in on do
				if says(i, words) then
					table.insert(buttons, i)
				elseif #seen < 8 and I.is_a(rec[i].class, "TextButton") and i.Text ~= "" then
					table.insert(seen, `"{i.Text}"`)
				end
			end
			-- Of several with the same words a player means the one they can press.
			local can = {}
			for again = 1, if #buttons == 1 then 2 else 1 do
				for _, i in if #can == 0 then buttons else {} do
					local at, reason, unknown = reach.button(side, i)
					if at ~= nil then
						table.insert(can, { i = i, at = at })
					end
					why, unsure = why or reason, unsure or unknown
				end
				if #can == 0 and #buttons == again then
					reach.scroll(side, buttons[1])
					unsure = nil
				end
			end
			unsure = if #can == 0 then unsure else nil
			if #can == 1 then
				reached = can[1]
				if reached.at and reach.mouse_held(side) then
					reached, why = nil, "can't be pressed while the game holds the mouse in the middle of the screen (`UserInputService.MouseBehavior` is `.LockCenter`)"
				end
			elseif #can > 1 then
				why = nil
			end
			near = reach.prompts(side, here)
			for _, one in if here == nil then reach.prompts(side, vector.zero) else {} do
				bodiless = bodiless or one.i.ActionText == words
			end
			local off_too = why_not
			why_not = nil
			for _, one in near do
				if one.i.ActionText == words then
					table.insert(prompts, one)
				elseif one.far <= one.within then
					table.insert(seen, `the prompt "{one.i.ActionText}"`)
				end
			end
			if #buttons == 0 and #prompts > 0 and prompts[1].far <= prompts[1].within then
				why_not, unsure = reach.hidden(side, prompts[1], near, head)
			elseif #prompts == 0 then
				why_not = off_too
			end
		end)
		if unsure ~= nil then
			gap(unsure)
		end
		if #buttons == 0 and here == nil and bodiless then
			error(
				`{side.name} has no body to stand at the prompt "{words}" with: \`join("{side.name}", at: Vector3(0, 5, 0))\` gives one`, 0
			)
		end
		if #buttons > 0 and reached == nil and why ~= nil then
			error(`{side.name} can't press "{words}": the button {why}`, 0)
		elseif #buttons > 1 and reached == nil then
			error(`{#buttons} buttons on {side.name}'s screen say "{words}": give the one meant words of its own`, 0)
		elseif #buttons == 0 and #prompts > 0 and prompts[1].far > prompts[1].within then
			local one = prompts[1]
			error(
				`{side.name} is {math.round(one.far)} studs from the prompt "{words}", which shows within {one.within}`, 0
			)
		elseif #buttons == 0 and #prompts > 0 and why_not ~= nil then
			error(`{side.name} doesn't see the prompt "{words}": {why_not}`, 0)
		elseif #buttons == 0 and #prompts == 0 and why_not ~= nil then
			error(`{side.name} can't press "{words}": the button {why_not}`, 0)
		elseif #buttons == 0 and #prompts == 0 then
			error(
				`no button on {side.name}'s screen says "{words}"` .. if #seen > 0 then `: it shows {table.concat(seen, ", ")}` else ": it shows none",
				0
			)
		end
		-- What the player's program sends for it at once, the test waits for.
		local function theirs(f)
			I.on(side, function()
				side.pressed = true
				f()
				run_deferred()
				side.pressed = nil
			end)
		end
		local function tell(i, name: string, ...)
			local s = rec[i].signals[name]
			if s ~= nil then
				s["\0now"](...)
			end
		end
		if reached ~= nil then
			local button, at = reached.i, reached.at
			if not at then
				-- A button on a sign in the world: whether they see it isn't looked at.
				at = Vector2.new(SCREEN.X / 2, SCREEN.Y / 2)
				table.insert(notes, `--rivet-side-- sign\t{side.name}\t{words}`)
			end
			theirs(function()
				side.pointer = at
				if side.over ~= button then
					if side.over ~= nil then
						tell(side.over, "MouseLeave", at.X, at.Y)
					end
					side.over = button
					tell(button, "MouseEnter", at.X, at.Y)
				end
				tell(button, "MouseButton1Down", at.X, at.Y)
				-- `Click` comes before `Up`, and the first of several clicks is number 0 (the app, 31 December, `tests/player/`,
				-- "keys"). A click 0.40 s after the one before still counts on, one 0.50 s after it begins again.
				side.clicks = if side.clicked == button and I.frame() - side.clicked_at < 0.5 / FRAME then side.clicks + 1 else 0
				side.clicked, side.clicked_at = button, I.frame()
				tell(button, "MouseButton1Click")
				tell(button, "MouseButton1Up", at.X, at.Y)
				tell(button, "Activated", click(at), side.clicks)
			end)
			return
		end
		-- Roblox tells the player's own program and the server's, of the prompt itself and for all prompts together.
		local prompt = prompts[1].i
		local there = side.origin[prompt]
		local function both(services, i, who, name: string)
			local service = services.ProximityPromptService
			local s, all = rec[i].signals[name], service and rec[service].signals[if name == "Triggered" or name == "TriggerEnded" then `Prompt{name}` else name]
			if s ~= nil then
				s["\0now"](who)
			end
			if all ~= nil then
				all["\0now"](i, who)
			end
		end
		local function told(name: string)
			theirs(function()
				both(side.services, prompt, side.player, name)
			end)
			if there ~= nil then
				local function hears()
					both(I.server.services, there, p, name)
				end
				if ping > 0 then
					S.task.delay(ping / 2, hears)
				else
					hears()
				end
			end
		end
		local held = prompts[1].holds
		local function done()
			if held > 0 then
				told("PromptButtonHoldEnded")
			end
			told("Triggered")
			told("TriggerEnded")
		end
		if held > 0 then
			told("PromptButtonHoldBegan")
			local over = false
			S.task.delay(held, function()
				if not over and not side.gone and not stopped(side) then
					over = true
					done()
				end
			end)
			-- Who walks away, or loses sight of it, ends it early, and nothing is triggered.
			S.task.spawn(function()
				while not over and not side.gone and not stopped(side) do
					local still = false
					local now, eyes = spot()
					I.on(side, function()
						for _, one in reach.prompts(side, now) do
							if one.i == prompt then
								still = one.far <= one.within and reach.hidden(side, one, {}, eyes) == nil
							end
						end
					end)
					if not still then
						over = true
						told("PromptButtonHoldEnded")
						return
					end
					S.task.wait()
				end
			end)
		else
			done()
			if ping > 0 and coroutine.isyieldable() then
				S.task.wait(ping / 2)
			end
		end
	end

	-- Whether a player's program runs, and the server has heard what it sent
	-- as it started, such as whether they wear a headset: a test's next line
	-- comes after it.
	function sides_api.ready(p): boolean
		local side = side_of[p]
		if side == nil or stopped(side) then
			return true
		elseif not side.started then
			return false
		elseif not side.first then
			side.first = true
			for _, l in { side.up, side.up_quick } do
				for _, item in l.items do
					item.first = true
				end
			end
		end
		return not on_way(side, "first")
	end

	function sides_api.ping(): number
		return ping
	end

	-- How long an answer takes to reach a player.
	function sides_api.back(p): number
		local side = side_of[p]
		if side == nil or pause == 0 then
			return if side == nil then 0 else ping / 2
		end
		local now = I.frame()
		return math.max(ping / 2, (side.through(now + math.ceil(ping / 2 / FRAME)) - now) * FRAME)
	end

	function sides_api.tell(side)
		if side.gap ~= nil then
			table.insert(notes, `--rivet-side-- stopped\t{side.name}\t{side.gap[1]}\t{side.gap[2]}`)
		end
		if options.verbose then
			local count = 0
			for _ in side.origin do
				count += 1
			end
			local _, stops = side.through(I.frame())
			table.insert(notes, `--rivet-side-- heard\t{side.name}\t{count}\t{side.heard}\t{side.sent}\t{side.lost}\t{stops}`)
		end
	end

	-- The test is over: each side goes on alone until it has started, and
	-- heard what was on its way, and a little longer, so a mistake there
	-- isn't missed because the test was short.
	function sides_api.finish()
		local until_ = I.frame() + 10
		for _, side in sides do
			for _, l in { side.shown, side.down, side.down_quick } do
				for _, item in l.items do
					until_ = math.max(until_, item.at + 10)
				end
			end
		end
		local limit = I.frame() + 600
		while #sides > 0 and I.frame() < math.min(until_, limit) do
			I.next_frame()
			for _, side in sides do
				if not side.shown_all then
					until_ = math.max(until_, I.frame() + math.ceil((ping * 0.7) / FRAME) + 10)
				end
			end
			sides_api.frame()
		end
		for _, side in sides do
			sides_api.tell(side)
		end
		if without > 0 then
			table.insert(notes, `--rivet-side-- without\t{without}`)
		end
		for _, note in notes do
			I.print(note)
		end
	end

	-- Which of what a player's side asks of Roblox (`standin/uses.rs`) isn't
	-- here, by its place in the list.
	function sides_api.lacks(asks: { { any } }): { number }
		local out = {}
		local ON_SIDES = { Ray = Ray, Font = S.Font, Content = Content }
		local values = {
			CFrame = CFrame.identity, Vector2 = Vector2.new(), Color3 = S.Color3.new(), UDim = S.UDim.new(0, 0),
			UDim2 = S.UDim2.new(0, 0, 0, 0), Random = S.Random.new(1), DateTime = S.DateTime.now(),
			NumberRange = S.NumberRange.new(0), Rect = S.Rect.new(0, 0, 0, 0), TweenInfo = S.TweenInfo.new(),
			Ray = Ray.new(vector.zero, vector.zero), RaycastParams = S.RaycastParams.new(),
			BrickColor = S.BrickColor.new("White"),
		}
		-- What reading it stops with, when that is a gap.
		local function gone(from: any, key: string): boolean
			local ok, message = pcall(function()
				local v = from[key]
				return v
			end)
			return not ok and type(message) == "table" and message.rivet_gap ~= nil
		end
		local function lacking(kind: string, of: string, name: string): boolean
			if kind == "static" then
				local from = ON_SIDES[of] or S[of]
				return from ~= nil and gone(from, name)
			elseif kind == "of" then
				local v = values[of]
				if of == "Vector3" then
					return S.vector_methods[name] == nil and not table.find({ "X", "Y", "Z", "Magnitude", "Unit" }, name)
				end
				return v ~= nil and gone(v, name)
			end
			local c = I.class(of)
			-- What is done with a picture of the game's own is never reached: there is none (`AssetService`, above).
			if c == nil or of == "EditableImage" then
				return false
			end
			for _, n in c.chain do
				if kind == "method" then
					local own, all = CLASS_METHODS[n], I.class_methods[n]
					if own and own[name] or all and all[name] then
						return false
					end
				elseif I.physics_events[n] and I.physics_events[n][name] and not DRIVEN[name] then
					return true
				end
			end
			if kind == "method" then
				return methods[name] == nil
			elseif name == "InputBegan" or name == "InputEnded" then
				return true -- a test's keys reach the game's actions, and its presses a button's own events
			elseif (name == "MouseEnter" or name == "MouseLeave") and not I.is_a(c, "GuiButton") then
				return true
			end
			return not (I.driven[name] or DRIVEN[name] or of == "Sound" and I.sounds.events[name])
		end
		for n, ask in asks do
			if lacking(ask[1], ask[2], ask[3]) then
				table.insert(out, n)
			end
		end
		S.on_gap = nil
		return out
	end

	-- What random play presses on a screen, and reads of the network.
	sides_api.sides = sides
	S.sides = sides_api
	return sides_api
end
