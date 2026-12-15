-- Remotes that give back a value, on real Roblox: a client's call waits for
-- the server's answer, which comes on `rivet reply` with the call's number.
-- A call the server stops in, or drops, stops the client's call; a call
-- without a number is dropped unanswered, and a player who left hears
-- nothing. tests/roblox/run.py builds tests/cases/answers.rivet and runs it.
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

local A = server()
program(A.game, A.Instance, function() end)
local ava = A.player(9931, "Ava")
A.join(ava)
local reply
for _, r in A.remotes() do
	if r.Name == "rivet reply" then
		reply = r
	end
end

-- Ava's client: its calls reach the server as hers, and what the server
-- answers her comes back to it.
local heard = {}
local function client_part(expose_client)
	local remote = function(name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[name] = f end },
			-- The server hears it later, as over the network.
			FireServer = function(_, ...)
				local values = table.pack(...)
				task.defer(function()
					A.fire_raw(name, ava, table.unpack(values, 1, values.n))
				end)
			end,
		}
	end
	local folder = { WaitForChild = function(_, name) return remote(name) end }
	local game = {
		GetService = function(_, name)
			if name == "ReplicatedStorage" then
				return { WaitForChild = function() return folder end }
			end
			return real:GetService(name)
		end,
	}
	local Instance = { new = function(class) return wrap(RealInstance.new(class)) end }
{{CLIENT}}
end
-- What the server sends Ava reaches her client in the order it was sent,
-- as RemoteEvents do across remotes.
for _, r in A.remotes() do
	local fire = r.FireClient
	function r.FireClient(self, p, ...)
		fire(self, p, ...)
		if p == ava and heard[r.Name] then
			heard[r.Name](...)
		end
	end
end

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end
local function said(text)
	return table.find(printed, text) ~= nil
end

local client_stop
task.spawn(function()
	local ok, message = pcall(client_part, function() end)
	client_stop = if ok then "it ended" else tostring(message)
end)
local started = os.clock()
while client_stop == nil and os.clock() - started < 15 do
	task.wait(0.1)
end
check("the first chest is a reward", said("rewarded"))
check("the second makes the player wait", said("wait 5"))
check("a list of structs comes back whole", said("2 offers, the last Shield for 7"))
check("a case with values goes through a client remote", said("heard wait 3 and 2"))
check("what the server sent before its answer is heard first", (table.find(printed, "heard wait 3 and 2") or 99) < (table.find(printed, "2 offers, the last Shield for 7") or 0))
check("an int packed out comes back", said("pinged 2"))
check("several values come back as a tuple", said("bought true: Success!") and said("bought false: Need 20 coins!"))
check("a remote that waits answers when it is done", said("waited"))
check("an optional answer can be nil", said("nothing"))
check("a stop in the remote stops the client's call", client_stop ~= nil and string.find(client_stop, "the server stopped in the remote `open_chest`", 1, true) ~= nil)
check("and nothing after it runs", not said("never"))
print(`the client's call stopped: {client_stop}`)

local before = #reply.sent
A.fire_raw("open_chest", ava, "gold")
task.wait(0.1)
check("a call without its number is dropped unanswered", #reply.sent == before)
A.fire_raw("open_chest", ava, 77, 42)
task.wait(0.1)
local last = reply.sent[#reply.sent]
check("a value of the wrong type is answered with nothing", #reply.sent == before + 1 and last[2] == 77 and last[3] == nil)
task.wait(1.1)
A.fire_raw("ping", ava, 90, wire_in("ping", 5))
A.fire_raw("ping", ava, 91, wire_in("ping", 5))
task.wait(0.1)
local first, second = reply.sent[#reply.sent - 1], reply.sent[#reply.sent]
check("a call within the limit is answered with its value", first[2] == 90 and first[3] == true and first[4] == 6)
check("one past it is answered with nothing", second[2] == 91 and second[3] == nil)
A.leave(ava)
before = #reply.sent
A.fire_raw("offers", ava, 92)
task.wait(0.1)
check("a player who left hears no answer", #reply.sent == before)
listening:Disconnect()
local remotes = real:GetService("ReplicatedStorage"):FindFirstChild("RivetRemotes")
if remotes then
	remotes:Destroy()
end
print(if failed == 0 then "all passed" else `{failed} failed`)
