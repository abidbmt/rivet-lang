-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local kennel = rivet_luau_module(require("@game/ServerScriptService/Kennel"), "@game/ServerScriptService/Kennel", "adopt", "count", "find")
local pets = rivet_luau_module(require("@game/ReplicatedStorage/Pets"), "@game/ReplicatedStorage/Pets", "new")
local tame = rivet_luau_module(require("@game/ReplicatedStorage/Tame"), "@game/ReplicatedStorage/Tame")
local function describe(pet: {any})
	local mood: string = pet:GetMood()
	return `{pet.Name} is {mood} after {pet.Bites} bites`
end

local rex: {any} = kennel.adopt("Rex")
local fido: {any} = pets.new("Fido")
print(describe(rex))
rex:Feed({["Name"] = "bone", ["Bites"] = 2})
rex:Feed({["Name"] = "biscuit", ["Bites"] = 1, ["Treat"] = true})
print(describe(rex))
print(tame(rex))
rex:Befriend(fido)
rivet_logs:Output("{tame(rex)}, {rex.Friends.len()} friend", { ["tame(rex)"] = tostring(tame(rex)), ["rex.Friends.len()"] = #rex.Friends })
local _1 = workspace:FindFirstChild("Kennel")
if _1 ~= nil and not _1:IsA("Model") then _1 = nil end
rex.Home = _1
local kept: number, called: string = kennel.count()
rivet_logs:Output("{called} keeps {kept}", { called = called, kept = kept })
print(kennel.find("Fido") == nil)
print(kennel.Name)
