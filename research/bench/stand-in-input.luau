-- STAND-IN for one player's input, off Roblox and on it, for research/bench/input.luau, after
-- stand-in-players.luau. A Luau execution task has no player, keyboard, gamepad or screen, and
-- ContextActionService refuses a server ("can only be called from a local script", checked on
-- Roblox by input-ias.luau). So UserInputService, ContextActionService, GuiService, HapticService,
-- RunService's frame events and Roblox's input actions (InputContext, InputAction, InputBinding,
-- InputActionLabel) are the stand-in's here, on Roblox too, and the bench presses the keys.
-- The stand-in's input actions do what Roblox's do on Roblox (input-ias.luau, 2026-12-15): their
-- handlers run deferred; several bindings on one action are not combined, the last to change wins;
-- a disabled context fires nothing. And what Roblox documents (InputContext, read 2026-12-15): a
-- context with a higher Priority goes first, and one with Sink keeps the keys it binds from lower
-- contexts. What Roblox itself costs per press, Fire and a handler, input-ias.luau measures.
-- Off Roblox, Enum holds Roblox's own items and values for the input enums, as Roblox printed them
-- (input-enums.luau on a server, 2026-12-15), legacy names too; input.sh checks they still match.
if __standin then
	local data = {
		KeyCode = "None=0|Unknown Backspace=8 Tab=9 Clear=12 Return=13 Pause=19 Escape=27 Space=32 QuotedDouble=34 Hash=35 Dollar=36 Percent=37 Ampersand=38 Quote=39 LeftParenthesis=40 RightParenthesis=41 Asterisk=42 Plus=43 Comma=44 Minus=45 Period=46 Slash=47 Zero=48 One=49 Two=50 Three=51 Four=52 Five=53 Six=54 Seven=55 Eight=56 Nine=57 Colon=58 Semicolon=59 LessThan=60 Equals=61 GreaterThan=62 Question=63 At=64 LeftBracket=91 BackSlash=92 RightBracket=93 Caret=94 Underscore=95 Backquote=96 A=97 B=98 C=99 D=100 E=101 F=102 G=103 H=104 I=105 J=106 K=107 L=108 M=109 N=110 O=111 P=112 Q=113 R=114 S=115 T=116 U=117 V=118 W=119 X=120 Y=121 Z=122 LeftCurly=123 Pipe=124 RightCurly=125 Tilde=126 Delete=127 World0=160 World1=161 World2=162 World3=163 World4=164 World5=165 World6=166 World7=167 World8=168 World9=169 World10=170 World11=171 World12=172 World13=173 World14=174 World15=175 World16=176 World17=177 World18=178 World19=179 World20=180 World21=181 World22=182 World23=183 World24=184 World25=185 World26=186 World27=187 World28=188 World29=189 World30=190 World31=191 World32=192 World33=193 World34=194 World35=195 World36=196 World37=197 World38=198 World39=199 World40=200 World41=201 World42=202 World43=203 World44=204 World45=205 World46=206 World47=207 World48=208 World49=209 World50=210 World51=211 World52=212 World53=213 World54=214 World55=215 World56=216 World57=217 World58=218 World59=219 World60=220 World61=221 World62=222 World63=223 World64=224 World65=225 World66=226 World67=227 World68=228 World69=229 World70=230 World71=231 World72=232 World73=233 World74=234 World75=235 World76=236 World77=237 World78=238 World79=239 World80=240 World81=241 World82=242 World83=243 World84=244 World85=245 World86=246 World87=247 World88=248 World89=249 World90=250 World91=251 World92=252 World93=253 World94=254 World95=255 KeypadZero=256 KeypadOne=257 KeypadTwo=258 KeypadThree=259 KeypadFour=260 KeypadFive=261 KeypadSix=262 KeypadSeven=263 KeypadEight=264 KeypadNine=265 KeypadPeriod=266 KeypadDivide=267 KeypadMultiply=268 KeypadMinus=269 KeypadPlus=270 KeypadEnter=271 KeypadEquals=272 Up=273 Down=274 Right=275 Left=276 Insert=277 Home=278 End=279 PageUp=280 PageDown=281 F1=282 F2=283 F3=284 F4=285 F5=286 F6=287 F7=288 F8=289 F9=290 F10=291 F11=292 F12=293 F13=294 F14=295 F15=296 NumLock=300 CapsLock=301 ScrollLock=302 RightShift=303 LeftShift=304 RightControl=305 LeftControl=306 RightAlt=307 LeftAlt=308 RightMeta=309 LeftMeta=310 LeftSuper=311 RightSuper=312 Mode=313 Compose=314 Help=315 Print=316 SysReq=317 Break=318 Menu=319 Power=320 Euro=321 Undo=322 ButtonX=1000 ButtonY=1001 ButtonA=1002 ButtonB=1003 ButtonR1=1004 ButtonL1=1005 ButtonR2=1006 ButtonL2=1007 ButtonR3=1008 ButtonL3=1009 ButtonStart=1010 ButtonSelect=1011 DPadLeft=1012 DPadRight=1013 DPadUp=1014 DPadDown=1015 Thumbstick1=1016 Thumbstick2=1017 Thumbstick1Up=1018 Thumbstick1Down=1019 Thumbstick1Left=1020 Thumbstick1Right=1021 Thumbstick2Up=1022 Thumbstick2Down=1023 Thumbstick2Left=1024 Thumbstick2Right=1025 MouseLeftButton=1026 MouseRightButton=1027 MouseMiddleButton=1028 MouseBackButton=1029 MouseNoButton=1030 MouseX=1031 MouseY=1032 MousePosition=1033 TouchPosition=1034|Touch MouseWheel=1035 TrackpadPan=1040 TrackpadPinch=1045 MouseDelta=1048 TouchDelta=1049 TouchPinch=1050 ButtonCenter=1051 ButtonBack=1052 ButtonUp=1053 ButtonDown=1054 ButtonLeft=1055 ButtonRight=1056 RotationRate=1061 PitchRate=1062 YawRate=1063 RollRate=1064 LinearAcceleration=1070 Gravity=1075 PitchTilt=1080 RollTilt=1081 SpatialOrientation=1082",
		UserInputType = "MouseButton1=0 MouseButton2=1 MouseButton3=2 MouseWheel=3 MouseMovement=4 Touch=7 Keyboard=8 Focus=9 Accelerometer=10 Gyro=11 Gamepad1=12 Gamepad2=13 Gamepad3=14 Gamepad4=15 Gamepad5=16 Gamepad6=17 Gamepad7=18 Gamepad8=19 TextInput=20 InputMethod=21 None=22",
		UserInputState = "Begin=0 Change=1 End=2 Cancel=3 None=4",
		VibrationMotor = "Large=0 Small=1 LeftTrigger=2 RightTrigger=3 LeftHand=4 RightHand=5",
		InputActionType = "Bool=0 Direction1D=1 Direction2D=2 Direction3D=3 ViewportPosition=4 CFrame=5",
		MouseBehavior = "Default=0 LockCenter=1 LockCurrentPosition=2",
		InputBindingType = "Automatic=0 Scriptable=1",
		PreferredInput = "KeyboardAndMouse=0 Gamepad=1 Touch=2 MicroGamepad=3",
		SwipeDirection = "Right=0 Left=1 Up=2 Down=3 None=4",
		ContextActionResult = "Sink=0 Pass=1",
		RenderPriority = "First=0 Input=100 Camera=200 Character=300 Last=2000",
		PlayerActions = "CharacterForward=0 CharacterBackward=1 CharacterLeft=2 CharacterRight=3 CharacterJump=4",
		ContextActionPriority = "Low=1000 Medium=2000|Default High=3000",
		ContentSourceType = "None=0 Uri=1 Object=2 Opaque=3",
	}
	local base = Enum
	local built = {}
	local itemMeta = { __type = "EnumItem" }
	itemMeta.__index = itemMeta
	itemMeta.__tostring = function(item)
		return "Enum." .. tostring(item.EnumType) .. "." .. item.Name
	end
	function itemMeta.IsA(item, name)
		return tostring(item.EnumType) == name
	end
	local function build(name)
		local enum = { __items = {}, __byName = {}, __byValue = {} }
		setmetatable(enum, {
			__type = "Enum",
			__tostring = function()
				return name
			end,
			__index = function(_, key)
				if key == "GetEnumItems" then
					return function()
						return table.clone(enum.__items)
					end
				elseif key == "FromName" then
					return function(_, n)
						return enum.__byName[n]
					end
				elseif key == "FromValue" then
					return function(_, v)
						return enum.__byValue[v]
					end
				end
				error(`{key} is not a valid member of "Enum.{name}"`, 2)
			end,
		})
		for part in string.gmatch(data[name], "%S+") do
			local first, value, legacy = string.match(part, "^([^=]+)=(%-?%d+)(.*)$")
			local list = string.split(first .. legacy, "|")
			local item = setmetatable({ Name = list[1], Value = tonumber(value), EnumType = enum }, itemMeta)
			table.insert(enum.__items, item)
			enum.__byValue[item.Value] = item
			for _, n in list do
				enum.__byName[n] = item
				rawset(enum, n, item)
			end
		end
		return enum
	end
	Enum = setmetatable({}, {
		__index = function(_, name)
			if data[name] then
				built[name] = built[name] or build(name)
				return built[name]
			end
			return base[name]
		end,
	})
	-- Content, the value an InputBinding's DisplayImage holds.
	local contentMeta = { __type = "Content" }
	contentMeta.__index = contentMeta
	Content = {
		none = setmetatable({ SourceType = Enum.ContentSourceType.None }, contentMeta),
		fromUri = function(uri: string)
			return setmetatable({ SourceType = Enum.ContentSourceType.Uri, Uri = uri }, contentMeta)
		end,
	}
