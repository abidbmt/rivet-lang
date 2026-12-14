-- Pain 26: every library in the collection for attributes, names and tags that are untyped
-- strings. Three jobs on Roblox: reading three typed attributes off 1,000 parts (or values kept in
-- a Configuration beside them); binding 1,000 parts by a tag and letting them go; checking 1,000
-- models for three named children. Each library is used as its README or its types show, beside
-- the same by hand and in Rivet, with probes for a missing or wrong value, a misspelt name and the
-- places a tag binds. Off Roblox the libraries only load. Built and run by research/bench/instances.sh.

local roblox = not __standin
local TS = require(Packages.rbxts_include.RuntimeLib)
local rbxts = Packages.node_modules["@rbxts"]
local flamework = Packages.node_modules["@flamework"]
local function import(module)
	return TS.import(Packages, module)
end

local RUNS = 9
local REPS = 10 -- passes in each timed run of jobs 1 and 3
local N = 1000

---------------------------------------------------------------- every library, loaded first

local L, failed = {}, {}
local function load(key, fn)
	local ok, v = pcall(fn)
	if ok then
		L[key] = v
	else
		failed[key] = tostring(v)
	end
end
load("t", function() return require(Packages.t) end)
load("rt", function() return import(rbxts.t.lib.ts).t end)
load("attribute", function() return import(rbxts.attribute.out).Attributes end)
load("attributes", function() return import(rbxts.attributes.out.Index).default end)
load("attribute-util", function() return import(rbxts["attribute-util"].out) end)
load("strict-instances", function() return import(rbxts["strict-instances"].out).TypedAttributes end)
load("attributes-validate", function() return import(rbxts["attributes-validate"].out) end)
load("zycore-attributes", function() return import(rbxts.zycore.out.Attributes).Attributes end)
load("zycore-tags", function() return import(rbxts.zycore.out.Tags).Tags end)
load("conf", function() return import(rbxts.conf.out).Conf end)
load("config", function() return import(rbxts.config.out) end)
load("instance-parser", function() return import(rbxts["flamework-instance-parser"].out) end)
load("rquery", function() return import(rbxts.rquery.out).RQuery end)
load("rbxts-binder", function() return import(rbxts.binder.out) end)
load("rbxts-component", function() return import(rbxts.component.out) end)
load("roblox-observers", function() return require(rbxts["roblox-observers"].src) end)
-- @rbxts/fabric's Promise and t are two lines each that find the roblox-ts runtime in
-- ReplicatedStorage, where a roblox-ts game keeps it; here they get what those lines find there.
load("fabric", function()
	__bundle.preload(rbxts.fabric.src.Promise, TS.Promise)
	__bundle.preload(rbxts.fabric.src.t, import(rbxts.t.lib.ts).t)
	return import(rbxts.fabric.src.FabricLib)
end)
load("flamework", function()
	local components = import(flamework.components.out)
	return {
		core = import(flamework.core.out),
		components = components,
		setter = import(flamework.components.out.baseComponent).SYMBOL_ATTRIBUTE_SETTER,
	}
end)
load("kash-attributor", function() return require(Packages.Kash.Attributor) end)
load("kash-predicates", function() return require(Packages.Kash.Predicates).Predicates end)
load("kash-binder", function() return require(Packages.Kash.Binder) end)
load("rbxutil-component", function() return require(Packages.RbxComponent.Component) end)
load("aresh", function() return require(Packages.AreshComponent) end)
load("praxis-binder", function() return require(Packages.Praxis.Binder) end)
load("praxis-child", function() return require(Packages.Praxis.Child) end)
load("observers", function() return require(Packages.Observers) end)
load("scoped", function() return require(Packages.ScopedCollection) end)
load("redblox", function() return require(Packages.RedBlox.Collection) end)
load("moonlets", function() return require(Packages.Moonlets.Wrapper) end)
load("querybuilder", function() return require(Packages.QueryBuilder) end)
load("nevermore-binder", function() return require(Packages.Nevermore.binder.Shared.Binder) end)
load("nevermore-attribute", function() return require(Packages.Nevermore.attributeutils.Shared.AttributeValue) end)
-- Rivet's file connects its tag signals as it loads, which the stand-in does not have.
if roblox then
	load("rivet", function() return require(Packages.RivetInstances) end)
end

local names = {}
for key in failed do
	table.insert(names, key)
end
table.sort(names)
for _, key in names do
	print(`load | {key} | stops: {failed[key]}`)
end
if not roblox then
	local n = 0
	for _ in L do
		n += 1
	end
	print(`loads | {n} libraries load | the jobs need Roblox's attributes, tags and Instances`)
	return
end

---------------------------------------------------------------- helpers

