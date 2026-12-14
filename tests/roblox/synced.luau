-- `synced var` on real Roblox: each change on the server reaches every
-- client once the code that made it is done, one send for many changes;
-- nothing goes when nothing differs; a player who joins gets what the others
-- have at once, or nothing while it is still as declared.
-- tests/roblox/run.py builds tests/cases/synced.rivet and runs it.
local real = game

{{SERVERS}}

local function program(game, Instance, expose)
{{PROGRAM}}
end

-- Each player's client: the handlers it connects, by remote, and what its
-- copies of the synced names hold.
local clients = {}
local function client_part(name)
	local heard = {}
	local c = { heard = heard }
	clients[name] = c
	local remote = function(remote_name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[remote_name] = f end },
			FireServer = function() end,
		}
	end
	local folder = { WaitForChild = function(_, n) return remote(n) end }
	local me = { Name = name }
	local game = {
		GetService = function(_, service)
			if service == "Players" then
				return { LocalPlayer = me }
			elseif service == "ReplicatedStorage" then
				return { WaitForChild = function() return folder end }
			end
			return real:GetService(service)
		end,
	}
	local Instance = { new = function(class) return wrap(RealInstance.new(class)) end }
	local function expose_client() end
{{CLIENT}}
	c.read = function()
		return race, rows, wind
	end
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

-- The network: what the server fires reaches each player's client, a moment
-- later, in order. Each send is counted by remote, with its bytes.
local players = {}
local sends, bytes = {}, {}
A.on_fire = function(r, p, ...)
	sends[r.Name] = (sends[r.Name] or 0) + 1
	local b = ...
	if typeof(b) == "buffer" then
		bytes[r.Name] = buffer.len(b)
	end
	local args = table.pack(...)
	for _, player in players do
		if p == false or p == player then
			local f = clients[player.Name].heard[r.Name]
			if f then
				task.delay(0.02, f, table.unpack(args, 1, args.n))
			end
		end
	end
end
local function count()
	return (sends.synced_race or 0) + (sends.synced_rows or 0) + (sends.synced_wind or 0)
end

local ava = A.player(9971, "Ava")
client_part("Ava")
table.insert(players, ava)
A.join(ava)
task.wait(0.2)
local race, rows, wind = clients.Ava.read()
check("a player who joins while nothing changed hears nothing", count() == 0)
check("and holds each name as declared", race.left == 30 and race.stage[1] == "Waiting" and race.leader == nil and #rows == 0 and wind == 4.5)

A.fire("start", ava)
task.wait(0.2)
race, rows, wind = clients.Ava.read()
check("five changes in one remote send once for each name", sends.synced_race == 1 and sends.synced_rows == 1 and sends.synced_wind == 1)
check("the client holds the server's race", race.stage[1] == "Racing" and race.stage[2] == 1 and race.left == 29 and race.leader == "Ava")
check("and its rows and wind", #rows == 1 and rows[1].name == "Ava" and rows[1].laps == 0 and wind == 6.5)
print(`the race went in {bytes.synced_race} bytes, the rows in {bytes.synced_rows}`)

A.fire("go", ava)
task.wait(0.2)
race, rows = clients.Ava.read()
check("a change through another name, in a function, is sent", sends.synced_rows == 2 and rows[1].laps == 1)
check("and only the name it changed", sends.synced_race == 1 and sends.synced_wind == 1)

A.fire("again", ava)
task.wait(0.2)
check("a change to the same value sends nothing", count() == 4)

local bo = A.player(9972, "Bo")
client_part("Bo")
table.insert(players, bo)
A.join(bo)
task.wait(0.2)
local bo_race, bo_rows, bo_wind = clients.Bo.read()
check("a player who joins later hears each name once, at once", count() == 7)
check("and holds what everyone else does", bo_race.left == 29 and bo_race.leader == "Ava" and bo_rows[1].laps == 1 and bo_wind == 6.5)

A.fire("finish", bo)
task.wait(0.2)
race, rows = clients.Ava.read()
bo_race, bo_rows = clients.Bo.read()
check("a whole new value reaches every client", race.stage[1] == "Done" and bo_race.stage[1] == "Done" and race.leader == "Ava" and #rows == 0 and #bo_rows == 0)
check("once each, to all", sends.synced_race == 3 and sends.synced_rows == 4)

print(if failed == 0 then "all passed" else `{failed} failed`)
