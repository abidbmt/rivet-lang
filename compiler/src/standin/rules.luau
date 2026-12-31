--!optimize 2
--!nocheck
-- What Roblox does by itself when Instances come together: which can't be made or can't go into which, which part of a
-- body is its root, which joint holds, and what grows with a model. Each was asked of a real server
-- (`tests/standin/games.luau`, `parents.luau`, 0.751 on 2026-12-29). `server.luau` calls these from the moment there are
-- Instances, so what they need of it they look up when they are called.
return function(S, rec, data, fail, gap, own_sources)
	own_sources[debug.info(1, "s")] = true
	local function pairs_of(text: string): { [string]: string }
		local out = {}
		for of, names in string.gmatch(text, "(%w+): ([%w ]+)") do
			for name in string.gmatch(names, "%w+") do
				out[name] = of
			end
		end
		return out
	end

	-- What only Roblox may make, by what a script lacks for it.
	S.LACKS = pairs_of("InternalTest: CustomLog FollowRotationBoneBehavior FollowTwistBoneBehavior NavigationGenerator "
		.. "NavigationLink NavigationMeshConfiguration NavigationModifier RealtimeMedia; RobloxScript: AnimationBinding "
		.. "AvatarAbilityRules CustomFaceControls Noise RTAnimationTracker RelativeGui StateMachineDefinition TrackerStreamAnimation "
		.. "VideoDeviceInput; Plugin: PluginAction PluginCapabilities StandalonePluginScripts; LocalUser: DebuggerWatch; "
		.. "WritePlayer: Player; RobloxEngine: CSGDictionaryService FlyweightService NonReplicatedCSGDictionaryService")
	-- The API calls these creatable, and a script may not make them.
	S.UNMADE = {
		Breakpoint = true, ExplorerFilter = true, ParabolaAdornment = true, StudioAttachment = true, StudioCallout = true,
		VirtualInputManager = true,
	}
	for name in string.gmatch(" Callbacks Class Classes Enum EnumItem Enums Events Functions Member Properties YieldFunctions", " (%a*)") do
		S.UNMADE["ReflectionMetadata" .. name] = true
	end
	S.UNMADE.ReflectionMetadata = true
	local SECOND = pairs_of("made: HeightmapImporterService MemoryStoreService ProximityPromptService TestService VirtualInputManager")
	function S.not_made(name: string)
		if S.LACKS[name] then
			fail(`The current thread cannot create '{name}' (lacking capability {S.LACKS[name]})`)
		elseif name == "ParabolaAdornment" then
			fail("ParabolaAdornment may only be instantiated by CoreScripts at this time")
		elseif name == "AuroraScript" then
			fail("This type can not be instantiated")
		elseif name == "InternalSyncItem" then
			fail("Internal Permission is required for this feature.")
		elseif SECOND[name] then
			gap(`doesn't make a second \`{name}\`, which Roblox does`)
		elseif string.find(data.others, ` {name} `, 1, true) then
			gap(`doesn't know \`{name}\`, since no file of the game writes that name out`)
		end
		fail(`Unable to create an Instance of type "{name}"`)
	end

	-- What goes only into some.
	local ONLY_IN = {
		AdPortal = { { "Part" }, "AdPortal must be parented to a Part." },
		Animator = { { "Humanoid", "AnimationController" }, "Animator has to be placed under Humanoid or AnimationController!" },
		Bone = { { "BasePart", "Bone" }, "Bones must be parented to a BasePart or another Bone." },
	}
	for _, name in { "WrapDeformer", "WrapLayer", "WrapTarget" } do
		ONLY_IN[name] = { { "MeshPart" }, "BaseWrap must be parented to a MeshPart." }
	end
	local NOWHERE = { AdvancedDragger = "AdvancedDragger", Dragger = "Dragger", GetTextBoundsParams = "Instance" }
	function S.can_be_in(c, up, called: string)
		local only = ONLY_IN[c.name]
		if only ~= nil then
			for _, one in only[1] do
				if up.is[one] and (one ~= "Part" or up.name == "Part") then
					return
				end
			end
			fail(only[2])
		elseif up.name == "TextChannelWindow" and not (c.is.LuaSourceContainer or c.is.UICorner or c.is.UIAspectRatioConstraint or c.is.UISizeConstraint) then
			fail("TextChannelWindow only accepts Script, LocalScript, ModuleScript, UICorner, UIAspectRatioConstraint, or UISizeConstraint as children")
		elseif NOWHERE[c.name] then
			fail(`The Parent property of {NOWHERE[c.name]} is locked, current parent: NULL, new parent {called}`)
		elseif c.name == "SurfaceAppearance" and up.is.BasePart and not up.is.MeshPart then
			fail("SurfaceAppearance can only be parented to MeshParts.")
		end
	end

	-- A Humanoid's root part. Roblox looks for it when the Humanoid comes. A part that comes after it may also get the
	-- name later, once: from then on nobody waits for it.
	local ROOTS = { HumanoidRootPart = true, Torso = true }
	local function root_in(body)
		local torso = nil
		for _, k in rec[body].kids do
			local r = rec[k]
			if r.class.is.BasePart then
				if r.props.Name == "HumanoidRootPart" then
					return k
				elseif r.props.Name == "Torso" then
					torso = torso or k
				end
			end
		end
		return torso
	end
	local function humanoids(body, f)
		if not rec[body].has_body then
			return
		end
		for _, k in rec[body].kids do
			if rec[k].class.is.Humanoid then
				f(rec[k])
			end
		end
	end
	function S.root_came(i, body)
		local r = rec[i]
		if r.class.is.Humanoid then
			r.root = root_in(body)
		elseif r.class.is.BasePart then
			humanoids(body, function(h)
				h.waits = h.waits or S.by_instance()
				h.waits[i] = not ROOTS[r.props.Name] or nil
				if not ROOTS[r.props.Name] then
					return
				elseif r.props.Name == "HumanoidRootPart" or h.root == nil or rec[h.root].props.Name == "Torso" then
					h.root = i
				end
			end)
		end
	end
	local function look_again(i, body)
		humanoids(body, function(h)
			if h.root == i then
				h.root = root_in(body)
			end
		end)
	end
	function S.root_left(i, body)
		if rec[i].class.is.Humanoid then
			rec[i].root = nil
		elseif rec[i].class.is.BasePart then
			look_again(i, body)
		end
	end
	function S.renamed(i, body, was: string)
		if ROOTS[was] then
			look_again(i, body)
		elseif ROOTS[rec[i].props.Name] then
			humanoids(body, function(h)
				if h.waits ~= nil and h.waits[i] then
					local its = h.root and rec[h.root].props.Name
					if its == "HumanoidRootPart" and rec[i].props.Name == its then
						return
					end
					h.waits[i] = nil
					if its == nil or its ~= rec[i].props.Name and its == "Torso" then
						h.root = i
					end
				end
			end)
		end
	end

	-- Whether a joint or a weld between two parts holds: all of it in the world, and one of the two loose.
	local function in_world(i): boolean
		while i ~= nil do
			if rec[i].class.name == "Workspace" then
				return true
			end
			i = rec[i].parent
		end
		return false
	end
	local function ends(i, r): (any, any)
		local get = S.inside.get
		if not r.class.is.Constraint then
			return get(i, r, "Part0"), get(i, r, "Part1")
		end
		local a, b = get(i, r, "Attachment0"), get(i, r, "Attachment1")
		return a and rec[a].parent, b and rec[b].parent
	end
	-- Whether nothing moves a part: anchored, or of a test player's body, which stands.
	local function fast(part): boolean
		return S.inside.get(part, rec[part], "Anchored") or rec[part].stands == true
	end
	local function holds(i, r): boolean
		local a, b = ends(i, r)
		return a ~= nil and b ~= nil and a ~= b and S.inside.get(i, r, "Enabled") and in_world(i) and in_world(a) and in_world(b)
			and not (fast(a) and fast(b))
	end
	-- Whether a rope, a motor or a force has something loose to pull at. Some of them need one end alone.
	function S.could_hold(i, r): boolean
		local a, b = ends(i, r)
		local function loose(part)
			return part ~= nil and in_world(part) and not fast(part)
		end
		return S.inside.get(i, r, "Enabled") and in_world(i) and a ~= b and (loose(a) or loose(b))
	end
	-- Two parts that hang together by others as well need only one of the joints, and Roblox picks which.
	function S.holds(i, r): boolean
		if not holds(i, r) then
			return false
		end
		local beside = {}
		local function node(part)
			return if fast(part) then "fixed" else part
		end
		local function look(at)
			for _, k in rec[at].kids do
				local its = rec[k]
				local is = its.class.is
				if k ~= i and (is.JointInstance or is.WeldConstraint or is.RigidConstraint) and holds(k, its) then
					local a, b = ends(k, its)
					a, b = node(a), node(b)
					beside[a], beside[b] = beside[a] or {}, beside[b] or {}
					table.insert(beside[a], b)
					table.insert(beside[b], a)
				end
				look(k)
			end
		end
		look(S.workspace)
		local a, b = ends(i, r)
		local seen, queue = { [node(a)] = true }, { node(a) }
		while #queue > 0 do
			for _, one in beside[table.remove(queue) :: any] or {} do
				if not seen[one] then
					seen[one] = true
					table.insert(queue, one)
				end
			end
		end
		if seen[node(b)] then
			gap("can't say which of several joints that hold the same parts is the active one")
		end
		return true
	end

	-- What of a thing grows with its model, and by which power (`compiler/roblox/scales.txt`).
	local grows = {}
	local function grown(v: any, by: number): any
		local t = S.typeof(v)
		if t == "UDim2" then
			return S.UDim2.new(v.X.Scale * by, v.X.Offset, v.Y.Scale * by, v.Y.Offset)
		elseif t == "NumberRange" then
			return S.NumberRange.new(v.Min * by, v.Max * by)
		elseif t == "NumberSequence" then
			local all = {}
			for _, k in v.Keypoints do
				table.insert(all, S.NumberSequenceKeypoint.new(k.Time, k.Value * by, k.Envelope * by))
			end
			return S.NumberSequence.new(all)
		elseif t == "CFrame" then
			return v.Rotation + v.Position * by
		end
		return v * by
	end
	function S.scale(i, r, by: number)
		local c = r.class.name
		local all = grows[c]
		if all == nil then
			all = {}
			for name, power in string.gmatch(data.scales[c] or "", "(%w+) (-?[%d.]+)") do
				table.insert(all, { name, tonumber(power) })
			end
			-- Its size goes by whole trusses.
			if c == "TrussPart" then
				table.insert(all, { "Size", 1 })
			end
			grows[c] = all
		end
		local get, set = S.inside.get, S.inside.set
		for _, one in all do
			if one[2] == 0 then
				S.inside.changed(i, one[1]) -- told of twice
			else
				set(i, r, one[1], grown(get(i, r, one[1]), by ^ one[2]))
			end
		end
		if c == "SpecialMesh" and get(i, r, "MeshType") == S.Enum.MeshType.FileMesh then
			set(i, r, "Scale", get(i, r, "Scale") * by)
		end
	end
end
