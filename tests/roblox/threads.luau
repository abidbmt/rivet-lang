-- A stop in each kind of thread Rivet starts, a `spawn` block, an `after`
-- timer, a remote and a handler of a press, is reported with the Rivet lines
-- it passed through and where the thread started, by the program itself;
-- what a thread deferred runs however it ends, a stop or `until` included.
-- tests/roblox/run.py builds tests/cases/threads.rivet and runs it.
local real = game
local seen, errors = {}, {}
local listening = real:GetService("LogService").MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError then
		table.insert(errors, message)
	end
	if
		kind == Enum.MessageType.MessageError
		or kind == Enum.MessageType.MessageWarning
		or kind == Enum.MessageType.MessageOutput
	then
		table.insert(seen, message)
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
-- The first message that holds every part, by its place among those seen.
local function found(...): number?
	for at, message in seen do
		local all = true
		for _, part in { ... } do
			if not string.find(message, part, 1, true) then
				all = false
			end
		end
		if all then
			return at
		end
	end
	return nil
end

-- The program has no client to pack what it sends, so an int is packed here
-- as a client packs it: zigzag, then 7 bits a byte.
local function packed(n)
	local z = if n >= 0 then 2 * n else -2 * n - 1
	local bytes = {}
	while z >= 128 do
		table.insert(bytes, z % 128 + 128)
		z //= 128
	end
	table.insert(bytes, z)
	return buffer.fromstring(string.char(table.unpack(bytes)))
end

local ava = A.player(9921, "Ava")
local ok, message = pcall(A.fire_raw, "wave", ava, packed(0))
task.wait()
-- The error is the stop's first line, which the Error Report counts by; all
-- of it is the warning just before.
local whole = seen[found("threads.rivet:54: an int // by 0\n") or 0] or ""
print(whole)
check("a stop in a remote is its first line alone", not ok and message == "threads.rivet:54: an int // by 0")
check("and all of it, before, names its line and the remote", string.find(whole, "^threads%.rivet:54: an int // by 0\n") ~= nil and string.find(whole, "in the remote `wave`, sent by Ava (9921): wave(0)\n", 1, true) ~= nil)
check("and the calls the server heard before it", string.find(whole, "the last calls the server heard, oldest first:\n    Ava (9921): wave(0), 0.0 s before", 1, true) ~= nil)
-- A stop in a handler of a press names the player and the press, which is
-- among the last calls; one in a `StateChanged` handler names the change,
-- which isn't, since a stick's changes come up to 20 a second.
A.fire_raw("input Hands.clap", ava)
A.fire_raw("input Hands.tilt", ava, 0.75)
task.wait()
local clapped = seen[found("threads.rivet:4: no place 4 in a list of 2\n") or 0] or ""
print(clapped)
check("a stop in a press's handler names the player and the press", string.find(clapped, "\n  in the `on` at threads.rivet:75, sent by Ava (9921): Hands.clap.Pressed()\n", 1, true) ~= nil)
check("and the press is among the last calls the server heard", string.find(clapped, "\n    Ava (9921): Hands.clap.Pressed(), 0.0 s before", 1, true) ~= nil)
local tipped = seen[found("threads.rivet:81: Ava tipped over\n") or 0] or ""
print(tipped)
check("a stop in a change's handler names the change", string.find(tipped, "\n  in the `on` at threads.rivet:79, sent by Ava (9921): Hands.tilt.StateChanged(0.75)\n", 1, true) ~= nil)
check("which isn't among the last calls", string.find(tipped, "Hands.clap.Pressed(), 0.0 s before", 1, true) ~= nil and string.find(tipped, "StateChanged(0.75), ", 1, true) == nil)
A.fire_raw("crunch", ava, packed(10))
A.fire_raw("crunch", ava, packed(3000000))
A.fire_raw("crunch", ava, packed(12000000))
task.wait(3)
listening:Disconnect()
for _, m in seen do
	print(m)
end
check("a remote that stops runs its `defer` first", found("Ava put a hand down") ~= nil)
check("a stop in a `spawn` block names its lines and where it started", found("threads.rivet:4: no place 3 in a list of 2", "in the `spawn` at threads.rivet:7") ~= nil)
check("and the part it made is gone, by its `defer`", workspace:FindFirstChild("Flag") == nil)
local starts, gone = found("the cleanup starts"), found("the bubble is gone")
local stopped = found("threads.rivet:4: no place 5 in a list of 2", "in a `defer`, run as `until` ended its thread")
check("`until` ends a thread mid-wait, and its `defer`s run, last first", starts ~= nil and gone ~= nil and starts < gone)
check("so the part it made outside its owner is gone", workspace:FindFirstChild("Bubble") == nil)
check("a `defer` that stops is shown on its own, after the rest ran", stopped ~= nil and gone ~= nil and gone < stopped)
check("and the thread never went on", found("never: the arena goes first") == nil)
check("a remote that runs past 4 ms is reported as slow, naming it", found("slow: the remote `crunch` ran ", " ms in one go (a frame has 16.7 ms)") ~= nil)
check("a quick one is not, and a slow one is reported again when it runs far longer", (function()
	local n = 0
	for _, m in seen do
		if string.find(m, "slow:", 1, true) then
			n += 1
		end
	end
	return n == 2
end)())
check("a stop in an `after` timer names its line and where it started", found("threads.rivet:42: the timer stopped", "in the `after` at threads.rivet:41") ~= nil)
check("and its error, which the Error Report counts by, is its first line alone", (function()
	-- Roblox writes the error's stack after it in the Output, not in it.
	for _, e in errors do
		if (string.match(e, "^(.-)\n    Stack Begin") or e) == "threads.rivet:42: the timer stopped" then
			return true
		end
	end
	return false
end)())
local remotes = real:GetService("ReplicatedStorage"):FindFirstChild("RivetRemotes")
if remotes then
	remotes:Destroy()
end
print(if failed == 0 then "all passed" else `{failed} failed`)
