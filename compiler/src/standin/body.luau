--!optimize 2
--!nolint
-- What Roblox does by itself with a model that has a Humanoid, and with what somebody can pick up, each as its real server
-- did it (`tests/standin/rigs.luau`, asked of 0.751 on 2026-12-29): limbs that nothing bumps into, a tool in the hand,
-- a hat on the head, the colours of `BodyColors`, and the `TouchInterest` in a handle that lies in the world.
return function(S)
	local I = S.inside
	local rec, get, set, gap = I.rec, I.get, I.set, I.gap
	local methods, make, set_parent = I.methods, I.make, I.set_parent
	I.own_sources[debug.info(1, "s")] = true
	local CFrame = S.CFrame

	-- Only what these are in is looked at, so that a game without them loses no time.
	local BODILY = { Humanoid = true, Tool = true, Accessory = true, Hat = true, Accoutrement = true, BodyColors = true, HumanoidDescription = true }
	function S.is_bodily(name: string): boolean
		return BODILY[name] == true
	end

	local LIMBS = { R6 = {}, R15 = {} }
	for name in string.gmatch("LeftUpperArm LeftLowerArm LeftHand RightUpperArm RightLowerArm RightHand LeftUpperLeg LeftLowerLeg LeftFoot RightUpperLeg RightLowerLeg RightFoot", "%w+") do
		LIMBS.R15[name] = false
	end
	LIMBS.R15.UpperTorso, LIMBS.R15.LowerTorso, LIMBS.R6.Torso = true, true, true
	for _, name in { "Left Arm", "Right Arm", "Left Leg", "Right Leg" } do
		LIMBS.R6[name] = false
	end
	local function colour_of(name: string, r15: boolean): string?
		if not r15 then
			return if LIMBS.R6[name] ~= nil then string.gsub(name, " ", "") .. "Color3" elseif name == "Head" then "HeadColor3" else nil
		elseif name == "Head" or string.find(name, "Torso$") and LIMBS.R15[name] then
			return if name == "Head" then "HeadColor3" else "TorsoColor3"
		elseif LIMBS.R15[name] == nil then
			return nil
		end
		local side = string.match(name, "^Left") or "Right"
		return side .. (if string.find(name, "Arm$") or string.find(name, "Hand$") then "Arm" else "Leg") .. "Color3"
	end

	local function kid_of(i, class: string, name: string?): any
		for _, k in rec[i].kids do
			local r = rec[k]
			if r.class.is[class] and (name == nil or r.props.Name == name) then
				return k
			end
		end
		return nil
	end
	-- A player's copy of what the server has, which gets there as the server left it.
	local function copied(i): boolean
		local side = rec[i].side
		return side ~= I.server and side.origin[i] ~= nil
	end
	local function in_workspace(i): boolean
		while i ~= nil do
			local r = rec[i]
			if r.class.name == "Workspace" then
				return true
			end
			i = r.parent
		end
		return false
	end
	local function is_r15(hum): boolean
		local rig = if rec[hum].bare == nil then get(hum, rec[hum], "RigType") else nil
		return rig ~= nil and rig.Name == "R15"
	end

	local function limbs(model)
		local hum = if rec[model].has_body then kid_of(model, "Humanoid") else nil
		if hum == nil then
			return
		end
		local kinds = if is_r15(hum) then LIMBS.R15 else LIMBS.R6
		local seen = {}
		for _, k in rec[model].kids do
			local r = rec[k]
			local name = r.props.Name
			local collides = if r.class.is.BasePart then kinds[name] else nil
			-- The first of a name is the limb.
			if collides ~= nil and not seen[name] then
				seen[name] = true
				-- Without a word to who listens.
				I.keep(k, r, "CanCollide", collides)
			end
		end
	end
	-- An old body's Humanoid knows its limbs from when it came: the first of each name, or none where that is no part. One
	-- that comes later takes the place (`tests/standin/learned.luau`).
	local function known_limbs(hum, model, but: any): { [string]: any }
		local h = rec[hum]
		if h.limbs == nil then
			local seen = {}
			for _, k in rec[model].kids do
				local r = rec[k]
				local name = r.props.Name
				if k ~= but and seen[name] == nil and colour_of(name, false) ~= nil then
					seen[name] = if r.class.is.BasePart then k else false
				end
			end
			h.limbs = seen
		end
		return h.limbs
	end
	local function limb_moved(i, old, parent)
		local name = rec[i].props.Name
		if colour_of(name, false) == nil then
			return
		end
		for _, p in { old, parent } do
			local hum = if rec[p].has_body then kid_of(p, "Humanoid") else nil
			if hum ~= nil then
				local all = known_limbs(hum, p, i)
				if p == parent then
					all[name] = i
				elseif all[name] == i then
					all[name] = false
				end
			end
		end
	end
	local function paint(colors, model)
		local hum = if model ~= nil and rec[model].class.is.Model then kid_of(model, "Humanoid") else nil
		if hum == nil then
			return
		end
		local r15 = is_r15(hum)
		local limbs = if r15 then nil else known_limbs(hum, model)
		local seen = {}
		for _, k in table.clone(rec[model].kids) do
			local r = rec[k]
			local name = colour_of(r.props.Name, r15)
			-- The first of a name is a new body's limb, also one that is no part.
			if name ~= nil and not seen[r.props.Name] and (limbs == nil or limbs[r.props.Name] == k) then
				seen[r.props.Name] = true
				if r.class.is.BasePart then
					set(k, r, "Color", get(colors, rec[colors], name))
				end
			end
		end
	end

	-- A handle that lies in the world waits to be touched.
	local function lies(handle, there: boolean)
		local has = kid_of(handle, "TouchTransmitter")
		if there and has == nil and get(handle, rec[handle], "CanTouch") then
			local t = make("TouchTransmitter", nil, true)
			rec[t].props.Name = "TouchInterest"
			set_parent(t, handle)
		elseif not there and has ~= nil and (rec[handle].touches or 0) == 0 then
			methods.Destroy(has)
		end
	end
	-- Roblox makes a joint only once: a copy brought its own.
	local function joined(class: string, name: string, parent, first: string, second: string, a, b): any
		for _, k in rec[parent].kids do
			local r = rec[k]
			if r.class.name == class and r.props.Name == name and get(k, r, first) == a and get(k, r, second) == b then
				return k, false
			end
		end
		local k = make(class, nil)
		rec[k].props.Name = name
		set(k, rec[k], first, a)
		set(k, rec[k], second, b)
		return k, true
	end
	local function weld(name: string, parent, first, second, c0, c1): any
		local w, new = joined("Weld", name, parent, "Part0", "Part1", first, second)
		if new then
			set(w, rec[w], "C0", c0)
			set(w, rec[w], "C1", c1)
			set_parent(w, parent)
		end
		return w
	end
	local function placed(part, at)
		if in_workspace(part) and not get(part, rec[part], "Anchored") then
			set(part, rec[part], "CFrame", at)
		end
	end

	-- Roblox makes a new body, and the hats of any, as large as the numbers in its Humanoid say, and puts the joints anew:
	-- not worked out here.
	local SIZES = { BodyHeightScale = true, BodyWidthScale = true, BodyDepthScale = true, HeadScale = true, BodyTypeScale = true, BodyProportionScale = true }
	local function not_sized(hum)
		for _, k in rec[hum].kids do
			local r = rec[k]
			if r.class.name == "NumberValue" and SIZES[r.props.Name] then
				gap(`can't say how large Roblox makes a body by the \`{r.props.Name}\` in its Humanoid: switch \`AutomaticScalingEnabled\` off to keep it as it is`)
			end
		end
	end
	local function body_sized(hum)
		local h = rec[hum]
		local model = h.parent
		if copied(hum) or model == nil or not in_workspace(model) or not is_r15(hum) or not get(hum, h, "AutomaticScalingEnabled") then
			return
		end
		for _, limb in rec[model].kids do
			if rec[limb].class.is.BasePart and (rec[limb].props.Name == "Head" or LIMBS.R15[rec[limb].props.Name] ~= nil) then
				not_sized(hum)
			end
		end
	end

	-- What each tool and hat hangs on. One that a body brought along from a place outside the Workspace, or that was put on
	-- there, hangs `aside`: the joint outlives the Humanoid and the way out of the game.
	local held = S.by_instance()
	-- A `Hat` that lies in the world keeps what it hung on by the head: only an `Accessory` is freed of that.
	local function let_go(thing, stays: boolean?)
		local h = held[thing]
		if h == nil then
			return
		end
		held[thing] = nil
		if rec[h.weld].parent ~= nil and not (stays and rec[h.weld].props.Name == "HeadWeld" and rec[thing].class.name ~= "Accessory") then
			methods.Destroy(h.weld)
		end
		if h.tool then
			set(h.handle, rec[h.handle], "CanCollide", true)
		end
	end
	local DOWN = CFrame.new(0, -1, 0, 1, 0, 0, 0, 0, 1, 0, -1, 0)
	local function grip(tool, handle, hum): boolean
		local rig = rec[tool].parent
		local arm, c0
		if is_r15(hum) then
			local whole = kid_of(rig, "BasePart", "HumanoidRootPart") or kid_of(rig, "BasePart", "UpperTorso")
			arm = if whole ~= nil then kid_of(rig, "BasePart", "RightHand") else nil
			local at = arm and kid_of(arm, "Attachment", "RightGripAttachment")
			c0 = if at ~= nil then get(at, rec[at], "CFrame") else CFrame.new(0, -0.2, 0) * DOWN.Rotation
		else
			local torso = kid_of(rig, "BasePart", "Torso")
			arm = if torso ~= nil and kid_of(torso, "JointInstance", "Right Shoulder") ~= nil then kid_of(rig, "BasePart", "Right Arm") else nil
			c0 = DOWN
		end
		if arm == nil then
			return false
		end
		local c1 = get(tool, rec[tool], "Grip")
		held[tool] = { tool = true, handle = handle, weld = weld("RightGrip", arm, arm, handle, c0, c1), hum = hum }
		set(handle, rec[handle], "CanCollide", false)
		placed(handle, get(arm, rec[arm], "CFrame") * c0 * c1:Inverse())
		return true
	end
	-- Roblox writes down how large an accessory was once it is put on or taken off by itself.
	local function measured(hat, handle)
		if rec[hat].class.name == "Accessory" and kid_of(handle, "Vector3Value", "OriginalSize") == nil then
			local v = make("Vector3Value", nil)
			rec[v].props.Name = "OriginalSize"
			set(v, rec[v], "Value", get(handle, rec[handle], "Size"))
			set_parent(v, handle)
		end
	end
	-- What a hat hangs on: the first attachment that the body has too, by a `Weld` or, on an R15 body, by a constraint, and
	-- otherwise the head (`tests/standin/learned.luau`).
	local function hung(hat, handle, hum): (any, any)
		local model = rec[hat].parent
		for _, here in table.clone(rec[handle].kids) do
			for _, part in if rec[here].class.is.Attachment then rec[model].kids else {} do
				local there = if rec[part].class.is.BasePart then kid_of(part, "Attachment", rec[here].props.Name) else nil
				if there == nil then
					continue
				end
				local c0, c1 = get(here, rec[here], "CFrame"), get(there, rec[there], "CFrame")
				local at = get(part, rec[part], "CFrame") * c1 * c0:Inverse()
				if is_r15(hum) then
					local w, new = joined("RigidConstraint", "AccessoryRigidConstraint", handle, "Attachment0", "Attachment1", here, there)
					if new then
						set_parent(w, handle)
					end
					return w, at
				end
				return weld("AccessoryWeld", handle, handle, part, c0, c1), at
			end
		end
		local head = kid_of(model, "BasePart", "Head")
		if head == nil then
			return nil, nil
		end
		local up, point = CFrame.new(0, 0.5, 0), get(hat, rec[hat], "AttachmentPoint")
		return weld("HeadWeld", head, head, handle, up, point), get(head, rec[head], "CFrame") * up * point:Inverse()
	end
	local function wear(hat, handle, hum, asked: boolean, aside: boolean?)
		if get(hum, rec[hum], "AutomaticScalingEnabled") then
			not_sized(hum)
		end
		if asked then
			measured(hat, handle)
		end
		local w, at = hung(hat, handle, hum)
		set(handle, rec[handle], "CanCollide", false)
		if w == nil then
			return
		end
		-- In the world Roblox makes it twice, and for a moment the handle lies there in between. Who listens hears it.
		if in_workspace(handle) and not aside and kid_of(handle, "TouchTransmitter") == nil then
			lies(handle, true)
			lies(handle, false)
			methods.Destroy(w)
			w, at = hung(hat, handle, hum)
		end
		held[hat] = { handle = handle, weld = w, hum = hum, aside = aside }
		placed(handle, at)
	end

	-- A tool or a hat that came or went, by itself (`asked`: it was in `old`) or with what it is in.
	local function thing_moved(thing, asked: boolean, was_there: boolean, old)
		local r = rec[thing]
		if copied(thing) then
			return
		end
		local parent = r.parent
		local there = parent ~= nil and I.in_game(parent)
		local world = there and in_workspace(parent)
		local handle = kid_of(thing, "BasePart", "Handle")
		local hum = parent and kid_of(parent, "Humanoid")
		local hat = r.class.name ~= "Tool"
		local h = held[thing]
		local taken_off = hat and (h ~= nil or asked and old ~= nil and old ~= parent and I.in_game(old) and kid_of(old, "Humanoid") ~= nil)
		if taken_off and asked and handle ~= nil and world then
			measured(thing, handle)
		end
		if asked or hum == nil or not there and not (h ~= nil and h.aside) then
			let_go(thing, world)
		end
		if handle == nil then
			return
		end
		if there and hum ~= nil and hat then
			if asked then
				if world or r.class.name == "Accessory" then
					wear(thing, handle, hum, true, not world)
				end
				lies(handle, not world)
				return
			elseif not was_there and world then
				held[thing] = nil
				wear(thing, handle, hum, false)
				lies(handle, false)
				return
			end
		elseif there and hum ~= nil and h == nil and (asked or not was_there) and world and grip(thing, handle, hum) then
			lies(handle, false)
			return
		end
		if held[thing] == nil and (asked or not (was_there and world)) then
			if taken_off and world then
				lies(handle, true)
				lies(handle, false)
			end
			lies(handle, world or hat and there)
		elseif not there then
			lies(handle, false)
		end
	end

	-- After `i` got another parent, with all that is in it. A player's side does the limbs and the colours itself, and the
	-- rest where it made the body or the hat: what the server has gets there as the server left it.
	function S.body_moved(i, old, all: { any }, was_there: boolean)
		local r = rec[i]
		local parent = r.parent
		local class = r.class
		local world = parent ~= nil and in_workspace(parent)
		if class.is.BasePart then
			limb_moved(i, old, parent)
			for _, p in { old, parent } do
				if r.props.Name == "Handle" and BODILY[rec[p].class.name] and rec[p].class.name ~= "Humanoid" then
					thing_moved(p, true, was_there, nil)
				end
			end
			for _, p in { old, parent } do
				if in_workspace(p) then
					limbs(p)
				end
			end
		elseif class.name == "BodyColors" then
			-- An old body that it leaves is painted once more.
			local hum = if old ~= nil then kid_of(old, "Humanoid") else nil
			if hum ~= nil and not is_r15(hum) then
				paint(i, old)
			end
			paint(i, parent)
		elseif class.name == "NumberValue" and parent ~= nil and rec[parent].class.name == "Humanoid" then
			body_sized(parent)
		elseif class.name == "Humanoid" and not copied(i) then
			r.limbs = nil
			if parent ~= nil then
				known_limbs(i, parent)
			end
			-- Where another Humanoid is left in it, everything stays on, and on a player's side every hat does.
			for _, p in { if old ~= nil and kid_of(old, "Humanoid") == nil then old else nil, parent } do
				for _, k in table.clone(rec[p].kids) do
					local its = rec[k].class.name
					local hat = rec[k].class.is.Accoutrement
					local handle = if hat then kid_of(k, "BasePart", "Handle") else nil
					if its == "Tool" and p == old then
						thing_moved(k, true, was_there, nil)
					elseif hat and p == old and held[k] ~= nil and (r.side ~= I.server or held[k].aside) then
						continue
					elseif hat and p == old and held[k] ~= nil then
						let_go(k)
						if handle ~= nil and in_workspace(p) then
							lies(handle, true)
						end
					elseif handle ~= nil and p ~= old and world and held[k] == nil and not is_r15(i) then
						wear(k, handle, i, false, true)
					end
				end
			end
		end
		for _, d in all do
			local its = rec[d].class
			if its.name == "Humanoid" and world and rec[d].parent ~= nil then
				local model = rec[d].parent
				limbs(model)
				body_sized(d)
				-- A body from elsewhere in the game: its Humanoid puts on what isn't on yet, unless it is of the new kind.
				if d ~= i and was_there and not in_workspace(old) and not copied(i) and not is_r15(d) then
					for _, k in table.clone(rec[model].kids) do
						local handle = if rec[k].class.is.Accoutrement and held[k] == nil then kid_of(k, "BasePart", "Handle") else nil
						if handle ~= nil then
							wear(k, handle, d, false, true)
						end
					end
				end
			elseif its.name == "Tool" or its.is.Accoutrement then
				thing_moved(d, d == i, was_there, old)
			end
		end
	end
	-- After a property of one of them changed.
	function S.body_changed(i, r, prop: string)
		if r.class.name == "BodyColors" and string.find(prop, "Color3?$") then
			paint(i, r.parent)
		elseif prop == "Grip" and held[i] ~= nil then
			local w = held[i].weld
			set(w, rec[w], "C1", get(i, r, "Grip"))
		elseif prop == "AttachmentPoint" and held[i] ~= nil and rec[held[i].weld].props.Name == "HeadWeld" then
			local w = held[i].weld
			set(w, rec[w], "C1", get(i, r, "AttachmentPoint"))
		elseif prop == "Value" and r.parent ~= nil and SIZES[r.props.Name] and rec[r.parent].class.name == "Humanoid" then
			body_sized(r.parent)
		elseif r.class.name == "HumanoidDescription" then
			-- Roblox keeps the limbs, the colours and what is worn as children of it, which nobody made here.
			if string.find(prop, "Accessory$") or string.find(prop, "Color$") or prop == "Head" or prop == "Torso" or string.find(prop, "^%u%l+Arm$") or string.find(prop, "^%u%l+Leg$") then
				r.lacks = r.lacks or {}
			end
		elseif prop == "AutomaticScalingEnabled" or prop == "RigType" then
			body_sized(i)
		end
	end
end
