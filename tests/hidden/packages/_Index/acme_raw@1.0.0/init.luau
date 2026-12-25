-- Reads a thing as it is, which no line of Rivet can: Rivet knows which
-- things may wait, and works them out before one of its lines reads them.
local raw = {}

local function at(from: Instance, path: string): any
	local x: any = from
	for name in string.gmatch(path, "[^/]+") do
		x = x and x:FindFirstChild(name)
	end
	return x
end

function raw.text(from: Instance, path: string): string
	local x = at(from, path)
	return if x == nil then "nothing" else x.Text
end

function raw.volume(from: Instance, path: string): number
	return at(from, path).Volume
end

function raw.count(from: Instance, path: string): number
	return #at(from, path):GetChildren()
end

return raw
