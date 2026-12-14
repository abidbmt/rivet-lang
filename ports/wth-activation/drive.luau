-- Welcome To Hell's activation on the stand-in world: roblox.luau, then each file of original/, unchanged,
-- inside a function that `require` finds by the path the file names, then button.luau, the game's side, and
-- play.luau. Trove and t are the packages the original names (@rbxts/trove 1.3.0 and @rbxts/t 3.2.1, from
-- npm), in original/packages/ unchanged; the kit's own packages/trove.luau and packages/t.luau only fetch them
-- from ReplicatedStorage, so `require` gives what they give: trove's module, and t's `.t`.
--#include roblox.luau
local script = {}
local modules, loaded = {}, {}
local function require(path)
	local name = path:gsub("^@self/", "attributes/"):gsub("^%.%./", ""):gsub("^%./", "")
	if loaded[name] == nil then
		loaded[name] = modules[name]()
		if name == "packages/t" then loaded[name] = loaded[name].t end
	end
	return loaded[name]
end
modules["packages/t"] = function()
--#include original/packages/t.lua
end
modules["packages/trove"] = function()
--#include original/packages/trove.lua
end
-- types.luau holds only types.
modules["types"] = function() return {} end
modules["attributes/Attribute"] = function()
--#include original/attributes/Attribute.luau
end
modules["attributes/AttributeGroup"] = function()
--#include original/attributes/AttributeGroup.luau
end
modules["attributes"] = function()
--#include original/attributes/init.luau
end
modules["character"] = function()
--#include original/character.luau
end
modules["touch"] = function()
--#include original/touch.luau
end
modules["activation"] = function()
--#include original/activation.luau
end
local activation = require("activation")
local trove = require("packages/trove")
do
--#include button.luau
end
--#include play.luau
