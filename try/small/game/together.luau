--!optimize 2
--!nocheck
-- Which parts hang together by welds, joints and motors, which one of them is the root, and where that puts the others.
-- Each rule here was read from what a real server answered (0.751), and is asked again by `tests/standin/together.luau`.
--
-- A part's place is `props.CFrame`, which may be an old one: Roblox puts a part where its joint wants it only when
-- somebody asks where it is (`place`), when the world is searched, and twice in each frame (`take_up`).
--
-- What a record has of it: `named` on a part, the joints in the world that name it, and `ties`, those of them that are
-- switched on with both ends there; `stamp`, a number that changes with its place; and `node`, what it hangs on.
return function(S, I)
	I.own_sources[debug.info(1, "s")] = true
	local rec, get, NIL, server = I.rec, I.get, I.NIL, I.server
	local CFrame = S.CFrame
	local whole = CFrame.identity
	local T = {}
	S.together = T

	local function kept(r, key: string)
		local v = r.props[key]
		return if v == NIL then nil else v
	end
	local function at_of(p)
		return rec[p].props.CFrame or whole
	end
	-- Which world an Instance is in. A joint in the `JointsService` is in the Workspace's.
	local function world_of(i)
		local p = rec[i].parent
		while p ~= nil do
			local is = rec[p].class.is
			if is.WorldRoot then
				return p
			elseif rec[p].class.name == "JointsService" then
				return if rec[i].class.is.JointInstance then S.workspace else nil
			end
			p = rec[p].parent
		end
		return nil
	end
	local function fast(p): boolean
		local r = rec[p]
		return r.props.Anchored == true or r.stands == true
	end
	local function part_of(attachment)
		local up = rec[attachment].parent
		while up ~= nil and rec[up].class.is.Attachment do
			up = rec[up].parent
		end
		return up
	end
	local function ends(r): (any, any)
		if not r.class.is.Constraint then
			return kept(r, "Part0"), kept(r, "Part1")
		end
		local a, b = kept(r, "Attachment0"), kept(r, "Attachment1")
		return a and part_of(a), b and part_of(b)
	end

	-- Of two joints, the one whose class stands first here holds. What isn't here never does.
	local RANK = { Weld = 4, ManualWeld = 4, Snap = 4, Glue = 4, ManualGlue = 4, WeldConstraint = 3, RigidConstraint = 3.5, Motor = 2, Motor6D = 1 }
	local NAMED = { Torso = 1, HumanoidRootPart = 2 }

	local G = S.grid -- in which order a search finds them (`grid.luau`)
	local stamps = 0
	local todo: { any } = {}
	local added: { any } = {}
	local comes = 0
	local fresh: { any } = {} -- bodies of several parts, with something to `take_up`

	local function again(p)
		local r = rec[p]
		if not r.todo then
			r.todo = true
			table.insert(todo, p)
		end
	end

	---------------------------------------------------------------------------
	-- Places
	---------------------------------------------------------------------------

	local function put(p, r, to)
		if r.props.CFrame == to then
			return
		end
		r.props.CFrame = to
		stamps += 1
		if S.stir ~= nil then
			S.stir(r)
		end
		r.stamp = stamps
		S.values.clear(r, "CFrame")
		if r.near ~= nil then
			S.near.moved(r)
		end
		if S.grid.on then
			S.grid.changed(p, r, "CFrame")
		end
	end
	-- Where a joint has its other part, seen from `up`.
	local function apart(j, up)
		local r = rec[j]
		local is = r.class.is
		if is.JointInstance then
			local c0, c1 = get(j, r, "C0"), get(j, r, "C1")
			local turn = if is.Motor6D then r.turned elseif is.Motor and kept(r, "CurrentAngle") then CFrame.Angles(0, 0, kept(r, "CurrentAngle")) else nil
			if kept(r, "Part0") == up then
				return (if turn then c0 * turn else c0) * c1:Inverse()
			end
			-- The older class turns the same way round seen from either side.
			return (if turn then c1 * (if is.Motor6D then turn:Inverse() else turn) else c1) * c0:Inverse()
		elseif is.RigidConstraint then
			return if rec[kept(r, "Attachment0")].parent == up then r.ends[1] * r.ends[2]:Inverse() else r.ends[2] * r.ends[1]:Inverse()
		end
		return if r.link[1] == up then r.link[3] else r.link[3]:Inverse()
	end
	local function fit(p, r, node)
		local up = node.up
		local over = rec[up].stamp or 0
		if node.seen ~= over then
			put(p, r, at_of(up) * apart(node.joint, up))
			node.seen, node.waits = over, nil
		end
	end
	-- A part's own way up to its root, and each on it in its place.
	local function put_right(p)
		local r = rec[p]
		local node = r.node
		if node ~= nil and node.up ~= nil then
			put_right(node.up)
			fit(p, r, node)
		end
	end
	local function put_all(root)
		local queue, n = { root }, 1
		while queue[n] do
			local p = queue[n]
			for _, k in rec[p].node.kids do
				local r = rec[k]
				if r.node.waits ~= (rec[p].stamp or 0) then
					fit(k, r, r.node)
				end
				table.insert(queue, k)
			end
			n += 1
		end
	end

	---------------------------------------------------------------------------
	-- What hangs together
	---------------------------------------------------------------------------

	local function size_of(p, r): (number, number)
		local s = get(p, r, "Size")
		local tier = if r.class.is.Seat or r.class.is.VehicleSeat then 3 else NAMED[r.props.Name] or 0
		return tier, math.max(s.x * s.y, s.y * s.z, s.x * s.z)
	end
	-- What counts of a part, before its size: not `Massless`, then its `RootPriority`.
	local function weight(p)
		local r = rec[p]
		local tier, face = size_of(p, r)
		return { if r.props.Massless == true then 0 else 1, kept(r, "RootPriority") or 0, tier, face, r.made }
	end
	local function before(a, b): boolean
		for k = 1, #a do
			if a[k] ~= b[k] then
				return a[k] > b[k]
			end
		end
		return false
	end

	-- `todo` are parts of which a joint went, or that count otherwise now, and `added` are joints that came since the last
	-- `settle`. Trees are kept from one to the next: in which order a part has what hangs on it, `GetConnectedParts` shows.
	local function top_of(p)
		local node = rec[p].node
		while node ~= nil and node.up ~= nil do
			p = node.up
			node = rec[p].node
		end
		return p
	end
	local function body_of(p)
		return rec[top_of(p)].node.body
	end
	local function node_of(p)
		local r = rec[p]
		local node = r.node
		if node == nil then
			node = { kids = {} }
			r.node = node
		end
		return node
	end
	local function drop(list, one)
		local at = table.find(list, one)
		if at then
			list[at] = list[#list]
			list[#list] = nil
		end
	end
	-- Every part of a tree, its top first.
	local function parts_of(top): { any }
		local out, n = { top }, 1
		while out[n] do
			local node = rec[out[n]].node
			for _, k in if node ~= nil then node.kids else {} do
				table.insert(out, k)
			end
			n += 1
		end
		return out
	end
	-- `p` hangs on nothing any more, and what hangs on it stays.
	local function cut(p)
		local node = rec[p].node
		if node ~= nil and node.up ~= nil then
			local over = rec[node.up].node
			drop(over.kids, p)
			local body = rec[top_of(p)].node.body
			if body ~= nil then
				body.gone = true
			end
			node.up, node.joint, node.seen, node.waits = nil, nil, nil, nil
			if G.on then
				G.split(parts_of(p))
			end
		end
	end
	-- The whole tree hangs on `p` now.
	local function turn_to(p)
		local way, at = { p }, rec[p].node.up
		while at ~= nil do
			table.insert(way, at)
			at = rec[at].node.up
		end
		local body = rec[way[#way]].node.body
		rec[way[#way]].node.body = nil
		local joints = {}
		for k = 1, #way - 1 do
			joints[k] = rec[way[k]].node.joint
		end
		for k = 1, #way - 1 do
			local kid, over = rec[way[k]].node, rec[way[k + 1]].node
			drop(over.kids, way[k])
			table.insert(kid.kids, way[k + 1])
			over.up, over.joint, over.seen, over.waits = way[k], joints[k], nil, nil
		end
		local node = rec[p].node
		node.up, node.joint, node.seen, node.waits, node.body = nil, nil, nil, nil, body
	end
	local function hang(p, on, j)
		if rec[p].node.up ~= nil then
			turn_to(p)
		end
		local node = rec[p].node
		if node.body ~= nil then
			node.body.gone = true
			node.body = nil
		end
		node.up, node.joint, node.seen = on, j, nil
		table.insert(rec[on].node.kids, p)
	end
	local function fresh_body(root, pulled: boolean?)
		local node = rec[root].node
		if node == nil then
			return
		end
		if node.body ~= nil then
			node.body.gone = true
			node.body = nil
		end
		if #node.kids == 0 then
			rec[root].node = nil
		else
			node.body = { root = root, listed = true, pulled = pulled }
			for _, p in parts_of(root) do
				rec[p].node.waits = nil
			end
			table.insert(fresh, node.body)
		end
	end
	local function worth(j, a, b)
		local r = rec[j]
		local by = if a[3] ~= b[3] then (if a[3] > b[3] then a else b) elseif a[4] > b[4] then a else b
		return { RANK[r.class.name] or 0, math.max(a[1], b[1]), math.max(a[2], b[2]), by[3], by[4], r.made }
	end
	-- Of joints in a ring one is left out: the best stay. All that is anchored is one ground.
	local function of_rings(ties: { any }): { any }
		table.sort(ties, function(a, b)
			return before(a[4], b[4])
		end)
		local over, stay = {}, {}
		local function top(p)
			if fast(p) then
				return "ground"
			end
			while over[p] ~= nil do
				p = over[p]
			end
			return p
		end
		for _, tie in ties do
			local x, y = top(tie[1]), top(tie[2])
			if x ~= y then
				if x == "ground" then
					over[y] = "ground"
				else
					over[x] = y
				end
				table.insert(stay, tie)
			end
		end
		return stay
	end

	-- What a rope, a hinge or the like holds to something else, of all parts of a tree: each such joint, once.
	local function pulls_of(parts: { any }): { any }
		local out = {}
		for _, p in parts do
			for _, j in rec[p].ties or {} do
				local r = rec[j]
				if RANK[r.class.name] == nil and r.names[2] ~= nil and not (fast(r.names[1]) and fast(r.names[2])) then
					table.insert(out, { r.names[1], r.names[2], j })
				end
			end
		end
		return out
	end
	local function is_pulled(top): boolean
		local r = rec[top]
		if r.node ~= nil and r.node.body ~= nil then
			return r.node.body.pulled == true
		end
		return #pulls_of(parts_of(top)) > 0
	end
	-- The trees that such joints link with this one, by their tops, and those joints.
	local function linked(top): ({ any }, { any })
		local tops, seen, ties, tied, n = { top }, { [top] = true }, {}, {}, 1
		while tops[n] do
			for _, tie in pulls_of(parts_of(tops[n])) do
				if not tied[tie[3]] then
					tied[tie[3]] = true
					table.insert(ties, tie)
					for k = 1, 2 do
						local other = top_of(tie[k])
						if not seen[other] then
							seen[other] = true
							table.insert(tops, other)
						end
					end
				end
			end
			n += 1
		end
		return tops, ties
	end
	-- Whether the tree of `a` stays as it is when it is joined to the tree of `b`: the one with the better root does.
	local function leads(a, b): boolean
		local function best(top)
			local it = weight(top)
			local still = fast(top)
			for _, other in if is_pulled(top) then linked(top) else {} do
				still = still or fast(other)
				local w = weight(other)
				if before(w, it) then
					it = w
				end
			end
			return it, still
		end
		if fast(a) or fast(b) then
			return fast(a)
		end
		local x, still = best(a)
		local y, its_still = best(b)
		if still ~= its_still then
			return still
		end
		return not before(y, x)
	end
	local function join(a, b, j)
		node_of(a)
		node_of(b)
		local x, y = top_of(a), top_of(b)
		local first = leads(x, y)
		if G.on then
			G.join(if first then x else y, if first then y else x)
		end
		if first then
			hang(b, a, j)
		else
			hang(a, b, j)
		end
	end

	-- Which part is the root. The best one, and of several as good the one that was made last. But a tree that hangs on
	-- another by a hinge, a rope or the like has the part with the hinge for its root, however small that is.
	local function root_it(top, done)
		if done[top] then
			return
		end
		done[top] = true
		local tops, ties = { top }, {}
		if #pulls_of(parts_of(top)) > 0 then
			tops, ties = linked(top)
		end
		local weights, best = {}, {}
		for _, one in tops do
			local it = one
			for _, p in parts_of(one) do
				weights[p] = weight(p)
				if not fast(it) and (fast(p) or before(weights[p], weights[it])) then
					it = p
				end
			end
			best[one] = it
		end
		if #ties > 0 then
			for _, tie in ties do
				tie[4] = worth(tie[3], weights[tie[1]], weights[tie[2]])
			end
			table.sort(ties, function(a, b)
				return before(a[4], b[4])
			end)
			local first, order = nil, table.clone(tops)
			table.sort(order, function(a, b)
				if fast(a) ~= fast(b) then
					return fast(a)
				end
				return before(weights[best[a]], weights[best[b]])
			end)
			local been = {}
			for _, one in order do
				if been[one] then
					continue
				end
				been[one] = true
				-- As the best of the joints lead away from what was reached.
				local found = true
				while found do
					found = false
					for _, tie in ties do
						local x, y = top_of(tie[1]), top_of(tie[2])
						if been[x] ~= been[y] then
							local to = if been[x] then y else x
							been[to], found = true, true
							if not fast(to) then
								best[to] = if been[x] and to == y then tie[2] else tie[1]
							end
							break
						end
					end
				end
			end
		end
		for _, one in tops do
			local root = best[one]
			if rec[root].node ~= nil then
				if root ~= one then
					turn_to(root)
				end
				done[root] = true
				fresh_body(root, #ties > 0)
			end
			if G.on then
				G.rooted(root)
			end
		end
	end

	-- A joint more. Where its parts hang together already, by a ring or by the ground, the worst joint of the ring goes.
	local function add(j, a, b)
		local x, y = top_of(a), top_of(b)
		if x == y or fast(x) and fast(y) then
			local over, at = {}, a
			while at ~= nil do
				over[at] = true
				at = rec[at].node and rec[at].node.up
			end
			local worst, it = worth(j, weight(a), weight(b)), nil
			local function look(p, til)
				while p ~= nil and p ~= til do
					local node = rec[p].node
					if node == nil or node.up == nil then
						return
					end
					local its = worth(node.joint, weight(p), weight(node.up))
					if before(worst, its) then
						worst, it = its, p
					end
					p = node.up
				end
			end
			local meet = b
			while meet ~= nil and not over[meet] do
				meet = rec[meet].node and rec[meet].node.up
			end
			look(a, meet)
			look(b, meet)
			if it == nil then
				return
			end
			cut(it)
		end
		join(a, b, j)
	end

	local function settle()
		if #todo == 0 and #added == 0 then
			return
		end
		local start, came = todo, added
		todo, added = {}, {}
		for _, first in start do
			rec[first].todo = nil
		end
		local is_new = {}
		for _, one in came do
			if rec[one[1]].came == one[2] then
				is_new[one[1]] = true
			end
		end
		local seen, touched = {}, {}
		for _, first in start do
			if seen[first] then
				continue
			end
			-- All that hangs together there, by any joint.
			seen[first] = true
			local all, ties, tied, n = { first }, {}, {}, 1
			while all[n] do
				for _, j in rec[all[n]].ties or {} do
					local r = rec[j]
					if not tied[j] and not is_new[j] and RANK[r.class.name] ~= nil then
						tied[j] = true
						for _, p in r.names do
							if not seen[p] then
								seen[p] = true
								table.insert(all, p)
							end
						end
						if not (fast(r.names[1]) and fast(r.names[2])) then
							table.insert(ties, { r.names[1], r.names[2], j })
						end
					end
				end
				n += 1
			end
			local weights = {}
			for _, p in all do
				weights[p] = weight(p)
			end
			for _, tie in ties do
				tie[4] = worth(tie[3], weights[tie[1]], weights[tie[2]])
			end
			local on, stay = {}, of_rings(ties)
			for _, tie in stay do
				on[tie[3]] = true
			end
			for _, p in all do
				local node = rec[p].node
				if node ~= nil and node.up ~= nil and not on[node.joint] then
					cut(p)
				end
				table.insert(touched, p)
			end
			for _, tie in stay do
				local a, b, j = tie[1], tie[2], tie[3]
				local x, y = node_of(a), node_of(b)
				if not (x.up == b and x.joint == j or y.up == a and y.joint == j) then
					join(a, b, j)
				end
			end
		end
		for _, one in came do
			local j = one[1]
			if rec[j].came == one[2] then
				is_new[j] = nil
				local names = rec[j].names
				if not (fast(names[1]) and fast(names[2])) then
					add(j, names[1], names[2])
				end
				table.insert(touched, names[1])
				table.insert(touched, names[2])
			end
		end
		local done = {}
		for _, p in touched do
			root_it(top_of(p), done)
		end
	end
	T.settle, T.world_of = settle, world_of

	-- Each part goes where its joint wants it.
	local function take_up()
		settle()
		if #fresh == 0 then
			return
		end
		local all = fresh
		fresh = {}
		for _, body in all do
			if not body.gone then
				put_all(body.root)
				if G.on then
					G.check(body.root)
				end
				body.held = true
				body.listed = nil
			end
		end
	end
	T.take_up = take_up
	for _, name in { "along", "around" } do
		local plainly = S.near[name]
		S.near[name] = function(...)
			take_up()
			return plainly(...)
		end
	end

	---------------------------------------------------------------------------
	-- Joints
	---------------------------------------------------------------------------

	-- The last one takes its place (0.751).
	local function out_of(list, j)
		if list ~= nil then
			drop(list, j)
		end
	end
	-- A joint less, though it held nothing: what hangs together there isn't `held` any more.
	local function loosen(p)
		local node = rec[p].node
		if node ~= nil then
			local top = top_of(p)
			if rec[top].node.body ~= nil then
				fresh_body(top, rec[top].node.body.pulled)
			end
		end
	end
	local function untie(j, r)
		for _, p in r.names or {} do
			local its = rec[p]
			out_of(its.named, j)
			if r.on then
				out_of(its.ties, j)
				if RANK[r.class.name] == nil or its.node ~= nil and its.node.joint == j then
					cut(p)
					again(p)
				end
				loosen(p)
			end
			if #its.named == 0 then
				its.named, its.ties = nil, nil
			end
		end
		r.names, r.on, r.came = nil, nil, nil
	end
	local coming = {} -- how two parts lay when what holds them came into the world, before the later of them did
	local function link(r, a, b)
		local old = r.link
		local now = coming[r] or T.place(a):Inverse() * T.place(b)
		if old ~= nil and old[1] == a and old[2] == b then
			if not r.switched then
				return
			end
			r.switched = nil
			-- Switched off and on again with less than a hundred-thousandth between, it is as before.
			local x, y = { now:GetComponents() }, { old[3]:GetComponents() }
			local near = true
			for k = 1, 12 do
				near = near and math.abs(x[k] - y[k]) < 1e-5
			end
			if near then
				return
			end
		end
		r.link, r.switched = { a, b, now }, nil
	end
	-- A RigidConstraint keeps where its two Attachments were when it joined. That one of them was moved, it only takes up
	-- in a step of physics.
	local rigid = {}
	local function look_at_ends(r)
		r.ends = { rec[kept(r, "Attachment0")].props.CFrame or whole, rec[kept(r, "Attachment1")].props.CFrame or whole }
	end
	-- Constraints that hold a part with one end, and what says so.
	local ONE_END = {
		VectorForce = "either", Torque = "either", LinearVelocity = "RelativeTo", AngularVelocity = "RelativeTo", AlignPosition = "Mode", AlignOrientation = "Mode",
	}
	-- What a joint names, or whether it is there, changed.
	local function look_at(j)
		local r = rec[j]
		local world = world_of(j)
		local a, b = ends(r)
		if a ~= nil and not rec[a].class.is.BasePart then
			a = nil
		end
		if b ~= nil and not rec[b].class.is.BasePart then
			b = nil
		end
		if r.class.is.Constraint and (b ~= nil or ONE_END[r.class.name]) then
			-- Some hold a part to the world, and most of those then don't count their second end.
			local alone = ONE_END[r.class.name]
			local to = if alone == nil or alone == "either" then nil else get(j, r, alone).Name
			if to ~= nil and to ~= "Attachment1" and to ~= "TwoAttachment" then
				b = nil
			elseif b == nil and (to == "TwoAttachment" or to == "Attachment1" and r.class.name == "LinearVelocity") then
				a = nil
			end
		elseif r.class.is.Constraint then
			a = nil
		end
		local names, on = nil, false
		if world ~= nil and a ~= nil and a ~= b and (b ~= nil or r.class.is.Constraint and not r.class.is.RigidConstraint) then
			names = { a, b }
			on = get(j, r, "Enabled") and world_of(a) == world and (b == nil or world_of(b) == world)
		end
		local was = r.names
		if was ~= nil and names ~= nil and was[1] == a and was[2] == b and (r.on or false) == on then
			return
		end
		untie(j, r)
		if names == nil then
			return
		end
		if on and r.class.is.WeldConstraint then
			link(r, a, b)
		elseif on and r.class.is.RigidConstraint then
			look_at_ends(r)
		end
		r.names, r.on, r.world = names, on, world
		for _, p in names do
			local its = rec[p]
			its.named, its.ties = its.named or {}, its.ties or {}
			table.insert(its.named, j)
			if on then
				table.insert(its.ties, j)
				if b ~= nil and RANK[r.class.name] == nil then
					again(p)
				end
			end
		end
		if on and RANK[r.class.name] ~= nil then
			comes += 1
			r.came = comes
			table.insert(added, { j, comes })
		end
	end

	local function is_joint(is): boolean
		return (is.JointInstance or is.WeldConstraint or is.Constraint) and not (is.VelocityMotor or is.NoCollisionConstraint)
	end
	local function look(j)
		look_at(j)
		if G.on then
			settle()
		end
	end
	local JOINT_NAMES = { Part0 = true, Part1 = true, Enabled = true, Attachment0 = true, Attachment1 = true }
	local function waits_for(j)
		settle()
		for _, p in rec[j].names or {} do
			local node = rec[p].node
			if node ~= nil and node.joint == j then
				node.seen = nil
				node.waits = if body_of(p).held and rec[j].class.is.Motor then rec[node.up].stamp or 0 else nil
				local body = body_of(p)
				if not body.listed then
					body.listed = true
					table.insert(fresh, body)
				end
			end
		end
	end
	-- A `Transform` that was written goes into effect with the next step of physics, and only there a motor turns by itself.
	local MOTOR_TURNS = { CurrentAngle = true, DesiredAngle = true, MaxVelocity = true }
	local turning, spinning = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
	function T.turns(j)
		turning[j] = true
	end
	local function turn_all()
		for j in spinning do
			rec[j].spins = rec[j].spins or rec[j].on
		end
		for j in turning do
			local r = rec[j]
			if r.on then
				turning[j] = nil
				local to = kept(r, "Transform")
				r.turned = if to == whole then nil else to
				waits_for(j)
				for _, p in r.names do
					local node = rec[p].node
					if node ~= nil and node.joint == j then
						node.waits = nil
					end
				end
			end
		end
	end
	local function joint_changed(j, r, key: string, now, was)
		if r.side ~= server then
			return
		elseif JOINT_NAMES[key] then
			comes += 1
			r.switched = true
			if key == "Part0" or key == "Attachment0" then
				r.at0 = comes
			elseif key == "Part1" or key == "Attachment1" then
				r.at1 = comes
			end
			if key == "Attachment0" or key == "Attachment1" then
				if was ~= nil and was ~= NIL then
					out_of(rec[was].tied, j)
				end
				if now ~= nil then
					rec[now].tied = rec[now].tied or {}
					table.insert(rec[now].tied, j)
				end
			end
			look(j)
		elseif key == "C0" or key == "C1" then
			waits_for(j)
		elseif ONE_END[r.class.name] == key then
			look(j)
		elseif MOTOR_TURNS[key] and r.class.is.Motor then
			if key == "CurrentAngle" and r.class.is.Motor6D then
				-- What waits in `Transform` comes with it, and the angle only counts where there is none.
				local to = kept(r, "Transform") or whole
				if turning[j] or to == whole then
					r.turned = if to ~= whole then to else CFrame.Angles(0, 0, now or 0)
				end
				turning[j] = nil
			end
			if key == "CurrentAngle" then
				waits_for(j)
			end
			local off = (kept(r, "DesiredAngle") or 0) ~= (kept(r, "CurrentAngle") or 0) and (kept(r, "MaxVelocity") or 0) ~= 0
			spinning[j] = if off then true else nil
		end
	end
	local function attachment_changed(_, r, key: string)
		if key == "CFrame" and r.tied ~= nil then
			for _, j in r.tied do
				if rec[j].on and rec[j].class.is.RigidConstraint then
					rigid[j] = true
				end
			end
		end
	end

	-- Physics that isn't here: whether a loose part is still where it was put, and as fast. Before the next step of physics
	-- nothing moved it, and nothing does where there is no gravity, nothing pulls and nothing touches.
	-- `put_at` and `sped_at` of a part are the step it was given its place and its speed at.
	local ticks, pulled = 0, 0
	function T.rests(p, what: string): boolean
		settle()
		local node = rec[p].node
		local r = if node ~= nil then rec[top_of(p)] else rec[p]
		while node ~= nil and node.up ~= nil do
			if rec[node.joint].spins then
				return false
			end
			node = rec[node.up].node
		end
		if r.props.Anchored == true or r.stands then
			return true
		end
		local since = if string.find(what, "Velocity", 1, true) then r.sped_at else r.put_at
		return (since or 0) >= pulled and not r.adrift
	end
	local function drift(world)
		local pulls = {}
		local function look(i)
			for _, k in rec[i].kids do
				local r = rec[k]
				local is = r.class.is
				if is.BodyMover then
					pulls[T.root(i)] = true
				elseif is.Humanoid or is.ControllerManager then
					for _, d in I.methods.GetDescendants(i) do
						if rec[d].class.is.BasePart then
							pulls[T.root(d)] = true
						end
					end
				elseif is.Constraint and not is.RigidConstraint and r.class.name ~= "NoCollisionConstraint" and get(k, r, "Enabled") then
					local a, b = ends(r)
					for _, p in { a, b } do
						pulls[T.root(p)] = true
					end
				end
				look(k)
			end
		end
		look(world)
		local function box(p): (vector, vector)
			local at, s = at_of(p), get(p, rec[p], "Size") / 2
			return at.Position, vector.abs(at.XVector) * s.x + vector.abs(at.YVector) * s.y + vector.abs(at.ZVector) * s.z
		end
		for _, p in I.methods.GetDescendants(world) do
			local r = rec[p]
			if not r.class.is.BasePart or r.class.name == "Terrain" or fast(p) then
				continue
			end
			local root = T.root(p)
			local its = rec[root]
			if fast(root) or its.adrift then
				continue
			elseif pulls[root] or (kept(its, "AssemblyLinearVelocity") or vector.zero) ~= vector.zero or (kept(its, "AssemblyAngularVelocity") or vector.zero) ~= vector.zero then
				its.adrift = true
			elseif get(p, r, "CanCollide") then
				local at, half = box(p)
				for _, other in S.near.around(world, at, vector.magnitude(half)) do
					if other ~= p and rec[other].class.is.BasePart and T.root(other) ~= root and get(other, rec[other], "CanCollide") then
						local there, its_half = box(other)
						local gap = vector.abs(there - at) - half - its_half
						if math.max(gap.x, gap.y, gap.z) < 0 then
							its.adrift = true
							break
						end
					end
				end
			end
		end
	end
	-- Where a step of physics would be. `T.steps` counts them.
	T.steps = 0
	function T.step()
		take_up()
		ticks += 1
		T.steps = ticks
		for j in rigid do
			if rec[j].on then
				look_at_ends(rec[j])
				waits_for(j)
			end
		end
		table.clear(rigid)
		if get(S.workspace, rec[S.workspace], "Gravity") ~= 0 then
			pulled = ticks
		else
			drift(S.workspace)
		end
		turn_all()
	end

	local PART_WEIGHS = { Anchored = true, Massless = true, RootPriority = true, Size = true, Name = true }
	local function part_changed(p, r, key: string, now, was)
		if key == "Anchored" and now == false then
			r.put_at, r.sped_at = ticks, ticks
		end
		if key == "Material" and r.named ~= nil then
			T.place(p) -- in a running game. In a task of Open Cloud, where physics stands still, it stays where it is
		end
		if r.ties ~= nil and PART_WEIGHS[key] and (key ~= "Name" or NAMED[now] ~= NAMED[was]) then
			if G.on and key ~= "Anchored" then
				G.weighs(p)
			end
			again(p)
			if G.on then
				settle()
			end
		end
	end
	-- Which of them each class of Instances has, by its name.
	setmetatable(S.hands.after, {
		__index = function(all, name: string)
			local class = I.class(name)
			local is = class and class.is or {}
			local f = if is.BasePart then part_changed
				elseif is.Attachment then attachment_changed
				elseif (is.JointInstance or is.WeldConstraint or is.Constraint) and not (is.VelocityMotor or is.NoCollisionConstraint) then joint_changed
				else false
			all[name] = f
			return f
		end,
	})

	-- The joints that name a part, the one that named it last first.
	function T.named_last(p): { any }
		local out = table.clone(rec[p].named or {})
		local at = {}
		for k, j in out do
			local r = rec[j]
			at[j] = { (if r.names[1] == p then r.at0 else r.at1) or 0, k }
		end
		table.sort(out, function(a, b)
			local x, y = at[a], at[b]
			return if x[1] ~= y[1] then x[1] > y[1] else x[2] < y[2]
		end)
		return out
	end
	-- `i` has another place in the tree of Instances now, and `all` that is in it, or is in the game for the first time
	-- (`came`). What leaves a world lets go of its joints first, each part of the last one first. What comes into one comes
	-- one by one, and a joint is there with the last of itself and its parts: of those that come with one part the one that
	-- named it last is first.
	function T.parented(i, all: { any }, came: boolean)
		local joints, seen = nil, {}
		local function also(j)
			if not seen[j] then
				seen[j] = true
				joints = joints or {}
				table.insert(joints, { j, #joints })
			end
		end
		for _, d in all do
			local r = rec[d]
			local is = r.class.is
			if is.BasePart and came then
				r.put_at, r.sped_at, r.adrift = ticks, ticks, nil
			end
			for _, j in r.named or r.tied or {} do
				also(j)
			end
			if is_joint(is) then
				also(d)
			end
		end
		if joints == nil then
			if G.on then
				G.parent(i, rec[i].parent)
			end
			return
		end
		local world = world_of(i)
		if rec[i].class.is.WorldRoot then
			world = i
		end
		for _, d in all do
			local r = rec[d]
			local named = r.named
			if named ~= nil then
				for _, j in T.named_last(d) do
					local its = rec[j]
					if its.names ~= nil and (world ~= its.world or world_of(j) ~= its.world) then
						untie(j, its)
						if G.on then
							settle()
						end
					end
				end
			elseif r.names ~= nil and world_of(d) ~= r.world then
				untie(d, r)
			end
		end
		-- As they come: each after what is in it, but the first one, if it is a part.
		local order, at = {}, {}
		local function each(d)
			for _, k in rec[d].kids do
				each(k)
			end
			if d ~= i or not rec[i].class.is.BasePart then
				table.insert(order, d)
			end
		end
		if rec[i].class.is.BasePart then
			table.insert(order, i)
		end
		each(i)
		for k, d in order do
			at[d] = k
		end
		for _, one in joints do
			local r = rec[one[1]]
			local a, b = ends(r)
			local x, y = a and at[a] or 0, b and at[b] or 0
			one[3] = math.max(x, y, at[one[1]] or 0)
			one[4] = if x >= y then r.at0 or 0 else r.at1 or 0
		end
		table.sort(joints, function(a, b)
			if a[3] ~= b[3] then
				return a[3] < b[3]
			elseif a[4] ~= b[4] then
				return a[4] > b[4]
			end
			return a[2] < b[2]
		end)
		local n = 1
		for k, d in order do
			local its = rec[d]
			if G.on and its.class.is.BasePart then
				G.comes(d)
			elseif world ~= nil and its.class.is.WeldConstraint then
				local a, b = ends(its)
				if a ~= nil and b ~= nil then
					coming[its] = T.place(a):Inverse() * T.place(b)
				end
			end
			while joints[n] ~= nil and joints[n][3] <= k do
				look(joints[n][1])
				n += 1
			end
		end
		table.clear(coming)
	end
	-- A search asks for the first time, and these came before it did.
	function T.watched(parts: { any })
		settle()
		local joints = {}
		for _, p in parts do
			local node = rec[p].node
			if node ~= nil and node.up ~= nil then
				table.insert(joints, node.joint)
			end
		end
		table.sort(joints, function(a, b)
			return rec[a].came < rec[b].came
		end)
		for _, j in joints do
			local names = rec[j].names
			local x, y = rec[names[1]].cubes, rec[names[2]].cubes
			if x ~= nil and y ~= nil then
				if not fast(x.root) and (fast(y.root) or before(weight(y.root), weight(x.root))) then
					x, y = y, x
				end
				G.join(x.root, y.root)
			end
		end
		for _, p in parts do
			G.rooted(top_of(p))
		end
	end

	---------------------------------------------------------------------------
	-- What others ask
	---------------------------------------------------------------------------

	-- Where a part is.
	function T.place(p)
		settle()
		put_right(p)
		return at_of(p)
	end
	function T.root(p)
		settle()
		return top_of(p)
	end
	-- All that hang together with a part, the root first.
	function T.all(p): { any }
		settle()
		local node = rec[p].node
		if node == nil then
			return { p }
		end
		local out, n = { top_of(p) }, 1
		while out[n] do
			for _, k in rec[out[n]].node.kids do
				table.insert(out, k)
			end
			n += 1
		end
		return out
	end
	-- Where each is as the root sees it, for what `T.all` gave.
	function T.seen(all): { [any]: any }
		local out = { [all[1]] = whole }
		for k = 2, #all do
			local node = rec[all[k]].node
			out[all[k]] = out[node.up] * apart(node.joint, node.up)
		end
		return out
	end
	-- The same as `GetConnectedParts` says them: with `deep`, a loose body's from its root, the joint that was put in last
	-- first, and an anchored one's from the part that is asked.
	function T.beside(p, deep: boolean): { any }
		settle()
		local out = { p }
		local r = rec[p]
		if deep then
			local world = world_of(p)
			if world == nil then
				return {}
			end
			local root = T.root(p)
			if not fast(root) and (world == S.workspace or world_of(world) == nil) then
				out = {}
				local function walk(at)
					table.insert(out, at)
					local node = rec[at].node
					if node ~= nil then
						for k = #node.kids, 1, -1 do
							walk(node.kids[k])
						end
					end
				end
				walk(root)
				return out
			end
		end
		local seen, stack = { [p] = true }, { p }
		while #stack > 0 do
			local at = table.remove(stack)
			for _, j in rec[at].ties or {} do
				if RANK[rec[j].class.name] ~= nil then
					local a, b = ends(rec[j])
					local other = if a == at then b else a
					if not deep or not seen[other] then
						seen[other] = true
						table.insert(out, other)
						if deep then
							table.insert(stack, other)
						end
					end
				end
			end
		end
		return out
	end
	-- Whether a joint is the one that holds its two parts.
	function T.holds(j): boolean
		settle()
		for _, p in rec[j].names or {} do
			local node = rec[p].node
			if node ~= nil and node.joint == j then
				return true
			end
		end
		return false
	end

	---------------------------------------------------------------------------
	-- A part that is given a place
	---------------------------------------------------------------------------

	local plain = false
	local function plainly(p, to)
		plain = true
		I.set(p, rec[p], "CFrame", to)
		plain = false
	end
	-- The joint's own side of `p` is where `p` is now, so that its other part stays.
	local function own_side(j, p)
		local r = rec[j]
		local is = r.class.is
		if not is.JointInstance then
			return
		end
		local other = if r.names[1] == p then r.names[2] else r.names[1]
		local here, there = at_of(p), at_of(other)
		-- However the motor is turned: that turns the part once more.
		if r.names[1] == p then
			r.props.C0 = S.kept_straight(j, r, "C0", here:Inverse() * there * get(j, r, "C1"))
		else
			r.props.C1 = S.kept_straight(j, r, "C1", here:Inverse() * there * get(j, r, "C0"))
		end
	end
	local function in_place(p)
		local node = rec[p].node
		local j = rec[node.joint]
		local turned = j.class.is.Motor and (j.turned ~= nil or (kept(j, "CurrentAngle") or 0) ~= 0)
		node.seen = if turned then nil else rec[node.up].stamp or 0
	end
	local function switch(j, on: boolean)
		rec[j].props.Enabled = on
		rec[j].switched = true
		look(j)
		I.changed(j, "Enabled")
	end
	-- By one of the other names of its place, a part goes alone. Its WeldConstraints are switched off for that long, so
	-- whatever they hold stays. Each other joint is changed on this part's side, silently, and what it holds stays too,
	-- but for what hangs on this part by a joint that came after the one that this part hangs on: that follows.
	local function alone(p, r, to)
		local off = {}
		for _, j in r.ties do
			if rec[j].class.is.WeldConstraint then
				table.insert(off, j)
			end
		end
		for _, j in off do
			switch(j, false)
		end
		settle()
		local node = r.node
		local by = node and node.joint
		local stay, follow, led = {}, false, {}
		local old = at_of(p)
		for _, j in r.ties or {} do
			local its = rec[j]
			local other = if its.names[1] == p then its.names[2] else its.names[1]
			local held = other ~= nil and rec[other].node
			local kid = held and held.joint == j
			if not (kid and follow) then
				if other ~= nil then
					T.place(other)
				end
				local agrees = other ~= nil and its.class.is.JointInstance and vector.magnitude((old * apart(j, p)).Position - at_of(other).Position) < 1e-3
				table.insert(stay, { j, kid and other, agrees })
			elseif its.class.is.JointInstance then
				table.insert(led, { j, other, T.place(other) })
			end
			follow = follow or j == by and j ~= nil
		end
		if by == nil then
			plainly(p, to)
		else
			put(p, r, to)
		end
		for _, one in stay do
			own_side(one[1], p)
			-- Of several joints to a part that hangs on this one, those that don't hold it are changed twice.
			local its = rec[one[1]]
			local other = if its.names[1] == p then its.names[2] else its.names[1]
			local held = other and rec[other].node
			-- But only one that has them where they are.
			if not one[2] and held and held.up == p and its.class.is.JointInstance and one[3] then
				local side = if its.names[1] == p then "C0" else "C1"
				its.props[side] = S.kept_straight(one[1], its, side, at_of(p):Inverse() * old * its.props[side])
			end
		end
		if by ~= nil then
			node.seen = nil
			-- What follows goes as `p` went, and then its joint is changed too. Under a motor that is turned `p` turns once more
			-- in between, so there it ends somewhere else, as on Roblox.
			local now = at_of(p)
			local by_all = T.place(p) * old:Inverse()
			for _, one in led do
				local its = rec[one[1]]
				local first = its.names[1] == p
				local side = if first then "C0" else "C1"
				its.props[side] = S.kept_straight(one[1], its, side, now:Inverse() * (by_all * one[3]) * get(one[1], its, if first then "C1" else "C0"))
				rec[one[2]].node.seen = nil
				put_right(one[2])
			end
		end
		for _, one in stay do
			if one[2] then
				rec[one[2]].node.seen = nil
			end
		end
		for _, j in off do
			switch(j, true)
		end
	end
	T.moves = { CFrame = true, Position = true, Orientation = true, Rotation = true }
	-- Whether it was done here, as for a part that hangs together with others.
	function T.write(p, r, key: string, to): boolean
		if plain then
			return false
		end
		settle()
		local node = r.node
		if node == nil then
			if key == "CFrame" or r.ties == nil or #r.ties == 0 then
				return false
			elseif get(p, r, key) == to then
				return true
			end
			alone(p, r, select(2, S.worked_set[`BasePart_{key}`](p, r, to)))
			return true
		end
		put_right(p)
		local up, body = node.up, body_of(p)
		if key == "CFrame" then
			if up == nil then
				plainly(p, to)
			elseif T.bulk then
				local was = at_of(p)
				plainly(p, to)
				put(p, r, was)
				in_place(p)
				return true
			else
				to = S.kept_straight(p, r, "CFrame", to)
				plainly(body.root, to * at_of(p):Inverse() * at_of(body.root)) -- in this order, to the last digit
			end
		else
			if get(p, r, key) == to then
				return true
			end
			to = select(2, S.worked_set[`BasePart_{key}`](p, r, to))
			alone(p, r, to)
		end
		if body.held and not body.gone then
			put_all(body.root)
			if G.on then
				G.check(body.root)
			end
		end
		return true
	end
	function T.sped(r)
		r.sped_at = ticks
	end
	-- `set` gave a part a place of its own.
	function T.moved(r, other: boolean?)
		if other and r.named ~= nil then
			stamps += 1
			r.stamp = stamps
		end
		r.put_at, r.adrift = ticks, nil
	end

	-- All of these go by themselves, and stay as they are to each other.
	function T.shift(parts: { any }, went: (any) -> any)
		local to, was = {}, {}
		for _, p in parts do
			was[p] = T.place(p)
			to[p] = went(was[p])
		end
		-- A root that comes after others of its body calls them back, and they follow it only when somebody asks, or when one
		-- that hangs on them has its turn after the root.
		local back, went_first = {}, {}
		for _, p in parts do
			local node = rec[p].node
			if node ~= nil and node.up ~= nil then
				local top = top_of(p)
				went_first[top] = went_first[top] or {}
				table.insert(went_first[top], p)
				if back[node.up] then
					put_right(node.up)
				end
			else
				for _, q in went_first[p] or {} do
					back[q] = true
					put(q, rec[q], was[q])
					rec[q].node.seen = nil
				end
			end
			plainly(p, to[p])
		end
		for _, p in parts do
			local node = rec[p].node
			if node ~= nil and node.up ~= nil then
				if back[p] then
					continue
				elseif to[node.up] ~= nil then
					in_place(p)
				else
					node.seen = nil
				end
			end
		end
		for _, p in parts do
			if rec[p].node ~= nil then
				local body = body_of(p)
				if body.held and not body.gone then
					put_all(body.root)
					if G.on then
						G.check(body.root)
					end
				end
			end
		end
	end
	-- Whether a joint grows with a model: not if one of its parts is outside.
	-- What it grows by: `by`, but from the size that this model gave it last.
	function T.grows(j, r, within: { [any]: boolean }, model, to: number, by: number): number?
		local a, b = kept(r, "Part0"), kept(r, "Part1")
		if a ~= nil and not within[a] or b ~= nil and not within[b] then
			return nil
		end
		if r.grown ~= nil and r.grown[1] == model then
			by = to / r.grown[2]
		end
		r.grown = { model, to }
		local link = r.link
		if link ~= nil then
			r.link = { link[1], link[2], link[3].Rotation + link[3].Position * by }
			for _, p in { link[1], link[2] } do
				local node = rec[p].node
				if node ~= nil and node.joint == j then
					node.seen = nil
				end
			end
		end
		return by
	end
	-- How fast a point goes that hangs together with a part. That puts no part in its place.
	function T.speed_at(p, at: vector): vector
		settle()
		local root = T.root(p)
		local its = rec[root]
		local v, turns = get(root, its, "AssemblyLinearVelocity"), get(root, its, "AssemblyAngularVelocity")
		if turns == vector.zero or its.props.Anchored == true then
			return v
		end
		return v + vector.cross(turns, at - get(root, its, "AssemblyCenterOfMass"))
	end
	-- The joints in a copy name their parts one after the other, as they lie in it.
	function T.copied_all(all: { any })
		for _, d in all do
			local r = rec[d]
			if r.props.Part0 ~= nil or r.props.Part1 ~= nil then
				comes += 1
				r.at0, r.at1 = comes, comes
			end
		end
	end
	-- A copy of a WeldConstraint holds its parts as that one does.
	function T.copied(j, copy, made)
		local link = rec[j].link
		if link ~= nil then
			rec[copy].link = { made[link[1]] or link[1], made[link[2]] or link[2], link[3] }
		end
	end
	-- The parts of a model that go with it by hand: of those that hang together, only the first.
	-- With `firsts` a part whose root is outside doesn't go at all.
	function T.led(parts: { any }, firsts: boolean?): { any }
		settle()
		local among, out, gone = {}, {}, {}
		for _, p in parts do
			among[p] = true
		end
		for _, p in parts do
			local node = rec[p].node
			local root = node and top_of(p)
			if root == nil or root == p then
				table.insert(out, p)
			elseif not firsts and not among[root] and not gone[root] then
				gone[root] = true
				table.insert(out, p)
			end
		end
		return out
	end

	return T
end
