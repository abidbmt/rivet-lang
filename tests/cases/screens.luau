-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local rivet_shows = {
	rivet_set(), -- round
	rivet_set(), -- names
	rivet_set(), -- open
	rivet_set(), -- wares
}

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_reprice = Instance.new("RemoteEvent")
remote_reprice.Name = "reprice"
remote_reprice.Parent = rivet_remotes
local remote_restock = Instance.new("RemoteEvent")
remote_restock.Name = "restock"
remote_restock.Parent = rivet_remotes
local remote_reload = Instance.new("RemoteEvent")
remote_reload.Name = "reload"
remote_reload.Parent = rivet_remotes
local remote_add = Instance.new("RemoteEvent")
remote_add.Name = "add"
remote_add.Parent = rivet_remotes
local remote_close = Instance.new("RemoteEvent")
remote_close.Name = "close"
remote_close.Parent = rivet_remotes
local remote_earn = Instance.new("RemoteEvent")
remote_earn.Name = "earn"
remote_earn.Parent = rivet_remotes
local remote_show_board = Instance.new("RemoteEvent")
remote_show_board.Name = "show_board"
remote_show_board.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.reprice(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		local a2
		a2, at = readint(b, at, len)

		if a2 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1, a2
	end

	function rivet_unpack.restock(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		local a2
		a2, at = readint(b, at, len)

		if a2 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1, a2
	end

	@native function rivet_pack.show_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 1 > room then
				grow(at + 1)
			end

			buffer.writeu8(out, at, v3.made)
			at += 1
		end

		return taken(at)
	end
end

local Progress = rivet_saved("Progress", function()
	return {coins = 0, owned = {}}
end, {
	{"coins", "int", nil},
	{"owned", {key = "string", map = "int"}, nil},
}, rivet_dirty)

Progress.remote = rivet_mirror_remote("Progress")
local GOLD: Color3 = Color3.fromRGB(240, 200, 60)

@native local function stars(n: number)
	local s: string = ""

	for _ = 1, n do
		s ..= "*"
	end

	return s
end

local round: number = 1
local names: {any} = {}
local open: boolean = true
local sign = Instance.new("SurfaceGui")
sign.Name = "Sign"

do
	do
		local _1 = Instance.new("TextLabel")
		_1.Name = "Round"

		local function _2()
			_1.Text = `Round {round}`
		end

		rivet_follow(_1, _2, rivet_shows[1])
		_1.Size = UDim2.new(1, 0, 1, 0)
		_1.Parent = sign
	end

	do
		local _3 = Instance.new("TextLabel")
		_3.Name = "Stars"

		local function _4()
			_3.Text = stars(round)
		end

		rivet_follow(_3, _4, rivet_shows[1])
		_3.Parent = sign
	end

	local function _5(part: number)
		if part == 1 then
			do
				local _6 = Instance.new("TextLabel")
				_6.Name = "Count"

				local function _7()
					_6.Text = `{#names} names`
				end

				rivet_follow(_6, _7, rivet_shows[2])
				_6.Parent = sign
			end

			@native local function _8()
				local function _9(name: string, _10)
					do
						local _11 = Instance.new("StringValue")
						_11.Name = name
						_11.Value = name .. "!"
						_11.Parent = sign
						rivet_made(_10, _11)
					end
				end

				for _, name: string in names do
					rivet_row(name, _9)
				end
			end

			rivet_rows(sign, _8, true, "deep", nil, rivet_shows[2])
		end
	end

	local function _12()
		return if open then 1 else 0
	end

	rivet_part(sign, _12, _5, rivet_shows[3])
end

sign.Parent = workspace
round += 1
rivet_show(rivet_shows[1])
local wares: {any} = {{name = "hat", price = 5, stock = 2}, {name = "cap", price = 3, stock = 1}}
local stall = Instance.new("Folder")
stall.Name = "Stall"

do
	@native local function _13()
		local function _14(ware: {any}, _15)
			do
				local _16 = Instance.new("StringValue")

				local function _17(ware: {any})
					_16.Name = ware.name
				end

				_17(ware)
				rivet_field(_15, _17, "name")

				local function _18(ware: {any})
					_16.Value = `{ware.name}: {ware.price}`
				end

				_18(ware)
				rivet_field(_15, _18, "name")
				rivet_field(_15, _18, "price")
				_16.Parent = stall
				rivet_made(_15, _16)
			end

			do
				if ware.stock == 0 then
					do
						local _19 = Instance.new("BoolValue")

						local function _20(ware: {any})
							_19.Name = ware.name .. " sold out"
						end

						_20(ware)
						rivet_field(_15, _20, "name")
						_19.Parent = stall
						rivet_made(_15, _19)
					end
				end
			end
		end

		for _, ware: {any} in wares do
			rivet_row(ware, _14)
		end
	end

	rivet_rows(stall, _13, true, "flat", { name = true, price = true }, rivet_shows[4])
end

stall.Parent = workspace

local function reprice(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local i
	i, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if i == nil then
		return
	end

	local price
	price, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if price == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	;(wares[i] or rivet_past_end(wares, i)).price = price
	rivet_show(rivet_shows[4], wares[i], "price")
end

remote_reprice.OnServerEvent:Connect(rivet_thread("remote `reprice`", reprice, true, nil, 1))
rivet_said[1] = {"reprice", rivet_unpack.reprice, "v", "v"}

local function restock(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local i
	i, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if i == nil then
		return
	end

	local stock
	stock, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if stock == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 2, rivet_b
	;(wares[i] or rivet_past_end(wares, i)).stock = stock
	rivet_show(rivet_shows[4])
end

remote_restock.OnServerEvent:Connect(rivet_thread("remote `restock`", restock, true, nil, 2))
rivet_said[2] = {"restock", rivet_unpack.restock, "v", "v"}

local function reload(player)
	wares = {{name = "hat", price = (wares[1] or rivet_past_end(wares, 1)).price, stock = 2}, {name = "cap", price = 3, stock = 1}}
	rivet_show(rivet_shows[4])
end

remote_reload.OnServerEvent:Connect(rivet_thread("remote `reload`", function(player)
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 3
	reload(player)
end, true, nil, 3))

rivet_said[3] = {"reload", false}

local function add(player, name: string)
	table.insert(names, name)
	rivet_show(rivet_shows[2])
end

remote_add.OnServerEvent:Connect(rivet_thread("remote `add`", function(player, name)
	if not (type(name) == "string" and #name <= 800 and (utf8.len(name) or 201) <= 200) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 4, name
	add(player, name)
end, true, nil, 4))

rivet_said[4] = {"add", false, "s"}
rivet_watch(remote_add, "add", "a text of more than 200 characters", function(name) return (type(name) == "string" and #name <= 800 and (utf8.len(name) or 201) <= 200) end)

local function close(player)
	open = false
	rivet_show(rivet_shows[3])
end

remote_close.OnServerEvent:Connect(rivet_thread("remote `close`", function(player)
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 5
	close(player)
end, true, nil, 5))

rivet_said[5] = {"close", false}

local function earn(player)
	local p: {any} = Progress.saves[player]

	if p == nil then
		return
	end

	p.coins += 1
	rivet_dirty(Progress, p)
	local p_owned: {any} = p.owned
	p_owned["hat"] = (p_owned["hat"] or 0) + 1
	rivet_dirty(Progress, p)
end

remote_earn.OnServerEvent:Connect(rivet_thread("remote `earn`", function(player)
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 6
	earn(player)
end, true, nil, 6))

rivet_said[6] = {"earn", false}

Players.PlayerAdded:Connect(rivet_thread("`on` at screens.rivet:143", function(player)
	remote_show_board:FireClient(player, rivet_pack.show_board({{name = player.Name, made = 0}}))
end, true))

rivet_saved_start({Progress})
