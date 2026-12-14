-- Nevermore's loader, as far as its octree needs it: a name is a module beside the one asking.
return {
	load = function(script)
		return function(name)
			return require(script.Parent[name])
		end
	end,
}
