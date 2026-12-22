-- Every framework and loader in the collection that starts a game's modules (pain 24,
-- research/frameworks.md), each started the way its README starts a game, on the same modules.
-- Five traces, the same for all:
--   order  Alpha uses Charlie, Bravo uses Alpha; the folder lists Alpha, Bravo, Charlie
--   fail   Bravo's init stops with an error; Alpha and Charlie are fine
--   wait   Alpha's init waits a second
--   cycle  Alpha uses Bravo and Bravo uses Alpha
--   many   200 modules, each using the one before: the time from the start call until every
--          module has started, the framework's own load included, as a server pays it once
-- A module's file holds only `return __module(script)`: the adapter below gives it the shape its
-- framework asks for, written the way that framework's README writes one. "uses" is written the
-- framework's way too: a name, a require, a marker, an injection; where a framework has no way to
-- say it, the module just reads the other at init, as a game would.
local out = print
local realGame = game

-- What the frameworks print, warn and throw is kept, to show who names what.
local said = {}
local function text(...)
	local parts = table.pack(...)
	for i = 1, parts.n do parts[i] = tostring(parts[i]) end
	return table.concat(parts, " ", 1, parts.n)
end
local quiet = false
warn = function(...) if not quiet then table.insert(said, "warn: " .. text(...)) end end
local onPrint -- an Anvil program's prints are its trace, "init alpha"
print = function(...)
	local s = text(...)
	if string.find(s, "^bundle%-load ") then return out(s) end -- a record of what loads, for Roblox
	local thrown = string.match(s, "^stand%-in: a thread errored: (.*)")
	if onPrint and not thrown then return onPrint(s) end
	if quiet then return end
	table.insert(said, if thrown then "thrown: " .. thrown else "print: " .. s)
end
if not __standin then
	realGame:GetService("LogService").MessageOut:Connect(function(message, kind)
		if kind == Enum.MessageType.MessageError and not quiet then table.insert(said, "thrown: " .. message) end
	end)
end
shared = shared or {}
if not __standin then
	-- On Roblox the bundle's folders and modules are tables: they answer typeof and type as
	-- Instances do, as the stand-in makes them answer off Roblox.
	local realtypeof, realtype = typeof, type
	local function kind(v)
		local mt = realtype(v) == "table" and getmetatable(v)
		return realtype(mt) == "table" and rawget(mt, "__type") or nil
	end
	typeof = function(v) return kind(v) or realtypeof(v) end
	type = function(v) return if kind(v) then "userdata" else realtype(v) end
end

local TRACES = {
	{ name = "order", mods = { { "AlphaService", uses = { "CharlieService" } }, { "BravoService", uses = { "AlphaService" } }, { "CharlieService" } } },
	{ name = "fail", mods = { { "AlphaService" }, { "BravoService", fails = true }, { "CharlieService" } } },
	{ name = "wait", mods = { { "AlphaService", waits = 1 }, { "BravoService" } } },
	{ name = "cycle", mods = { { "AlphaService", uses = { "BravoService" } }, { "BravoService", uses = { "AlphaService" } } } },
}
local MANY = 200
local many = {}
for i = 1, MANY do
	many[i] = { string.format("S%03dService", i), uses = i > 1 and { string.format("S%03dService", i - 1) } or nil }
end

