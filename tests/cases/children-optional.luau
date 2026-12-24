-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_kids_Miner = {"Player"}
local rivet_kids_Shop = {"Model", "Sign", "Part"}

local function rivet_is_Shop(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil
	end

	local c1 = x:FindFirstChild("Sign")

	if c1 == nil or not c1:IsA("Part") then
		return nil, nil
	end

	return x, c1
end

local function clovers_of(player)
	local miner = rivet_as_kids(player, rivet_kids_Miner, false)

	if miner == nil then
		return 0
	end

	local _2
	local it = rivet_child(miner, "Clovers", "IntValue")

	if it ~= nil then
		_2 = it.Value
	else
		_2 = nil
	end

	local _1 = _2

	if _1 == nil then
		_1 = 0
	end

	return _1
end

local function ring(found)
	local shop = rivet_as_kids(found, rivet_kids_Shop)

	if shop == nil then
		return
	end

	local bell = rivet_child(shop, "Bell", "Sound")

	if bell == nil then
		return
	end

	bell:Play()
end

Players.PlayerAdded:Connect(rivet_thread("`on` at children-optional.rivet:23", function(player)
	print(clovers_of(player))
end, true))

workspace.ChildAdded:Connect(rivet_thread("`on` at children-optional.rivet:27", function(child)
	ring(child)
end, true))
