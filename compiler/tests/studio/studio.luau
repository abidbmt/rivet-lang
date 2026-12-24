-- A small Studio for Rivet's plugin, off Roblox: tests/studio.rs puts it
-- before the plugin's code and one of the checks beside it. It holds the
-- limits Studio showed on the owner's computer (0.752, 2026-12-24) that the
-- plugin has to live with, and says no as Studio does.
local MOST = 200000

local function signal()
	local s = { on = {} }
	function s:Connect(f)
		local c = { f = f }
		function c:Disconnect()
			c.f = nil
		end
		table.insert(s.on, c)
		return c
	end
	function s:Fire(...)
		for _, c in table.clone(s.on) do
			if c.f then
				c.f(...)
			end
		end
	end
	return s
end

local IS_A = {
	Script = "LuaSourceContainer",
	LocalScript = "LuaSourceContainer",
	ModuleScript = "LuaSourceContainer",
}

-- What `Clone`, a model file and the script editor may do: no limit.
local FREE = false

local Instance = {}
function Instance.new(class: string, parent: any?)
	local props = { Name = class, ClassName = class } :: any
	local attributes, children = {}, {}
	if IS_A[class] then
		props.Source = ""
	elseif class == "StringValue" then
		props.Value = ""
	end
	local self = {}
	local m = {}
	function m:IsA(name)
		return name == class or name == IS_A[class] or name == "Instance"
	end
	function m:GetChildren()
		return table.clone(children)
	end
	function m:FindFirstChild(name)
		for _, child in children do
			if child.Name == name then
				return child
			end
		end
		return nil
	end
	function m:GetAttribute(name)
		return attributes[name]
	end
	function m:SetAttribute(name, value)
		attributes[name] = value
	end
	function m:GetAttributes()
		return table.clone(attributes)
	end
	function m:GetFullName()
		return if props.Parent then `{props.Parent:GetFullName()}.{props.Name}` else props.Name
	end
	function m:Destroy()
		self.Parent = nil
		for _, child in table.clone(children) do
			child:Destroy()
		end
	end
	function m:kids()
		return children
	end
	setmetatable(self, {
		__index = function(_, name)
			if m[name] then
				return m[name]
			end
			if props[name] ~= nil then
				return props[name]
			end
			local child = m.FindFirstChild(self, name)
			if child or name == "Parent" or name == "RunContext" then
				return child
			end
			error(`{name} is not a valid member of {class} "{props.Name}"`, 2)
		end,
		__newindex = function(_, name, value)
			if name == "Parent" then
				if props.Parent then
					local kids = props.Parent:kids()
					local at = table.find(kids, self)
					if at then
						table.remove(kids, at)
					end
				end
				props.Parent = value
				if value then
					table.insert(value:kids(), self)
				end
				return
			end
			if (name == "Source" or name == "Value") and #value >= MOST and not FREE then
				error(
					`Unable to assign property {name}. Provided string length ({#value}) is greater than or equal to max length ({MOST})`,
					2
				)
			end
			props[name] = value
		end,
	})
	self.Parent = parent
	return self
end

-- A folder's tree from a table, as a model file brings it.
local function tree(class: string, name: string, text: string?, children: { any }?)
	local made = Instance.new(class)
	made.Name = name
	if text then
		FREE = true
		made[if class == "StringValue" then "Value" else "Source"] = text
		FREE = false
	end
	for _, child in children or {} do
		child.Parent = made
	end
	return made
end

local Enum = setmetatable({}, {
	__index = function(_, enum)
		return setmetatable({}, {
			__index = function(_, item)
				return `{enum}.{item}`
			end,
		})
	end,
})

local services = {} :: any
for _, name in { "ServerScriptService", "ServerStorage", "ReplicatedStorage", "StarterPlayer", "Workspace" } do
	services[name] = Instance.new(name)
end
services.ChangeHistoryService = {
	TryBeginRecording = function()
		return "recording"
	end,
	FinishRecording = function() end,
}
services.EncodingService = {}
services.HttpService = {}
services.LogService = { MessageOut = signal() }
services.RunService = {}
services.SerializationService = {}

local open = {} -- the scripts open in the editor
services.ScriptEditorService = {
	GetEditorSource = function(_, script)
		return script.Source
	end,
	FindScriptDocument = function(_, script)
		return open[script]
	end,
	-- Takes a text of any length, once the script is in the place.
	UpdateSourceAsync = function(_, script, change)
		if services.noEditor or script.Parent == nil then
			error("UpdateSourceAsync failed")
		end
		local text = change(script.Source)
		FREE = true
		script.Source = text
		FREE = false
	end,
}

local game = {
	GetService = function(_, name)
		return services[name] or error(`'{name}' is not a valid Service name`)
	end,
}

local function check(name: string, ok: any, detail: any?)
	print(if ok then `ok {name}` else `FAIL {name}{if detail then `: {detail}` else ""}`)
end
