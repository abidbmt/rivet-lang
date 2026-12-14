-- Pain 5: every class library in the collection, on one job: a gun is made with 10 ammo, fired
-- three times and reloaded with 3, as classes.rivet does with a struct and functions. Then two
-- mistakes, at run time:
--   "`.` for `:`": `gun.fire()`, the method called with a dot.
--   "a misspelled field": `gun.ammmo = 5`, then a fire; what it gives back says if the typo took.
-- What a checker says before the run (Rivet's compiler, luau-analyze) is printed by classes.sh.
-- "by hand" is the metatable class most code writes. Rivet's is what classes.rivet compiles to at
-- -O1, mounted as RivetClasses. Built and run by research/bench/classes.sh.

-- Lines before this one belong to the libraries: a stop says whose line it names.
local FIRST_LINE = debug.info(1, "l")

-- Each library: { make(ammo) -> gun, fire(gun) -> ammo left, reload(gun, n), job(n) -> total,
-- dot(gun), typo(gun) }. job is the loop written in the library's own form.
local libraries = {}
local function add(name, build)
	table.insert(libraries, { name, build })
end

add("by hand", function()
	local Gun = {}
	Gun.__index = Gun
	function Gun.new(ammo)
		return setmetatable({ ammo = ammo }, Gun)
	end
	function Gun:fire()
		self.ammo -= 1
		return self.ammo
	end
	function Gun:reload(n)
		self.ammo += n
	end
	return {
		job = function(n)
			local total = 0
			for _ = 1, n do
				local gun = Gun.new(10)
				gun:fire()
				gun:fire()
				gun:fire()
				gun:reload(3)
				total += gun.ammo
			end
			return total
		end,
		dot = function()
			local gun = Gun.new(10)
			return gun.fire()
		end,
		typo = function()
			local gun = Gun.new(10)
			gun.ammmo = 5
			return gun:fire()
		end,
	}
end)

add("Rivet", function()
	return { job = require(Packages.RivetClasses).job }
end)

add("Class++ (ClassPP)", function()
	local ClassPP = require(Packages.ClassPP)
	ClassPP.autoObjectDestruction = false
	local class = ClassPP.class
	local Gun = class("Gun")({
		constructor = function(self, ammo)
			self.ammo = ammo
		end,
		Public = {
			ammo = 0,
			fire = function(self)
				self.ammo -= 1
				return self.ammo
			end,
			reload = function(self, n)
				self.ammo += n
			end,
		},
	})
	return {
		job = function(n)
			local total = 0
			for _ = 1, n do
				local gun = Gun.new(10)
				gun:fire()
				gun:fire()
				gun:fire()
				gun:reload(3)
				total += gun.ammo
			end
			return total
		end,
		dot = function()
			local gun = Gun.new(10)
			return gun.fire()
		end,
		typo = function()
			local gun = Gun.new(10)
			gun.ammmo = 5
			return gun:fire()
		end,
	}
end)

add("Class++, its own destroy on (the default)", function()
	local ClassPP = require(Packages.ClassPP)
	ClassPP.autoObjectDestruction = true
	local Gun = ClassPP.class("GunAuto")({
		constructor = function(self, ammo)
			self.ammo = ammo
		end,
		Public = {
			ammo = 0,
			fire = function(self)
				self.ammo -= 1
				return self.ammo
			end,
			reload = function(self, n)
				self.ammo += n
			end,
		},
	})
	return {
		job = function(n)
			local total = 0
			for _ = 1, n do
				local gun = Gun.new(10)
				gun:fire()
				gun:fire()
				gun:fire()
				gun:reload(3)
				total += gun.ammo
			end
			return total
		end,
	}
end)

add("ClasseV2", function()
	local Classe = require(Packages.ClasseV2)
	local Meta = Classe.meta({})
	function Meta.construct(self, ammo)
		self.ammo = ammo
		return self
	end
	function Meta.fire(self)
		self.ammo -= 1
		return self.ammo
	end
	function Meta.reload(self, n)
		self.ammo += n
	end
	local Gun = Classe.build(Meta)
	return {
		job = function(n)
			local total = 0
			for _ = 1, n do
				local gun = Gun.new(10)
				gun:fire()
				gun:fire()
				gun:fire()
				gun:reload(3)
				total += gun.ammo
			end
			return total
		end,
		dot = function()
			local gun = Gun.new(10)
			return gun.fire()
		end,
		typo = function()
			local gun = Gun.new(10)
			gun.ammmo = 5
			return gun:fire()
		end,
	}
end)

add("petra", function()
	local petra = require(Packages.petra)
	local Fires = petra.trait("Fires", function(impl)
		impl.fire = petra.fn()
		impl.reload = petra.fn()
	end)
	local Gun = petra.struct(Fires)({ ammo = petra.prop() })({
		Fires = {
			fire = function(self)
				self.ammo -= 1
				return self.ammo
			end,
			reload = function(self, n)
				self.ammo += n
			end,
		},
	})
	return {
		job = function(n)
			local total = 0
			for _ = 1, n do
				local gun = Gun({ ammo = 10 })
				gun:fire()
				gun:fire()
				gun:fire()
				gun:reload(3)
				total += gun.ammo
			end
			return total
		end,
		dot = function()
			local gun = Gun({ ammo = 10 })
			return gun.fire()
		end,
		typo = function()
			local gun = Gun({ ammo = 10 })
			gun.ammmo = 5
			return gun:fire()
		end,
	}
end)

local built = {}
for _, lib in libraries do
	local ok, made = pcall(lib[2])
	if not ok then
		print(`builds | {lib[1]} | no | {string.sub(tostring(made), 1, 200)}`)
		continue
	end
	made.name = lib[1]
	table.insert(built, made)
end

local function said(f)
	local ok, result = pcall(f)
	if ok then
		return `goes on, gives {tostring(result)}`
	end
	local line = tonumber(string.match(tostring(result), ":(%d+): "))
	local whose = if line == nil then "names no line" elseif line >= FIRST_LINE then "names the bench's line" else "names the library's line"
	local text = string.gsub(tostring(result), "^.-:%d+: ", "")
	text = string.gsub(text, "0x%x+", "0x...")
	text = string.gsub(text, "\n", " / ")
	return `stops, {whose}: {string.sub(text, 1, 200)}`
end

for _, lib in built do
	local ok, total = pcall(lib.job, 1)
	print(`right | {lib.name} | {if ok and total == 10 then "right" else `wrong: {total}`}`)
	if lib.dot then
		print(`. for : | {lib.name} | {said(lib.dot)}`)
		print(`a misspelled field | {lib.name} | {said(lib.typo)}`)
	end
end

local n = 10000
local candidates = {}
for _, lib in built do
	local job = lib.job
	table.insert(candidates, { lib.name, function(times)
		job(times)
	end })
end
__bench("a gun made, fired three times and reloaded", n, 9, candidates)
