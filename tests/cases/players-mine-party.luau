-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local Turn_Nobody = table.freeze({"Nobody"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_invite = Instance.new("RemoteEvent")
remote_invite.Name = "invite"
remote_invite.Parent = rivet_remotes
local remote_accept = Instance.new("RemoteEvent")
remote_accept.Name = "accept"
remote_accept.Parent = rivet_remotes
local remote_chip_in = Instance.new("RemoteEvent")
remote_chip_in.Name = "chip_in"
remote_chip_in.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local remote_invite_limit = rivet_limit(2)
local remote_accept_limit = rivet_limit(2)
local remote_chip_in_limit = rivet_limit(2)
local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.chip_in(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end
end

local rivet_shape_Invite = {}
local rivet_shape_Seat = {}
local rivet_cases_Turn = { tags = {} }

rivet_cases_Turn.tags = {
	Nobody = {whole = Turn_Nobody},
	Of = {{"who", {maybe = "Player"}}},
}

rivet_shape_Invite.fields = {
	{"from", "Player", nil},
	{"at", "number", nil},
}

rivet_shape_Seat.fields = {
	{"who", "Player", nil},
	{"place", "int", nil},
}

local Partying = rivet_per_player(function()
	return {members = {}, ready = {}, pot = {}, invite = nil, leader = nil, seats = {}, turn = Turn_Nobody}
end, { "members", "ready", "pot", "invite", "leader", "seats", "turn" })

rivet_mirror_kind(Partying, "Partying", {
	{"members", {list = "Player"}, nil},
	{"ready", {key = "Player", set = true}, nil},
	{"pot", {key = "Player", map = "int"}, nil},
	{"invite", {maybe = rivet_shape_Invite}, nil},
	{"leader", {maybe = "Player"}, nil},
	{"seats", {list = rivet_shape_Seat}, nil},
	{"turn", rivet_cases_Turn, nil},
})

rivet_per_player_start()
local parties: {any} = {}

@native local function party_of(player)
	local _1 = nil

	for _, party: {any} in parties do
		if table.find(party.members, player) ~= nil then
			_1 = party
			break
		end
	end

	return _1
end

@native local function show(party: {any})
	local party_members: {any} = party.members
	local party_ready: {any} = party.ready
	local party_pot: {any} = party.pot

	for _, member in party_members do
		local partying: {any} = Partying.of[member]

		if partying == nil then
			continue
		end

		partying.members = table.clone(party_members)
		rivet_dirty(Partying, partying)
		partying.ready = table.clone(party_ready)
		rivet_dirty(Partying, partying)
		partying.pot = table.clone(party_pot)
		rivet_dirty(Partying, partying)
		partying.leader = party_members[1] or rivet_past_end(party_members, 1)
		rivet_dirty(Partying, partying)
		local partying_seats: {any} = partying.seats
		table.clear(partying_seats)
		rivet_dirty(Partying, partying)

		for place: number, who in party_members do
			table.insert(partying_seats, {who = who, place = place})
			rivet_dirty(Partying, partying)
		end

		partying.turn = {"Of", party_members[1] or rivet_past_end(party_members, 1)}
		rivet_dirty(Partying, partying)
	end
end

local function invite(player, who)
	local theirs: {any} = Partying.of[who]

	if theirs == nil then
		return
	end

	if who == player or party_of(who) ~= nil then
		return
	end

	theirs.invite = {from = player, at = workspace:GetServerTimeNow()}
	rivet_dirty(Partying, theirs)
end

remote_invite.OnServerEvent:Connect(rivet_thread("remote `invite`", function(player, who)
	if not remote_invite_limit(player) then
		return
	end

	if not (typeof(who) == "Instance" and who:IsA("Player")) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, who
	invite(player, who)
end, true, nil, 1))

rivet_said[1] = {"invite", false, "i"}
rivet_watch(remote_invite, "invite", "an Instance the server doesn't have, as one a client made", function(who) return (typeof(who) == "Instance" and who:IsA("Player")) end)

local function accept(player)
	local partying: {any} = Partying.of[player]

	if partying == nil then
		return
	end

	local invite_: {any} = partying.invite

	if invite_ == nil then
		return
	end

	partying.invite = nil
	rivet_dirty(Partying, partying)
	local invite_from = invite_.from
	local party: {any}? = party_of(invite_from)

	if party ~= nil then
		table.insert(party.members, player)
		show(party)
	else
		local party: {any} = {members = {invite_from, player}, ready = {}, pot = {}}
		table.insert(parties, party)
		show(party)
	end
end

remote_accept.OnServerEvent:Connect(rivet_thread("remote `accept`", function(player)
	if not remote_accept_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 2
	accept(player)
end, true, nil, 2))

rivet_said[2] = {"accept", false}

local function chip_in(player, rivet_b)
	if not remote_chip_in_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local coins
	coins, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if coins == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 3, rivet_b
	local party: {any} = party_of(player)

	if party == nil then
		return
	end

	local party_pot_: {any} = party.pot
	party_pot_[player] = (party_pot_[player] or 0) + math.clamp(coins, 0, 100)
	party.ready[player] = true
	show(party)
end

remote_chip_in.OnServerEvent:Connect(rivet_thread("remote `chip_in`", chip_in, true, nil, 3))
rivet_said[3] = {"chip_in", rivet_unpack.chip_in, "v"}

Players.PlayerRemoving:Connect(rivet_thread("`on` at players-mine-party.rivet:93", @native function(player)
	local party: {any} = party_of(player)

	if party == nil then
		return
	end

	do
		local _2 = party.members
		local _3 = 0

		for _4 = 1, #_2 do
			local member = _2[_4]

			if member ~= player then
				_3 += 1
				_2[_3] = member
			end
		end

		for _4 = #_2, _3 + 1, -1 do
			_2[_4] = nil
		end
	end

	party.ready[player] = nil
	party.pot[player] = nil
	show(party)
end, true))
