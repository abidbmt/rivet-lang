-- What a client may send a server remote: how often (`@limit(per_second:)`,
-- which an input struct's press takes too), and how long a string is, 200
-- characters unless `@limit` names it, and only valid UTF-8. A call past any
-- of them is dropped before the remote runs. tests/roblox/run.py builds
-- tests/cases/limit.rivet and runs it.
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

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end
-- Whether the remote ran: it prints the first value it is sent.
local function ran(name, ...)
	local before = #printed
	A.fire(name, ...)
	task.wait(0.2)
	for i = before + 1, #printed do
		local first = (select(2, ...))
		if printed[i] == first then
			return true
		end
	end
	return false
end

local ava = A.player(9931, "Ava")
A.join(ava)
local e20 = string.rep("é", 20)
check("a name of 20 characters, 40 bytes, is heard", ran("rename", ava, e20, nil, nil))
check("one of 21 is dropped", not ran("rename", ava, string.rep("é", 21), nil, nil))
check("a motto of 1,000 characters is heard", ran("rename", ava, "Ana", string.rep("m", 1000), nil))
check("one of 1,001 is dropped", not ran("rename", ava, "Ana", string.rep("m", 1001), nil))
check("a title of 200 characters, the most unless @limit says, is heard", ran("rename", ava, "Bo", nil, string.rep("t", 200)))
check("one of 201 is dropped", not ran("rename", ava, "Bo", nil, string.rep("t", 201)))
check("a string that is not valid UTF-8 is dropped", not ran("rename", ava, "Ana\xff", nil, nil))
check("so is a surrogate's encoding", not ran("rename", ava, "\xed\xa0\x80", nil, nil))
check("a string of a megabyte is dropped", not ran("rename", ava, string.rep("x", 1000000), nil, nil))
check("the default holds where only per_second is given", ran("report", ava, string.rep("r", 200)))
task.wait(2.1)
check("past it, the call is dropped", not ran("report", ava, string.rep("r", 201)))
check("and a dropped call spends the player's turn", not ran("report", ava, "hello"))
-- A press past an action's own `@limit` is dropped as a remote's call is.
local function waves(n)
	local before = #printed
	for _ = 1, n do
		A.fire_raw("input Hands.wave", ava)
	end
	task.wait(0.2)
	local heard = 0
	for i = before + 1, #printed do
		if printed[i] == "Ava waves" then
			heard += 1
		end
	end
	return heard
end
check("two presses a second are heard, and a third is dropped", waves(3) == 2)
task.wait(1)
check("a second later the next is heard", waves(1) == 1)
listening:Disconnect()
local remotes = real:GetService("ReplicatedStorage"):FindFirstChild("RivetRemotes")
if remotes then
	remotes:Destroy()
end
print(if failed == 0 then "all passed" else `{failed} failed`)
