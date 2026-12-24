-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_shows = {
	rivet_set(), -- lot
}

local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_synced_lot = rivet_remotes:WaitForChild("synced_lot")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_unpack.synced_lot(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local v1 = buffer.readu8(b, at)
			local v2 = buffer.readu8(b, at + 1)
			local v3
			local t4 = buffer.readu8(b, at + 2)
			at += 3

			if t4 == 1 then
				local n6
				n6, at = readuint(b, at, len)
				local v5 = buffer.readstring(b, at, n6)
				at += n6
				v3 = v5
			end

			a1 = {number = v1, bid = v2, leader = v3}
		end

		return a1
	end
end

local lot: {any} = {number = 0, bid = 0, leader = nil}

local function synced_lot(value: {any})
	lot = value
	rivet_show(rivet_shows[1])
end

remote_synced_lot.OnClientEvent:Connect(rivet_thread("remote `synced_lot`", function(...)
	synced_lot(rivet_unpack.synced_lot(...))
end, true))

local function bid_text()
	local leader: string = lot.leader

	if leader == nil then
		return "No bids yet"
	end

	return `{lot.bid} coins, {leader}`
end

local function lot_panel()
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 12)
	frame.Size = UDim2.new(0, 320, 0, 132)

	do
		do
			local _1 = Instance.new("UICorner")
			_1.CornerRadius = UDim.new(0, 10)
			_1.Parent = frame
		end

		do
			local _2 = Instance.new("TextLabel")

			local function _3()
				_2.Text = `Lot {lot.number}`
			end

			rivet_follow(_2, _3, rivet_shows[1])
			_2.Size = UDim2.new(1, 0, 0, 34)
			_2.Parent = frame
		end

		do
			local _4 = Instance.new("TextLabel")

			local function _5()
				_4.Text = bid_text()
			end

			rivet_follow(_4, _5, rivet_shows[1])
			_4.Position = UDim2.new(0, 0, 0, 40)
			_4.Size = UDim2.new(1, 0, 0, 50)
			_4.Parent = frame
		end
	end

	return frame
end

local function bid_button(step: number)
	local _6 = Instance.new("TextButton")
	_6.Name = "Bid"

	local function _7()
		_6.Text = `Bid {lot.bid + step}`
	end

	rivet_follow(_6, _7, rivet_shows[1])
	_6.Size = UDim2.new(0, 120, 0, 40)

	local function _8()
		_6.Visible = lot.number > 0
	end

	rivet_follow(_6, _8, rivet_shows[1])
	return _6
end

do
	local function _9()
		local gui = rivet_wait_kids(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"), "PlayerGui", "PlayerGui", "story.rivet:50")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Auction"

		do
			lot_panel().Parent = screengui
			bid_button(10).Parent = screengui
		end

		screengui.Parent = gui
	end

	_9()
end
