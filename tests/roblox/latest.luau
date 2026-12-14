-- `@latest` remotes on real Roblox, with the network standing in: each call
-- through the UnreliableRemoteEvent is lost half the time and late by up to
-- half a second, so many come out of order, while the RemoteEvent's arrive in
-- order. Each client must run only calls newer than the last it ran, and end
-- on the newest; a player who joins gets the last call to every player; a
-- call too big for an unreliable message goes reliably at once.
-- tests/roblox/run.py builds tests/cases/latest.rivet and runs it.
local real = game
local printed = {}
local listening = real:GetService("LogService").MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageOutput then
		table.insert(printed, message)
	end
end)

{{SERVERS}}

local function program(game, Instance, expose)
{{PROGRAM}}
end

-- Each player's client, with the handlers it connects, by remote.
local clients = {}
local function client_part(name)
	local heard = {}
	clients[name] = heard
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

-- The network: what the server fires reaches each player's client.
local rng = Random.new(7)
local players = {}
local sent, lost, late, sure = 0, 0, 0, {}
local newest_arrived = {}
local function deliver(r, p, b, x)
	for _, player in players do
		if p == false or p == player then
			local f = clients[player.Name][r.Name]
			if r.unreliable then
				sent += 1
				if rng:NextNumber() < 0.5 then
					lost += 1
				else
					task.delay(rng:NextNumber() * 0.5, function()
						local n = buffer.readu16(b, 0)
						local key = player.Name .. r.Name
						if newest_arrived[key] ~= nil and n < newest_arrived[key] then
							late += 1
						end
						newest_arrived[key] = math.max(newest_arrived[key] or 0, n)
						f(b, x)
					end)
				end
			else
				table.insert(sure, r.Name)
				task.delay(0.05, f, b, x)
			end
		end
	end
end
A.on_fire = deliver

local function seen(name)
	local waves = {}
	for _, line in printed do
		local wave = string.match(line, "^" .. name .. " sees wave (%d+)$")
		if wave then
			table.insert(waves, tonumber(wave))
		end
	end
	return waves
end
local function rising(list)
	for i = 2, #list do
		if list[i] <= list[i - 1] then
			return false
		end
	end
	return true
end

local ava = A.player(9961, "Ava")
client_part("Ava")
table.insert(players, ava)
A.join(ava)
task.wait(0.3)
check("a player who joins hears the score", seen("Ava")[1] == 0)

A.fire("burst", ava, 60)
task.wait(0.8)
local early = seen("Ava")
print(`{sent} calls sent unreliably, {lost} lost, {late} came after a newer one; Ava ran {#early - 1} of 60 before the RemoteEvent`)
check("calls were lost and came out of order", lost > 10 and late > 3)
check("the client ran only calls newer than the last it ran", rising(early))
check("and skipped the lost and the late", #early - 1 < 60)
task.wait(2.5)
local after = seen("Ava")
check("the newest goes again through the RemoteEvent, so the client ends on it", after[#after] == 60 and rising(after))
check("once", #sure >= 1 and #sure <= 3)

local bo = A.player(9962, "Bo")
client_part("Bo")
table.insert(players, bo)
A.join(bo)
task.wait(0.3)
check("a player who joins later gets the last call to every player, reliably", seen("Bo")[1] == 60)

-- Numbers: a call runs when it is ahead of the last that ran, by less than
-- half of 65,536, round past 65,535 to 0.
local f = clients.Ava.show_score
local function ran(n, wave)
	local b = wire_pack.show_score({ wave = wave, left = 0 })
	buffer.writeu16(b, 0, n)
	local before = #seen("Ava")
	f(b)
	task.wait(0.1)
	local now = seen("Ava")
	return #now > before and now[#now] == wave
end
check("calls far ahead run, up to 65,535 and round past it to 0", ran(20000, 1000) and ran(40000, 1001) and ran(60000, 1002) and ran(65535, 1003) and ran(0, 1004))
check("a call numbered as the last that ran, or behind it, is dropped", not ran(0, 1005) and not ran(65535, 1006) and not ran(35536, 1007))
check("one more than half way round ahead counts as behind", not ran(32768, 1008))
check("one ahead runs", ran(1, 1009))

-- A player's first call, and one too big for an unreliable message, go
-- through the RemoteEvent at once; the rest unreliably.
local function names_seen(n)
	local times = 0
	for _, line in printed do
		if line == `Ava sees {n} names` then
			times += 1
		end
	end
	return times
end
local before_sure = #sure
A.fire("names", ava, 3)
task.wait(0.2)
check("a player's first call goes reliably at once", sure[before_sure + 1] == "show_names!" and names_seen(3) == 1)
A.fire("names", ava, 200)
task.wait(0.2)
check("a call past 997 bytes goes reliably at once", sure[before_sure + 2] == "show_names!" and names_seen(200) == 1)
A.fire("names", ava, 4)
task.wait(2.6)
local four = A.last("show_names", ava)
check("a small one goes unreliably, and runs once", four ~= nil and #four == 4 and names_seen(4) == 1)

listening:Disconnect()
print(if failed == 0 then "all passed" else `{failed} failed`)
