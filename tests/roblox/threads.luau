-- A stop in each kind of thread Rivet starts, a `spawn` block, an `after`
-- timer and a remote, is reported with the Rivet lines it passed through and
-- where the thread started, by the program itself. tests/roblox/run.py builds
-- tests/cases/threads.rivet and runs it.
local real = game
local seen = {}
local listening = real:GetService("LogService").MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError then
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
local function found(...)
	for _, message in seen do
		local all = true
		for _, part in { ... } do
			if not string.find(message, part, 1, true) then
				all = false
			end
		end
		if all then
			return true
		end
	end
	return false
end

local ava = A.player(9921, "Ava")
local ok, message = pcall(A.fire, "wave", ava, 0)
print(message)
check("a stop in a remote names its line and the remote", not ok and string.find(message, "^threads%.rivet:21: an int // by 0\n") ~= nil and string.find(message, "in the remote `wave`$") ~= nil)
task.wait(3)
listening:Disconnect()
for _, m in seen do
	print(m)
end
check("a stop in a `spawn` block names its lines and where it started", found("threads.rivet:4: no place 3 in a list of 2", "in the `spawn` at threads.rivet:7"))
check("a stop in an `after` timer names its line and where it started", found("threads.rivet:13: the timer stopped", "in the `after` at threads.rivet:12"))
local remotes = real:GetService("ReplicatedStorage"):FindFirstChild("RivetRemotes")
if remotes then
	remotes:Destroy()
end
print(if failed == 0 then "all passed" else `{failed} failed`)
