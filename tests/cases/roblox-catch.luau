--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from roblox-catch.rivet at -O1. Edit the Rivet file, not this one.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local rivet_err = table.freeze({})

local function rivet_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == rivet_err

	if err ~= (type(b) == "table" and b[1] == rivet_err) then
		return false
	end

	if err then
		return a[2] == b[2]
	end

	return a == b
end

local model = Instance.new("Model")
model.Name = "Box"

do
	do
		local _1 = Instance.new("Part")
		_1.Name = "Lid"
		_1.Size = Vector3.new(4, 1, 2)
		_1.Position = Vector3.new(0, 5, 0)
		_1.Parent = model
	end
end

model.Parent = workspace

local function load(key: string)
	local store = DataStoreService:GetDataStore("RivetCatch")

	if store == nil then
		return -1
	end

	local _3, _4, _5 = pcall(store.GetAsync, store, key)
	local _2 = if _3 then {_4, _5} else {rivet_err, tostring(_4)}
	local _6 = _2

	if not (type(_6) == "table" and _6[1] == rivet_err) then
		return 1
	else
		local message = _6[2]
		warn("not loaded: " .. message)
		return 0
	end
end

local _7, found = pcall(workspace.FindFirstChild, workspace, "Box")
if not _7 then found = {rivet_err, tostring(found)} end

if type(found) ~= "table" then
	local box = found
	print((if box ~= nil then box.Name else nil) or "none")
else
	local message = found[2]
	print(message)
end

local _8, bad = pcall(HttpService.JSONDecode, HttpService, "{not json")
if not _8 then bad = {rivet_err, tostring(bad)} end

if not (type(bad) == "table" and bad[1] == rivet_err) then
	print("decoded")
else
	local message = bad[2]
	print(`failed: {string.len(message) > 0}`)
end

local _9, _10, _11 = pcall(model.GetBoundingBox, model)
local size = if _9 then {_10, _11} else {rivet_err, tostring(_10)}

if not (type(size) == "table" and size[1] == rivet_err) then
	local frame_extent = size
	local frame: CFrame = frame_extent[1]
	local extent: vector = frame_extent[2]
	print(`box {extent.X}`)
else
	local message = size[2]
	print(message)
end

local _13, _12 = pcall(Players.GetUserIdFromNameAsync, Players, "")
if not _13 then _12 = {rivet_err, tostring(_12)} end
local _14 = _12

if type(_14) ~= "table" then
	print("found nobody")
else
	print("no such player")
end

print(load("k1"))
return nil
