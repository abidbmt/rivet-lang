-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_shows = {
	false,
	false,
	false,
	false,
	rivet_set(), -- tab
	rivet_set(), -- board
	rivet_set(), -- Progress.coins
}

local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_reprice = rivet_remotes:WaitForChild("reprice")
local remote_restock = rivet_remotes:WaitForChild("restock")
local remote_reload = rivet_remotes:WaitForChild("reload")
local remote_add = rivet_remotes:WaitForChild("add")
local remote_close = rivet_remotes:WaitForChild("close")
local remote_earn = rivet_remotes:WaitForChild("earn")
local remote_show_board = rivet_remotes:WaitForChild("show_board")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_pack.reprice(a1, a2)
		local at = 0
		at = int(at, a1)
		at = int(at, a2)
		return taken(at)
	end

	function rivet_pack.restock(a1, a2)
		local at = 0
		at = int(at, a1)
		at = int(at, a2)
		return taken(at)
	end

	@native function rivet_unpack.show_board(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local n5
				n5, at = readuint(b, at, len)
				local v4 = buffer.readstring(b, at, n5)
				at += n5
				local v6 = buffer.readu8(b, at)
				v3 = {name = v4, made = v6}
			end

			a1[i2] = v3
			at += 1
		end

		return a1
	end
end

local Progress = rivet_mine("Progress", function()
	return {coins = 0, owned = {}}
end, {
	{"coins", "int", nil},
	{"owned", {key = "string", map = "int"}, nil},
}, rivet_shows[7])

local GOLD: Color3 = Color3.fromRGB(240, 200, 60)
local tab: number = 0
local board: {any} = {}

local function show_board(entries: {any})
	board = entries
	rivet_show(rivet_shows[6])
end

remote_show_board.OnClientEvent:Connect(rivet_thread("remote `show_board`", function(...)
	show_board(rivet_unpack.show_board(...))
end, true))

local function coins_text()
	return `{Progress.record.coins} coins`
end

@native local function row(entry: {any})
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 30)

	do
		do
			local _1 = Instance.new("TextLabel")
			_1.Text = `{entry.name}: {entry.made}`
			_1.Parent = frame
		end
	end

	return frame
end

do
	local function _2()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screens.rivet:115")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Shop"
		screengui.ResetOnSpawn = false

		do
			local _3 = Instance.new("TextLabel")

			local function _4()
				_3.Text = coins_text()
			end

			rivet_follow(_3, _4, rivet_shows[7])
			_3.TextColor3 = GOLD
			_3.Parent = screengui
		end

		local shop = Instance.new("TextButton")
		shop.Text = "Shop"

		local function _5()
			if tab == 0 then
				shop.BackgroundColor3 = GOLD
			else
				shop.BackgroundColor3 = Color3.new(0, 0, 0)
			end
		end

		rivet_follow(shop, _5, rivet_shows[5])

		do
			do
				local _6 = Instance.new("UICorner")
				_6.CornerRadius = UDim.new(0, 8)
				_6.Parent = shop
			end
		end

		shop.Parent = screengui

		shop.Activated:Connect(rivet_thread("`on` at screens.rivet:124", function()
			tab = 0
			rivet_show(rivet_shows[5])
			remote_earn:FireServer()
		end, true))

		local frame_ = Instance.new("Frame")

		local function _7()
			frame_.Visible = tab == 1
		end

		rivet_follow(frame_, _7, rivet_shows[5])

		do
			do
				local _8 = Instance.new("UIListLayout")
				_8.SortOrder = Enum.SortOrder.LayoutOrder
				_8.Parent = frame_
			end

			@native local function _9()
				local function _10(entry: {any}, _11)
					local _12 = row(entry)
					_12.Parent = frame_
					rivet_made(_11, _12)
				end

				for _, entry: {any} in board do
					rivet_row(entry, _10)
				end
			end

			rivet_rows(frame_, _9, true, "flat", 0, rivet_shows[6])

			local function _13(part_: number)
				if part_ == 1 then
					do
						local _14 = Instance.new("TextLabel")
						_14.Text = "Nobody yet"
						_14.LayoutOrder = 10001
						_14.Parent = frame_
					end
				end
			end

			local function _15()
				return if #board == 0 then 1 else 0
			end

			rivet_part(frame_, _15, _13, rivet_shows[6])
		end

		frame_.Parent = screengui
		screengui.Parent = gui
	end

	_2()
end