local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local function median(xs)
	table.sort(xs)
	return xs[(#xs + 1) // 2]
end

local function say(v)
	if type(v) == "string" then
		return string.format("%q", v)
	end
	return tostring(v)
end

local function clean(err)
	return (string.gsub(tostring(err), "^[^\n]-:%d+: ", ""):gsub("\n.*", ""))
end

local function try(fn, ...)
	local ok, v = pcall(fn, ...)
	if ok then
		return say(v)
	end
	return "stops: " .. clean(v)
end

local function settle(frames)
	for _ = 1, frames do
		task.wait()
	end
end

local function waitUntil(cond, seconds)
	local t = os.clock()
	while not cond() and os.clock() - t < seconds do
		task.wait()
	end
	return cond()
end

local function part(parent, name)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Size = Vector3.one
	p.Name = name
	p.Parent = parent
	return p
end

local function only(job)
	return __only == nil or string.find(__only, job, 1, true) ~= nil
end

local rivet = L.rivet

---------------------------------------------------------------- Flamework's components
-- What rbxts-transformer-flamework writes for `@Component({ tag, defaults })` on a class that
-- extends `BaseComponent<Attributes, BasePart>`: the class as roblox-ts compiles it, its
-- identifier, the guards made from its attribute and instance types, and Reflect.decorate. Every
-- component exists before `Flamework.ignite()`, which can run once.

local fw
local fwHooks = {}
local FW_TAGS = { "S_flamework", "B_flamework", "P_flamework" }
local function flameworkUp()
	if fw then
		return fw
	end
	local F = L.flamework
	local core, C = F.core, F.components
	local rt = L.rt
	local function class(name, config, members)
		local K = setmetatable({}, {
			__tostring = function() return name end,
			__index = C.BaseComponent,
		})
		K.__index = K
		function K.new(...)
			local self = setmetatable({}, K)
			return self:constructor(...) or self
		end
		function K:constructor(...)
			C.BaseComponent.constructor(self, ...)
		end
		for k, v in members do
			K[k] = v
		end
		core.Reflect.defineMetadata(K, "identifier", "game/components@" .. name)
		core.Reflect.defineMetadata(K, "flamework:implements", if members.onStart then { "$:flamework@OnStart" } else {})
		core.Reflect.decorate(K, "$c:components@Component", C.Component, { config })
		return K
	end
	local turret = class("TurretF", {
		tag = "TurretF",
		defaults = { range = 50, team = "red", armed = false },
		attributes = { range = rt.number, team = rt.string, armed = rt.boolean },
		instanceGuard = rt.instanceIsA("BasePart"),
	}, {})
	for _, tag in FW_TAGS do
		class("Bound" .. tag, { tag = tag, instanceGuard = rt.instanceIsA("BasePart") }, {
			onStart = function(self)
				local h = fwHooks[tag]
				if h then
					h.bind(self.instance)
				end
			end,
			destroy = function(self)
				local h = fwHooks[tag]
				if h then
					h.unbind(self.instance)
				end
				C.BaseComponent.destroy(self)
			end,
		})
	end
	core.Flamework.ignite()
	fw = { turret = turret, components = core.Modding.resolveSingleton(C.Components), setter = F.setter }
	return fw
end

---------------------------------------------------------------- job 1: typed attributes

local function jobAttributes()
	local folder = Instance.new("Folder")
	folder.Name = "Turrets"
	folder.Parent = workspace
	local function values(c, range, team, armed)
		local cfg = Instance.new("Configuration")
		cfg.Name = "TurretConfig"
		if range ~= nil then
			local v = Instance.new(if type(range) == "string" then "StringValue" else "NumberValue")
			v.Name = "range"
			v.Value = range
			v.Parent = cfg
		end
		local tv = Instance.new("StringValue")
		tv.Name = "team"
		tv.Value = team
		tv.Parent = cfg
		local av = Instance.new("BoolValue")
		av.Name = "armed"
		av.Value = armed
		av.Parent = cfg
		cfg.Parent = c
	end
	local parts, configs, expected = {}, {}, 0
	for i = 1, N do
		local range, team, armed = i % 100, if i % 2 == 0 then "red" else "blue", i % 3 ~= 0
		if armed and team == "red" then
			expected += range
		end
		local p = part(folder, "Turret" .. i)
		p:SetAttribute("range", range)
		p:SetAttribute("team", team)
		p:SetAttribute("armed", armed)
		p:AddTag("Turret")
		parts[i] = p
		local c = part(folder, "Configured" .. i)
		values(c, range, team, armed)
		configs[i] = c
	end
	-- probe parts: a red armed turret whose range is missing, "far" or 7
	local function attrPart(range)
		local p = part(folder, "Probe")
		p:SetAttribute("team", "red")
		p:SetAttribute("armed", true)
		if range ~= nil then
			p:SetAttribute("range", range)
		end
		p:AddTag("Turret")
		return p
	end
	local function cfgPart(range)
		local p = part(folder, "ConfiguredProbe")
		values(p, range, "red", true)
		return p
	end
	local function rangeNow(p, kind)
		if kind ~= "cfg" then
			return say(p:GetAttribute("range"))
		end
		local held = {}
		for _, v in p.TurretConfig:GetChildren() do
			if v.Name == "range" then
				table.insert(held, `{v.ClassName} {say(v.Value)}`)
			end
		end
		return if #held == 0 then "nothing" else table.concat(held, " and ")
	end

	local rt, t = L.rt, L.t
	local A = {}
	local function form(name, f)
		f.name = name
		table.insert(A, f)
	end

	local function handPass(ws)
		local sum = 0
		for _, p in ws do
			if p:GetAttribute("armed") and p:GetAttribute("team") == "red" then
				sum += p:GetAttribute("range")
			end
		end
		return sum
	end
	form("by hand: GetAttribute, no checks", {
		pass = handPass,
		read = function(p) return p:GetAttribute("range") end,
		write = function(p, v) p:SetAttribute("range", v) end,
		misspelt = function(p) return p:GetAttribute("rnge") end,
	})
	form("by hand: GetAttributes() once a part, no checks", {
		pass = function(ws)
			local sum = 0
			for _, p in ws do
				local a = p:GetAttributes()
				if a.armed and a.team == "red" then
					sum += a.range
				end
			end
			return sum
		end,
		read = function(p) return p:GetAttributes().range end,
		write = function(p, v) p:SetAttribute("range", v) end,
		misspelt = function(p) return p:GetAttributes().rnge end,
	})
	if rivet then
		form("Rivet: a tag struct's fields", {
			pass = rivet.red_range,
			read = rivet.read_range,
			noWrite = "the build stops (rivet-build)",
			noMisspelt = "the build stops (rivet-build)",
		})
	end
	if L.attribute then
		local Attributes = L.attribute
		local function wrap(p)
			return Attributes.new(p, { range = 50, team = "red", armed = false })
		end
		local function valuesPass(ws)
			local sum = 0
			for _, w in ws do
				local v = w.Values
				if v.armed and v.team == "red" then
					sum += v.range
				end
			end
			return sum
		end
		form("@rbxts/attribute 1.0.0: new Attributes(part, defaults).Values", {
			make = function(ps)
				local ws = {}
				for i, p in ps do
					ws[i] = wrap(p)
				end
				return ws
			end,
			pass = valuesPass,
			read = function(p) return wrap(p).Values.range end,
			write = function(p, v) wrap(p).Values.range = v end,
			misspelt = function(p) return wrap(p).Values.rnge end,
		})
		form("@rbxts/attribute 1.0.0: one defaults table for every part", {
			make = function(ps)
				local defaults = { range = 50, team = "red", armed = false }
				local ws = {}
				for i, p in ps do
					ws[i] = Attributes.new(p, defaults)
				end
				return ws
			end,
			pass = valuesPass,
		})
	end
	if L.attributes then
		local Attributes = L.attributes
		form("@rbxts/attributes 1.0.0: a proxy table", {
			make = function(ps)
				local ws = {}
				for i, p in ps do
					ws[i] = Attributes(p)
				end
				return ws
			end,
			pass = function(ws)
				local sum = 0
				for _, w in ws do
					if w.armed and w.team == "red" then
						sum += w.range
					end
				end
				return sum
			end,
			read = function(p) return Attributes(p).range end,
			write = function(p, v) Attributes(p).range = v end,
			misspelt = function(p) return Attributes(p).rnge end,
		})
	end
	if L["attribute-util"] then
		local U = L["attribute-util"]
		form("@rbxts/attribute-util 1.0.1: getAttribute(part)(name)", {
			pass = function(ws)
				local sum = 0
				for _, p in ws do
					local get = U.getAttribute(p)
					if get("armed") and get("team") == "red" then
						sum += get("range")
					end
				end
				return sum
			end,
			read = function(p) return U.getAttribute(p)("range") end,
			write = function(p, v) U.setAttribute(p)("range", v) end,
			misspelt = function(p) return U.getAttribute(p)("rnge") end,
		})
	end
	if L["strict-instances"] then
		local TA = L["strict-instances"]
		form("@rbxts/strict-instances 1.0.0: TypedAttributes, no defaults", {
			make = function(ps)
				local ws = {}
				for i, p in ps do
					ws[i] = TA.new(p)
				end
				return ws
			end,
			pass = function(ws)
				local sum = 0
				for _, w in ws do
					if w:Get("armed") and w:Get("team") == "red" then
						sum += w:Get("range")
					end
				end
				return sum
			end,
			read = function(p) return TA.new(p):Get("range") end,
			write = function(p, v) TA.new(p):Set("range", v) end,
			misspelt = function(p) return TA.new(p):Get("rnge") end,
			extra = function()
				local p = attrPart(7)
				TA.new(p, { range = 50, team = "red", armed = false })
				return `made with defaults on a part whose range is 7: the part now holds {say(p:GetAttribute("range"))}`
			end,
		})
	end
	if L["kash-attributor"] then
		local Attributor = L["kash-attributor"]
		form("KashTheKing Attributor: a proxy table", {
			make = function(ps)
				local ws = {}
				for i, p in ps do
					ws[i] = Attributor(p)
				end
				return ws
			end,
			pass = function(ws)
				local sum = 0
				for _, w in ws do
					if w.armed and w.team == "red" then
						sum += w.range
					end
				end
				return sum
			end,
			read = function(p) return Attributor(p).range end,
			write = function(p, v) Attributor(p).range = v end,
			misspelt = function(p) return Attributor(p).rnge end,
			extra = function()
				local p = attrPart(7)
				local ok, all = pcall(function() return Attributor(p)() end)
				if not ok then
					return `calling it for every attribute (range 7, team "red", armed true): stops: {clean(all)}`
				end
				local keys = {}
				for k, v in all do
					table.insert(keys, `[{say(k)}] = {say(v)}`)
				end
				table.sort(keys)
				return `calling it for every attribute (range 7, team "red", armed true) gives \{ {table.concat(keys, ", ")} }`
			end,
		})
	end
	if L["kash-predicates"] then
		local P = L["kash-predicates"]
		local turret = P.Combine({ P.Attribute("armed", "boolean"), P.Attribute("team", "string"), P.Attribute("range", "number") })
		local function one(name)
			local check = P.Attribute(name, "number")
			return function(p)
				local ok, v = check(p)
				return if ok then v else "fails"
			end
		end
		form("KashTheKing Predicates 0.2.3: Combine { Attribute(name, type) }", {
			pass = function(ws)
				local sum = 0
				for _, p in ws do
					local ok, _, team, range = turret(p)
					if ok and team == "red" then
						sum += range
					end
				end
				return sum
			end,
			read = one("range"),
			noWrite = "reads only",
			misspelt = one("rnge"),
			extra = function()
				local p = attrPart(7)
				p:SetAttribute("armed", false)
				local ok = P.Attribute("armed", "boolean")(p)
				return `Attribute("armed", "boolean") on a part whose armed is false: {if ok then "passes" else "fails"}`
			end,
		})
	end
	if L["zycore-attributes"] then
		local Z = L["zycore-attributes"]
		form("@rbxts/zycore 2.8.1: Attributes.get(part, name, guard)", {
			pass = function(ws)
				local sum = 0
				for _, p in ws do
					if Z.get(p, "armed", rt.boolean) and Z.get(p, "team", rt.string) == "red" then
						sum += Z.get(p, "range", rt.number)
					end
				end
				return sum
			end,
			read = function(p) return Z.get(p, "range", rt.number) end,
			write = function(p, v) Z.setAll(p, { range = v }) end,
			misspelt = function(p) return Z.get(p, "rnge", rt.number) end,
		})
	end
	if L["attributes-validate"] then
		local V = L["attributes-validate"]
		local shape = { range = "number", team = "string", armed = "boolean" }
		form("@rbxts/attributes-validate 1.3.0: validate(part, types), then GetAttribute", {
			pass = function(ws)
				local sum = 0
				for _, p in ws do
					if V.default(p, shape) and p:GetAttribute("armed") and p:GetAttribute("team") == "red" then
						sum += p:GetAttribute("range")
					end
				end
				return sum
			end,
			read = function(p)
				return if V.default(p, { range = "number" }) then p:GetAttribute("range") else "fails"
			end,
			noWrite = "checks only",
			misspelt = function(p)
				return if V.default(p, { rnge = "number" }) then p:GetAttribute("rnge") else "fails"
			end,
			extra = function()
				local good, wrong = attrPart(7), attrPart("far")
				local list = V.default(good, { range = { "number", "string" } })
				local message = V.validateWithMessage(wrong, { range = "number" })
				return `range 7 against the list \{"number", "string"}: {say(list)}; range "far" with its message: {say(message[2])}`
			end,
		})
	end
	if L.aresh then
		local Aresh = L.aresh
		local C = Aresh.Create({ Tag = "TurretAresh", Attributes = { range = t.number, team = t.string, armed = t.boolean } })
		Aresh.Register(C)
		local function bound(p)
			p:AddTag("TurretAresh")
			waitUntil(function() return C.From(p) ~= nil end, 1)
			return C.From(p)
		end
		form("areshaistg component: Component.Create { Attributes = t checks }", {
			make = function(ps)
				for _, p in ps do
					p:AddTag("TurretAresh")
				end
				waitUntil(function() return C.From(ps[#ps]) ~= nil end, 2)
				local ws = {}
				for i, p in ps do
					ws[i] = C.From(p)
				end
				return ws, "bound by its tag"
			end,
			pass = function(ws)
				local sum = 0
				for _, ci in ws do
					local a = ci.Attributes
					if a.armed and a.team == "red" then
						sum += a.range
					end
				end
				return sum
			end,
			read = function(p) return bound(p).Attributes.range end,
			write = function(p, v) bound(p).Attributes.range = v end,
			misspelt = function(p) return bound(p).Attributes.rnge end,
		})
	end
	if L.flamework then
		-- getComponent makes one at once when it can; the tag's own signal comes a moment later
		local function component(p)
			local f = flameworkUp()
			p:AddTag("TurretF")
			settle(3)
			return f.components:getComponent(p, f.turret)
		end
		form("Flamework components 1.3.2: this.attributes", {
			make = function(ps)
				local f = flameworkUp()
				for _, p in ps do
					p:AddTag("TurretF")
				end
				waitUntil(function() return f.components:getComponent(ps[#ps], f.turret) ~= nil end, 2)
				local ws = {}
				for i, p in ps do
					ws[i] = f.components:getComponent(p, f.turret)
				end
				return ws, "bound by its tag"
			end,
			pass = function(ws)
				local sum = 0
				for _, c in ws do
					local a = c.attributes
					if a.armed and a.team == "red" then
						sum += a.range
					end
				end
				return sum
			end,
			read = function(p) return component(p).attributes.range end,
			-- `this.attributes.range = v`, as the transformer writes it
			write = function(p, v)
				local c = component(p)
				c[fw.setter](c, "range", v)
			end,
			misspelt = function(p) return component(p).attributes.rnge end,
			extra = function()
				local p = attrPart(7)
				local c = component(p)
				local before = c.attributes.range
				p:SetAttribute("range", "far")
				settle(2)
				return `another script sets range "far" on a part whose component read {say(before)}: this.attributes.range gives {say(c.attributes.range)}, the part holds {say(p:GetAttribute("range"))}`
			end,
		})
	end
	if L["nevermore-attribute"] then
		local AV = L["nevermore-attribute"]
		local function wrap(p)
			return { range = AV.new(p, "range", 50), team = AV.new(p, "team", "red"), armed = AV.new(p, "armed", false) }
		end
		form("Nevermore AttributeValue 14.43.0: .Value, with a default", {
			make = function(ps)
				local ws = {}
				for i, p in ps do
					ws[i] = wrap(p)
				end
				return ws
			end,
			pass = function(ws)
				local sum = 0
				for _, w in ws do
					if w.armed.Value and w.team.Value == "red" then
						sum += w.range.Value
					end
				end
				return sum
			end,
			read = function(p) return AV.new(p, "range", 50).Value end,
			write = function(p, v) AV.new(p, "range", 50).Value = v end,
			misspelt = function(p) return AV.new(p, "rnge", 50).Value end,
		})
	end
	if L["instance-parser"] then
		local parse = L["instance-parser"].parseInstanceTree
		local function attr(name, guard)
			return { name, { "attribute", guard }, false }
		end
		local turret = { "object", { attr("range", rt.number), attr("team", rt.string), attr("armed", rt.boolean) } }
		local function one(name)
			local meta = { "object", { attr(name, rt.number) } }
			return function(p)
				local r = parse(p, meta)
				return if r.success then r.value[name] else "fails: " .. r.errors[1].message
			end
		end
		form("flamework-instance-parser 0.1.1: parseInstanceTree<{ range: Attribute<number> ... }>", {
			pass = function(ws)
				local sum = 0
				for _, p in ws do
					local r = parse(p, turret)
					if r.success then
						local v = r.value
						if v.armed and v.team == "red" then
							sum += v.range
						end
					end
				end
				return sum
			end,
			read = one("range"),
			noWrite = "reads only",
			misspelt = one("rnge"),
		})
	end
	form("by hand: a Configuration's values, cfg.range.Value", {
		kind = "cfg",
		pass = function(ws)
			local sum = 0
			for _, p in ws do
				local c = p.TurretConfig
				if c.armed.Value and c.team.Value == "red" then
					sum += c.range.Value
				end
			end
			return sum
		end,
		read = function(p) return p.TurretConfig.range.Value end,
		write = function(p, v) p.TurretConfig.range.Value = v end,
		misspelt = function(p) return p.TurretConfig.rnge.Value end,
	})
	if L.conf then
		local Conf = L.conf
		form("@rbxts/conf 0.0.1: get(name, type) over a Configuration", {
			kind = "cfg",
			make = function(ps)
				local ws = {}
				for i, p in ps do
					ws[i] = Conf.new(p.TurretConfig)
				end
				return ws
			end,
			pass = function(ws)
				local sum = 0
				for _, c in ws do
					if c:get("armed", "boolean") and c:get("team", "string") == "red" then
						sum += c:get("range", "number")
					end
				end
				return sum
			end,
			read = function(p) return Conf.new(p.TurretConfig):get("range", "number") end,
			write = function(p, v) Conf.new(p.TurretConfig):set("range", v) end,
			misspelt = function(p) return Conf.new(p.TurretConfig):get("rnge", "number") end,
		})
	end
	if L.config then
		local Config = L.config
		form("@rbxts/config 0.0.1: Config.new(name, part).range", {
			kind = "cfg",
			make = function(ps)
				local ws = {}
				for i, p in ps do
					ws[i] = Config.new("Turret", p)
				end
				return ws
			end,
			pass = function(ws)
				local sum = 0
				for _, c in ws do
					if c.armed and c.team == "red" then
						sum += c.range
					end
				end
				return sum
			end,
			read = function(p) return Config.new("Turret", p).range end,
			write = function(p, v) Config.new("Turret", p).range = v end,
			misspelt = function(p) return Config.new("Turret", p).rnge end,
		})
	end

	-- Each form makes what it needs, then the forms take turns: REPS passes of each form a run,
	-- RUNS runs, each form's middle run printed, so a slower moment of the server falls on all.
	local made = {}
	for _, f in A do
		local ok, err = pcall(function()
			local ws, note = if f.kind == "cfg" then configs else parts, ""
			if f.make then
				local start = os.clock()
				local m, how = f.make(ws)
				ws = m
				note = how or string.format("making one for each part: %.1f ms", (os.clock() - start) * 1000)
			end
			made[f] = { ws = ws, note = note, times = {} }
		end)
		if not ok then
			made[f] = { stopped = clean(err) }
		end
	end
	for _ = 1, RUNS do
		for _, f in A do
			local m = made[f]
			if not m.stopped then
				local t0 = os.clock()
				local ok, sum = pcall(function()
					local sum
					for _ = 1, REPS do
						sum = f.pass(m.ws)
					end
					return sum
				end)
				if ok then
					table.insert(m.times, (os.clock() - t0) * 1e6 / REPS)
					m.sum = sum
				else
					m.stopped = clean(sum)
				end
			end
		end
		task.wait()
	end
	for _, f in A do
		local m = made[f]
		if m.stopped then
			print(`attributes | {f.name} | stops: {m.stopped}`)
		else
			local answer = if m.sum == expected then "right" else `wrong: {say(m.sum)} for {expected}`
			print(`attributes | {f.name} | {string.format("%.0f", median(m.times))} µs per 1,000 parts | {answer} | {m.note}`)
		end
	end
	for _, f in A do
		if f.read then
			local mk = if f.kind == "cfg" then cfgPart else attrPart
			local function look(fn, range)
				local p = mk(range)
				local before = rangeNow(p, f.kind)
				local r = try(fn, p)
				local after = rangeNow(p, f.kind)
				if after ~= before then
					r ..= ` (the part now holds {after})`
				end
				if p:GetAttribute("rnge") ~= nil then
					r ..= ` (the part now holds rnge = {say(p:GetAttribute("rnge"))})`
				end
				return r
			end
			local write = f.noWrite
			if f.write then
				local p = mk(7)
				local wrote, werr = pcall(f.write, p, "far")
				write = if wrote then `the part holds {rangeNow(p, f.kind)}, a read gives {try(f.read, p)}` else `stops: {clean(werr)}`
			end
			local misspelt = if f.misspelt then look(f.misspelt, 7) else f.noMisspelt
			print(`attributes-probe | {f.name} | missing: {look(f.read, nil)} | "far": {look(f.read, "far")} | writing "far": {write} | misspelt "rnge" on a part with range 7: {misspelt}`)
		end
		if f.extra then
			print(`attributes-extra | {f.name} | {try(f.extra)}`)
		end
	end
	folder:Destroy()
end

---------------------------------------------------------------- job 2: binding by a tag

local function jobBinding()
	local folder = Instance.new("Folder")
	folder.Name = "Bound"
	folder.Parent = workspace
	local parts = {}
	for i = 1, N do
		parts[i] = part(folder, "Bound" .. i)
	end
	local heartbeats = 0
	RunService.Heartbeat:Connect(function()
		heartbeats += 1
	end)

	local function counter()
		local c = { binds = 0, unbinds = 0, net = {}, ever = {} }
		local function mark()
			local now = os.clock()
			if not c.first then
				c.first, c.firstFrame = now, heartbeats
			end
			c.last = now
		end
		function c.bind(inst)
			c.binds += 1
			c.net[inst] = (c.net[inst] or 0) + 1
			c.ever[inst] = true
			mark()
		end
		function c.unbind(inst)
			c.unbinds += 1
			c.net[inst] = (c.net[inst] or 0) - 1
			mark()
		end
		function c.reset()
			c.binds, c.unbinds, c.first, c.last, c.firstFrame = 0, 0, nil, nil, nil
		end
		return c
	end

	-- The code's own time and the callbacks': from the first AddTag to the end of the loop, then
	-- from the first callback after it to the last. The frames until the first callback are counted
	-- apart, not in the time.
	local function measure(c, act, field)
		c.reset()
		local f0 = heartbeats
		local t0 = os.clock()
		act()
		local t1 = os.clock()
		waitUntil(function() return c[field] >= N end, 2)
		if not c.first then
			return nil, 0, c[field]
		end
		return ((t1 - t0) + (c.last - math.max(c.first, t1))) * 1000, c.firstFrame - f0, c[field]
	end

	local B = {}
	local function form(name, f)
		f.name = name
		table.insert(B, f)
	end

	form("by hand: GetInstanceAddedSignal, GetTagged", {
		start = function(tag, bind, unbind)
			CS:GetInstanceAddedSignal(tag):Connect(bind)
			CS:GetInstanceRemovedSignal(tag):Connect(unbind)
			for _, i in CS:GetTagged(tag) do
				task.spawn(bind, i)
			end
		end,
	})
	if rivet then
		form("Rivet: on Bound.added, on Bound.removed", {
			start = function(_, bind, unbind)
				rivet.hooks(bind, unbind)
				return "Bound"
			end,
			startOnce = true,
		})
	end
	form("Roblox: CollectionService:CreateCollection(\"BasePart.tag\", game)", {
		start = function(tag, bind, unbind)
			local c = CS:CreateCollection("BasePart." .. tag, game)
			c.OnAdded = bind
			c.OnRemoved = unbind
		end,
	})
	if L["rbxutil-component"] then
		form("RbxUtil Component 2.4.10: Component.new { Tag }, Start and Stop", {
			start = function(tag, bind, unbind)
				local K = L["rbxutil-component"].new({ Tag = tag })
				function K:Start()
					bind(self.Instance)
				end
				function K:Stop()
					unbind(self.Instance)
				end
			end,
		})
	end
	if L.observers then
		form("RbxObservers 1.0.0: observeTag", {
			start = function(tag, bind, unbind)
				L.observers.observeTag(tag, function(inst)
					bind(inst)
					return function()
						unbind(inst)
					end
				end)
			end,
		})
	end
	if L["roblox-observers"] then
		form("@rbxts/roblox-observers 1.0.13: observeTag", {
			start = function(tag, bind, unbind)
				L["roblox-observers"].observeTag(tag, function(inst)
					bind(inst)
					return function()
						unbind(inst)
					end
				end)
			end,
		})
	end
	if L["nevermore-binder"] then
		form("Nevermore Binder 14.52.0: Binder.new(tag, constructor):Start()", {
			start = function(tag, bind, unbind)
				local b = L["nevermore-binder"].new(tag, function(inst)
					bind(inst)
					return { Destroy = function() unbind(inst) end }
				end)
				b:Start()
			end,
		})
	end
	if L["rbxts-binder"] then
		form("@rbxts/binder 6.0.0-ts.3: Binder.new(tag, constructor):Start()", {
			start = function(tag, bind, unbind)
				local b = L["rbxts-binder"].new(tag, function(inst)
					bind(inst)
					return { Destroy = function() unbind(inst) end }
				end)
				b:Start()
			end,
		})
	end
	if L["kash-binder"] then
		form("KashTheKing Binder 0.6.3: Binder.new(constructor, { Tags, AutoStart })", {
			start = function(tag, bind, unbind)
				L["kash-binder"].new(function(inst, trove)
					bind(inst)
					trove:Add(function()
						unbind(inst)
					end)
					return trove
				end, { Tags = { tag }, AutoStart = true })
			end,
		})
	end
	if L["praxis-binder"] then
		form("Praxis Binder: Binder.new(tag, class)", {
			start = function(tag, bind, unbind)
				L["praxis-binder"].new(tag, {
					new = function(inst)
						bind(inst)
						return { Destroy = function() unbind(inst) end }
					end,
				})
			end,
		})
	end
	if L.scoped then
		form("scoped-collection: new(tag, { workspace }), start()", {
			start = function(tag, bind, unbind)
				local c = L.scoped.new(tag, { workspace })
				c:setFunction_onLoaded(bind)
				c:setFunction_onUnloaded(unbind)
				c:start()
			end,
		})
	end
	if L.redblox then
		form("red-blox Util Collection (and @rbxts/redblox-ts 1.0.1, the same file)", {
			start = function(tag, bind, unbind)
				L.redblox(tag, function(inst)
					bind(inst)
					return function()
						unbind(inst)
					end
				end)
			end,
		})
	end
	if L.aresh then
		form("areshaistg component: Component.Create, Register", {
			start = function(tag, bind, unbind)
				local C = L.aresh.Create({ Tag = tag })
				C.Start = function(ci)
					bind(ci.Instance)
				end
				C.Stop = function(ci)
					unbind(ci.Instance)
				end
				L.aresh.Register(C)
			end,
		})
	end
	if L["rbxts-component"] then
		-- `@Component({ Tag }) class K extends TagComponent`, as roblox-ts 1.3 compiles it
		form("@rbxts/component 1.2.0: @Component({ Tag }) extends TagComponent", {
			start = function(tag, bind, unbind)
				local RC = L["rbxts-component"]
				local K = setmetatable({}, { __index = RC.TagComponent })
				K.__index = K
				function K.new(...)
					local self = setmetatable({}, K)
					return self:constructor(...) or self
				end
				function K:constructor(...)
					RC.TagComponent.constructor(self, ...)
				end
				function K:Start()
					bind(self.Object)
				end
				function K:Stop()
					unbind(self.Object)
				end
				RC.Component({ Tag = tag })(K)
			end,
		})
	end
	if L.fabric then
		form("Fabric 1.1.11 (@rbxts/fabric): a unit with a tag", {
			start = function(tag, bind, unbind)
				local fabric = L.fabric.Fabric.new("bench" .. tag)
				L.fabric.useTags(fabric)
				fabric:registerUnit({
					name = "Unit" .. tag,
					tag = tag,
					onInitialize = function(self)
						bind(self.ref)
					end,
					onDestroy = function(self)
						unbind(self.ref)
					end,
				})
			end,
		})
	end
	if L.flamework then
		-- Its components are made before Flamework.ignite(), each for one of FW_TAGS.
		form("Flamework components 1.3.2: @Component({ tag }), onStart, destroy", {
			start = function(tag, bind, unbind)
				fwHooks[tag] = { bind = bind, unbind = unbind }
				flameworkUp()
			end,
		})
	end
	if L.moonlets then
		form("Moonlets Wrapper 0.1.0: Wrapper(construct):Tag(tag)", {
			start = function(tag, bind, unbind)
				local W = L.moonlets(function(inst)
					bind(inst)
					return {}, function()
						unbind(inst)
					end
				end)
				W:Tag(tag)
			end,
		})
	end
	if L["zycore-tags"] then
		form("@rbxts/zycore 2.8.1: Tags.onAdded, Tags.onRemoved", {
			start = function(tag, bind, unbind)
				L["zycore-tags"].onAdded(tag, bind)
				L["zycore-tags"].onRemoved(tag, unbind)
			end,
		})
	end

	local function tagOf(f, kind, i)
		return if f.name:find("^Flamework") then kind .. "_flamework" else kind .. "_" .. i
	end

	for i, f in B do
		local ok, err = pcall(function()
			-- start: 1,000 tagged already, then the library starts
			local startText = "–"
			if not f.startOnce then
				local c = counter()
				local tag = tagOf(f, "S", i)
				for _, p in parts do
					p:AddTag(tag)
				end
				local f0 = heartbeats
				local t0 = os.clock()
				f.start(tag, c.bind, c.unbind)
				local t1 = os.clock()
				waitUntil(function() return c.binds >= N end, 2)
				if c.binds < N then
					startText = `binds {c.binds} of {N}`
				else
					startText = string.format("%.1f ms (%d frames)", ((t1 - t0) + (c.last - math.max(c.first, t1))) * 1000, c.firstFrame - f0)
				end
				for _, p in parts do
					p:RemoveTag(tag)
				end
				settle(3)
			end
			-- add and remove, RUNS times on a tag of its own
			local c = counter()
			local tag = f.start(tagOf(f, "B", i), c.bind, c.unbind) or tagOf(f, "B", i)
			settle(2)
			local adds, removes, addFrames, removeFrames, note = {}, {}, 0, 0, ""
			for r = 1, RUNS do
				local ms, fr, n = measure(c, function()
					for _, p in parts do
						p:AddTag(tag)
					end
				end, "binds")
				if n < N then
					note = `binds {n} of {N}`
					for _, p in parts do
						p:RemoveTag(tag)
					end
					settle(3)
					break
				end
				adds[r], addFrames = ms, math.max(addFrames, fr)
				settle(1)
				if c.binds > N then
					note = `binds {c.binds} times for {N}`
				end
				ms, fr, n = measure(c, function()
					for _, p in parts do
						p:RemoveTag(tag)
					end
				end, "unbinds")
				if n < N then
					note = `lets go of {n} of {N}`
					settle(3)
					break
				end
				removes[r], removeFrames = ms, math.max(removeFrames, fr)
				settle(1)
			end
			local add = if #adds > 0 then string.format("%.1f ms", median(adds)) else "–"
			local remove = if #removes > 0 then string.format("%.1f ms", median(removes)) else "–"
			print(`binding | {f.name} | start {startText} | add {add} | remove {remove} | frames before the first callback: {addFrames} and {removeFrames} | {note}`)
		end)
		if not ok then
			print(`binding | {f.name} | stops: {clean(err)}`)
		end
		local pok, perr = pcall(function()
			local c = counter()
			local tag = f.start(tagOf(f, "P", i), c.bind, c.unbind) or tagOf(f, "P", i)
			settle(2)
			local function state(inst)
				local net = c.net[inst] or 0
				return if net > 0 then "bound" elseif c.ever[inst] then "let go" else "never bound"
			end
			local a = part(folder, "ProbeA")
			a:AddTag(tag)
			a:RemoveTag(tag)
			settle(5)
			local once = state(a)
			local d = part(folder, "ProbeD")
			d:AddTag(tag)
			settle(5)
			local destroyed = state(d) .. " before"
			if state(d) == "bound" then
				d:Destroy()
				settle(5)
				destroyed = state(d)
			end
			local m = part(folder, "ProbeM")
			m:AddTag(tag)
			settle(5)
			local moved = state(m) .. " before"
			if state(m) == "bound" then
				m.Parent = ServerStorage
				settle(5)
				moved = state(m)
			end
			local s = part(ServerStorage, "ProbeS")
			s:AddTag(tag)
			settle(5)
			local stored = state(s)
			local folderTagged = Instance.new("Folder")
			folderTagged.Parent = folder
			folderTagged:AddTag(tag)
			settle(5)
			print(`binding-probe | {f.name} | tagged and untagged at once: {once} | destroyed: {destroyed} | moved to ServerStorage: {moved} | tagged in ServerStorage: {stored} | a Folder tagged: {state(folderTagged)}`)
			m:Destroy()
			s:Destroy()
		end)
		if not pok then
			print(`binding-probe | {f.name} | stops: {clean(perr)}`)
		end
	end

	-- Rivet's start: the file loads again, with 1,000 tagged already.
	if rivet then
		rivet.hooks(function() end, function() end)
		for _, p in parts do
			p:AddTag("Bound")
		end
		settle(3)
		__bundle.reset()
		local t0 = os.clock()
		local again = require(Packages.RivetInstances)
		local ms = (os.clock() - t0) * 1000
		print(`binding-start | Rivet: on Bound.added, on Bound.removed | {string.format("%.1f ms", ms)}, the file loading again | binds {again.bound_count()} of {N}`)
	end
	folder:Destroy()
end

---------------------------------------------------------------- job 3: typed children

local function jobChildren()
	local folder = Instance.new("Folder")
	folder.Name = "Bodies"
	folder.Parent = ServerStorage
	local function body(parent, name, opts)
		local m = Instance.new("Model")
		m.Name = name
		local h = Instance.new(if opts.folder then "Folder" else "Humanoid")
		h.Name = "Humanoid"
		if not opts.folder then
			h.Health = opts.health
		end
		h.Parent = m
		if not opts.noRoot then
			part(m, "HumanoidRootPart")
		end
		if not opts.noHead then
			part(m, "Head")
		end
		m.Parent = parent
		return m
	end
	local models, whole, heads, health = {}, 0, 0, 0
	for i = 1, N do
		local opts = { folder = i % 50 == 0, noRoot = i % 100 == 7, noHead = i % 10 == 3, health = i % 100 + 1 }
		models[i] = body(folder, "Body" .. i, opts)
		if not opts.folder and not opts.noRoot then
			whole += 1
			health += opts.health
			if not opts.noHead then
				heads += 1
			end
		end
	end
	local expected = `{whole} whole, {heads} with a head, health {health}`
	local probe = Instance.new("Folder")
	probe.Name = "Probe"
	probe.Parent = ServerStorage
	local function probeBody(opts)
		probe:ClearAllChildren()
		opts.health = 50
		return body(probe, "Probe", opts)
	end

	local rt, t = L.rt, L.t
	local C = {}
	local function form(name, f)
		f.name = name
		table.insert(C, f)
	end

	form("by hand: FindFirstChild and IsA", {
		pass = function(ms)
			local w, hd, hp = 0, 0, 0
			for _, m in ms do
				local h, root = m:FindFirstChild("Humanoid"), m:FindFirstChild("HumanoidRootPart")
				if h and h:IsA("Humanoid") and root and root:IsA("BasePart") then
					w += 1
					hp += h.Health
					local head = m:FindFirstChild("Head")
					if head and head:IsA("BasePart") then
						hd += 1
					end
				end
			end
			return w, hd, hp
		end,
		accepts = function(m, name)
			local h, root = m:FindFirstChild(name or "Humanoid"), m:FindFirstChild("HumanoidRootPart")
			return h ~= nil and h:IsA("Humanoid") and root ~= nil and root:IsA("BasePart")
		end,
	})
	form("by hand: names only, m.Humanoid.Health", {
		pass = function(ms)
			local w, hd, hp = 0, 0, 0
			for _, m in ms do
				local h = m:FindFirstChild("Humanoid")
				if h and m:FindFirstChild("HumanoidRootPart") then
					w += 1
					hp += h.Health
					if m:FindFirstChild("Head") then
						hd += 1
					end
				end
			end
			return w, hd, hp
		end,
		accepts = function(m, name)
			return m:FindFirstChild(name or "Humanoid") ~= nil and m:FindFirstChild("HumanoidRootPart") ~= nil
		end,
	})
	if rivet then
		form("Rivet: m as? Body", {
			pass = rivet.bodies,
			accepts = function(m, name)
				if name then
					return "the build stops (rivet-build)"
				end
				return rivet.is_body(m)
			end,
		})
	end
	if L["instance-parser"] then
		local parse = L["instance-parser"].parseInstanceTree
		local function meta(name)
			return { "object", {
				{ name, { "instance", rt.instanceIsA("Humanoid") }, false },
				{ "HumanoidRootPart", { "instance", rt.instanceIsA("BasePart") }, false },
				{ "Head", { "instance", rt.instanceIsA("BasePart") }, true },
			} }
		end
		local BODY = meta("Humanoid")
		form("flamework-instance-parser 0.1.1: parseInstanceTree<Body>", {
			pass = function(ms)
				local w, hd, hp = 0, 0, 0
				for _, m in ms do
					local r = parse(m, BODY)
					if r.success then
						w += 1
						hp += r.value.Humanoid.Health
						if r.value.Head then
							hd += 1
						end
					end
				end
				return w, hd, hp
			end,
			accepts = function(m, name)
				return parse(m, if name then meta(name) else BODY).success
			end,
		})
	end
	if t then
		local function check(name)
			return t.children({
				[name] = t.instanceIsA("Humanoid"),
				HumanoidRootPart = t.instanceIsA("BasePart"),
				Head = t.optional(t.instanceIsA("BasePart")),
			})
		end
		local BODY = check("Humanoid")
		form("t 3.2.1: t.children { Humanoid = t.instanceIsA(...) }", {
			pass = function(ms)
				local w, hd, hp = 0, 0, 0
				for _, m in ms do
					if BODY(m) then
						w += 1
						hp += m.Humanoid.Health
						if m:FindFirstChild("Head") then
							hd += 1
						end
					end
				end
				return w, hd, hp
			end,
			accepts = function(m, name)
				return (if name then check(name) else BODY)(m)
			end,
		})
	end
	if L["kash-predicates"] then
		local P = L["kash-predicates"]
		local function check(name)
			return P.Combine({ P.Child(name, "Humanoid"), P.Child("HumanoidRootPart", "BasePart") })
		end
		local BODY, HEAD = check("Humanoid"), P.Child("Head", "BasePart")
		form("KashTheKing Predicates 0.2.3: Combine { Child(name, class) }", {
			pass = function(ms)
				local w, hd, hp = 0, 0, 0
				for _, m in ms do
					local ok, h = BODY(m)
					if ok then
						w += 1
						hp += h.Health
						if HEAD(m) then
							hd += 1
						end
					end
				end
				return w, hd, hp
			end,
			accepts = function(m, name)
				return ((if name then check(name) else BODY)(m))
			end,
		})
	end
	if L["praxis-child"] then
		local Child = L["praxis-child"]
		form("Praxis Child: FromPathOptional(model, { name })", {
			pass = function(ms)
				local w, hd, hp = 0, 0, 0
				for _, m in ms do
					local h = Child.FromPathOptional(m, { "Humanoid" })
					if h and Child.FromPathOptional(m, { "HumanoidRootPart" }) then
						w += 1
						hp += h.Health
						if Child.FromPathOptional(m, { "Head" }) then
							hd += 1
						end
					end
				end
				return w, hd, hp
			end,
			accepts = function(m, name)
				return Child.FromPathOptional(m, { name or "Humanoid" }) ~= nil and Child.FromPathOptional(m, { "HumanoidRootPart" }) ~= nil
			end,
		})
	end
	if L.rquery then
		local Q = L.rquery
		form("@rbxts/rquery 1.2.0: UnreliablePath<Humanoid>(name, model)", {
			pass = function(ms)
				local w, hd, hp = 0, 0, 0
				for _, m in ms do
					local h = Q.UnreliablePath("Humanoid", m)
					if h and Q.UnreliablePath("HumanoidRootPart", m) then
						w += 1
						hp += h.Health
						if Q.UnreliablePath("Head", m) then
							hd += 1
						end
					end
				end
				return w, hd, hp
			end,
			accepts = function(m, name)
				return Q.UnreliablePath(name or "Humanoid", m) ~= nil and Q.UnreliablePath("HumanoidRootPart", m) ~= nil
			end,
		})
	end
	if L.querybuilder then
		local QB = L.querybuilder
		-- its README's way: a function that reads like the code by hand, turned into a query
		local function query(name, head)
			return QB.fromOperation(function(m)
				local h, root = m:FindFirstChild(name), m:FindFirstChild("HumanoidRootPart")
				local ok = m:IsA("Model") and h ~= nil and h:IsA("Humanoid") and root ~= nil and root:IsA("BasePart")
				if head then
					local hd = m:FindFirstChild("Head")
					return ok and hd ~= nil and hd:IsA("BasePart")
				end
				return ok
			end):ToQuery()
		end
		local BODY, WITH_HEAD = query("Humanoid"), query("Humanoid", true)
		form(`QueryBuilder 0.2.7: QueryDescendants("{BODY}")`, {
			pass = function()
				local found = folder:QueryDescendants(BODY)
				local hp = 0
				for _, m in found do
					hp += m.Humanoid.Health
				end
				return #found, #folder:QueryDescendants(WITH_HEAD), hp
			end,
			accepts = function(_, name)
				return #probe:QueryDescendants(if name then query(name) else BODY) > 0
			end,
		})
		local chained = QB.new()
			:SetClass("Model")
			:Child(QB.new():SetClass("Humanoid"):SetName("Humanoid"))
			:Child(QB.new():SetClass("BasePart"):SetName("HumanoidRootPart"))
		print(`children-extra | QueryBuilder 0.2.7 | Model, :Child(Humanoid#Humanoid), :Child(BasePart#HumanoidRootPart) gives {say(chained:ToQuery())}`)
	end

	-- the passes take turns, as in job 1
	local runs = {}
	for _, f in C do
		runs[f] = { times = {} }
	end
	for _ = 1, RUNS do
		for _, f in C do
			local m = runs[f]
			if not m.stopped then
				local t0 = os.clock()
				local ok, w, hd, hp = pcall(function()
					local w, hd, hp
					for _ = 1, REPS do
						w, hd, hp = f.pass(models)
					end
					return w, hd, hp
				end)
				if ok then
					table.insert(m.times, (os.clock() - t0) * 1e6 / REPS)
					m.got = `{w} whole, {hd} with a head, health {hp}`
				else
					m.stopped = clean(w)
				end
			end
		end
		task.wait()
	end
	for _, f in C do
		local m = runs[f]
		if m.stopped then
			print(`children | {f.name} | stops: {m.stopped}`)
		else
			print(`children | {f.name} | {string.format("%.0f", median(m.times))} µs per 1,000 models | {if m.got == expected then "right" else `wrong: {m.got}; right: {expected}`}`)
		end
	end
	for _, f in C do
		local function verdict(opts, name)
			local m = probeBody(opts)
			local pok, r = pcall(f.accepts, m, name)
			if not pok then
				return "stops: " .. clean(r)
			end
			return if type(r) == "string" then r elseif r then "taken" else "turned down"
		end
		print(`children-probe | {f.name} | whole: {verdict({})} | no Head: {verdict({ noHead = true })} | Humanoid a Folder: {verdict({ folder = true })} | no root: {verdict({ noRoot = true })} | whole, name misspelt "Humanod": {verdict({}, "Humanod")}`)
	end
	folder:Destroy()
	probe:Destroy()
end

if only("attributes") then
	jobAttributes()
end
if only("children") then
	jobChildren()
end
if only("binding") then
	jobBinding()
end