-- One run: the hooks every module's init and start call, whatever its framework names them.
local events, ready, inits, starts, counting, t0 = {}, {}, 0, 0, false, 0
local function short(name) return (string.gsub(name, "Service$", "")) end
-- seconds: the stand-in's clock off Roblox; on Roblox a task's time() stands still
local now = if __standin then time else os.clock
local function stamp() return if t0 and now() - t0 >= 0.5 then string.format(" at %.0fs", now() - t0) else "" end
-- On Roblox a run's threads live on into the next run: a hook keeps the run it was made in, and
-- a later run does not hear from it.
local run = 0
local function hooks(spec)
	local h = { name = spec[1], uses = spec.uses or {} }
	local mine = run
	function h.init()
		if mine == run then inits += 1 end
		if not counting and mine == run then
			local early = {}
			for _, dep in h.uses do
				if not ready[dep] then table.insert(early, short(dep)) end
			end
			table.insert(events, "init " .. short(h.name) .. stamp() .. (#early > 0 and " (" .. table.concat(early, ", ") .. " not ready)" or ""))
		end
		if spec.fails then error("broke", 0) end
		if spec.waits then task.wait(spec.waits) end
		if mine == run then ready[h.name] = true end
	end
	function h.start()
		if mine ~= run then return end
		starts += 1
		if not counting then table.insert(events, "start " .. short(h.name) .. stamp()) end
	end
	return h
end

-- A stand-in for a service some frameworks look in for modules, such as ServerScriptService.
local function folderLike(name, children, descendants)
	local f = {}
	f.Name, f.ClassName = name, "Folder"
	function f:GetChildren() return table.clone(children) end
	function f:GetDescendants() return table.clone(descendants or children) end
	function f:IsA(c) return c == "Folder" or c == "Instance" end
	function f:FindFirstChild(n) for _, c in children do if c.Name == n then return c end end return nil end
	f.WaitForChild = f.FindFirstChild
	function f:GetFullName() return name end
	return setmetatable(f, { __index = function(_, key) return f:FindFirstChild(key) end })
end
local function withServices(map)
	return setmetatable({}, { __index = function(_, key)
		if key == "GetService" or key == "FindService" then
			return function(_, name) return map[name] or realGame:GetService(name) end
		end
		local v = realGame[key]
		if type(v) == "function" then return function(_, ...) return v(realGame, ...) end end
		return v
	end })
end

local FW = {}
local function define(name, a)
	a.name = name
	table.insert(FW, a)
end

local P = Packages

define("by hand", {
	load = function() return nil end,
	make = function(_, h) return { Init = h.init, Start = h.start } end,
	start = function(_, folder)
		local mods = {}
		for _, m in folder:GetChildren() do table.insert(mods, require(m)) end
		for _, m in mods do m.Init() end
		for _, m in mods do task.spawn(m.Start) end
	end,
})

-- Anvil's runs are Anvil programs (research/bench/frameworks-anvil), built by `anvil build` and
-- run as the Luau it writes: a file's top level runs once, after the files it uses. The cycle
-- trace does not build, so frameworks.sh shows what the compiler says instead.
define("Anvil", {
	anvil = true,
	nostart = true,
	load = function() return nil end,
	start = function(_, folder) require(P.Anvil[folder.Name]) end,
})

define("Knit", {
	load = function() return require(P.Knit) end,
	make = function(Knit, h)
		local s = Knit.CreateService({ Name = h.name, Client = {} })
		function s:KnitInit()
			for _, dep in h.uses do Knit.GetService(dep) end
			h.init()
		end
		function s:KnitStart() h.start() end
		return s
	end,
	start = function(Knit, folder)
		Knit.AddServices(folder)
		Knit.Start():catch(warn)
	end,
})

define("deknit", {
	load = function() return require(P.DeKnit) end,
	make = function(_, h)
		return { Init = function() h.init() end, Start = function() h.start() end }
	end,
	start = function(DeKnit, folder) DeKnit.Start({ CodePath = folder }):catch(warn) end,
})

define("RbxUtil Loader", {
	load = function() return require(P.RbxUtilLoader) end,
	make = function(_, h)
		h.init()
		return { OnStart = function() h.start() end }
	end,
	start = function(Loader, folder) Loader.SpawnAll(Loader.LoadChildren(folder), "OnStart") end,
})

define("Leaf", {
	load = function() return require(P.Leaf) end,
	make = function(_, h, script)
		local m = {}
		for _, dep in h.uses do m[dep] = require(script.Parent[dep]) end
		function m.onInit() h.init() end
		function m.onStart() h.start() end
		return m
	end,
	start = function(Leaf, folder)
		Leaf.addServices(folder)
		Leaf.start()
	end,
})

define("Lumin", {
	load = function() return require(P.Lumin) end,
	make = function(_, h, script)
		local uses = {}
		for _, dep in h.uses do table.insert(uses, require(script.Parent[dep])) end
		return { Name = h.name, Uses = uses, Init = function() h.init() end, Start = function() h.start() end }
	end,
	start = function(Lumin, folder)
		Lumin.Add({ folder })
		Lumin.Start()
	end,
})

define("ModuleLoader", {
	services = function(folder) return { ServerScriptService = folder } end,
	load = function() return require(P.ModuleLoader) end,
	make = function(_, h)
		return { Setup = function() h.init() end, Start = function() h.start() end }
	end,
	start = function(ModuleLoader) ModuleLoader.Init() end,
})

define("Quill", {
	load = function() return { quill = require(P.QuillCore), deps = require(P.QuillDependencies) } end,
	make = function(fw, h, script)
		local m = { init = function() h.init() end, start = function() h.start() end }
		for _, dep in h.uses do m[dep] = fw.deps.use(require(script.Parent[dep])) end
		return m
	end,
	start = function(fw, folder)
		fw.quill.new():with_mod(fw.deps.mod()):with_modules(folder:GetChildren()):write()
	end,
})

define("Hermes", {
	load = function() return require(P.Hermes) end,
	make = function(Hermes, h)
		return {
			Name = h.name,
			Init = function(self)
				for _, dep in h.uses do self.Hermes:Use(dep) end
				h.init()
			end,
			Start = function() h.start() end,
		}
	end,
	start = function(Hermes, folder)
		Hermes:Register(folder:GetChildren())
		Hermes:Fly()
	end,
})

define("Moonlets Bootloader", {
	load = function() return require(P.MoonletsBootloader) end,
	make = function(_, h)
		h.init()
		return { Start = function() h.start() end }
	end,
	start = function(NewBootloader, folder)
		local b = NewBootloader(folder:GetChildren())
		b:Initialize()
		b:Start()
	end,
})

define("wirebox", {
	load = function()
		local W = require(P.Wirebox)
		local c = W.Collection.new()
		-- as published, provide(c) alone stops at the first module: its Table.Assign writes into
		-- the overrides it was not given; an empty table lets it run
		return { W = W, c = c, provide = W.provide(c, {}) }
	end,
	make = function(fw, h)
		local function new()
			h.init()
			return { start = h.start }
		end
		local b = fw.provide(new):Singleton():Name(h.name)
		for _, dep in h.uses do b:With(dep) end
		return new
	end,
	start = function(fw, folder)
		local names = {}
		for _, m in folder:GetChildren() do require(m); table.insert(names, m.Name) end
		local p = fw.W.Provider.FromCollection(fw.c)
		-- wirebox builds; starting is the game's own loop
		for _, n in names do task.spawn(p:GetService(n).start) end
	end,
})

define("Nuclear", {
	load = function() return require(P.Nuclear) end,
	make = function(_, h) return { Init = function() h.init() end, Start = function() h.start() end } end,
	start = function(Nuclear, folder) Nuclear:Start(folder:GetChildren()) end,
})

define("Bootstrapper", {
	load = function() return require(P.Bootstrapper) end,
	make = function(_, h) return { init = function() h.init() end, start = function() h.start() end } end,
	start = function(B, folder)
		local mods = B.loadChildren(folder)
		B.run(mods, ":init")
		B.spawn(mods, ":start")
	end,
})

define("Modula", {
	load = function() return require(P.Modula) end,
	make = function(_, h) return { Init = function() h.init() end, OnStart = function() h.start() end } end,
	start = function(Modula, folder) Modula:Load(folder, { Depth = "Children" }):catch(warn) end,
})

define("sapphire", {
	load = function() return require(P.Sapphire) end,
	make = function(_, h) return { init = function() h.init() end, start = function() h.start() end } end,
	start = function(sapphire, folder)
		local s = sapphire()
		s:register_singletons(folder)
		s:start()
	end,
})

define("artwork", {
	load = function() return require(P.Artwork) end,
	make = function(artwork, h, script)
		local p = { onInit = function() h.init() end, onStart = function() h.start() end }
		for _, dep in h.uses do p[dep] = require(script.Parent[dep]) end
		artwork.register(p)
		return p
	end,
	start = function(artwork, folder)
		artwork.loadChildren(folder)
		artwork.ignite()
	end,
})

define("Chief", {
	load = function() return { Chief = require(P.roblox_packages.core), Dependencies = require(P.ChiefDependencies) } end,
	make = function(fw, h, script)
		local m = { Init = function() h.init() end, Start = function() h.start() end }
		for _, dep in h.uses do m[dep] = fw.Dependencies.use(script.Parent[dep]) end
		return m
	end,
	start = function(fw, folder)
		fw.Chief.new():AddModules(folder:GetChildren()):AddExtensions({ fw.Dependencies.new() }):Start()
	end,
})

define("Hydrogen", {
	nostart = true,
	load = function() return require(P.Hydrogen) end,
	make = function(_, h)
		h.init()
		return {}
	end,
	start = function(Hydrogen, folder) Hydrogen.Start({ ModuleDirectory = folder, ModuleSuffix = "Service$" }) end,
})

define("Prvd 'M Wrong", {
	load = function() return require(P.prvd.prvdmwrong) end,
	make = function(prvd, h, script)
		local p = {}
		if #h.uses > 0 then
			p.dependencies = {}
			for _, dep in h.uses do p.dependencies[dep] = prvd.depend(require(script.Parent[dep])) end
		end
		function p.constructor() h.init() end
		function p.start() h.start() end
		return prvd(p)
	end,
	start = function(prvd, folder) prvd.root():useModules(folder:GetChildren()):start() end,
})

define("Allure", {
	load = function() return require(P.Allure) end,
	make = function(Allure, h, script)
		local deps = {}
		for _, dep in h.uses do table.insert(deps, require(script.Parent[dep])) end
		local content = { OnInit = function() h.init() end, OnStart = function() h.start() end }
		local node = Allure:Node(table.unpack(deps))(content)({})
		return node()
	end,
	start = function(Allure, folder)
		Allure:NodeTree()
			:LoadChildren(folder)
			:ForEach(function(_, node) node:OnInit() end, function(_, node, err) warn(node, "ran into an error during OnInit", err) end, 5)
			:ForEachParallel(function(_, node) node:OnStart() end, function(_, node, err) warn(node, "ran into an error during OnStart", err) end)
	end,
})

-- Order 2.2.1 runs a game as it loads: the modules under ServerScriptService.Server's `tasks`
-- folder, found through `shared("Name")`.
define("Order", {
	services = function(folder)
		local mods = folder:GetChildren()
		local tasks = folderLike("tasks", mods)
		local server = folderLike("Server", { tasks }, mods)
		return {
			ServerScriptService = folderLike("ServerScriptService", { server }),
			ReplicatedStorage = folderLike("ReplicatedStorage", { folderLike("Shared", {}) }),
		}
	end,
	make = function(_, h)
		local m = { Prep = function() h.init() end, Init = function() h.start() end }
		for _, dep in h.uses do m[dep] = shared(dep) end
		return m
	end,
	load = function() return nil end,
	start = function() require(P.Order) end,
})

define("Nevermore ServiceBag", {
	load = function() return require(P.Nevermore.ServiceBag.ServiceBag) end,
	make = function(_, h, script)
		local service = { ServiceName = h.name }
		function service:Init(serviceBag)
			for _, dep in h.uses do serviceBag:GetService(require(script.Parent[dep])) end
			h.init()
		end
		function service:Start() h.start() end
		return service
	end,
	start = function(ServiceBag, folder)
		local bag = ServiceBag.new()
		for _, m in folder:GetChildren() do bag:GetService(require(m)) end
		bag:Init()
		bag:Start()
	end,
})

-- Loren 2.0 beta, laid out as its project template lays it out: LorenRuntime and LorenPackages
-- in ReplicatedStorage, LorenServer in ServerScriptService.
define("Loren", {
	services = function()
		return {
			ReplicatedStorage = folderLike("ReplicatedStorage", { P.LorenRuntime, P.LorenPackages }),
			ServerScriptService = folderLike("ServerScriptService", { P.LorenServer }),
		}
	end,
	load = function() return require(P.LorenRuntime) end,
	make = function(_, h)
		return {
			Dependencies = table.clone(h.uses),
			LorenIgnite = function() h.init() end,
			LorenBurn = function() h.start() end,
		}
	end,
	start = function(Loren, folder)
		Loren.AddServices(folder)
		Loren.SetOnFire():expect()
	end,
})

-- Knit 1.7 again, as two npm packages ship it for roblox-ts: knit-rbxts 1.7.4 is Knit's source
-- without its started-already checks; @rbxts/knit 0.0.21-alpha.0 is Knit as it was in 2021.
local function rbxtsKnit() return require(P.rbxts_include.RuntimeLib).import(P, P.node_modules["@rbxts"]["knit-rbxts"].out.Knit).KnitServer end
for _, which in { { "knit-rbxts", rbxtsKnit },
	{ "@rbxts/knit", function() return require(P.rbxts_include.RuntimeLib).import(P, P.node_modules["@rbxts"].knit.Knit).KnitServer end } } do
	define(which[1], {
		load = which[2],
		make = function(Knit, h)
			local s = Knit.CreateService({ Name = h.name, Client = {} })
			function s:KnitInit()
				for _, dep in h.uses do Knit.GetService(dep) end
				h.init()
			end
			function s:KnitStart() h.start() end
			return s
		end,
		start = function(Knit, folder)
			Knit.AddServices(folder)
			Knit.Start():catch(warn)
		end,
	})
end

-- roblox-ts packages: what roblox-ts writes for a class, and an import is a require.
-- One RuntimeLib per run, as one per server; what an earlier run's RuntimeLib marked in _G is
-- cleared at each start (begin, below).
local function runtime() return require(P.rbxts_include.RuntimeLib) end
local function rbxts(scope, name, ...)
	return runtime().import(P, P.node_modules[scope][name].out, ...)
end
local function class(name, methods)
	local C = setmetatable({}, { __tostring = function() return name end })
	C.__index = C
	function C.new(...)
		local self = setmetatable({}, C)
		return self:constructor(...) or self
	end
	function C:constructor() end
	for k, v in methods do C[k] = v end
	return C
end
local function imports(h, script)
	local found = {}
	for _, dep in h.uses do found[dep] = runtime().import(script, script.Parent, dep)[dep] end
	return found
end

define("Proton", {
	load = function() return rbxts("@rbxts", "proton") end,
	make = function(Proton, h, script)
		local deps = imports(h, script)
		local C = class(h.name, {
			constructor = function()
				for _, d in deps do Proton.Proton.get(d) end
				h.init()
				Proton.Proton.onStart(h.start)
			end,
		})
		Proton.Provider()(C)
		return { [h.name] = C }
	end,
	start = function(Proton, folder)
		for _, m in folder:GetChildren() do require(m) end
		Proton.Proton.start()
	end,
})

define("Crochet", {
	load = function() return rbxts("@rbxts", "crochet") end,
	make = function(Crochet, h, script)
		local deps = imports(h, script)
		local C = class(h.name, {
			onInit = function()
				for _, d in deps do Crochet.CrochetServer:getService(d) end
				h.init()
			end,
			onStart = function() h.start() end,
		})
		return { [h.name] = C }
	end,
	start = function(Crochet, folder)
		local ctors = {}
		for _, m in folder:GetChildren() do table.insert(ctors, require(m)[m.Name]) end
		Crochet.CrochetServer:registerServices(ctors)
		Crochet.CrochetServer:start()
	end,
})

define("TGFramework", {
	load = function() return rbxts("@rbxts", "tgframework") end,
	make = function(TG, h)
		return { default = TG.Service.new({
			Name = h.name,
			Dependencies = table.clone(h.uses),
			Initialize = function() h.init() end,
			Start = function() h.start() end,
		}) }
	end,
	start = function(TG, folder)
		local server = TG.FrameworkServer.new()
		server:AddServices(folder)
		server:Start():catch(warn)
	end,
})

define("@rbxts/loader", {
	load = function() return rbxts("@rbxts", "loader") end,
	make = function(L, h, script)
		local deps = imports(h, script)
		local C = class(h.name, {
			constructor = function()
				for _, d in deps do L.Loader.Get(d) end
				h.init()
			end,
			Start = function() h.start() end,
		})
		L.Loader.AutoLoad(C)
		return { [h.name] = C }
	end,
	start = function(L, folder) L.Loader.Load(folder) end,
})

-- ProviderService has no README; a provider's own init and start are replaced through its
-- connect, and startAllProviders starts them in its dependency order.
define("ProviderService", {
	load = function() return rbxts("@rbxts", "providerservice") end,
	make = function(PS, h) return h end,
	start = function(PS, folder)
		local service = PS.ProviderService.new()
		for _, m in folder:GetChildren() do
			local h = require(m)
			service:createProvider(h.name, PS.ProviderServiceType.Server, { dependencies = table.clone(h.uses) })
			service:connect(h.name, "init", function(self)
				self.initialized = true
				h.init()
			end)
			service:connect(h.name, "start", function(self)
				if not self.initialized then self:init() end
				self.started = true
				h.start()
			end)
		end
		service:startAllProviders()
	end,
})

-- Flamework 1.3.2 is a TypeScript transformer and a runtime. A service here is what the
-- transformer writes for `@Service() class AlphaService implements OnInit, OnStart` with its
-- dependencies in the constructor: the class, three metadata calls and Reflect.decorate
-- (FireTS/rbxts-transformer-flamework, transformClassDeclaration.ts).
define("Flamework", {
	services = function(folder) return { ServerScriptService = folderLike("ServerScriptService", folder:GetChildren()) } end,
	load = function() return rbxts("@flamework", "core") end,
	make = function(F, h)
		local C = class(h.name, {
			onInit = function() h.init() end,
			onStart = function() h.start() end,
		})
		F.Reflect.defineMetadata(C, "identifier", "game/services@" .. h.name)
		if #h.uses > 0 then
			local ids = {}
			for _, dep in h.uses do table.insert(ids, "game/services@" .. dep) end
			F.Reflect.defineMetadata(C, "flamework:parameters", ids)
		end
		F.Reflect.defineMetadata(C, "flamework:implements", { "$:flamework@OnInit", "$:flamework@OnStart" })
		F.Reflect.decorate(C, "$:flamework@Service", F.Service, {})
		return { [h.name] = C }
	end,
	start = function(F)
		F.Flamework._addPaths({ { "ServerScriptService" } })
		F.Flamework.ignite()
	end,
})

-- Each run of a framework: a fresh load, as a new server's.
local current, fw, specOf = nil, nil, {}
__module = function(script)
	local spec = specOf[script.Name]
	return current.make(fw, hooks(spec), script)
end

local RunService = realGame:GetService("RunService")
local function begin(a, mods)
	__bundle.reset()
	for k in _G do
		if type(k) ~= "string" then _G[k] = nil end
	end
	if __standin then
		-- a new server: nothing left waiting or connected from the run before
		__drop()
		for _, name in { "Heartbeat", "Stepped", "PreSimulation", "PostSimulation", "RenderStepped", "PreRender", "PreAnimation" } do
			for _, c in table.clone(RunService[name]._list) do c:Disconnect() end
		end
	end
	run += 1
	events, ready, inits, starts, said = {}, {}, 0, 0, {}
	onPrint = a.anvil and function(line)
		if string.find(line, "^init ") then inits += 1 end
		if not counting then table.insert(events, line .. stamp()) end
	end or nil
	specOf = {}
	for _, s in mods do specOf[s[1]] = s end
	current = a
end

local function runTrace(a, trace)
	local folder = P.Traces[trace.name]
	begin(a, trace.mods)
	if a.services then game = withServices(a.services(folder)) end
	t0 = now()
	local result = "ok"
	local finished = false
	task.spawn(function()
		local ok, err = pcall(function()
			fw = a.load()
			a.start(fw, folder)
		end)
		if not ok then result = "the start call stopped: " .. tostring(err) end
		finished = true
	end)
	-- 12 seconds of frames off Roblox, on the stand-in's clock; 8 on Roblox
	if __standin then
		for _ = 1, 12 * 60 do __frame() end
	else
		task.wait(8)
	end
	if not finished then result = "the start call still waits" end
	game = realGame
	local lines = {}
	for _, s in said do
		-- the message without its traceback, on one line
		local kept = {}
		for line in string.gmatch(s, "[^\n]+") do
			if string.find(line, "^%s*[Ss]tack") or string.find(line, "^%s*Traceback") then break end
			local frame = string.find(line, "^%s*/") or string.find(line, "^%s*%[C%]") or string.find(line, "^%s*Packages%.")
			if not string.find(line, "^%s*$") and not frame then table.insert(kept, (string.gsub(line, "^%s+", ""))) end
		end
		local one = table.concat(kept, " ")
		if #one > 300 then one = string.sub(one, 1, 300) .. "..." end
		table.insert(lines, one)
	end
	-- whether the error reached the output at all, and whether the message names the module, or
	-- only a traceback under it
	local all = table.concat(said, "\n") .. "\n" .. result
	local message = table.concat(lines, "\n") .. "\n" .. (string.gsub(result, "\n.*", ""))
	local flags = ""
	if trace.name == "fail" then
		flags = string.format(" | error shown: %s, Bravo named: %s", string.find(all, "broke") and "yes" or "no",
			if string.find(message, "Bravo") then "yes" elseif string.find(all, "Bravo") then "in a traceback only" else "no")
	end
	out(string.format("%s | %s | %s | %s | %s%s", trace.name, a.name, table.concat(events, ", "),
		#lines > 0 and table.concat(lines, " / ") or "nothing said", (string.gsub(result, "\n.*", "")), flags))
end

-- The many trace: clock time from the start call until every module has started (or, for a
-- framework with no start step, been set up), and the frames that took.
local function timeMany(a)
	local folder = P.Traces.many
	begin(a, many)
	counting = true
	if a.services then game = withServices(a.services(folder)) end
	quiet = true
	local c0, v0, frames = __clock(), now(), 0
	task.spawn(function()
		fw = a.load()
		a.start(fw, folder)
	end)
	local need = function() return inits >= MANY and (a.nostart or starts >= MANY) end
	while not need() and now() - v0 < 30 do
		if __standin then __frame() else task.wait() end
		frames += 1
	end
	local spent = __clock() - c0
	quiet = false
	game = realGame
	counting = false
	return spent, frames, need()
end

-- ONLY names the frameworks to run, by commas; off Roblox "by hand" and Anvil run beside them. A
-- bundle for Roblox, which takes no arguments, bakes ONLY in as __only, one framework per task.
local ONLY, MODE = ...
ONLY = if ONLY == nil or ONLY == "" then __only else ONLY
if MODE == "names" then -- for frameworks.sh, which runs each on Roblox
	for _, a in FW do out(a.name) end
	return
end
local only = ONLY and string.split(ONLY, ",")
local function chosen(a)
	if not only then return true end
	return table.find(only, a.name) ~= nil or (__standin and (a.name == "by hand" or a.name == "Anvil"))
end

out("trace | framework | what ran | what it said | the start call")
for _, trace in TRACES do
	for _, a in FW do
		if chosen(a) and not (a.anvil and trace.name == "cycle") then runTrace(a, trace) end
	end
end
local ROUNDS = 15
out("many | framework | ms to start 200 modules (middle of " .. ROUNDS .. ") | frames waited | all started")
for _, a in FW do
	if chosen(a) then
		local times, frames, all = {}, 0, true
		for _ = 1, ROUNDS do
			local t, f, ok = timeMany(a)
			table.insert(times, t)
			frames = f
			all = all and ok
			if not ok then break end -- one round that never finishes is enough
		end
		table.sort(times)
		out(string.format("many | %s | %.3f ms | %d | %s", a.name, times[math.ceil(#times / 2)] * 1000, frames, all and "yes" or "no"))
	end
end