end

anvil_bench.client_side = false -- RunService:IsClient() while true; the bench sets it
anvil_bench.typing = false -- a TextBox has focus: input reaches UserInputService processed
anvil_bench.made = {} -- every stand-in InputContext, InputAction and InputBinding, in order
anvil_bench.cas_buttons = 0 -- touch buttons ContextActionService was asked to make

local anvil_bench_input_signal = anvil_bench_signal
local anvil_bench_base_typeof = typeof
local anvil_bench_base_new = Instance.new
local anvil_bench_base_game = game

-- Whether a value is one of the stand-in's objects (`type` says userdata for them off Roblox).
local function anvil_bench_fake(v: any): boolean
	local ok, children = pcall(rawget, v, "__children")
	return ok and children ~= nil
end

-- A stand-in object: a table with fields, whose events are made when first asked for.
local anvil_bench_input_meta = { __type = "Instance" }
local anvil_bench_input_methods = {}
anvil_bench_input_meta.__index = function(self, key)
	local m = anvil_bench_input_methods[key]
	if m then
		return m
	end
	local events = rawget(self, "__events")
	if events and events[key] ~= nil then
		if events[key] == true then
			events[key] = anvil_bench_input_signal()
		end
		return events[key]
	end
	for _, child in rawget(self, "__children") or {} do
		if child.Name == key then
			return child
		end
	end
	if key == "Parent" then
		return nil
	end
	error(`{key} is not a valid member of {rawget(self, "ClassName")} (the stand-in's)`, 2)
