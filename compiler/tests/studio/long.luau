-- A large game's script is longer than Studio takes in `Source`, and a file
-- it reads longer than a StringValue takes in `Value`.
local function build(version: number, main: string, data: string)
	local root = Instance.new("Folder")
	root.Name = "1"
	tree("Folder", "Rivet", nil, {
		tree("Script", "main", main, { tree("ModuleScript", "part", "return 1") }),
		tree("StringValue", "data", data),
	}).Parent = root
	return { good = version, owns = { { "ServerScriptService", "Rivet" } }, whole = {}, roots = { root } }
end

local place = services.ServerScriptService
local long = string.rep("-", 784554)
local state = { sent = {}, seen = {}, kept = {} }

-- The place `rivet dev` made holds the game already, as another build of it.
tree("Folder", "Rivet", nil, {
	tree("Script", "main", long, { tree("ModuleScript", "part", "return 1") }),
	tree("StringValue", "data", long),
}).Parent = place
local main = place.Rivet.main

local counts = Sync.apply(build(1, long .. "1", long), state)
check("a long script takes a build's text", place.Rivet.main.Source == long .. "1")
check("it is the same instance", place.Rivet.main == main)
check("one script changed", Sync.said(counts) == "1 script changed", Sync.said(counts))

counts = Sync.apply(build(2, long .. "2", long .. "2"), state)
check("so does a long text", place.Rivet.data.Value == long .. "2")
check("one of each changed", Sync.said(counts) == "1 script changed, 1 value changed", Sync.said(counts))
check("nothing is there twice", #place.Rivet:GetChildren() == 2, #place.Rivet:GetChildren())

-- Where the editor doesn't do it, the build's own script comes in.
services.noEditor = true
counts = Sync.apply(build(3, long .. "3", "short"), state)
check("without the editor, the build's script", place.Rivet.main.Source == long .. "3")
check("with what is in it", place.Rivet.main.part.Source == "return 1")
check("a short text again", place.Rivet.data.Value == "short")
check("still nothing twice", #place.Rivet:GetChildren() == 2, #place.Rivet:GetChildren())
check("no change of Studio's named", #counts.edited == 0, table.concat(counts.edited, ", "))
check("the same build changes nothing", Sync.said(Sync.apply(build(3, long .. "3", "short"), state)) == "nothing changed")
