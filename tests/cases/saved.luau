-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_shape_Plant = {}

local function _1()
	return 0
end

local function _2()
	return CFrame.new(0, 0, 0)
end

rivet_shape_Plant.fields = {
	{"seed", {cases = {"Carrot", "Pumpkin"}}, nil},
	{"spot", "Vector3", nil},
	{"planted", "number", _1},
	{"turned", "CFrame", _2},
}

local Garden = rivet_saved("Garden", function()
	return {gold = 20, seeds = {[0] = 3}, plants = {}, notes = {}, best = nil, color = Color3.fromRGB(90, 160, 60), badges = {[0] = true}, visits = {}}
end, {
	{"gold", "int", nil, "coins"},
	{"seeds", {key = {cases = {"Carrot", "Pumpkin"}}, map = "int"}, nil},
	{"plants", {list = rivet_shape_Plant}, nil},
	{"notes", {key = "int", map = "string"}, nil},
	{"best", {maybe = "number"}, nil},
	{"color", "Color3", nil},
	{"badges", {key = {cases = {"Carrot", "Pumpkin"}}, set = true}, nil},
	{"visits", {key = "int", set = true}, nil},
}, false)

Garden.loaded:Connect(rivet_thread("`on` at saved.rivet:26", function(player, garden: {any})
	table.insert(garden.plants, {seed = 1, spot = Vector3.new(1, 2, 3), planted = 0, turned = CFrame.new(0, 0, 0)})
	garden.gold += garden.seeds[0] or 0
	garden.visits[7] = true
	print(player.Name)
end, true))

rivet_saved_start({Garden})
