-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_shows = {
	rivet_set(), -- Invite.from
	rivet_set(), -- Partying.invite
	rivet_set(), -- Partying.leader
	rivet_set(), -- Partying.members
	rivet_set(), -- Partying.pot
	rivet_set(), -- Partying.ready
	rivet_set(), -- Partying.seats
	rivet_set(), -- Partying.turn
	rivet_set(), -- the items of every [Seat]
	rivet_set(), -- the entries of every Set[Player]
	rivet_set(), -- the entries of every [Player: int]
}

local Turn_Nobody = table.freeze({"Nobody"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_invite = rivet_remotes:WaitForChild("invite")
local remote_accept = rivet_remotes:WaitForChild("accept")
local remote_chip_in = rivet_remotes:WaitForChild("chip_in")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_pack.chip_in(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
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

local Partying = rivet_mine("Partying", function()
	return {members = {}, ready = {}, pot = {}, invite = nil, leader = nil, seats = {}, turn = Turn_Nobody}
end, {
	{"members", {list = "Player"}, nil},
	{"ready", {key = "Player", set = true}, nil},
	{"pot", {key = "Player", map = "int"}, nil},
	{"invite", {maybe = rivet_shape_Invite}, nil},
	{"leader", {maybe = "Player"}, nil},
	{"seats", {list = rivet_shape_Seat}, nil},
	{"turn", rivet_cases_Turn, nil},
}, rivet_shows[1], rivet_shows[2], rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11])

@native local function row(member)
	local mine: {any} = Partying.record

	local function coins_get()
		return mine.pot[member] or 0
	end

	local function leads_get()
		return mine.leader == member
	end

	local _1 = Instance.new("TextLabel")
	_1.Name = member.Name

	local function _2()
		local coins: number = coins_get()
		local leads: boolean = leads_get()
		_1.Text = `{member.DisplayName}{if leads then " (leader)" else ""}: {coins} coins`
	end

	rivet_follow(_1, _2, rivet_shows[3], rivet_shows[5], rivet_shows[11])

	local function _3()
		if mine.ready[member] ~= nil then
			_1.TextColor3 = Color3.new(0, 1, 0)
		else
			_1.TextColor3 = Color3.new(1, 1, 1)
		end
	end

	rivet_follow(_1, _3, rivet_shows[6], rivet_shows[10])
	return _1
end

do
	local function _4()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "players-mine-party.rivet:115")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Party"

		do
			do
				local _5 = Instance.new("TextLabel")
				_5.Name = "Invite"

				local function _6()
					local invite_: {any}? = Partying.record.invite

					if invite_ ~= nil then
						_5.Text = invite_.from.Name .. " asks you in"
					else
						_5.Text = ""
					end
				end

				rivet_follow(_5, _6, rivet_shows[1], rivet_shows[2])
				_5.Parent = screengui
			end

			do
				local _7 = Instance.new("TextLabel")
				_7.Name = "Turn"

				local function _8()
					local _9 = Partying.record.turn
					local _10 = _9[1]

					if _10 == "Of" then
						local who = _9[2]
						_7.Text = `{(if who ~= nil then who.Name else nil) or "nobody"}'s turn of {#Partying.record.seats}`
					else
						_7.Text = ""
					end
				end

				rivet_follow(_7, _8, rivet_shows[7], rivet_shows[8], rivet_shows[9])
				_7.Parent = screengui
			end

			local frame = Instance.new("Frame")
			frame.Name = "Members"

			do
				@native local function _11()
					local function _12(member, _13)
						local _14 = row(member)
						_14.Parent = frame
						rivet_made(_13, _14)
					end

					for _, member in Partying.record.members do
						rivet_row(member, _12)
					end
				end

				rivet_rows(frame, _11, true, "deep", rivet_shows[4])
			end

			frame.Parent = screengui
		end

		screengui.Parent = gui
	end

	_4()
end
