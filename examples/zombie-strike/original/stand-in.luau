-- What of Roblox Zombie Strike's pure modules use, off Roblox: a tree of
-- modules found by path, and Roblox's value types as plain tables.
__modules = {}
local loaded = {}

local Node = {}
local function node(path)
	return setmetatable({ __path = path }, Node)
end
Node.__index = function(self, key)
	if key == "Parent" then
		local p = rawget(self, "__path")
		return node((string.gsub(p, "%.[^%.]+$", "")))
	elseif key == "WaitForChild" or key == "FindFirstChild" then
		return function(this, name)
			return node(rawget(this, "__path") .. "." .. name)
		end
	end
	return node(rawget(self, "__path") .. "." .. key)
end

game = {
	GetService = function(_, name)
		return node(name)
	end,
}
game.Players = node("Players")

local realRequire = require
function require(x)
	if type(x) == "table" and rawget(x, "__path") then
		local path = rawget(x, "__path")
		if loaded[path] == nil then
			local f = __modules[path] or error("no module " .. path)
			loaded[path] = f(x)
		end
		return loaded[path]
	end
	return realRequire(x)
end

local function value(kind, fields)
	fields.__kind = kind
	return setmetatable(fields, {
		__tostring = function(v)
			if kind == "Color3" then
				return string.format("%d, %d, %d", math.round(v.R * 255), math.round(v.G * 255), math.round(v.B * 255))
			end
			return kind
		end,
	})
end

Color3 = {
	new = function(r, g, b) return value("Color3", { R = r or 0, G = g or 0, B = b or 0 }) end,
	fromRGB = function(r, g, b) return value("Color3", { R = (r or 0) / 255, G = (g or 0) / 255, B = (b or 0) / 255 }) end,
}

local oldTypeof = typeof
function typeof(v)
	if type(v) == "table" and rawget(v, "__kind") then
		return rawget(v, "__kind")
	end
	return oldTypeof and oldTypeof(v) or type(v)
end

-- Random as Roblox's, seeded: a drive seeds it and prints what comes out.
Random = {
	new = function(seed)
		local state = seed or 1
		local r = {}
		function r.NextNumber(_, a, b)
			state = (state * 1103515245 + 12345) % 2147483648
			local x = state / 2147483648
			if a then return a + (b - a) * x end
			return x
		end
		function r.NextInteger(self, a, b)
			return a + math.floor(self:NextNumber() * (b - a + 1))
		end
		return r
	end,
}

warn = function(...) print("warn:", ...) end
