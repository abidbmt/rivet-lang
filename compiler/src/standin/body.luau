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
	local BODILY = { Humanoid = true, Tool = true, Accessory = true, Hat = true, Accoutrement = true, BodyColors = true }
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
		local rig = get(hum, rec[hum], "RigType")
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
	local function paint(colors)
		local model = rec[colors].parent
		local hum = model and kid_of(model, "Humanoid")
		if hum == nil then
			return
		end
		local r15 = is_r15(hum)
		for _, k in rec[model].kids do
			local r = rec[k]
			local name = if r.class.is.BasePart then colour_of(r.props.Name, r15) else nil
			if name ~= nil then
				set(k, r, "Color", get(colors, rec[colors], name))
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
		elseif not there and has ~= nil then
			methods.Destroy(has)
		end
	end
	local function weld(name: string, parent, first, second, c0, c1): any
		-- A copy brought its own.
		local w = kid_of(parent, "Weld", name)
		if w ~= nil and get(w, rec[w], "Part0") == first and get(w, rec[w], "Part1") == second then
			return w
		end
		w = make("Weld", nil)
		local r = rec[w]
		r.props.Name = name
		set(w, r, "C0", c0)
		set(w, r, "C1", c1)
		set(w, r, "Part0", first)
		set(w, r, "Part1", second)
		set_parent(w, parent)
		return w
	end
	local function placed(part, at)
		if in_workspace(part) and not get(part, rec[part], "Anchored") then
			set(part, rec[part], "CFrame", at)
		end
	end

	-- What each tool and hat hangs on.
	local held = setmetatable({}, { __mode = "k" })
	local function let_go(thing)
		local h = held[thing]
		if h == nil then
			return
		end
		held[thing] = nil
		if rec[h.weld].parent ~= nil then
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
	-- Roblox writes down how large a hat was once it is put on or taken off by itself.
	local function measured(handle)
		if kid_of(handle, "Vector3Value", "OriginalSize") == nil then
			local v = make("Vector3Value", nil)
			rec[v].props.Name = "OriginalSize"
			set(v, rec[v], "Value", get(handle, rec[handle], "Size"))
			set_parent(v, handle)
		end
	end
	local function wear(hat, handle, hum, asked: boolean): boolean
		if asked then
			measured(handle)
		end
		set(handle, rec[handle], "CanCollide", false)
		for _, here in table.clone(rec[handle].kids) do
			for _, part in if rec[here].class.is.Attachment then rec[rec[hat].parent].kids else {} do
				local there = if rec[part].class.is.BasePart then kid_of(part, "Attachment", rec[here].props.Name) else nil
				if there ~= nil then
					local c0, c1 = get(here, rec[here], "CFrame"), get(there, rec[there], "CFrame")
					local w = weld("AccessoryWeld", handle, handle, part, c0, c1)
					-- In the world Roblox makes it twice, and for a moment the handle lies there in between. Who listens hears it.
					if in_workspace(handle) and kid_of(handle, "TouchTransmitter") == nil then
						lies(handle, true)
						lies(handle, false)
						methods.Destroy(w)
						w = weld("AccessoryWeld", handle, handle, part, c0, c1)
					end
					held[hat] = { handle = handle, weld = w, hum = hum }
					placed(handle, get(part, rec[part], "CFrame") * c1 * c0:Inverse())
					return true
				end
			end
		end
		return false
	end

	-- A tool or a hat that came or went, by itself (`asked`) or with what it is in.
	local function thing_moved(thing, asked: boolean, was_there: boolean)
		local r = rec[thing]
		if r.side ~= I.server then
			return
		end
		local parent = r.parent
		local there = parent ~= nil and I.in_game(parent)
		local world = there and in_workspace(parent)
		local handle = kid_of(thing, "BasePart", "Handle")
		local hum = parent and kid_of(parent, "Humanoid")
		local taken_off = held[thing] ~= nil and r.class.name ~= "Tool"
		if taken_off and asked and handle ~= nil and world then
			measured(handle)
		end
		if asked or not there or hum == nil then
			let_go(thing)
		end
		if handle == nil then
			return
		end
		if there and hum ~= nil and held[thing] == nil and (asked or not was_there) then
			if r.class.name ~= "Tool" then
				wear(thing, handle, hum, asked)
				lies(handle, not world)
				return
			elseif world and grip(thing, handle, hum) then
				lies(handle, false)
				return
			end
		end
		if held[thing] == nil and (asked or not (was_there and world)) then
			if taken_off and world then
				lies(handle, true)
				lies(handle, false)
			end
			lies(handle, world)
		end
	end

	-- After `i` got another parent, with all that is in it. A player's side does the limbs and the colours itself, and
	-- gets the rest from the server.
	function S.body_moved(i, old, all: { any }, was_there: boolean)
		local r = rec[i]
		local parent = r.parent
		local class = r.class
		local world = parent ~= nil and in_workspace(parent)
		if class.is.BasePart then
			for _, p in { old, parent } do
				if r.props.Name == "Handle" and BODILY[rec[p].class.name] and rec[p].class.name ~= "Humanoid" then
					thing_moved(p, true, was_there)
				end
			end
			for _, p in { old, parent } do
				if in_workspace(p) then
					limbs(p)
				end
			end
		elseif class.name == "BodyColors" and parent ~= nil then
			paint(i)
		elseif class.name == "Humanoid" and r.side == I.server then
			for _, p in { old, parent } do
				for _, k in table.clone(rec[p].kids) do
					local its = rec[k].class.name
					if its == "Tool" and p == old then
						thing_moved(k, true, was_there)
					elseif its ~= "Tool" and rec[k].class.is.Accoutrement and p == old then
						let_go(k)
					elseif its ~= "Tool" and rec[k].class.is.Accoutrement and world and held[k] == nil then
						local handle = kid_of(k, "BasePart", "Handle")
						if handle ~= nil then
							wear(k, handle, i, false)
						end
					end
				end
			end
		end
		for _, d in all do
			local its = rec[d].class
			if its.name == "Humanoid" and world and rec[d].parent ~= nil then
				limbs(rec[d].parent)
			elseif its.name == "Tool" or its.is.Accoutrement then
				thing_moved(d, d == i, was_there)
			end
		end
	end
	-- After a property of one of them changed.
	function S.body_changed(i, r, prop: string)
		if r.class.name == "BodyColors" and string.find(prop, "Color3?$") then
			paint(i)
		elseif prop == "Grip" and held[i] ~= nil then
			local w = held[i].weld
			set(w, rec[w], "C1", get(i, r, "Grip"))
		end
	end
end