end
-- Any change to an input action, context or binding: the keys' index is made again on the next press.
local anvil_bench_ias_dirty = true
anvil_bench_input_meta.__newindex = function(self, key, value)
	if string.sub(rawget(self, "ClassName"), 1, 5) == "Input" then
		anvil_bench_ias_dirty = true
	end
	if key == "Parent" then
		local old = rawget(self, "__parent")
		if old ~= nil and anvil_bench_fake(old) then
			local i = table.find(rawget(old, "__children"), self)
			if i then
				table.remove(rawget(old, "__children"), i)
			end
		end
		rawset(self, "__parent", value)
		if value ~= nil and anvil_bench_fake(value) then
			table.insert(rawget(value, "__children"), self)
			local added = rawget(value, "__events").ChildAdded
			if type(added) == "table" then
				added:Fire(self)
			end
		end
		return
	end
	local old = rawget(self, "__props")[key]
	rawget(self, "__props")[key] = value
	if old ~= value then
		local changed = rawget(self, "__changed")[key]
		if changed then
			changed:Fire(value)
		end
		local events = rawget(self, "__events")
		if type(events.Changed) == "table" then
			events.Changed:Fire(key)
		end
	end
end
anvil_bench_input_meta.__tostring = function(self)
	return self.Name
end
-- Fields live in __props, so that a change can fire its signal. A field not set reads as nil
-- where `lenient` (the screens' objects, whose many fields a game only writes), else it is an error.
local function anvil_bench_input_object(class: string, props: { [string]: any }, events: { string }, lenient: boolean?)
	local object = {
		ClassName = class,
		__props = props,
		__changed = {},
		__children = {},
		__events = { ChildAdded = true, ChildRemoved = true, Destroying = true, Changed = true, AncestryChanged = true },
	}
	props.Name = props.Name or class
	for _, e in events do
		object.__events[e] = true
	end
	local meta = table.clone(anvil_bench_input_meta)
	local index = meta.__index
	meta.__index = function(self, key)
		local v = props[key]
		if v ~= nil then
			return v
		end
		if key == "Parent" then
			return rawget(self, "__parent")
		end
		if lenient and anvil_bench_input_methods[key] == nil and rawget(self, "__events")[key] == nil then
			for _, child in rawget(self, "__children") do
				if child.Name == key then
					return child
				end
			end
			return nil
		end
		return index(self, key)
	end
	meta.__type = "Instance"
	return setmetatable(object, meta)
end
-- The classes a stand-in object is, besides its own.
local anvil_bench_input_kinds = {
	GuiObject = { Frame = true, TextLabel = true, TextButton = true, TextBox = true, ImageLabel = true, ImageButton = true,
		ScrollingFrame = true, CanvasGroup = true, ViewportFrame = true, InputActionLabel = true },
	GuiButton = { TextButton = true, ImageButton = true },
	LayerCollector = { ScreenGui = true, BillboardGui = true, SurfaceGui = true },
	BasePlayerGui = { PlayerGui = true },
}
function anvil_bench_input_methods.IsA(self, class: string)
	local own = self.ClassName
	if class == own or class == "Instance" then
		return true
	elseif class == "GuiBase2d" then
		return anvil_bench_input_kinds.GuiObject[own] == true or anvil_bench_input_kinds.LayerCollector[own] == true
	elseif class == "UIComponent" or class == "UIBase" then
		return string.sub(own, 1, 2) == "UI"
	end
	local kind = anvil_bench_input_kinds[class]
	return kind ~= nil and kind[own] == true
end
function anvil_bench_input_methods.GetChildren(self)
	return table.clone(rawget(self, "__children"))
end
function anvil_bench_input_methods.GetDescendants(self)
	local out = {}
	local function walk(o)
		for _, c in rawget(o, "__children") or {} do
			table.insert(out, c)
			walk(c)
		end
	end
	walk(self)
	return out
end
function anvil_bench_input_methods.FindFirstChild(self, name: string)
	for _, child in rawget(self, "__children") do
		if child.Name == name then
			return child
		end
	end
	return nil
end
anvil_bench_input_methods.WaitForChild = anvil_bench_input_methods.FindFirstChild
function anvil_bench_input_methods.FindFirstChildOfClass(self, class: string)
	for _, child in rawget(self, "__children") do
		if child.ClassName == class then
			return child
		end
	end
	return nil
end
anvil_bench_input_methods.FindFirstChildWhichIsA = anvil_bench_input_methods.FindFirstChildOfClass
function anvil_bench_input_methods.GetPropertyChangedSignal(self, key: string)
	local changed = rawget(self, "__changed")
	changed[key] = changed[key] or anvil_bench_input_signal()
	return changed[key]
end
function anvil_bench_input_methods.Destroy(self)
	local events = rawget(self, "__events")
	if type(events.Destroying) == "table" then
		events.Destroying:Fire()
	end
	for _, child in table.clone(rawget(self, "__children")) do
		child:Destroy()
	end
	self.Parent = nil
	rawset(self, "__destroyed", true)
end
function anvil_bench_input_methods.ClearAllChildren(self)
	for _, child in table.clone(rawget(self, "__children")) do
		child:Destroy()
	end
end
function anvil_bench_input_methods.GetAttribute(self, name: string)
	local attrs = rawget(self, "__attrs")
	return attrs and attrs[name]
end
function anvil_bench_input_methods.SetAttribute(self, name: string, value: any)
	local attrs = rawget(self, "__attrs") or {}
	rawset(self, "__attrs", attrs)
	attrs[name] = value
end
function anvil_bench_input_methods.GetAttributes(self)
	return table.clone(rawget(self, "__attrs") or {})
end
function anvil_bench_input_methods.GetAttributeChangedSignal(self, name: string)
	return anvil_bench_input_methods.GetPropertyChangedSignal(self, "@" .. name)
end
function anvil_bench_input_methods.IsDescendantOf(self, other)
	local p = rawget(self, "__parent")
	while p ~= nil do
		if p == other then
			return true
		end
		p = if anvil_bench_fake(p) then rawget(p, "__parent") else nil
	end
	return false
end
function anvil_bench_input_methods.GetFullName(self)
	return self.Name
end
function anvil_bench_input_methods.FindFirstAncestorOfClass(self, class: string)
	local p = rawget(self, "__parent")
	while p ~= nil and anvil_bench_fake(p) do
		if p.ClassName == class then
			return p
		end
		p = rawget(p, "__parent")
	end
	return nil
end
anvil_bench_input_methods.FindFirstAncestorWhichIsA = anvil_bench_input_methods.FindFirstAncestorOfClass

-- An InputObject, as UserInputService hands it to handlers.
local anvil_bench_io_meta = { __type = "InputObject" }
anvil_bench_io_meta.__index = {
	IsModifierKeyDown = function()
		return false
	end,
}
local function anvil_bench_input_io(key: EnumItem?, kind: EnumItem, state: EnumItem)
	return setmetatable({
		KeyCode = key or Enum.KeyCode.Unknown,
		UserInputType = kind,
		UserInputState = state,
		Position = Vector3.new(0, 0, 0),
		Delta = Vector3.new(0, 0, 0),
	}, anvil_bench_io_meta)
end

local function typeof(value: any): string
	if anvil_bench_typeof(value) == "table" then
		local meta = getmetatable(value)
		if meta == anvil_bench_io_meta then
			return "InputObject"
		elseif type(meta) == "table" and rawget(meta, "__type") == "Instance" and rawget(value, "__props") then
			return "Instance"
		end
	end
	return anvil_bench_base_typeof(value)
end

-- Roblox's own objects are userdata, and the stand-in's are tables. A library that walks tables
-- would walk into them (Inputter deep-copies its triggers, buttons too), so `type` says userdata
-- for them, on Roblox as off it: a function call more for every library alike.
local anvil_bench_base_type = type
local function type(value: any): string
	local kind = anvil_bench_base_type(value)
	if kind == "table" then
		local meta = getmetatable(value)
		if meta == anvil_bench_io_meta then
			return "userdata"
		elseif anvil_bench_base_type(meta) == "table" and rawget(meta, "__type") == "Instance" and rawget(value, "__props") then
			return "userdata"
		end
	end
	return kind
end

-- What device a key belongs to, and the InputObject's UserInputType for it.
local anvil_bench_mouse_keys = {
	MouseLeftButton = "MouseButton1",
	MouseRightButton = "MouseButton2",
	MouseMiddleButton = "MouseButton3",
}
local function anvil_bench_kind_of(key: EnumItem): (EnumItem, string)
	local mouse = anvil_bench_mouse_keys[key.Name]
	if mouse then
		return Enum.UserInputType[mouse], "KeyboardAndMouse"
	elseif string.match(key.Name, "^Button") or string.match(key.Name, "^DPad") or string.match(key.Name, "^Thumbstick") then
		return Enum.UserInputType.Gamepad1, "Gamepad"
	end
	return Enum.UserInputType.Keyboard, "KeyboardAndMouse"
end

-- UserInputService: its events fire when the bench presses; what it reports follows the presses.
local anvil_bench_uis_events = {}
for _, e in
	{
		"InputBegan", "InputEnded", "InputChanged", "LastInputTypeChanged", "TouchStarted", "TouchEnded", "TouchMoved",
		"TouchTap", "TouchTapInWorld", "TouchSwipe", "TouchPinch", "TouchPan", "TouchRotate", "TouchLongPress",
		"TouchDrag", "GamepadConnected", "GamepadDisconnected", "TextBoxFocused", "TextBoxFocusReleased",
		"WindowFocused", "WindowFocusReleased", "JumpRequest", "PointerAction", "DeviceAccelerationChanged",
		"DeviceGravityChanged", "DeviceRotationChanged",
	}
do
	anvil_bench_uis_events[e] = anvil_bench_input_signal()
end
local anvil_bench_uis_changed = {}
local anvil_bench_down = {} -- [KeyCode or UserInputType] = true while held
local anvil_bench_uis = {
	ClassName = "UserInputService",
	Name = "UserInputService",
	KeyboardEnabled = true,
	MouseEnabled = true,
	GamepadEnabled = true,
	TouchEnabled = false,
	VREnabled = false,
	AccelerometerEnabled = false,
	GyroscopeEnabled = false,
	MouseIconEnabled = true,
	ModalEnabled = false,
	OnScreenKeyboardVisible = false,
	MouseDeltaSensitivity = 1,
	MouseBehavior = Enum.MouseBehavior.Default,
	PreferredInput = Enum.PreferredInput.KeyboardAndMouse,
	__last = Enum.UserInputType.MouseMovement,
}
setmetatable(anvil_bench_uis, {
	__type = "Instance",
	__index = function(_, key)
		local e = anvil_bench_uis_events[key]
		if e then
			return e
		end
		error(`{key} is not a valid member of UserInputService (the stand-in's)`, 2)
	end,
})
function anvil_bench_uis.GetLastInputType()
	return anvil_bench_uis.__last
end
function anvil_bench_uis.IsKeyDown(_, key)
	return anvil_bench_down[key] == true
end
function anvil_bench_uis.IsMouseButtonPressed(_, kind)
	return anvil_bench_down[kind] == true
end
function anvil_bench_uis.IsGamepadButtonDown(_, _gamepad, key)
	return anvil_bench_down[key] == true
end
function anvil_bench_uis.GetKeysPressed()
	local out = {}
	for key in anvil_bench_down do
		if key.EnumType == Enum.KeyCode then
			table.insert(out, anvil_bench_input_io(key, Enum.UserInputType.Keyboard, Enum.UserInputState.Begin))
		end
	end
	return out
end
function anvil_bench_uis.GetMouseButtonsPressed()
	return {}
end
function anvil_bench_uis.GetMouseLocation()
	return Vector2.new(0, 0)
end
function anvil_bench_uis.GetMouseDelta()
	return Vector2.new(0, 0)
end
function anvil_bench_uis.GetConnectedGamepads()
	return { Enum.UserInputType.Gamepad1 }
end
function anvil_bench_uis.GetNavigationGamepads()
	return { Enum.UserInputType.Gamepad1 }
end
function anvil_bench_uis.GetGamepadConnected(_, gamepad)
	return gamepad == Enum.UserInputType.Gamepad1
end
function anvil_bench_uis.GetGamepadState()
	return {}
end
function anvil_bench_uis.GetSupportedGamepadKeyCodes()
	return {}
end
function anvil_bench_uis.GetFocusedTextBox()
	return nil
end
function anvil_bench_uis.GetStringForKeyCode(_, key)
	return if #key.Name == 1 then key.Name else ""
end
function anvil_bench_uis.GetImageForKeyCode()
	return ""
end
function anvil_bench_uis.GetPropertyChangedSignal(_, key)
	anvil_bench_uis_changed[key] = anvil_bench_uis_changed[key] or anvil_bench_input_signal()
	return anvil_bench_uis_changed[key]
end

-- The device in hand changes with the input: LastInputType at once, PreferredInput with it.
local function anvil_bench_use(kind: EnumItem, device: string)
	if anvil_bench_uis.__last ~= kind then
		anvil_bench_uis.__last = kind
		anvil_bench_uis_events.LastInputTypeChanged:Fire(kind)
	end
	local preferred = Enum.PreferredInput[device]
	if anvil_bench_uis.PreferredInput ~= preferred then
		anvil_bench_uis.PreferredInput = preferred
		local s = anvil_bench_uis_changed.PreferredInput
		if s then
			s:Fire()
		end
	end
end

-- ContextActionService: bound actions as a stack, a higher priority first, the newest first
-- among equals; a handler that returns anything but Pass sinks the input (Roblox's docs).
local anvil_bench_cas_bound = {}
local anvil_bench_cas_order = 0
local anvil_bench_cas = setmetatable({
	ClassName = "ContextActionService",
	Name = "ContextActionService",
	LocalToolEquipped = anvil_bench_input_signal(),
	LocalToolUnequipped = anvil_bench_input_signal(),
}, { __type = "Instance" })
local function anvil_bench_cas_bind(name, f, touch, priority, ...)
	anvil_bench_cas_order += 1
	anvil_bench_cas_bound[name] = { f = f, priority = priority, order = anvil_bench_cas_order, inputs = { ... } }
	if touch then
		anvil_bench.cas_buttons += 1
	end
end
function anvil_bench_cas.BindAction(_, name, f, touch, ...)
	anvil_bench_cas_bind(name, f, touch, Enum.ContextActionPriority.Default.Value, ...)
end
function anvil_bench_cas.BindActionAtPriority(_, name, f, touch, priority, ...)
	anvil_bench_cas_bind(name, f, touch, priority, ...)
end
function anvil_bench_cas.UnbindAction(_, name)
	anvil_bench_cas_bound[name] = nil
end
function anvil_bench_cas.UnbindAllActions()
	table.clear(anvil_bench_cas_bound)
end
function anvil_bench_cas.GetButton()
	return nil
end
function anvil_bench_cas.GetBoundActionInfo(_, name)
	return anvil_bench_cas_bound[name] and {} or nil
end
function anvil_bench_cas.SetTitle() end
function anvil_bench_cas.SetDescription() end
function anvil_bench_cas.SetImage() end
function anvil_bench_cas.SetPosition() end
local function anvil_bench_cas_dispatch(io)
	local list = {}
	for name, b in anvil_bench_cas_bound do
		for _, input in b.inputs do
			if input == io.KeyCode or input == io.UserInputType then
				table.insert(list, { name, b })
				break
			end
		end
	end
	table.sort(list, function(a, b)
		if a[2].priority ~= b[2].priority then
			return a[2].priority > b[2].priority
		end
		return a[2].order > b[2].order
	end)
	for _, entry in list do
		if entry[2].f(entry[1], io.UserInputState, io) ~= Enum.ContextActionResult.Pass then
			return
		end
	end
end

-- A screen's object: the fields a library reads before it sets them, at Roblox's defaults.
local anvil_bench_gui_events = { "InputBegan", "InputEnded", "InputChanged", "MouseEnter", "MouseLeave", "SelectionGained",
	"SelectionLost", "Activated", "MouseButton1Down", "MouseButton1Up", "MouseButton1Click", "MouseButton2Click" }
local anvil_bench_gui_text = { TextLabel = "Label", TextButton = "Button", TextBox = "" }
local function anvil_bench_gui_new(class: string)
	local props: { [string]: any } = {}
	local events = {}
	if anvil_bench_input_kinds.GuiObject[class] then
		props.Visible = true
		props.Active = anvil_bench_input_kinds.GuiButton[class] == true
		props.Interactable = true
		props.Size = UDim2.new(0, 100, 0, 100)
		props.Position = UDim2.new(0, 0, 0, 0)
		props.AnchorPoint = Vector2.new(0, 0)
		props.AbsoluteSize = Vector2.new(100, 100)
		props.AbsolutePosition = Vector2.new(0, 0)
		props.BackgroundTransparency = 0
		props.LayoutOrder = 0
		props.ZIndex = 1
		props.Text = anvil_bench_gui_text[class]
		events = anvil_bench_gui_events
	elseif anvil_bench_input_kinds.LayerCollector[class] then
		props.Enabled = true
		props.ResetOnSpawn = true
		props.AbsoluteSize = Vector2.new(1920, 1080)
	end
	return anvil_bench_input_object(class, props, events, true)
end
local anvil_bench_gui_classes = { ScreenGui = true, BillboardGui = true, SurfaceGui = true, PlayerGui = true }
for class in anvil_bench_input_kinds.GuiObject do
	anvil_bench_gui_classes[class] = class ~= "InputActionLabel"
end

-- Roblox's input actions.
local anvil_bench_contexts = {}
local function anvil_bench_ias_new(class: string)
	local object
	if class == "InputContext" then
		object = anvil_bench_input_object(class, { Enabled = true, Priority = 1000, Sink = false }, {})
		table.insert(anvil_bench_contexts, object)
	elseif class == "InputAction" then
		object = anvil_bench_input_object(class, {
			Enabled = true,
			Type = Enum.InputActionType.Bool,
			DisplayName = "",
			PreferredBinding = nil,
		}, { "Pressed", "Released", "StateChanged" }, true)
		rawset(object, "__state", false)
	elseif class == "InputBinding" then
		-- UIButton and UIModifier: nil until set
		local none = Enum.KeyCode.None
		object = anvil_bench_input_object(class, {
			Type = Enum.InputBindingType.Automatic,
			KeyCode = none,
			PrimaryModifier = none,
			SecondaryModifier = none,
			Up = none,
			Down = none,
			Left = none,
			Right = none,
			Forward = none,
			Backward = none,
			Scale = 1,
			Vector2Scale = Vector2.new(1, 1),
			Vector3Scale = Vector3.new(1, 1, 1),
			PressedThreshold = 0.5,
			ReleasedThreshold = 0.2,
			ResponseCurve = 1,
			Deadzone = NumberRange.new(0.1, 1),
			ClampMagnitudeToOne = true,
			PointerIndex = 0,
			DisplayName = "",
			DisplayImage = Content.none,
		}, {}, true)
	else -- InputActionLabel
		object = anvil_bench_gui_new(class)
	end
	table.insert(anvil_bench.made, object)
	return object
end
local function anvil_bench_ias_rest(action)
	local kind = action.Type
	if kind == Enum.InputActionType.Bool then
		return false
	elseif kind == Enum.InputActionType.Direction1D then
		return 0
	elseif kind == Enum.InputActionType.Direction3D then
		return Vector3.new(0, 0, 0)
	end
	return Vector2.new(0, 0)
end
-- An action moves to a new state: its handlers run deferred, as Roblox's do.
local function anvil_bench_ias_set(action, value)
	if rawget(action, "__state") == value then
		return
	end
	rawset(action, "__state", value)
	local events = rawget(action, "__events")
	local changed = events.StateChanged
	if type(changed) == "table" then
		task.defer(changed.Fire, changed, value)
	end
	if action.Type == Enum.InputActionType.Bool then
		local e = if value then events.Pressed else events.Released
		if type(e) == "table" then
			task.defer(e.Fire, e)
		end
	end
end
function anvil_bench_input_methods.GetState(self)
	local state = rawget(self, "__state")
	if state == false and self.Type ~= Enum.InputActionType.Bool then
		return anvil_bench_ias_rest(self)
	end
	return state
end
function anvil_bench_input_methods.Fire(self, value)
	if self.ClassName == "InputBinding" then
		local action = rawget(self, "__parent")
		if action and action.Enabled then
			anvil_bench_ias_set(action, value)
		end
	else
		anvil_bench_ias_set(self, value)
	end
end
-- A key goes down or up: every binding of it in an enabled context changes its action, a context
-- with a higher Priority first; a context with Sink keeps the keys it binds from lower ones.
-- The enabled contexts, a higher Priority first, each with the actions each key and button of
-- theirs drives: made again after any change to the input actions.
local anvil_bench_ias_index = {}
local function anvil_bench_ias_build()
	local list = {}
	for _, c in anvil_bench_contexts do
		if not rawget(c, "__destroyed") and c.Enabled then
			local keys, buttons = {}, {}
			for _, action in rawget(c, "__children") do
				if action.ClassName == "InputAction" and action.Enabled then
					for _, binding in rawget(action, "__children") do
						if binding.ClassName == "InputBinding" and binding.Type == Enum.InputBindingType.Automatic then
							local button = binding.UIButton
							if button ~= nil then
								buttons[button] = buttons[button] or {}
								table.insert(buttons[button], action)
							end
							local key = binding.KeyCode
							if key ~= Enum.KeyCode.Unknown then
								keys[key] = keys[key] or {}
								table.insert(keys[key], action)
							end
						end
					end
				end
			end
			table.insert(list, { priority = c.Priority, sink = c.Sink, keys = keys, buttons = buttons })
		end
	end
	table.sort(list, function(a, b)
		return a.priority > b.priority
	end)
	anvil_bench_ias_index = list
	anvil_bench_ias_dirty = false
end
local function anvil_bench_ias_key(key: EnumItem, button: any, down: boolean)
	if anvil_bench_ias_dirty then
		anvil_bench_ias_build()
	end
	for _, c in anvil_bench_ias_index do
		local actions = if button ~= nil then c.buttons[button] else c.keys[key]
		if actions then
			for _, action in actions do
				if action.Type == Enum.InputActionType.Bool then
					anvil_bench_ias_set(action, down)
				end
			end
			if c.sink then
				return
			end
		end
	end
end

-- GuiService and HapticService, as a game on a computer has them.
local anvil_bench_gui_service = setmetatable({
	ClassName = "GuiService",
	Name = "GuiService",
	AutoSelectGuiEnabled = true,
	GuiNavigationEnabled = true,
	SelectedObject = nil,
	MenuIsOpen = false,
	TouchControlsEnabled = true,
	MenuOpened = anvil_bench_input_signal(),
	MenuClosed = anvil_bench_input_signal(),
	GetGuiInset = function()
		return Vector2.new(0, 58), Vector2.new(0, 0)
	end,
	IsTenFootInterface = function()
		return false
	end,
	GetPropertyChangedSignal = function()
		return anvil_bench_input_signal()
	end,
}, { __type = "Instance" })
local anvil_bench_haptics = setmetatable({
	ClassName = "HapticService",
	Name = "HapticService",
	IsVibrationSupported = function()
		return false
	end,
	IsMotorSupported = function()
		return false
	end,
	SetMotor = function() end,
	GetMotor = function()
		return 0
	end,
}, { __type = "Instance" })

-- RunService: a client's frame events besides the players stand-in's Heartbeat, fired by the bench.
local anvil_bench_render = {}
local anvil_bench_frame_events = {
	RenderStepped = anvil_bench_input_signal(),
	PreRender = anvil_bench_input_signal(),
	PreAnimation = anvil_bench_input_signal(),
	PreSimulation = anvil_bench_input_signal(),
	PostSimulation = anvil_bench_input_signal(),
	Stepped = anvil_bench_input_signal(),
}
local anvil_bench_input_run = setmetatable({
	BindToRenderStep = function(_, name, priority, f)
		anvil_bench_render[name] = { priority = priority, f = f }
	end,
	UnbindFromRenderStep = function(_, name)
		anvil_bench_render[name] = nil
	end,
	IsClient = function()
		return anvil_bench.client_side
	end,
	IsServer = function()
		return not anvil_bench.client_side
	end,
}, {
	__index = function(_, key)
		return anvil_bench_frame_events[key] or anvil_bench_run_service[key]
	end,
})

-- A clock the bench can move on: os.clock, plus the seconds the bench has let pass, so that a
-- server's limit of so many calls a second sees time go by between rounds of presses.
local anvil_bench_skipped = 0
local anvil_bench_os = os
local os = setmetatable({
	clock = function()
		return anvil_bench_os.clock() + anvil_bench_skipped
	end,
}, { __index = anvil_bench_os })
function anvil_bench.pass(seconds: number)
	anvil_bench_skipped += seconds
end

-- One player, whose client this is, with a PlayerGui of the stand-in's.
local anvil_bench_player_gui = nil -- made with the screens' objects, below
function anvil_bench_player_methods.FindFirstChild(p, name)
	return rawget(p, name)
end
function anvil_bench_player_methods.WaitForChild(p, name)
	return rawget(p, name) or error(`the stand-in player has no {name}`)
end
function anvil_bench_player_methods.FindFirstChildOfClass(p, class)
	return if class == "PlayerGui" then rawget(p, "PlayerGui") else nil
end
function anvil_bench_player_methods.GetMouse()
	return { Hit = CFrame.new(), X = 0, Y = 0, Icon = "" }
end
function anvil_bench_player_methods.GetAttribute() end
function anvil_bench_player_methods.SetAttribute() end
function anvil_bench_player_methods.GetPropertyChangedSignal()
	return anvil_bench_input_signal()
end

local Instance = {
	new = function(class: string, parent: any?)
		local object
		if class == "InputContext" or class == "InputAction" or class == "InputBinding" or class == "InputActionLabel" then
			object = anvil_bench_ias_new(class)
		elseif anvil_bench_gui_classes[class] or string.sub(class, 1, 2) == "UI" then
			object = anvil_bench_gui_new(class)
		elseif class == "BindableEvent" then
			-- Roblox runs its handlers deferred (input-ias.luau): on Roblox after the bench's
			-- whole run, which never yields, so here they run in the bench's deferred queue.
			object = anvil_bench_input_object(class, {}, { "Event" })
			rawset(object, "Fire", function(self, ...)
				local args = table.pack(...)
				task.defer(function()
					self.Event:Fire(table.unpack(args, 1, args.n))
				end)
			end)
		else
			object = anvil_bench_base_new(class)
			if class == "RemoteEvent" or class == "UnreliableRemoteEvent" then
				function object.FireServer(self, ...)
					anvil_bench.fire_server(self.Name, anvil_bench_players.LocalPlayer, ...)
				end
			end
		end
		if parent ~= nil then
			object.Parent = parent
		end
		return object
	end,
}

local game = setmetatable({
	GetService = function(_, name: string)
		if name == "UserInputService" then
			return anvil_bench_uis
		elseif name == "ContextActionService" then
			return anvil_bench_cas
		elseif name == "GuiService" then
			return anvil_bench_gui_service
		elseif name == "HapticService" then
			return anvil_bench_haptics
		elseif name == "RunService" then
			return anvil_bench_input_run
		end
		return anvil_bench_base_game:GetService(name)
	end,
	-- The player's client has loaded the game; a Luau execution task's server says it has not.
	IsLoaded = function()
		return true
	end,
}, {
	__index = function(_, key: string)
		if key == "UserInputService" or key == "ContextActionService" or key == "GuiService" then
			return game:GetService(key)
		end
		return anvil_bench_base_game[key]
	end,
})

-- The player whose client this is joins, with a PlayerGui, and is Players.LocalPlayer.
function anvil_bench.local_player(name: string, id: number)
	local player = anvil_bench.join(name, id)
	anvil_bench_player_gui = anvil_bench_gui_new("PlayerGui")
	anvil_bench_player_gui.Name = "PlayerGui"
	rawset(player, "PlayerGui", anvil_bench_player_gui)
	anvil_bench_players.LocalPlayer = player
	return player
end

local anvil_bench_live = {} -- [key or button] = the InputObject of a press not yet ended

-- A key or button goes down or up (a KeyCode: MouseLeftButton for the mouse's), as a player
-- presses it: the device in hand follows it, UserInputService's event fires (processed while a
-- TextBox has focus), then ContextActionService's bindings and the input actions get it, unless
-- typing, since a TextBox takes the keys.
function anvil_bench.key(key: EnumItem, down: boolean)
	local kind, device = anvil_bench_kind_of(key)
	anvil_bench_use(kind, device)
	-- The same InputObject from the press to the release (Roblox's docs: "the same object persists
	-- and is updated until the input ends"); a trigger pressed all the way reads 1 in Position.Z.
	local io = anvil_bench_live[key]
	if io == nil then
		io = anvil_bench_input_io(if anvil_bench_mouse_keys[key.Name] then Enum.KeyCode.Unknown else key, kind, Enum.UserInputState.Begin)
	end
	anvil_bench_live[key] = if down then io else nil
	io.UserInputState = if down then Enum.UserInputState.Begin else Enum.UserInputState.End
	if key == Enum.KeyCode.ButtonR2 or key == Enum.KeyCode.ButtonL2 then
		io.Position = Vector3.new(0, 0, if down then 1 else 0)
	end
	if anvil_bench_mouse_keys[key.Name] then
		anvil_bench_down[kind] = if down then true else nil
	else
		anvil_bench_down[key] = if down then true else nil
	end
	local processed = anvil_bench.typing
	if down then
		anvil_bench_uis_events.InputBegan:Fire(io, processed)
	else
		anvil_bench_uis_events.InputEnded:Fire(io, processed)
	end
	if not processed then
		anvil_bench_cas_dispatch(io)
		anvil_bench_ias_key(key, nil, down)
	end
end

-- The player picks up another device without pressing anything yet.
function anvil_bench.use_device(device: string)
	local kind = if device == "Touch" then Enum.UserInputType.Touch elseif device == "Gamepad" then Enum.UserInputType.Gamepad1 else Enum.UserInputType.Keyboard
	anvil_bench_use(kind, device)
end

-- A finger goes down or up on a button (off Roblox only, where a button's events can be fired):
-- the device in hand is touch; the button's events fire, then UserInputService's, processed, as a
-- tap on a button is; then the input actions bound to the button.
function anvil_bench.tap(button: any, down: boolean)
	anvil_bench_use(Enum.UserInputType.Touch, "Touch")
	local io = anvil_bench_live[button] or anvil_bench_input_io(nil, Enum.UserInputType.Touch, Enum.UserInputState.Begin)
	anvil_bench_live[button] = if down then io else nil
	io.UserInputState = if down then Enum.UserInputState.Begin else Enum.UserInputState.End
	if down then
		button.InputBegan:Fire(io)
		button.MouseButton1Down:Fire(0, 0)
		anvil_bench_uis_events.TouchStarted:Fire(io, true)
		anvil_bench_uis_events.InputBegan:Fire(io, true)
	else
		button.InputEnded:Fire(io)
		button.MouseButton1Up:Fire(0, 0)
		button.Activated:Fire(io, 1)
		button.MouseButton1Click:Fire()
		anvil_bench_uis_events.TouchEnded:Fire(io, true)
		anvil_bench_uis_events.InputEnded:Fire(io, true)
	end
	anvil_bench_ias_key(Enum.KeyCode.Unknown, button, down)
end

-- A client's frame: what is bound to render steps by priority, RenderStepped and PreRender, then
-- the simulation's events and Heartbeat, then what was deferred.
function anvil_bench.frame(dt: number?)
	local step = dt or 1 / 60
	local bound = {}
	for _, b in anvil_bench_render do
		table.insert(bound, b)
	end
	table.sort(bound, function(a, b)
		return a.priority < b.priority
	end)
	for _, b in bound do
		b.f(step)
	end
	anvil_bench_frame_events.RenderStepped:Fire(step)
	anvil_bench_frame_events.PreRender:Fire(step)
	anvil_bench_frame_events.PreAnimation:Fire(step)
	anvil_bench_frame_events.PreSimulation:Fire(step)
	anvil_bench_frame_events.Stepped:Fire(0, step)
	anvil_bench_frame_events.PostSimulation:Fire(step)
	anvil_bench.heartbeat(step)
	anvil_bench.drain()
end
