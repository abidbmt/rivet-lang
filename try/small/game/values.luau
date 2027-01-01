--!optimize 2
--!nocheck
-- What a property is before a game sets it, what it takes, and what Roblox keeps of that. The facts are in
-- `data.classes`: each property's type from Roblox's API, and the lines of `compiler/roblox/values.txt`, which Roblox's
-- own server gave (`tools/roblox-values.py`). What it keeps in a way not told there is a gap once it is read.
return function(S, I)
	I.own_sources[debug.info(1, "s")] = true
	local fail, gap = I.fail, I.gap
	local classes = I.data.classes
	local W = I.worked
	local V = {}

	-- A property's value from its line: `4 1.2 2`, by its type.
	local function numbers(text: string): ...number
		local t = {}
		for n in string.gmatch(text, "%S+") do
			table.insert(t, tonumber(n))
		end
		return table.unpack(t)
	end
	local function keys(text: string, key)
		local t = {}
		for one in string.gmatch(text, "[^,]+") do
			table.insert(t, key(numbers(one)))
		end
		return t
	end
	local made = {
		number = tonumber, int = tonumber,
		bool = function(text)
			return text == "true"
		end,
		Vector3 = function(text)
			return vector.create(numbers(text))
		end,
		Vector2 = function(text)
			return S.Vector2.new(numbers(text))
		end,
		UDim2 = function(text)
			return S.UDim2.new(numbers(text))
		end,
		UDim = function(text)
			return S.UDim.new(numbers(text))
		end,
		Color3 = function(text)
			return S.Color3.new(numbers(text))
		end,
		CFrame = function(text)
			return S.CFrame.new(numbers(text))
		end,
		Rect = function(text)
			return S.Rect.new(numbers(text))
		end,
		NumberRange = function(text)
			return S.NumberRange.new(numbers(text))
		end,
		NumberSequence = function(text)
			return S.NumberSequence.new(keys(text, S.NumberSequenceKeypoint.new))
		end,
		ColorSequence = function(text)
			return S.ColorSequence.new(keys(text, function(t, r, g, b)
				return S.ColorSequenceKeypoint.new(t, S.Color3.new(r, g, b))
			end))
		end,
		BrickColor = function(text)
			return S.BrickColor.new(text)
		end,
		Font = function(text)
			local weight, style, family = string.match(text, "^(%w+) (%w+) (.*)$")
			return S.Font.new(family, S.Enum.FontWeight[weight], S.Enum.FontStyle[style])
		end,
		Content = function(text)
			return if text == "None" then S.content() else S.content(nil, string.sub(text, 2, -2))
		end,
	}

	-- What follows from other things in the world, so a value from a new one alone says nothing.
	local WORLD = {}
	for name in string.gmatch("BasePart.ExtentsCFrame BasePart.ReceiveAge BasePart.ResizeIncrement BasePart.ResizeableFaces "
		.. "Humanoid.FloorMaterial Bone.TransformedCFrame Bone.TransformedWorldCFrame GuiBase2d.AbsolutePosition GuiBase2d.AbsoluteSize "
		.. "GuiObject.AbsoluteRotation ScrollingFrame.AbsoluteCanvasSize ScrollingFrame.AbsoluteWindowSize UIGridStyleLayout.AbsoluteContentSize", "%S+") do
		WORLD[name] = true
	end
	-- Its own rules: how a text lies in its room (`screen.luau`), and what a set value of these is.
	local ITS_OWN = {}
	for name in string.gmatch("Humanoid.Health "
		.. "ScrollingFrame.CanvasPosition UIAspectRatioConstraint.AspectRatio UIGridLayout.FillDirectionMaxCells", "%S+") do
		ITS_OWN[name] = true
	end

	local function whole(v: number): number
		return if v >= 0 then math.floor(v) else math.ceil(v)
	end
	local f32 = I.f32
	-- What Roblox keeps of a number, by its kind.
	local function hold(kind: string, lo: number?, hi: number?)
		local function within(v: number): number
			return if lo ~= nil and v < lo then lo elseif hi ~= nil and v > hi then hi else v
		end
		if kind == "float" then
			if lo == nil and hi == nil then
				return f32
			end
			return function(v)
				return f32(within(v))
			end
		elseif kind == "double" then
			return within
		elseif kind == "int" then
			return function(v)
				return within(if math.abs(v) >= 2147483648 then -2147483648 else whole(v))
			end
		elseif kind == "int64" then
			return function(v)
				-- What 64 bits can't hold is the least that they can.
				if not (math.abs(v) < 9223372036854775808) then
					v = -9223372036854775808
				elseif math.abs(v) < 4503599627370496 then
					v = if v >= 0 then math.floor(v + 0.5) else math.ceil(v - 0.5)
				end
				return within(v)
			end
		elseif kind == "whole" then
			return function(v)
				return whole(within(v))
			end
		elseif kind == "keeps" then
			return function(v, was)
				return if v > 0 then f32(v) else was
			end
		end
		return nil
	end
	-- And of a value of several numbers, each within the same limits.
	local function hold_each(of: string, lo: number?, hi: number?)
		lo, hi = lo or -math.huge, hi or math.huge
		if of == "Vector3" then
			local least, most = vector.one * lo, vector.one * hi
			return function(v)
				return vector.clamp(v, least, most)
			end
		elseif of == "Vector2" then
			return function(v)
				return S.Vector2.new(math.clamp(v.X, lo, hi), math.clamp(v.Y, lo, hi))
			end
		elseif of == "Color3" then
			return function(v)
				return S.Color3.new(math.clamp(v.R, lo, hi), math.clamp(v.G, lo, hi), math.clamp(v.B, lo, hi))
			end
		elseif of == "NumberRange" then
			return function(v)
				return S.NumberRange.new(math.clamp(v.Min, lo, hi), math.clamp(v.Max, lo, hi))
			end
		end
		return nil
	end

	-- Whom a change tells: `Name` for all who listen, `Name-` for those of every change alone.
	local function said(names: string)
		local told = {}
		for name, quiet in string.gmatch(names, "(%w+)(%-?)") do
			table.insert(told, { name = name, quiet = quiet == "-" })
		end
		return told
	end
	-- All that is known of a class's property, read from its lines the first time it is needed.
	local function read(c, key: string)
		-- A service's or a mouse's picture has no line in `values.txt`, and takes an address as any other does.
		local rule = { of = "any", text = if key == "MouseIcon" or key == "CameraButtonIcon" or key == "Icon" and c.is.Mouse then "\"\"" else nil } :: any
		for _, n in c.chain do
			local d = classes[n]
			local _, at = string.find(d[2], ` {key}:`, 1, true)
			if at ~= nil then
				local letter, of, fixed = string.match(d[2], "^(%a)([%w_%.]*)(!?)", at + 1)
				rule.of, rule.fixed, rule.thing = of, fixed == "!", letter == "o"
				break
			end
		end
		for _, n in c.chain do
			local d = classes[n]
			local _, at = string.find(d[8], `\n{key} `, 1, true)
			if at ~= nil then
				local line = string.sub(d[8], at + 1, string.find(d[8], "\n", at, true) :: number - 1)
				local before, tells = string.match(line, "^(.-) ?~ ?([%w %-]*)$")
				if tells ~= nil then
					line = before
					rule.told = said(tells)
				end
				line = string.match(line, "^(.-) ?> [%w ]+$") or line
				local value, limits = string.match(line, "^= (.*) | (.-)$")
				if value == nil then
					value, limits = string.match(line, "^= (.*)$"), string.match(line, "^| (.-)$")
				end
				rule.text = value
				if limits ~= nil then
					local kind, least, most = "", nil, nil
					for word in string.gmatch(limits, "%S+") do
						local lo, hi = string.match(word, "^(.-)%.%.(.*)$")
						if lo ~= nil then
							least, most = tonumber(lo), tonumber(hi)
						elseif word == "by" then
							break
						else
							kind = word
						end
					end
					if kind == "?" then
						rule.odd = true
					elseif kind == "" then
						rule.hold = hold_each(rule.of, least, most)
					else
						rule.hold = hold(kind, least, most)
					end
				end
				break
			end
		end
		for _, n in c.chain do
			local name = `{n}_{key}`
			rule.world = rule.world or WORLD[n .. "." .. key]
			rule.get, rule.set = rule.get or W.get[name], rule.set or W.set[name]
			rule.kept, rule.alone = rule.kept or W.kept[name], rule.alone or W.alone[name]
			if W.tells[name] ~= nil then
				rule.told = said(W.tells[name])
			end
			if W.tells_in_world[name] ~= nil then
				rule.told_in_world = said(W.tells_in_world[name])
			end
			if ITS_OWN[n .. "." .. key] then
				rule.odd = nil
			end
		end
		if rule.set ~= nil then
			rule.odd = nil
		end
		return rule
	end
	local function rule_of(c, key: string)
		local rule = c.rules[key]
		if rule == nil then
			rule = read(c, key)
			if S.authority then
				rule.text = I.data.authority[`{c.name}.{key}`] or rule.text
			end
			rule.double = I.doubles[`{c.name}.{key}`] == true
			c.rules[key] = rule
		end
		return rule
	end
	V.rule = rule_of

	-- For each property of a class, those that change it when they are set, such as `Image` for `ImageContent`, but none
	-- that is worked out when it is read.
	function V.movers(c)
		if c.movers == nil then
			c.movers = {}
			for _, n in c.chain do
				for line in string.gmatch(classes[n][8], "[^\n]+") do
					local key, links = string.match(line, "^(%w+) .*> ([%w ]+)")
					if links ~= nil then
						for link in string.gmatch(links, "%w+") do
							local rule = rule_of(c, link)
							if rule.get == nil and not rule.world and not rule.alone then
								local all = c.movers[link] or {}
								c.movers[link] = all
								if table.find(all, key) == nil then
									table.insert(all, key)
								end
							end
						end
					end
				end
			end
		end
		return c.movers
	end
	-- Lets go of what others said before `key` was set, which moved them.
	function V.clear(r, key: string)
		local c = r.class
		if c.moves == nil then
			c.moves = {}
			for link, all in V.movers(c) do
				for _, by in all do
					c.moves[by] = c.moves[by] or {}
					table.insert(c.moves[by], link)
				end
			end
		end
		local moves = c.moves[key]
		if moves ~= nil then
			for _, link in moves do
				r.props[link] = nil
			end
		end
	end

	-- What it is before a game sets it: whether that is known, and the value. On a player's side what a player's gamepad and
	-- tongue are was never asked, and how much of what is behind a window shows through is that player's own choice. The
	-- rest of what is theirs is as on a server, but for one (the app on a computer, 31 December, `tests/player/`, "classes").
	local OF_THE_PLAYER = { ["GuiService.PreferredTransparency"] = true, GamepadService = true, LocalizationService = true }
	function V.start(c, key: string, players: boolean?): (boolean, any)
		local rule = rule_of(c, key)
		if rule.text == nil or rule.world or players and (OF_THE_PLAYER[c.name] or OF_THE_PLAYER[`{c.name}.{key}`]) then
			return false, nil
		elseif players and key == "FadeOutViewOnCollision" then
			return true, false
		elseif rule.known == nil then
			local text = rule.text
			if text == "nil" then
				rule.known, rule.value = true, nil
			elseif string.sub(text, 1, 1) == "\"" then
				rule.known = true
				rule.value = string.gsub(string.gsub(string.sub(text, 2, -2), "\\\n", "\n"), "\\(.)", "%1")
				if rule.of == "Content" then
					rule.value = S.content(nil, rule.value)
				end
			elseif string.sub(rule.of, 1, 5) == "Enum." then
				rule.known, rule.value = true, S.Enum[string.sub(rule.of, 6)][text]
			elseif made[rule.of] ~= nil then
				rule.known, rule.value = true, made[rule.of](text)
				if rule.of == "number" and not I.doubles[`{c.name}.{key}`] then
					rule.value = f32(rule.value)
				end
			else
				rule.known = false
			end
		end
		return rule.known, rule.value
	end

	-- What a game gives it, as Roblox takes it: a text for a number, any value for a yes or no, or an error.
	local CALLED = { CFrame = "CoordinateFrame", Rect = "Rect2D", any = "ContentId", Rich = "string" }
	-- Those that a script may only read, by what it would need to write them.
	local LACKS: { [string]: { { string } } } = {}
	for _, line in {
		"NotAccessible MeshPart MeshId MeshContent HasSkinnedMesh HasJointOffset JointOffset",
		"NotAccessible Humanoid UsesAvatarCollider",
		"Plugin Humanoid CollisionType",
		"Plugin WrapLayer ShrinkFactor",
		"Plugin Workspace FilteringEnabled InterpolationThrottling",
		"Plugin RunService RunState",
		"RobloxScript StarterPlayer AllowCustomAnimations",
		"RobloxScript TextChatService ChatVersion",
		"RobloxScript GamepadService GamepadCursorEnabled",
		"Plugin SurfaceAppearance ColorMapContent EmissiveMaskContent MetalnessMapContent NormalMapContent RoughnessMapContent",
		"Plugin MaterialVariant BaseMaterial",
		"Plugin TriangleMeshPart CollisionPrecision",
		"PluginOrOpenCloud TriangleMeshPart CollisionFidelity FluidFidelity RenderFidelity SmoothingAngle",
		"PluginOrOpenCloud Decal EmissiveMaskContent MetalnessMapContent NormalMapContent RoughnessMapContent",
		"PluginOrOpenCloud BaseScript RunContext",
		"PluginOrOpenCloud Terrain Decoration GrassLength",
		"PluginOrOpenCloud Chat LoadDefaultChat",
		"PluginOrOpenCloud Lighting LightAttenuationMode LightingStyle PrioritizeLightingQuality",
		"PluginOrOpenCloud TextChatService ChatTranslationEnabled CreateDefaultCommands CreateDefaultTextChannels",
		"PluginOrOpenCloud ChatWindowConfiguration TextChannelDisplayMode",
		"PluginOrOpenCloud PlayerRole Text",
		"PluginOrOpenCloud Workspace AuthorityMode FallenPartsDestroyHeight StreamingEnabled",
		"PluginOrOpenCloud Workspace FallHeightEnabled",
		"LocalUser HttpService HttpEnabled",
		"Plugin SoundService CharacterSoundsUseNewApi",
		"PluginOrOpenCloud BaseWrap CageMeshContent CageMeshId CageOrigin ImportOrigin",
		"PluginOrOpenCloud WrapLayer BindOffset ReferenceMeshContent ReferenceMeshId ReferenceOrigin",
		"RobloxEngine PartOperation TriangleCount",
		"RobloxEngine Player AgeChecked HasRobloxSubscription Presence User",
		"RobloxEngine AudioPlayer IsPlaying",
		"RobloxEngine AudioRecorder IsRecording",
		"RobloxEngine AudioTextToSpeech IsPlaying",
		"RobloxScript AudioDeviceInput Active",
	} do
		local words = string.split(line, " ")
		for n = 3, #words do
			LACKS[words[n]] = LACKS[words[n]] or {}
			table.insert(LACKS[words[n]], { words[2], words[1] })
		end
	end
	-- The right that a script would need to write one that it may only read, if there is one.
	function V.lacks(c, key: string): string?
		for _, one in LACKS[key] or {} do
			if c.is[one[1]] then
				return one[2]
			end
		end
		return nil
	end
	local taken
	function V.given(c, key: string, v: any): any
		local rule = rule_of(c, key)
		if not rule.fixed then
			return taken(c, key, v, rule)
		elseif rule.of == "Region3int16" then
			fail(`Unable to set property {key}, type Region3int16`)
		end
		local right = V.lacks(c, key)
		if right ~= nil then
			fail(`The current thread cannot write '{key}' (lacking capability {right})`)
		elseif key == "CurrentPage" and S.typeof(v) == "Instance" and not v:IsA("GuiObject") then
			fail(`Expected GuiObject got {v.ClassName} for UIPageLayout.CurrentPage.`)
		elseif c.name ~= "TextChatMessageProperties" then
			taken(c, key, v, rule) -- one that can only be read says first what it isn't
		end
		fail(`Unable to assign property {key}. Property is read only`)
	end
	function taken(c, key: string, v: any, rule: any): any
		if c.is.TextChatMessageProperties and (key == "Text" or key == "PrefixText" or key == "Translation") then
			gap(`can't say whether \`{c.name}.{key}\` can be written: not where the place has \`TextChatService.PlatformIntegratedChat\` on, and no script can read that`)
		elseif c.is.HumanoidDescription and string.sub(key, -9) == "Accessory" and string.find(tostring(v), "[^%d,]") ~= nil then
			gap(`can't say what becomes of \`{c.name}.{key}\` from a text that isn't numbers with commas`)
		end
		local of = rule.of
		local is = type(v)
		if of == "number" or of == "int" then
			if is ~= "number" then
				local n = if is == "string" then tonumber(v) else nil
				if n == nil then
					S.warn(`value of type {S.typeof(v)} cannot be converted to a number`)
				end
				v = n or 0
			end
			if v <= 0 and key == "AspectRatio" and c.name == "UIAspectRatioConstraint" then
				fail("UIAspectRatioConstraint.AspectRatio set to a non-positive value. Value must be a positive.")
			elseif key == "FillDirectionMaxCells" then
				v = if math.abs(v) >= 2147483648 then -1 else whole(v) + 0
				if v < 0 then
					fail("UIGridLayout.FillDirectionMaxCells must be set to a non-negative number")
				end
			end
			return v
		elseif of == "bool" then
			return if v then true else false
		elseif is == "table" and I.kept_as_read(v) then
			return v
		elseif of == "string" or of == "any" or of == "Rich" then
			if is == "string" then
				if #v >= 200000 then
					fail(`Unable to assign property {key}. Provided string length ({#v}) is greater than or equal to max length (200000)`)
				end
				-- A property's text ends at a zero in it, as C's do. An attribute's doesn't.
				local zero = string.find(v, "\0", 1, true)
				return if zero ~= nil then string.sub(v, 1, zero - 1) else v
			elseif is == "number" then
				return tostring(v)
			elseif of == "any" and (rule.text == nil or string.sub(rule.text, 1, 1) ~= "\"") then
				return v
			end
		elseif string.sub(of, 1, 5) == "Enum." then
			local enum = string.sub(of, 6)
			if S.typeof(v) == "EnumItem" then
				local theirs = tostring(v.EnumType)
				if theirs ~= enum then
					fail(`Unable to assign property {key}. EnumItem of type {enum} expected, got an EnumItem of type {theirs}`)
				end
				return v
			elseif is == "number" or is == "string" then
				local n = tonumber(v)
				local item = if n ~= nil then S.Enum[enum]:FromValue(whole(n)) else S.Enum[enum]:FromName(v)
				if item == nil then
					fail(`Unable to assign property {key}. Invalid value {if n ~= nil then tostring(whole(n)) else `"{v}"`} for enum {enum}`)
				end
				return item
			end
			fail(`Unable to assign property {key}. EnumItem, number, or string expected, got {S.typeof(v)}`)
		elseif rule.thing then
			if v == nil then
				return nil
			elseif S.typeof(v) == "Instance" then
				if of ~= "Instance" and not v:IsA(of) then
					fail(`Expected {of} got {v.ClassName} for {c.name}.{key}.`)
				end
				return v
			end
		elseif S.typeof(v) == of or v == nil and of == "PhysicalProperties" then
			return v
		end
		fail(`Unable to assign property {key}. {CALLED[of] or of} expected, got {S.typeof(v)}`)
		return nil
	end

	-- What it says after another property was set that changes it (`r.unsure`): a picture's or a sound's address in its other
	-- form, or a gap.
	-- `quiet`: nil in place of a gap.
	function V.after(i, r, key: string, by: string, quiet: boolean?): any
		local of, from = rule_of(r.class, key).of, rule_of(r.class, by).of
		local v = r.props[by]
		if of == "BrickColor" and from == "Color3" then
			return S.BrickColor.new(v)
		elseif of == "Color3" and from == "BrickColor" then
			return v.Color
		elseif key == "MeshType" then
			return S.Enum.MeshType.FileMesh -- whatever it was, once its mesh or its picture is another
		elseif of == "Content" and type(v) == "string" then
			return if v == "" then S.content() else S.content(nil, v)
		elseif from == "Content" and of ~= "Content" and v ~= nil and v ~= I.NIL and (type(v) == "string" or rawget(v, "Object") == nil) then
			local uri = if type(v) == "string" then v else v.Uri or "" -- a text, as the place's file has it
			if of == "number" or of == "int" then
				return tonumber(string.match(uri, "^rbxassetid://(%d+)$")) or not quiet and gap(`can't say \`{r.class.name}.{key}\` after the game set \`{by}\``)
			end
			return uri
		elseif quiet then
			return nil
		end
		gap(`can't say \`{r.class.name}.{key}\` after the game set \`{by}\``)
	end
	return V
end
