--!optimize 2
-- Written by Rivet from try-roblox.rivet at -O1. Edit the Rivet file, not this one.
local TextService = game:GetService("TextService")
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
local function shown(player, text)
	local _1, result = pcall(TextService.FilterStringAsync, TextService, text, player.UserId)
	if not _1 then return {rivet_err, tostring(result)} end
	if result == nil then
		return {rivet_err, "no result"}
	end
	local _3, _2 = pcall(result.GetNonChatStringForBroadcastAsync, result)
	if not _3 then return {rivet_err, tostring(_2)} end
	return _2
end
local function name_of(id)
	local _4, name = pcall(Players.GetNameFromUserIdAsync, Players, id)
	if not _4 then return {rivet_err, tostring(name)} end
	return name
end
Players.PlayerAdded:Connect(function(player)
	local head
	local it = player.Character
	if it ~= nil then
		head = it:FindFirstChild("Head")
	else
		head = nil
	end
	if head ~= nil and not head:IsA("BasePart") then
		head = nil
	end
	local it_ = head
	if it_ ~= nil then
		it_:Destroy()
	end
	local _5 = shown(player, "hello")
	if type(_5) ~= "table" then
		local text = _5
		print(text)
	else
		local why = _5[2]
		print(`filter failed: {why}`)
	end
	local name = name_of(User.fromId(-5))
	if type(name) == "table" then
		name = "someone"
	end
	print(name)
end)
return nil
