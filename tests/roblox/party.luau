-- A player struct's client copy holding players, on real Roblox, from
-- tests/cases/players-mine-party.rivet: the server sends each player as their
-- user id, in a list, a set, a map's keys, an optional and a struct, and the
-- client finds each player again; one who has left is no longer there.
-- tests/roblox/run.py builds and runs it.
local real = game

{{SERVERS}}

-- The program checks a player a client names is one: a test player, a
-- table, stands in for a real Player here.
local typeof = function(v)
	if type(v) == "table" and v.root ~= nil then
		return "Instance"
	end
	return typeof(v)
end

local function program(game, Instance, expose)
{{PROGRAM}}
end

-- Bo's client, whose remotes the test fires, with its screen put in a
-- Folder standing in for his PlayerGui. Its Players holds the test players
-- in `here`.
local heard = {}
local here = {}
local gui = RealInstance.new("Folder")
gui.Name = "PlayerGui"
local function client_part(expose_client)
	local remote = function(name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[name] = f end },
			FireServer = function() end,
		}
	end
	local folder = { WaitForChild = function(_, name) return remote(name) end }
	local shown = { root = gui, IsA = function(_, class) return class == "PlayerGui" end }
	local me = {
		Name = "Bo",
		DisplayName = "Bo",
		UserId = 9302,
		WaitForChild = function() return shown end,
		FindFirstChild = function() return shown end,
	}
	local players = {
		LocalPlayer = me,
		GetPlayerByUserId = function(_, id)
			for _, p in here do
				if p.UserId == id then
					return p
				end
			end
			return nil
		end,
	}
	local game = {
		GetService = function(_, name)
			if name == "Players" then
				return players
			elseif name == "ReplicatedStorage" then
				return { WaitForChild = function() return folder end }
			end
			return real:GetService(name)
		end,
	}
	local Instance = { new = function(class) return wrap(RealInstance.new(class)) end }
{{CLIENT}}
end

local A = server()
program(A.game, A.Instance, function() end)

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end

local function count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end

local function player(id, name)
	local p = A.player(id, name)
	function p.IsA(_, class)
		return class == "Player" or class == "Instance"
	end
	return p
end
local ana = player(9301, "Ana")
local bo = player(9302, "Bo")
A.join(ana)
A.join(bo)
task.wait()
local sent = A.last("Partying", ana)
check("each player's copy is sent as they join", sent ~= nil and type(sent.members) == "table" and #sent.members == 0)

A.fire("invite", ana, bo)
task.wait()
local invited = A.last("Partying", bo)
check("a player in a struct goes as their user id", invited ~= nil and invited.invite ~= nil and invited.invite.from == 9301)

A.fire("accept", bo)
A.fire("chip_in", bo, 30)
task.wait()
sent = A.last("Partying", bo)
check("a list of players goes as their user ids", sent.members ~= nil and sent.members[1] == 9301 and sent.members[2] == 9302)
check("a set of players is keyed by their user ids", sent.ready ~= nil and sent.ready["9302"] == true)
check("a map's player keys are their user ids", sent.pot ~= nil and sent.pot["9302"] == 30)
check("an optional player goes as their user id", sent.leader == 9301)
check("so does one in a struct of a list", sent.seats ~= nil and sent.seats[2].who == 9302 and sent.seats[2].place == 2)
check("and one a case holds", sent.turn ~= nil and sent.turn.Of.who == 9301)

local mine
client_part(function(m) mine = m end)
here = { ana, bo }
local record = mine.record
check("a client's copy starts as the defaults", #record.members == 0 and record.leader == nil and record.invite == nil)
heard.Partying(invited)
check("the client finds a player in a struct again", record.invite ~= nil and record.invite.from == ana)
heard.Partying(sent)
check("and each of a list", #record.members == 2 and record.members[1] == ana and record.members[2] == bo)
check("and of a set", record.ready[bo] == true and record.ready[ana] == nil)
check("and a map's keys", record.pot[bo] == 30 and record.pot[ana] == nil)
check("and an optional", record.leader == ana and record.invite == nil)
check("and a list's structs", #record.seats == 2 and record.seats[2].who == bo and record.seats[2].place == 2)
check("and a case", record.turn[1] == "Of" and record.turn[2] == ana)
task.wait()
local members = gui:FindFirstChild("Party") and gui.Party:FindFirstChild("Members")
local function shows(name)
	local row = members and members:FindFirstChild(name)
	return if row then row.Text else nil
end
check("the screen shows a row for each player", shows("Ana") == "Ana (leader): 0 coins" and shows("Bo") == "Bo: 30 coins")
check("and reads a set of players", members.Bo.TextColor3 == Color3.new(0, 1, 0) and members.Ana.TextColor3 == Color3.new(1, 1, 1))

-- Cy has left Bo's game before a send that still names him reaches it.
heard.Partying({ members = { 9301, 9303, 9302 }, ready = { ["9303"] = true }, pot = { ["9301"] = 5, ["9303"] = 30 } })
check("a player who has left is no longer in a list", #record.members == 2 and record.members[1] == ana and record.members[2] == bo)
check("nor in a set", next(record.ready) == nil)
check("nor a map's key", record.pot[ana] == 5 and count(record.pot) == 1)
heard.Partying({ leader = 9303, turn = { Of = { who = 9303 } }, invite = { from = 9303, at = 5 } })
check("an optional that names one who left is nil", record.leader == nil)
check("so is one a case holds", record.turn[1] == "Of" and record.turn[2] == nil)
check("and an optional struct that needs them", record.invite == nil)
heard.Partying({ seats = { { who = 9301, place = 1 }, { who = 9303, place = 2 }, { who = 9302, place = 3 } } })
check("a struct that needs them drops out of its list", #record.seats == 2 and record.seats[2].who == bo and record.seats[2].place == 3)

A.leave(bo)
task.wait()
sent = A.last("Partying", ana)
check("the server sends what changed as one leaves", sent ~= nil and #sent.members == 1 and sent.members[1] == 9301 and next(sent.ready) == nil)
print(if failed == 0 then "all passed" else `{failed} failed`)
