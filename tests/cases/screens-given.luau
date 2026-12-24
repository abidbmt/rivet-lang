-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.buy(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 1 then
			return false
		end

		return true, a1
	end
end

local Logbook = rivet_saved("Logbook", function()
	return {money = 300, owned = {[0] = true}}
end, {
	{"money", "int", nil},
	{"owned", {key = {cases = {"Trainer", "Jet"}}, set = true}, nil},
}, rivet_dirty)

Logbook.remote = rivet_mirror_remote("Logbook")

local function rivet_text_Plane(value: number)
	if value == 0 then
		return "Trainer"
	else
		return "Jet"
	end
end

local function buy(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local plane = buffer.readu8(rivet_b, rivet_at)

	if plane > 1 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local book: {any} = Logbook.saves[player]

	if book == nil then
		return
	end

	local book_money: number = book.money

	if book_money >= 250 and not (book.owned[plane] ~= nil) then
		book.money = book_money - 250
		rivet_dirty(Logbook, book)
		book.owned[plane] = true
		rivet_dirty(Logbook, book)
	end
end

remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", buy, true, nil, 1))
rivet_said[1] = {"buy", rivet_unpack.buy, {"Trainer", "Jet"}}
rivet_saved_start({Logbook})
