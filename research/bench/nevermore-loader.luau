-- STAND-IN for Nevermore's loader, for research/bench/frameworks.luau and instances.luau. A Nevermore
-- package asks `require(script.Parent.loader).load(script)` for a require that takes a package's name;
-- this one finds the module of that name among the Nevermore packages the bench mounts, under
-- the folder named Nevermore.
return {
	load = function(from)
		local root = from:FindFirstAncestor("Nevermore")
		return function(name)
			if type(name) ~= "string" then return require(name) end
			for _, m in root:GetDescendants() do
				if m.Name == name and m:IsA("ModuleScript") then return require(m) end
			end
			error("nevermore-loader: no module " .. name)
		end
	end,
}
