-- `getfenv` for a script, which gets Roblox's names as locals and so has them in no table of its own. In a file by itself,
-- since Luau makes nothing in a file faster that asks for it.
return function(S, globals: string)
	return function(of: any)
		local real = getfenv(if type(of) == "number" and of > 0 then of + 1 elseif of == nil then 2 else of)
		return setmetatable({}, {
			__index = function(_, name)
				local own = real[name]
				return if own == nil and type(name) == "string" and string.find(globals, ` {name} `, 1, true) then S[name] else own
			end,
			__newindex = function(_, name, v)
				real[name] = v
			end,
		})
	end
end
