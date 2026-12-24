-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local TextService = game:GetService("TextService")
local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}

local function shown(player, text: string)
	local _1, result = pcall(TextService.FilterStringAsync, TextService, text, player.UserId)
	if not _1 then return {rivet_err, tostring(result)} end

	if result == nil then
		return {rivet_err, "no result"}
	end

	local _3, _2 = pcall(result.GetNonChatStringForBroadcastAsync, result)
	if not _3 then return {rivet_err, tostring(_2)} end
	return _2
end

local function name_of(id: User)
	local _4, name = pcall(Players.GetNameFromUserIdAsync, Players, id)
	if not _4 then return {rivet_err, tostring(name)} end
	return name
end

Players.PlayerAdded:Connect(rivet_thread("`on` at try-roblox.rivet:11", function(player)
	local head
	local it = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it ~= nil then
		head = rivet_child(it, "Head", "BasePart")
	else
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
		rivet_logs:Output("filter failed: {why}", { why = why })
	end

	local name: string = name_of(User.fromId(-5))

	if type(name) == "table" then
		name = "someone"
	end

	print(name)
end))
