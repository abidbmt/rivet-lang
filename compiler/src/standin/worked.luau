--!optimize 2
--!nocheck
-- What Roblox works out itself: a part's place said five ways, the hour as a clock's text, a corner's four radii. `get`
-- gives a property that follows from others, and `set` says which one is kept when it is set (nil when nothing is left
-- to keep). Every answer here is Roblox's own, asked of a server of 0.751 (`tests/standin/worked.luau`).
return function(S, I)
	I.own_sources[debug.info(1, "s")] = true
	local rec, fail, gap, f32, NIL = I.rec, I.fail, I.gap, I.f32, I.NIL
	local CFrame, Enum = S.CFrame, S.Enum
	-- `kept` is the name one is kept under, where that is another; `tells` is whom a change tells, where asking a new
	-- thing doesn't say it, and `tells_in_world` once it is in the Workspace.
	-- `alone` names those that a `set` here changes with another, so nothing else is to forget them.
	local W = { get = {}, set = {}, kept = {}, tells = {}, tells_in_world = {}, alone = {} }
	local get, set = W.get, W.set

	local function kept(r, key: string)
		local v = r.props[key]
		return if v == NIL then nil else v
	end
	local function turned(at)
		return at - at.Position
	end
	-- Degrees and back as Roblox works them out, in numbers of 32 bits: times one, then by the other
	-- (`tests/standin/turned.luau`).
	local function angled(v: vector)
		v = v * math.pi / 180
		return CFrame.Angles(v.x, v.y, v.z)
	end
	local function oriented(v: vector)
		v = v * math.pi / 180
		return CFrame.fromOrientation(v.x, v.y, v.z)
	end
	local function in_world(i): boolean
		local p = rec[i].parent
		while p ~= nil do
			if rec[p].class.name == "Workspace" then
				return true
			end
			p = rec[p].parent
		end
		return false
	end

	S.in_world = in_world

	-- Asking for a character that isn't there is written down: a test that fails says that its player joined without one.
	function get.Player_Character(i, r)
		local v = kept(r, "Character")
		if v == nil and r.side == I.server and S.bodiless ~= nil then
			S.bodiless[i] = true
		end
		return v
	end
	function get.UIPageLayout_CurrentPage(i)
		return S.page_of(i)
	end
	-- Nobody's hands are on anything here.
	function get.GuiObject_GuiState(_, r)
		return if r.props.Interactable == false then Enum.GuiState.NonInteractable else Enum.GuiState.Idle
	end

	---------------------------------------------------------------------------
	-- Parts
	---------------------------------------------------------------------------

	function get.BasePart_CFrame(i, r)
		return I.where_part(i, r, "CFrame")
	end
	function get.BasePart_Position(i, r)
		return I.where_part(i, r, "Position").Position
	end
	function get.BasePart_Orientation(i, r)
		return I.orientation(I.where_part(i, r, "Orientation"))
	end
	-- As `Orientation`, turned about X first, then Y, then Z, to three digits.
	function get.BasePart_Rotation(i, r)
		local x, y, z = I.where_part(i, r, "Rotation"):ToEulerAnglesXYZ()
		local function deg(a: number): number
			local d = math.round(math.deg(a) * 1000) / 1000 + 0
			return if d == -180 then 180 else d
		end
		return vector.create(deg(x), deg(y), deg(z))
	end
	function get.BasePart_BrickColor(i, r)
		return S.part_brick(I.get(i, r, "Color"))
	end
	local function at_of(r)
		return r.props.CFrame or CFrame.identity
	end
	function set.BasePart_Position(_, r, v: vector)
		return "CFrame", S.moved_to(at_of(r), v)
	end
	function set.BasePart_Orientation(_, r, v: vector)
		return "CFrame", S.moved_to(oriented(v), at_of(r).Position)
	end
	function set.BasePart_Rotation(_, r, v: vector)
		return "CFrame", S.moved_to(angled(v), at_of(r).Position)
	end
	-- A part keeps its colour in bytes, each cut and not rounded, and one past 1 or below 0 goes round.
	function set.BasePart_Color(_, _, v)
		local function byte(x: number): number
			local far = f32(x * 255)
			local whole = if x >= 0 then math.floor(far) else math.ceil(far)
			return if math.abs(whole) >= 2147483648 then 0 else whole % 256 / 255
		end
		return "Color", S.Color3.new(byte(v.R), byte(v.G), byte(v.B))
	end
	function set.BasePart_BrickColor(_, _, v)
		return "Color", v.Color
	end
	-- A body's colours are kept as they are, and the other name of each is the nearest of the old ones.
	for _, limb in { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" } do
		local name, kept_as = `BodyColors_{limb}Color`, `{limb}Color3`
		W.kept[name] = kept_as
		get[name] = function(i, r)
			return S.BrickColor.new(I.get(i, r, kept_as))
		end
		set[name] = function(_, _, v)
			return kept_as, v.Color
		end
	end
	-- A `Terrain` is a part that keeps nothing of these, without a word, and its BrickColor is none of its Color's.
	for name in string.gmatch(
		"Name Archivable Anchored Locked Transparency Size CFrame Position Orientation Rotation CanCollide Material Reflectance Velocity RotVelocity", "%w+"
	) do
		set[`Terrain_{name}`] = function()
			return nil
		end
	end
	function get.Terrain_BrickColor()
		return S.BrickColor.new("Medium stone grey")
	end
	function set.Terrain_BrickColor()
		return "Color", S.BrickColor.new("Medium stone grey").Color
	end
	W.tells.Terrain_Color = "BrickColor Color"
	-- Physics moves a loose part and says how fast it goes. An anchored one keeps what a game gives it.
	function get.BasePart_AssemblyLinearVelocity(i, r)
		I.where_part(i, r, "AssemblyLinearVelocity")
		if r.named ~= nil then
			r = rec[S.together.root(i)]
		end
		return kept(r, "AssemblyLinearVelocity") or vector.zero
	end
	function get.BasePart_AssemblyAngularVelocity(i, r)
		I.where_part(i, r, "AssemblyAngularVelocity")
		if r.named ~= nil then
			r = rec[S.together.root(i)]
		end
		return kept(r, "AssemblyAngularVelocity") or vector.zero
	end

	-- All that hang together go as fast as their root.
	for _, key in { "AssemblyLinearVelocity", "AssemblyAngularVelocity" } do
		set[`BasePart_{key}`] = function(i, r, v)
			if r.named ~= nil then
				local root = S.together.root(i)
				if root ~= i then
					I.set(root, rec[root], key, v)
					return nil
				end
			end
			S.together.sped(r)
			return key, v
		end
	end
	W.tells_in_world.BasePart_AssemblyLinearVelocity = "AssemblyLinearVelocity Velocity"
	W.tells_in_world.BasePart_AssemblyAngularVelocity = "AssemblyAngularVelocity RotVelocity"

	-- Of each material: what a cubic stud weighs, how it rubs and how it bounces, how much each of those two counts
	-- against the other thing's, and how much sound it takes in.
	S.materials = {}
	for name, numbers in string.gmatch(
		"Plastic=0.7,0.3,0.5,1,1,0.3 SmoothPlastic=0.7,0.2,0.5,1,1,0.2 Neon=0.7,0.3,0.2,1,1,0.3 Wood=0.35,0.48,0.2,1,1,0.25 "
			.. "WoodPlanks=0.35,0.48,0.2,1,1,0.25 Marble=2.563,0.2,0.17,1,1,0.01 Basalt=2.691,0.7,0.15,0.3,1,0.2 "
			.. "Slate=2.691,0.4,0.2,1,1,0.03 CrackedLava=2.691,0.65,0.15,1,1,0.35 Concrete=2.403,0.7,0.2,0.3,1,0.05 "
			.. "Limestone=2.691,0.5,0.15,1,1,0.15 Granite=2.691,0.4,0.2,1,1,0.2 Pavement=2.691,0.5,0.17,0.3,1,0.6 "
			.. "Brick=1.922,0.8,0.15,0.3,1,0.35 Pebble=2.403,0.4,0.17,1,1.5,0.4 Cobblestone=2.691,0.5,0.17,1,1,0.45 "
			.. "Rock=2.691,0.5,0.17,1,1,0.15 Sandstone=2.691,0.5,0.15,5,1,0.2 CorrodedMetal=7.85,0.7,0.2,1,1,0.15 "
			.. "DiamondPlate=7.85,0.35,0.25,1,1,0.05 Foil=2.7,0.4,0.25,1,1,0.1 Metal=7.85,0.4,0.25,1,1,0.1 Grass=0.9,0.4,0.1,1,1.5,0.7 "
			.. "LeafyGrass=0.9,0.4,0.1,2,2,0.75 Sand=1.602,0.5,0.05,5,2.5,0.55 Fabric=0.7,0.35,0.05,1,1,0.65 Snow=0.9,0.3,0.03,3,4,0.8 "
			.. "Mud=0.9,0.3,0.07,3,4,0.65 Ground=0.9,0.45,0.1,1,1,0.6 Asphalt=2.36,0.8,0.2,0.3,1,0.4 Salt=2.165,0.5,0.05,1,1,0.15 "
			.. "Ice=0.919,0.02,0.15,3,1,0.2 Glacier=0.919,0.05,0.15,2,1,0.7 Glass=2.403,0.25,0.2,1,1,0.1 "
			.. "ForceField=2.403,0.25,0.2,1,1,0 Air=0.01,0.01,0.01,1,1,0.01 Water=1,0.005,0.01,1,1,0.01 "
			.. "Cardboard=0.7,0.5,0.05,1,2,0.55 Carpet=1.1,0.4,0.25,1,2,0.65 CeramicTiles=2.4,0.51,0.2,1,1,0.04 "
			.. "ClayRoofTiles=2,0.51,0.2,1,1,0.3 RoofShingles=2.36,0.8,0.2,0.3,1,0.3 Leather=0.86,0.35,0.25,1,1,0.65 "
			.. "Plaster=0.75,0.6,0.2,0.3,1,0.3 Rubber=1.3,1.5,0.95,3,2,0.5",
		"(%a+)=(%S+)"
	) do
		local all = {}
		for n in string.gmatch(numbers, "[^,]+") do
			table.insert(all, f32(tonumber(n) :: number))
		end
		S.materials[name] = all
	end
	local SOLID = { Part = true, SpawnLocation = true, Seat = true, VehicleSeat = true, WedgePart = 0.5, CornerWedgePart = 1 / 3, TrussPart = true }
	local SHAPES = {
		Block = function(s: vector)
			return s.x * s.y * s.z
		end,
		Ball = function(s: vector)
			return math.pi / 6 * math.min(s.x, s.y, s.z) ^ 3
		end,
		Cylinder = function(s: vector)
			return math.pi / 4 * s.x * math.min(s.y, s.z) ^ 2
		end,
		Wedge = function(s: vector)
			return s.x * s.y * s.z / 2
		end,
		CornerWedge = function(s: vector)
			return s.x * s.y * s.z / 3
		end,
	}
	-- One that says nothing is none.
	function set.BasePart_CustomPhysicalProperties(_, _, v)
		return "CustomPhysicalProperties", if v ~= nil and v.Density == 0 then nil else v
	end
	function get.BasePart_CurrentPhysicalProperties(i, r)
		if I.get(i, r, "MaterialVariant") ~= "" then
			gap(`can't say the \`CurrentPhysicalProperties\` of a material of one's own`)
		end
		return kept(r, "CustomPhysicalProperties") or S.PhysicalProperties.new(I.get(i, r, "Material"))
	end
	function get.BasePart_Mass(i, r)
		if r.props.Massless == true and r.named ~= nil and r.side == I.server and S.together.root(i) ~= i then
			return 0
		end
		local solid = SOLID[r.class.name]
		local own = kept(r, "CustomPhysicalProperties")
		local dense = if own ~= nil then own.Density else S.materials[I.get(i, r, "Material").Name][1]
		if solid == nil or dense == nil or I.get(i, r, "MaterialVariant") ~= "" then
			gap(`can't say \`{r.class.name}.Mass\``)
		end
		local size = I.get(i, r, "Size")
		local shape = if solid == true and r.class.kind.Shape ~= nil then I.get(i, r, "Shape").Name else "Block"
		local room = SHAPES[shape]
		if room == nil then
			gap(`can't say the \`Mass\` of a {shape}`)
		end
		-- However thin it is, it weighs as much as one that is 0.05 studs thick.
		size = vector.max(size, vector.one * f32(0.05))
		return f32(f32(room(size) * (if solid == true then 1 else solid)) * f32(dense))
	end
	-- An anchored part in the Workspace is a body of its own, that nothing moves. Which loose ones hang together only
	-- Roblox's physics says.
	local function body(i, r, key: string)
		if S.together.world_of(i) == nil then
			return "alone"
		elseif r.props.Anchored == true then
			return "anchored"
		end
		if r.side ~= I.server or r.stands then
			return I.needs_physics(`say which loose parts hang together (\`{r.class.name}.{key}\`)`)
		end
		return "loose"
	end
	function get.BasePart_AssemblyMass(i, r)
		local how = body(i, r, "AssemblyMass")
		if how == "alone" then
			return get.BasePart_Mass(i, r)
		elseif how == "anchored" then
			return math.huge
		end
		local sum = 0
		for k, p in S.together.all(i) do
			local its = rec[p]
			if k == 1 and its.props.Anchored == true then
				return math.huge
			elseif k == 1 or its.props.Massless ~= true then
				sum += get.BasePart_Mass(p, its)
			end
		end
		return f32(sum)
	end
	function get.BasePart_AssemblyRootPart(i, r)
		if r.stands and in_world(i) then
			return I.methods.FindFirstChild(r.parent, "HumanoidRootPart")
		end
		return if body(i, r, "AssemblyRootPart") == "alone" then nil else S.together.root(i)
	end
	local function middle(i, r): vector
		if SOLID[r.class.name] ~= true or r.class.kind.Shape ~= nil and string.find(I.get(i, r, "Shape").Name, "Wedge", 1, true) then
			gap(`can't say the middle of a {r.class.name}'s mass`)
		end
		return vector.zero
	end
	function get.BasePart_CenterOfMass(i, r)
		return middle(i, r)
	end
	function get.BasePart_AssemblyCenterOfMass(i, r)
		local all = if body(i, r, "AssemblyCenterOfMass") == "alone" then { i } else S.together.all(i)
		middle(all[1], rec[all[1]])
		if #all == 1 then
			return I.get(all[1], rec[all[1]], "CFrame").Position
		end
		-- Kept as the root sees it, so asking for it puts no part in its place.
		local sum, at, seen = 0, vector.zero, S.together.seen(all)
		for k, p in all do
			local its = rec[p]
			middle(p, its)
			if k == 1 or its.props.Massless ~= true then
				local mass = get.BasePart_Mass(p, its)
				sum += mass
				at += seen[p].Position * mass
			end
		end
		return I.get(all[1], rec[all[1]], "CFrame") * (at / sum)
	end
	-- The size of the box round a part: a ball is as wide as its narrowest side, a cylinder as its narrower one.
	local function extents(i, r): vector
		local size: vector = I.get(i, r, "Size")
		local shape = if r.class.kind.Shape ~= nil then I.get(i, r, "Shape").Name else "Block"
		if shape == "Ball" then
			return vector.one * math.min(size.x, size.y, size.z)
		elseif shape == "Cylinder" then
			local wide = math.min(size.y, size.z)
			return vector.create(size.x, wide, wide)
		end
		return size
	end
	get.BasePart_ExtentsSize = extents
	-- A decal keeps the short address of a picture (`tests/standin/odd.luau`). Nothing else does.
	for _, key in { "ColorMap", "Texture", "NormalMap", "MetalnessMap", "RoughnessMap" } do
		set[`Decal_{key}`] = function(_, _, v: string)
			local id = string.match(v, "^https?://.*[?&][iI][dD]=([^&]+)")
			return key, if id ~= nil then `rbxassetid://{id}` else v
		end
	end
	-- A truss is two studs thick, whatever it is given, and as long as its longest side, 512 at most. With two sides of
	-- two studs, the third is its length, however short.
	function set.TrussPart_Size(_, _, v: vector)
		if v.y == 2 and v.z == 2 then
			return "Size", vector.create(math.clamp(v.x, 0.001, 512), 2, 2)
		elseif v.x == 2 and v.z == 2 then
			return "Size", vector.create(2, math.clamp(v.y, 0.001, 512), 2)
		elseif v.x == 2 and v.y == 2 then
			return "Size", vector.create(2, 2, math.clamp(v.z, 0.001, 512))
		end
		local x, y, z = math.clamp(v.x, 2, 512), math.clamp(v.y, 2, 512), math.clamp(v.z, 2, 512)
		if v.x >= v.y and v.x >= v.z then
			return "Size", vector.create(x, 2, 2)
		elseif v.y >= v.z then
			return "Size", vector.create(2, y, 2)
		end
		return "Size", vector.create(2, 2, z)
	end

	---------------------------------------------------------------------------
	-- Wires
	---------------------------------------------------------------------------

	-- Where sound goes in, and where it comes out.
	local SPEAKERS = "BackLeft BackRight Center Left Right Sub SurroundLeft SurroundRight"
	local PINS_IN = { AudioChannelMixer = `Input {SPEAKERS}`, AudioCompressor = "Input Sidechain" }
	local PINS_OUT = { AudioChannelSplitter = `Output {SPEAKERS}` }
	for name in string.gmatch("Chorus Compressor Distortion Echo Equalizer Fader Filter Flanger Gate Limiter PitchShifter Reverb Tremolo", "%a+") do
		PINS_IN[`Audio{name}`], PINS_OUT[`Audio{name}`] = PINS_IN[`Audio{name}`] or "Input", "Output"
	end
	for name in string.gmatch("AudioAnalyzer AudioChannelSplitter AudioDeviceOutput AudioEmitter AudioRecorder AudioSpeechToText AudioStreamReader VideoDisplay", "%a+") do
		PINS_IN[name] = "Input"
	end
	for name in string.gmatch("AudioChannelMixer AudioDeviceInput AudioListener AudioPlayer AudioStreamWriter AudioTextToSpeech AudioWindSynthesizer VideoPlayer", "%a+") do
		PINS_OUT[name] = "Output"
	end
	-- Connected as soon as both ends and their pins are there, and no sound goes in a circle.
	function get.Wire_Connected(i, r)
		local from, to = kept(r, "SourceInstance"), kept(r, "TargetInstance")
		if from == nil or to == nil or from == to then
			return false
		end
		local out, into = PINS_OUT[rec[from].class.name], PINS_IN[rec[to].class.name]
		if out == nil or into == nil then
			return false
		elseif table.find(string.split(out, " "), I.get(i, r, "SourceName")) == nil or table.find(string.split(into, " "), I.get(i, r, "TargetName")) == nil then
			return false
		end
		-- Only one that sound comes out of again can be part of a circle.
		if PINS_OUT[rec[to].class.name] ~= nil and PINS_IN[rec[from].class.name] ~= nil then
			gap("can't say whether a `Wire` between two that sound goes through is connected: that hangs on whether it closes a circle")
		end
		return true
	end
	for _, key in { "SourceInstance", "TargetInstance", "SourceName", "TargetName" } do
		W.tells[`Wire_{key}`] = `Connected Connected {key}`
	end

	---------------------------------------------------------------------------
	-- Models
	---------------------------------------------------------------------------

	-- How wide the box along the axes is, round one that is turned.
	local function reach(at, size: vector): vector
		return vector.abs(at.RightVector * size.x) + vector.abs(at.UpVector * size.y) + vector.abs(at.ZVector * size.z)
	end
	-- The box round every part of a model, and which way it lies: as its pivot where it has one, or else as the part that covers
	-- most of the ground, seen from above, the first one of those that cover as much. That one stays it, whatever happens
	-- to it or grows larger, until a part is added or leaves (`set_parent`).
	-- The pivot that nobody set (`its_own`) lies as the `PrimaryPart` does, whatever that one's `PivotOffset` says.
	function W.box(i, its_own: boolean?): (any, vector)
		local parts = {}
		local function look(p)
			for _, k in rec[p].kids do
				if rec[k].class.is.BasePart then
					table.insert(parts, k)
				end
				look(k)
			end
		end
		look(i)
		local r = rec[i]
		if #parts == 0 then
			return kept(r, "WorldPivot") or CFrame.identity, vector.zero
		end
		local lies = kept(r, "PrimaryPart") or kept(r, "WorldPivot")
		if lies ~= nil then
			local first = kept(r, "PrimaryPart")
			lies = turned(if its_own and first ~= nil then I.get(first, rec[first], "CFrame") else I.methods.GetPivot(i))
		elseif r.lies ~= nil then
			lies = turned(I.get(r.lies, rec[r.lies], "CFrame"))
		else
			local most = -1
			for _, p in parts do
				local at = I.get(p, rec[p], "CFrame")
				local half = reach(at, extents(p, rec[p])) / 2
				local box = (at.Position + half) - (at.Position - half)
				if f32(box.x * box.z) > most then
					most, lies, r.lies = f32(box.x * box.z), turned(at), p
				end
			end
		end
		-- From where the first part is: far out, numbers of 32 bits have no thousandths.
		local low, high = vector.one * math.huge, vector.one * -math.huge
		local back = lies:Inverse()
		local from = I.get(parts[1], rec[parts[1]], "CFrame").Position
		for _, p in parts do
			local at = back * (I.get(p, rec[p], "CFrame") - from)
			local half = reach(at, extents(p, rec[p])) / 2
			low, high = vector.min(low, at.Position - half), vector.max(high, at.Position + half)
		end
		return lies + (lies * ((low + high) / 2) + from), high - low
	end
	-- Roblox takes a part that isn't in the model for its `PrimaryPart`, and lets go of it once it looks at the model.
	local function look_at(i, r)
		local up = kept(r, "PrimaryPart")
		if up == nil then
			return
		end
		while up ~= nil and up ~= i do
			up = rec[up].parent
		end
		if up == nil then
			r.props.PrimaryPart = NIL
			r.strange = true
		end
	end
	S.look_at = look_at
	function get.Model_WorldPivot(i, r)
		look_at(i, r)
		return kept(r, "WorldPivot") or (W.box(i, true))
	end
	function set.Model_LevelOfDetail(i, r, v)
		look_at(i, r)
		return "LevelOfDetail", v
	end
	local model = {}
	I.class_methods.Model = model
	function model.GetBoundingBox(i): (any, vector)
		look_at(i, rec[i])
		if rec[i].strange then
			-- A part 100 studs up lay 150 up in its box, and 50 beside it, after one at 50, 50, 50 was the first.
			gap("can't say where the box of a model lies whose `PrimaryPart` was a part outside it")
		end
		return W.box(i)
	end
	function model.GetExtentsSize(i): vector
		look_at(i, rec[i])
		local _, size = W.box(i)
		return size
	end
	local function move_all(i, by: vector)
		if rec[i].side == I.server then
			local parts = {}
			for _, p in I.methods.GetDescendants(i) do
				if rec[p].class.is.BasePart then
					table.insert(parts, p)
				end
			end
			S.together.shift(parts, function(cf)
				return cf + by
			end)
			return
		end
		for _, p in I.methods.GetDescendants(i) do
			local r = rec[p]
			if r.class.is.BasePart then
				I.set(p, r, "CFrame", at_of(r) + by)
			end
		end
	end
	-- A pivot that was set stays where it is, its own and that of any model inside.
	function model.TranslateBy(i, by: vector)
		move_all(i, by)
	end
	-- Only in the Workspace, and never into what collides: how far Roblox lifts it out of that, this server can't say.
	function model.MoveTo(i, to: vector)
		local place = rec[i].parent
		while place ~= nil and not rec[place].class.is.WorldRoot do
			place = rec[place].parent
		end
		if place == nil then
			if I.in_game(i) and #I.methods.GetDescendants(i) > 0 then
				gap("can't say which parts `Model:MoveTo` moves outside the Workspace, since Roblox moves only some of them there: `PivotTo` moves all")
			end
			return
		end
		-- Where Roblox moves it, it lets go of what is outside.
		local joints = {}
		if rec[i].side == I.server then
			for _, p in I.methods.GetDescendants(i) do
				for _, joint in S.together.named_last(p) do
					table.insert(joints, joint)
				end
			end
		else
			joints = I.methods.GetDescendants(place)
		end
		for _, joint in joints do
			local its = rec[joint]
			local is = its.class.is
			if (is.JointInstance or is.WeldConstraint) and its.parent ~= nil then
				local a, b = kept(its, "Part0"), kept(its, "Part1")
				if a ~= nil and b ~= nil and I.methods.IsDescendantOf(a, i) ~= I.methods.IsDescendantOf(b, i) then
					if is.JointInstance then
						I.set_parent(joint, nil)
					elseif I.get(joint, its, "Enabled") then
						gap("can't say how long a WeldConstraint to a part outside stays switched off after `Model:MoveTo`, as Roblox does it: `PivotTo` leaves it on")
					end
				end
			end
		end
		local from = I.methods.GetPivot(i)
		local by = to - from.Position
		local any = false
		for _, p in I.methods.GetDescendants(i) do
			local r = rec[p]
			if not r.class.is.BasePart then
				continue
			end
			any = true
			if not I.get(p, r, "CanCollide") then
				continue
			end
			local half = reach(at_of(r), I.get(p, r, "Size")) / 2
			local at = at_of(r).Position + by
			for _, other in S.near.around(place, at, vector.magnitude(half)) do
				local its = rec[other]
				if I.get(other, its, "CanCollide") and not I.methods.IsDescendantOf(other, i) then
					local there = at_of(its)
					local apart = vector.abs(there.Position - at) - half - reach(there, I.get(other, its, "Size")) / 2
					if math.max(apart.x, apart.y, apart.z) < -1e-3 then
						gap(`can't say how far \`Model:MoveTo\` lifts a model out of \`{I.methods.GetFullName(other)}\``)
					end
				end
			end
		end
		if any then
			move_all(i, by)
			-- As Roblox 0.751 does it: a pivot that the parts say has gone with them, and goes the same way again.
			S.pivots_go(i, function(at)
				return at + by
			end)
			if kept(rec[i], "PrimaryPart") == nil then
				I.set(i, rec[i], "WorldPivot", I.methods.GetPivot(i) + by)
			end
		end
	end
	function I.methods.GetMass(i): number
		return I.get(i, rec[i], "Mass")
	end

	local part = {}
	I.class_methods.BasePart = part
	function part.GetRootPart(i)
		return I.get(i, rec[i], "AssemblyRootPart")
	end
	-- A player's own side doesn't work out yet what hangs together there.
	local function asked_there(i, key: string)
		if rec[i].side ~= I.server then
			I.needs_physics(`say what a part hangs on (\`{rec[i].class.name}:{key}\`)`)
		end
	end
	function part.GetConnectedParts(i, deep: boolean?): { any }
		asked_there(i, "GetConnectedParts")
		return S.together.beside(i, deep == true)
	end
	function part.GetJoints(i): { any }
		asked_there(i, "GetJoints")
		return table.clone(rec[i].ties or {})
	end

	function get.Humanoid_RootPart(_, r)
		return r.root
	end
	-- These hold by where their parts are (`rules.luau`). What a rope or a motor does in a world that moves, a server
	-- without physics never said.
	for _, class in { "JointInstance", "WeldConstraint", "RigidConstraint" } do
		get[class .. "_Active"] = S.holds
	end
	-- What moves a body is Roblox's physics.
	for name, key in { ControllerBase = "Active", RopeConstraint = "Length" } do
		get[`{name}_{key}`] = function(i, r)
			local runs = r.side ~= I.server or S.together.steps > 0 and I.in_game(i)
			if runs and (key == "Active" and r.parent ~= nil or key == "Length" and I.get(i, r, "WinchEnabled")) then
				return I.needs_physics(`say \`{r.class.name}.{key}\``)
			end
			return kept(r, key) or select(2, S.values.start(r.class, key))
		end
	end
	function get.Constraint_Active(i, r)
		return S.could_hold(i, r) and I.needs_physics(`say whether a \`{r.class.name}\` is \`Active\``)
	end

	---------------------------------------------------------------------------
	-- Attachments
	---------------------------------------------------------------------------

	local function degrees(at): vector
		local x, y, z = at:ToOrientation()
		return vector.create(x, y, z) * 180 / math.pi
	end
	local function world(r)
		return I.under(r.parent) * at_of(r)
	end
	local SAYS = {
		Position = function(at)
			return at.Position
		end,
		Orientation = degrees,
		Axis = function(at)
			return at.RightVector
		end,
		SecondaryAxis = function(at)
			return at.UpVector
		end,
	}
	-- What an attachment tells of, once by one of its many names it was turned or moved from `old` to `now`: a list, and
	-- maybe a second one after it. Roblox turns its `Axis` first and its `SecondaryAxis` after it, and tells of the second
	-- only where the first didn't bring it there already, to the last digit. By `WorldOrientation` each of the two tells
	-- for itself (`tests/standin/turned.luau`).
	local TELLS, AXIS = {}, { Axis = 1, SecondaryAxis = 2 }
	for name, words in { axis = "Axis SecondaryAxis Orientation CFrame", second = "SecondaryAxis Orientation CFrame", place = "Position CFrame" } do
		TELLS[name] = {}
		for word in string.gmatch(words, "%a+") do
			TELLS[name][word], TELLS[name]["World" .. word] = true, true
		end
	end
	function S.turned(asked: string, old, now): (any, any)
		local name = string.gsub(asked, "^World", "")
		if AXIS[name] ~= nil or name == "Position" then
			return if name == "Axis" then TELLS.axis elseif name == "Position" then TELLS.place else TELLS.second, nil
		end
		local between = S.on_axis(old, now.RightVector, 1)
		local axis, second = between ~= old, between.UpVector ~= now.UpVector
		if asked == "WorldOrientation" then
			return if axis then TELLS.axis else TELLS.second, if axis and second then TELLS.second else nil
		end
		local told = { CFrame = true, WorldCFrame = true }
		for name, is in { Axis = axis, SecondaryAxis = second, Orientation = axis or second, Position = old.Position ~= now.Position } do
			told[name], told["World" .. name] = is, is
		end
		return told, nil
	end
	for key, says in SAYS do
		get["Attachment_" .. key] = function(_, r)
			return says(at_of(r))
		end
		get["Attachment_World" .. key] = function(_, r)
			local at = world(r)
			return says(if key == "Orientation" then CFrame.fromMatrix(at.Position, at.RightVector, at.UpVector, vector.cross(at.RightVector, at.UpVector)) else at)
		end
		W.kept["Attachment_" .. key], W.kept["Attachment_World" .. key] = "CFrame", "CFrame"
		-- What its own frame is once this is set to `v`, as its part sees it. Only `Orientation` goes through `CFrame`.
		local function made(r, v: vector)
			if key == "Orientation" then
				return S.moved_to(oriented(v), at_of(r).Position)
			end
			S.whole = if key == "Position" then S.moved_to(at_of(r), v) else S.on_axis(at_of(r), v, AXIS[key])
			return S.whole
		end
		set["Attachment_" .. key] = function(i, r, v)
			if key == "Position" and v == I.get(i, r, key) then
				return nil, nil
			end
			return "CFrame", made(r, v)
		end
		set["Attachment_World" .. key] = function(_, r, v)
			local under = I.under(r.parent)
			if key == "Position" then
				v = under:PointToObjectSpace(v)
				return if v ~= at_of(r).Position then "CFrame" else nil, made(r, v)
			elseif key == "Orientation" then
				local to = oriented(v)
				S.whole = S.on_axis(at_of(r), under:VectorToObjectSpace(to.RightVector), 1)
				S.whole = S.on_axis(S.whole, under:VectorToObjectSpace(to.UpVector), 2)
				return "CFrame", S.whole
			end
			return "CFrame", made(r, under:VectorToObjectSpace(v))
		end
	end
	function get.Attachment_CFrame(_, r)
		return at_of(r)
	end
	W.kept.Attachment_WorldCFrame = "CFrame"
	W.tells.Attachment_CFrame = "Axis- WorldAxis- SecondaryAxis- WorldSecondaryAxis- Orientation- WorldOrientation- Position- WorldPosition- CFrame WorldCFrame-"
	function get.Attachment_WorldCFrame(_, r)
		return world(r)
	end
	function set.Attachment_WorldCFrame(_, r, v)
		return "CFrame", I.under(r.parent):Inverse() * v
	end

	-- An angle that is nearly the one it has changes nothing: 2 degrees for the old `Motor`, and more the larger it is.
	function set.Motor_DesiredAngle(_, r, v: number)
		local was = kept(r, "DesiredAngle") or 0
		local off = math.abs(f32(v) - was)
		local stays = if r.class.is.Motor6D then f32(off) < f32(0.001) else off <= math.rad(2) * (1 + math.abs(v))
		return if stays then nil else "DesiredAngle", f32(v)
	end
	-- Over 10 it stays as it was.
	function set.HandleAdornment_ZIndex(_, _, v)
		v = if math.abs(v) < 2147483648 then (if v < 0 then math.ceil(v) else math.floor(v)) else -2147483648
		return if v <= 10 then "ZIndex" else nil, v + 0
	end
	-- What a constraint says of its two ends: how far they are apart, along the first one's axis or in all, and how far
	-- the second is turned about it. 0 while an end is missing or outside the Workspace (`tests/standin/ends.luau`).
	local function ends(i, r): (any, any)
		local a, b = kept(r, "Attachment0"), kept(r, "Attachment1")
		if a == nil or b == nil or not (in_world(i) and in_world(a) and in_world(b)) then
			return nil, nil
		end
		return I.get(a, rec[a], "WorldCFrame"), I.get(b, rec[b], "WorldCFrame")
	end
	local function apart(i, r): number
		local a, b = ends(i, r)
		return if a ~= nil then f32(vector.magnitude(b.Position - a.Position)) else 0
	end
	get.RopeConstraint_CurrentDistance, get.RodConstraint_CurrentDistance, get.SpringConstraint_CurrentLength = apart, apart, apart
	function get.SlidingBallConstraint_CurrentPosition(i, r)
		local a, b = ends(i, r)
		return if a ~= nil then f32(vector.dot(b.Position - a.Position, a.XVector)) else 0
	end
	local function about(i, r): number
		local a, b = ends(i, r)
		return if a ~= nil then f32(math.deg(math.atan2(vector.dot(a.ZVector, b.YVector), vector.dot(a.YVector, b.YVector)))) else 0
	end
	get.HingeConstraint_CurrentAngle, get.CylindricalConstraint_CurrentAngle = about, about
	function get.TorsionSpringConstraint_CurrentAngle(i, r)
		local a, b = ends(i, r)
		return if a ~= nil then f32(math.deg(math.acos(math.clamp(vector.dot(a.YVector, b.YVector), -1, 1)))) else 0
	end

	---------------------------------------------------------------------------
	-- The screen
	---------------------------------------------------------------------------

	-- A rich text without its marks (`tests/standin/marks.luau`). One mark that isn't right (never closed, crossed, a colour
	-- that is none, a letter that no number has) and Roblox shows the whole text as it was written.
	local MEANT = { lt = "<", gt = ">", amp = "&", quot = "\"", apos = "'" }
	-- A letter by its number is one byte, whatever the number.
	local function numbered(n: number): string
		return string.char(bit32.band(if n > 0xFFFFFFFF then 0xFFFFFFFF else n, 0xFF))
	end
	local function meant(text: string): string
		if not string.find(text, "&", 1, true) then
			return text
		end
		return (
			string.gsub(text, "&(#?x?)(%w+);", function(how, word)
				if how == "" then
					return MEANT[word]
				elseif how == "#x" then
					return string.find(word, "^%x+$") and numbered(tonumber(word, 16) :: number) or nil
				elseif how == "#" then
					return string.find(word, "^%d+$") and numbered(tonumber(word) :: number) or nil
				end
				return nil
			end)
		)
	end
	local function colour(v: string): boolean
		local r, g, b = string.match(v, "^rgb%(%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*%)$")
		if r ~= nil then
			return tonumber(r) :: number <= 255 and tonumber(g) :: number <= 255 and tonumber(b) :: number <= 255
		end
		return string.find(v, "^#%x%x%x%x%x%x$") ~= nil or string.find(v, "^#%x%x%x$") ~= nil
	end
	-- What C reads of a text as a number: its beginning, whatever comes behind.
	local function begins_a_number(v: string): number?
		local n = string.match(v, "^%s*([%+%-]?%d+%.?%d*)") or string.match(v, "^%s*([%+%-]?%.%d+)")
		return if n ~= nil then tonumber(n) else nil
	end
	local function named(...: string)
		local all = {}
		for _, name in { ... } do
			all[name] = true
		end
		return function(v: string): boolean
			return all[string.lower(v)] == true
		end
	end
	local weight = named("thin", "extralight", "light", "regular", "medium", "semibold", "bold", "extrabold", "heavy")
	local MARKS: { [string]: { [string]: (string) -> any } } = {
		font = {
			color = colour,
			size = function(v)
				local n = string.match(v, "^%s*(%-?%d+)%s*$")
				return n ~= nil and math.abs((tonumber(n) :: number) + 0.5) < 2147483648
			end,
			face = function(v)
				return v ~= "Unknown" and S.Enum.Font:FromName(v) ~= nil
			end,
			family = function(v)
				return v ~= ""
			end,
			weight = function(v)
				local n = begins_a_number(v)
				return if n ~= nil then n >= 100 and n <= 900 and n % 100 == 0 else weight(v)
			end,
			transparency = begins_a_number,
		},
		stroke = {
			color = colour,
			thickness = begins_a_number,
			transparency = begins_a_number,
			joins = named("round", "bevel", "miter"),
			sizing = named("fixed", "scaled"),
		},
		mark = {
			color = colour,
			transparency = function(v)
				local n = begins_a_number(v)
				return n ~= nil and n >= 0 and n <= 1
			end,
		},
	}
	-- What stands behind a mark's name, up to its end: each `key="value"` behind a space, the first of a name counting.
	-- Gives where the text goes on, whether the mark shuts itself and what it says, or nothing if it isn't right.
	local function mark_ends(text: string, at: number, name: string): (number?, boolean?, { [string]: string }?)
		local checks, seen = MARKS[name], {}
		while true do
			local shut, to = string.match(text, "^%s*(/?)>()", at)
			if to ~= nil then
				return to, shut == "/", seen
			end
			local key, quote, after = string.match(text, "^%s+([%a_:][%w_:%.%-]*)%s*=%s*([\"'])()", at)
			local close = if key ~= nil then string.find(text, quote, after, true) else nil
			if close == nil then
				return nil
			end
			if seen[key] == nil then
				local good = checks ~= nil and checks[key]
				seen[key] = meant(string.sub(text, after, close - 1))
				if good and not good(seen[key]) then
					return nil
				end
			end
			at = close + 1
		end
	end
	-- Its pieces in turn: a text, `{ name, what it says }` where a mark opens, `false` where one shuts. Nil if it isn't right.
	function S.marked(text: string): { any }?
		if string.find(text, "^[^<]+<$") then
			return { meant(string.sub(text, 1, -2)) } -- one that opens nothing, at the very end
		end
		local out, open, at = {}, {}, 1
		while at <= #text do
			local from = string.find(text, "<", at, true)
			if from ~= at then
				table.insert(out, meant(string.sub(text, at, (from or #text + 1) - 1)))
			end
			if from == nil then
				break
			end
			local ends = if string.sub(text, from, from + 3) == "<!--"
				then { "-->", 4 }
				elseif string.sub(text, from, from + 8) == "<![CDATA[" then { "]]>", 9 }
				elseif string.sub(text, from, from + 1) == "<?" then { "?>", 2 }
				elseif string.sub(text, from, from + 8) == "<!DOCTYPE" then { ">", 9 }
				else nil
			if ends ~= nil then
				local _, to = string.find(text, ends[1], from + ends[2], true)
				if to == nil then
					return nil
				end
				at = to + 1
				continue
			end
			local shut, name, to = string.match(text, "^<(/?)([%a_:][%w_:%.%-]*)()", from)
			if name == nil then
				return nil
			elseif shut == "/" then
				to = string.match(text, "^%s*>()", to)
				if to == nil or table.remove(open) ~= name then
					return nil
				end
				table.insert(out, false)
				at = to
			else
				local next_at, alone, says = mark_ends(text, to, name)
				if next_at == nil then
					return nil
				elseif name == "br" then
					table.insert(out, "\n")
				end
				if not alone then
					table.insert(open, name)
					table.insert(out, { name, says })
				end
				at = next_at
			end
		end
		return if #open == 0 then out else nil
	end
	function S.plain(text: string): string?
		if not string.find(text, "[<&]") then
			return text
		end
		local pieces = S.marked(text)
		if pieces == nil then
			return nil
		end
		local out = {}
		for _, piece in pieces do
			if type(piece) == "string" then
				table.insert(out, piece)
			end
		end
		local all = table.concat(out)
		local zero = string.find(all, "\0", 1, true)
		return if zero ~= nil then string.sub(all, 1, zero - 1) else all
	end

	-- Text that fits its room breaks into lines, and one that may not break doesn't fit its room.
	for _, class in { "TextLabel", "TextButton", "TextBox" } do
		set[class .. "_TextScaled"] = function(i, r, v: boolean)
			if v and kept(r, "TextWrapped") ~= true then
				I.keep(i, r, "TextWrapped", true)
			end
			return "TextScaled", v
		end
		set[class .. "_TextWrapped"] = function(i, r, v: boolean)
			if not v and kept(r, "TextScaled") == true then
				I.keep(i, r, "TextScaled", false)
			end
			return "TextWrapped", v
		end
		W.tells[class .. "_TextWrapped"], W.alone[class .. "_TextWrapped"] = "TextWrapped TextScaled", true
		get[class .. "_ContentText"] = function(i, r)
			local text = I.get(i, r, "Text")
			return I.get(i, r, "RichText") and S.plain(text) or text
		end
		-- One font, asked for as a family or as one of a list.
		get[class .. "_FontFace"] = function(_, r)
			local face = kept(r, "FontFace")
			return if face ~= nil then table.clone(face) else I.font(Enum.Font.Legacy)
		end
		get[class .. "_Font"] = function(i, r)
			return S.Font.kind(get[class .. "_FontFace"](i, r))
		end
		set[class .. "_Font"] = function(_, _, v)
			if v == Enum.Font.Unknown then
				return nil
			end
			return "FontFace", I.font(v)
		end
		W.kept[class .. "_Font"] = "FontFace"
		set[class .. "_FontFace"] = function(_, _, v)
			return "FontFace", table.clone(v)
		end
	end
	-- `IgnoreGuiInset` is an older way to say two of the four `ScreenInsets`.
	function get.ScreenGui_IgnoreGuiInset(i, r)
		return I.get(i, r, "ScreenInsets") ~= Enum.ScreenInsets.CoreUISafeInsets
	end
	function set.ScreenGui_IgnoreGuiInset(i, r, v: boolean)
		if v == get.ScreenGui_IgnoreGuiInset(i, r) then
			return nil
		end
		return "ScreenInsets", if v then Enum.ScreenInsets.DeviceSafeInsets else Enum.ScreenInsets.CoreUISafeInsets
	end
	W.kept.ScreenGui_IgnoreGuiInset, W.kept.UICorner_TopLeftRadius = "ScreenInsets", "CornerRadius"
	-- `CornerRadius` is the first corner's, and sets all four.
	function get.UICorner_TopLeftRadius(i, r)
		return I.get(i, r, "CornerRadius")
	end
	local OTHERS = { "TopRightRadius", "BottomLeftRadius", "BottomRightRadius" }
	for _, key in OTHERS do
		get["UICorner_" .. key] = function(i, r)
			return kept(r, key) or I.get(i, r, "CornerRadius")
		end
	end
	function set.UICorner_CornerRadius(i, r, v)
		for _, key in OTHERS do
			I.keep(i, r, key, v)
		end
		return "CornerRadius", v
	end
	function set.UICorner_TopLeftRadius(i, r, v)
		for _, key in OTHERS do
			I.keep(i, r, key, I.get(i, r, key))
		end
		return "CornerRadius", v
	end

	---------------------------------------------------------------------------
	-- The rest
	---------------------------------------------------------------------------

	function get.BaseScript_Disabled(i, r)
		return not I.get(i, r, "Enabled")
	end
	function set.BaseScript_Disabled(_, _, v: boolean)
		return "Enabled", not v
	end
	-- A button is let go of no higher than it is pressed, whatever was asked for.
	function get.InputBinding_ReleasedThreshold(i, r)
		return math.min(kept(r, "ReleasedThreshold") or f32(0.2), I.get(i, r, "PressedThreshold"))
	end
	function set.InputBinding_ReleasedThreshold(_, _, v: number)
		return "ReleasedThreshold", f32(math.clamp(v, 0, 1))
	end
	-- Along a line there is no limit for each axis, but what was asked for is kept.
	function get.LinearVelocity_ForceLimitMode(i, r)
		return if I.get(i, r, "VelocityConstraintMode") == Enum.VelocityConstraintMode.Line then Enum.ForceLimitMode.Magnitude
			else kept(r, "ForceLimitMode") or Enum.ForceLimitMode.Magnitude
	end
	-- Before a letter as one sees it, however many bytes and marks it has, or behind the last, or nowhere (-1)
	-- (`tests/standin/cursor.luau`).
	local function letter(text: string, at: number): number
		if at == -1 then
			return at
		end
		at = math.clamp(if at < 0 then math.ceil(at) else math.floor(at), 1, #text + 1)
		if at > #text or not string.find(text, "[\128-\255]") then
			return at
		elseif utf8.len(text) == nil then
			gap("can't say where a cursor stands in a text that isn't UTF-8")
		end
		local function back(from: number): number
			repeat
				from -= 1
			until bit32.band(string.byte(text, from), 0xC0) ~= 0x80
			return from
		end
		at = back(at + 1)
		while at > 1 do
			local before = back(at)
			local c, was = utf8.codepoint(text, at), utf8.codepoint(text, before)
			local mark = c >= 0x300 and c <= 0x36F or c >= 0x20D0 and c <= 0x20FF or c == 0x200D or c >= 0xFE00 and c <= 0xFE0F
				or c >= 0x1F3FB and c <= 0x1F3FF or c >= 0xE0020 and c <= 0xE007F
			local joined = was == 0x200D and c >= 0x2190
			if c >= 0x1F1E6 and c <= 0x1F1FF then -- two of these make a flag
				local flags, from = 0, before
				while was >= 0x1F1E6 and was <= 0x1F1FF do
					flags += 1
					if from == 1 then
						break
					end
					from = back(from)
					was = utf8.codepoint(text, from)
				end
				return if flags % 2 == 1 then before else at
			elseif not mark and not joined then
				if c >= 0x483 and c <= 0x489 or c >= 0x591 and c <= 0x1CFF or c >= 0x302A and c <= 0x309A or c >= 0xA66F and c <= 0xABFF then
					gap("can't say where a cursor stands in this script")
				end
				return at
			end
			at = before
		end
		return at
	end
	for _, key in { "CursorPosition", "SelectionStart" } do
		set["TextBox_" .. key] = function(i, r, v: number)
			return key, letter(I.get(i, r, "Text"), v)
		end
	end
	-- One that stands behind the new text goes to its end, and one within a letter of it behind the letter. That is told of
	-- first.
	function set.TextBox_Text(i, r, v: string)
		for _, key in { "CursorPosition", "SelectionStart" } do
			local at = kept(r, key)
			if at ~= nil and at > 1 and not S.hands.clears() then
				local now = math.min(at, #v + 1)
				while letter(v, now) ~= now do
					now += 1
				end
				if now ~= at then
					I.keep(i, r, key, now)
					I.changed(i, key)
				end
			end
		end
		return "Text", v
	end
	-- How long the world has run. Whether it runs on from what a game sets it to, only a place that runs could say.
	-- On a player's side it moves with a frame's physics: what runs before that reads the last frame's (r-engine's
	-- `distributed_game_time`, from Studio).
	function get.Workspace_DistributedGameTime(i, r)
		return S.time() - (if r.side.before_physics then S.FRAME else 0)
	end
	function set.Workspace_DistributedGameTime()
		gap("can't say how `Workspace.DistributedGameTime` runs on once a game set it")
	end
	-- How far a seat's keys are pressed, and which way as a whole number.
	for _, key in { "Throttle", "Steer" } do
		get[`VehicleSeat_{key}`] = function(i, r)
			local v = I.get(i, r, key .. "Float")
			return if v >= 0.5 then 1 elseif v <= -0.5 then -1 else 0
		end
		set[`VehicleSeat_{key}`] = function(_, _, v: number)
			return key .. "Float", math.clamp(v, -1, 1)
		end
		W.kept[`VehicleSeat_{key}`] = key .. "Float"
	end
	-- Nobody plays on a server.
	function get.Players_LocalPlayer(_, r)
		return kept(r, "LocalPlayer")
	end
	function get.Sound_IsPlaying(i, r)
		return I.get(i, r, "Playing")
	end
	-- Roblox's own sounds and how long each is, asked of a server (`tests/standin/sounds.luau`, 2026-12-30). How long any
	-- other file is, and whether it is there, only Roblox knows: here it is there, and a second long, or as the sound's
	-- attribute `TimeLength` says.
	local OWN = {}
	for name, kinds, long in string.gmatch("action_falling.mp3.ogg=10;action_footsteps_plastic.mp3=2.48163265;action_get_up.mp3=0.574693878;"
		.. "action_jump.mp3=0.339591837;action_jump_land.mp3=0.26122449;action_swim.mp3=4.88489796;bass.mp3.wav=1.008;"
		.. "bfsl-minifigfoots1.mp3=2.16136054;bfsl-minifigfoots2.mp3=2.15426304;button.mp3.wav=0.576;"
		.. "clickfast.mp3.wav=0.288;collide.mp3.wav=1.20163265;electronicpingshort.mp3.wav=0.72;flashbulb.mp3.wav=0.36;"
		.. "grass.mp3.ogg=0.600816327;grass2.mp3.ogg=0.600816327;grass3.mp3.ogg=0.600816327;grassstone.mp3.ogg=0.600816327;"
		.. "grassstone2.mp3.ogg=0.600816327;grassstone3.mp3.ogg=0.600816327;hit.mp3.wav=0.835918367;ice.mp3.ogg=0.600816327;"
		.. "impact_explosion_03.mp3=2.58612245;impact_water.mp3=2.37714286;Kerplunk.mp3.wav=0.365714286;"
		.. "Kid saying Ouch.mp3.wav=0.648;Launching rocket.wav=1.8175;metal.mp3.ogg=0.600816327;metal2.mp3.ogg=0.600816327;"
		.. "metal3.mp3.ogg=0.600816327;oof.ogg=0.332290249;ouch.ogg=0.332290249;paintball.wav=0.906825397;"
		.. "Rocket shot.wav=5.331125;Rocket whoosh 01.wav=6.17739229;Rubber band.mp3=1.08;"
		.. "Rubber band sling shot.mp3=0.862040816;Shoulder fired rocket.wav=1.248125;snap.mp3.wav=0.417959184;"
		.. "splat.mp3.wav=0.504;switch.mp3.wav=0.235102041;SWITCH3.mp3.wav=0.365714286;swoosh.mp3.wav=0.432;"
		.. "swordlunge.mp3.wav=0.783673469;swordslash.mp3.wav=0.653061224;unsheath.mp3.wav=0.731428571;"
		.. "uuhhh.mp3.wav=0.332290249;victory.mp3.wav=1.30612245;volume_slider.ogg=0.845416667;"
		.. "woodgrass.mp3.ogg=0.600816327;woodgrass2.mp3.ogg=0.600816327;woodgrass3.mp3.ogg=0.600816327;", "([%w _-]+)([%w.]+)=([%d.]+);") do
		for kind in string.gmatch(kinds, "%w+") do
			OWN[`{name}.{kind}`] = tonumber(long)
		end
	end
	function S.sound_long(r): number?
		local id = r.props[if r.class.name == "AudioPlayer" then "Asset" else "SoundId"]
		if type(r.attrs.TimeLength) == "number" then
			return r.attrs.TimeLength
		elseif type(id) ~= "string" or id == "" then
			return nil
		end
		local own = string.match(id, "^rbxasset://sounds/(.+)$")
		if own ~= nil then
			return OWN[own]
		elseif string.match(id, "^rbxassetid://%d+$") == nil and string.match(id, "^https?://.*%d+$") == nil then
			return nil
		elseif S.asking then
			gap("can't say how long an uploaded sound is, or whether it is there: only Roblox has it")
		end
		return 1
	end
	function get.Sound_IsLoaded(i, r)
		return I.in_game(i) and S.sound_long(r) ~= nil and S.has_file(r)
	end
	function get.Sound_TimeLength(i, r)
		return if I.in_game(i) and S.has_file(r) or r.attrs.TimeLength ~= nil then S.sound_long(r) or 0 else 0
	end
	for _, key in { "SceneTriangleCount", "SceneDrawcallCount" } do
		get[`Stats_{key}`] = function(_, r)
			if r.side == I.server then
				return 0
			elseif S.asking or key == "SceneDrawcallCount" then
				gap("draws nothing, so it can't say how much a player's machine draws")
			end
			return 1 -- what waits for the first picture goes on
		end
	end
	function get.StyleRule_SelectorError()
		gap("can't say `StyleRule.SelectorError`: it reads no selector")
	end
	-- With something to play it is there with its file, as soon as it is in the game's tree, and as long as a `Sound` of it.
	function get.AudioPlayer_IsReady(i, r)
		return I.get(i, r, "Asset") ~= "" and I.in_game(i) and (I.get(i, r, "AutoLoad") or r.loaded == true) and S.sound_long(r) ~= nil and S.has_file(r)
	end
	function get.AudioPlayer_TimeLength(i, r)
		return if get.AudioPlayer_IsReady(i, r) then S.sound_long(r) or 0 else 0
	end
	function get.AudioTextToSpeech_IsLoaded(i, r)
		return I.get(i, r, "Text") ~= "" and I.in_game(i)
	end
	function get.AudioTextToSpeech_TimeLength(i, r)
		return if get.AudioTextToSpeech_IsLoaded(i, r) then r.attrs.TimeLength or 1 else 0
	end
	-- What it feels is Roblox's physics.
	for _, key in { "SensedPart", "HitFrame", "HitNormal", "SensedMaterial" } do
		get[`ControllerPartSensor_{key}`] = function(i, r)
			if in_world(i) then
				gap(`runs no physics, so it can't say \`ControllerPartSensor.{key}\``)
			end
			local set, _, value = r.props[key], S.values.start(r.class, key)
			return if set == nil then value elseif set == NIL then nil else set
		end
	end
	function set.GuiService_SelectedObject(_, _, v)
		local above = v
		while above ~= nil and rec[above].class.name ~= "PlayerGui" do
			if rec[above].class.name == "StarterGui" then
				gap("doesn't know what `GuiService.SelectedObject` is after it was set to a button in `StarterGui`, which Roblox warns of")
			end
			above = rec[above].parent
		end
		if v ~= nil and above == nil then
			fail(`Cannot set GuiService.SelectedObject to {I.full_name(v)} because it is not a descendant of a PlayerGui`)
		end
		return "SelectedObject", v
	end
	-- It takes a `CustomEvent` alone, and nothing else without a word.
	function set.CustomEventReceiver_Source(_, _, v)
		return if v ~= nil and rec[v].class.name ~= "CustomEvent" then nil else "Source", v
	end
	-- Written it stays as it is, on a server and on a player's side (r-engine's `gui_members`, from Studio).
	function set.GuiService_CoreGuiNavigationEnabled() end
	-- Also before it ever played.
	function get.Sound_IsPaused(i, r)
		return not I.get(i, r, "Playing")
	end
	-- Roblox works it out by itself from the legs of a body with Roblox's own joints, over what a game wrote.
	function get.Humanoid_HipHeight(i, r)
		if r.bare == nil and in_world(i) and I.get(i, r, "AutomaticScalingEnabled") and I.get(i, r, "RigType").Name == "R15" and r.parent ~= nil then
			local torso = I.methods.FindFirstChild(r.parent, "LowerTorso")
			if torso ~= nil and I.methods.FindFirstChild(torso, "RootRigAttachment") ~= nil then
				gap("can't say a `Humanoid.HipHeight` that Roblox works out from the legs: switch `AutomaticScalingEnabled` off to set it")
			end
		end
		return kept(r, "HipHeight") or 0
	end
	-- A place that is none, or endless, changes nothing.
	local function a_place(key: string)
		return function(_, r, v)
			local sum = v.X + v.Y + v.Z
			return if sum * 0 == 0 then key else nil, v
		end
	end
	-- A light with next to no direction shines the way that it does at first.
	function set.ViewportFrame_LightDirection(_, _, v: vector)
		return "LightDirection", if vector.dot(v, v) < 1e-5 then vector.create(-1, -1, -1) else v
	end
	set.Camera_CFrame, set.Camera_CoordinateFrame = a_place("CFrame"), a_place("CFrame")
	function set.SoundService_ListenerObject(_, _, v)
		if v ~= nil and not (v:IsA("PVInstance") or v:IsA("Attachment") or v:IsA("Camera")) then
			fail("SoundService.ListenerObject value given does not have a location")
		end
		return "ListenerObject", v
	end
	function set.BasePart_CollisionGroup(_, _, v: string)
		return "CollisionGroup", string.sub(v, 1, 100)
	end
	for _, name in { "TextLabel_LocalizedText", "TextButton_LocalizedText", "UIGridLayout_AbsoluteCellCount" } do
		get[name] = function(i, r)
			local class, key = string.match(name, "(%w+)_(%w+)")
			return if in_world(i) then gap(`can't read \`{class}.{key}\` of one that stands in the game`) else kept(r, key) or select(2, S.values.start(r.class, key))
		end
	end
	-- Roblox takes it without a word, and the camera goes on seeing in perspective.
	function set.Camera_ProjectionType() end
	-- The nearer one wins.
	for _, class in { "StarterPlayer", "Player" } do
		set[class .. "_CameraMaxZoomDistance"] = function(i, r, v: number)
			return "CameraMaxZoomDistance", math.clamp(f32(v), kept(r, "CameraMinZoomDistance") or 0.5, 100000)
		end
		set[class .. "_CameraMinZoomDistance"] = function(i, r, v: number)
			return "CameraMinZoomDistance", math.max(math.min(f32(v), kept(r, "CameraMaxZoomDistance") or 128), 0.5)
		end
	end
	-- Only a server sets how a player may look and walk.
	for _, key in { "DevComputerCameraMode", "DevComputerMovementMode", "DevTouchCameraMode", "DevTouchMovementMode" } do
		set["Player_" .. key] = function(i, r, v)
			if r.side ~= I.server then
				fail(`The current thread cannot set '{key}' (lacking capability RobloxScript)`)
			end
			return key, v
		end
	end
	-- Without an end no sound could reckon with them.
	for name, least in { DistanceFactor = 0, DopplerScale = f32(0.001), RolloffScale = f32(0.001) } do
		set["SoundService_" .. name] = function(_, _, v: number)
			return name, math.clamp(f32(v), least, 3.4028234663852886e38)
		end
	end
	-- One that Roblox newly has, and doesn't take here.
	function set.UIPageLayout_EasingStyle(_, _, v)
		return if v.Value <= 10 then "EasingStyle" else nil, v
	end
	-- Kept in radians, as a number of 32 bits.
	function set.Camera_FieldOfView(_, _, v: number)
		return "FieldOfView", (vector.one * math.clamp(v, 1, 120) * math.pi / 180 * 180 / math.pi).x
	end

	-- The hour, in whole seconds of the day. One that no day has is midnight.
	local function clock(seconds: number)
		return "ClockTime", f32(seconds % 86400 / 3600)
	end
	local function seconds_of(i, r): number
		return math.round(I.get(i, r, "ClockTime") * 3600)
	end
	function set.Lighting_ClockTime(_, _, v: number)
		-- Worked out in 32 bits: 14.2 is 14:12:00, and not a second before.
		return clock(if v >= 0 and v < 24 then math.floor(f32(f32(v) * 3600)) else 0)
	end
	function get.Lighting_TimeOfDay(i, r)
		local s = seconds_of(i, r)
		return string.format("%02d:%02d:%02d", s // 3600, s // 60 % 60, s % 60)
	end
	function set.Lighting_TimeOfDay(_, _, v: string)
		if v == "" then
			fail("basic_string")
		end
		local below, h, rest = string.match(v, "^(%-?)(%d+)(.*)$")
		if h == nil then
			fail("bad lexical cast: source type value could not be interpreted as target")
		end
		local m, s = string.match(rest, "^%D(%d+)"), string.match(rest, "^%D%d+%D(%d+)")
		local all = tonumber(h) * 3600 + (tonumber(m) or 0) * 60 + (tonumber(s) or 0)
		return clock(if below == "-" then -all else all)
	end
	W.tells.Lighting_ClockTime = "TimeOfDay ClockTime"
	-- Nobody hears of these (`tests/standin/tracks.luau`).
	W.tells.AnimationTrack_Priority, W.tells.AnimationTrack_TimePosition = "", ""
	I.class_methods.Lighting = {
		GetMinutesAfterMidnight = function(i)
			return seconds_of(i, rec[i]) / 60
		end,
		SetMinutesAfterMidnight = function(i, minutes: number)
			local r = rec[i]
			local _, v = clock(math.floor(minutes * 60))
			if v ~= I.get(i, r, "ClockTime") then
				r.props.ClockTime = v
				I.changed(i, "ClockTime")
			end
		end,
	}

	S.worked_set = set
	return W
end
