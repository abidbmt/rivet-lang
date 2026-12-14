-- Screens on real Roblox, from tests/cases/screens.rivet's server part: a
-- property that follows a var, a block remade when a list changes and when
-- a block around it goes, rows kept while one item's field changes, and a
-- saved struct sent to its player's client as `.mine`. tests/roblox/run.py
-- builds and runs it.
local real = game
local store = real:GetService("DataStoreService"):GetDataStore("Progress")

{{SERVERS}}

for _, name in { "Sign", "Stall" } do
	local old = workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local function program(game, Instance, expose)
{{PROGRAM}}
end

-- A client with no player, whose remotes the test fires: it runs its top
-- level, and its `client { }` lines stop at once.
local heard = {}
local function client_part(expose_client)
	local remote = function(name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[name] = function(...) f(wire_in(name, ...)) end end },
			FireServer = function() end,
		}
	end
	local folder = { WaitForChild = function(_, name) return remote(name) end }
	local game = {
		GetService = function(_, name)
			if name == "Players" then
				return { LocalPlayer = nil }
			elseif name == "ReplicatedStorage" then
				return { WaitForChild = function() return folder end }
			end
			return real:GetService(name)
		end,
	}
{{CLIENT}}
end

local A = server()
local P
program(A.game, A.Instance, function(p) P = p end)

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end
local function wait_for(cond, limit)
	local started = os.clock()
	while not cond() and os.clock() - started < limit do
		task.wait(0.25)
	end
	return cond()
end
local sign = workspace:FindFirstChild("Sign")
local function values()
	local out = {}
	for _, c in sign:GetChildren() do
		if c:IsA("StringValue") then
			table.insert(out, c.Value)
		end
	end
	table.sort(out)
	return table.concat(out, " ")
end
local function count()
	local label = sign:FindFirstChild("Count")
	return if label then label.Text else nil
end

check("the sign is made whole, then put in the workspace", sign ~= nil and sign:FindFirstChild("Round") ~= nil)
check("a property follows a var changed after it is made", sign.Round.Text == "Round 2")
check("a list starts empty", values() == "" and count() == "0 names")
local stranger = A.player(9299, "Stranger")
A.fire("add", stranger, "ana")
check("a push remakes the block that goes over the list", values() == "ana!" and count() == "1 names")
A.fire("add", stranger, "bo")
check("again, with no row made twice", values() == "ana! bo!" and count() == "2 names")
A.fire("close", stranger)
check("a block that goes takes the blocks inside it", values() == "" and count() == nil)
A.fire("add", stranger, "cy")
check("and they stay gone when the list changes again", values() == "" and count() == nil)

local stall = workspace:FindFirstChild("Stall")
local function ware(name)
	local v = stall:FindFirstChild(name)
	return if v then v.Value else nil
end
local hat = stall:FindFirstChild("hat")
check("a row for each item", ware("hat") == "hat: 5" and ware("cap") == "cap: 3")
A.fire("reprice", stranger, 1, 7)
check("a change to one item's field sets the property that reads it", ware("hat") == "hat: 7")
check("and the row stays: the same Instance", stall:FindFirstChild("hat") == hat and hat.Parent == stall)
check("the other rows are as they were", ware("cap") == "cap: 3" and #stall:GetChildren() == 2)
A.fire("reload", stranger)
check("a list made again with the same items keeps the rows", stall:FindFirstChild("hat") == hat)
A.fire("reprice", stranger, 1, 8)
check("and a field of its new item still reaches the row", ware("hat") == "hat: 8" and stall:FindFirstChild("hat") == hat)
A.fire("restock", stranger, 1, 0)
local remade = stall:FindFirstChild("hat")
check("a field the row reads elsewhere makes the row again", remade ~= nil and remade ~= hat and hat.Parent == nil)
check("with what that field shows", ware("hat") == "hat: 8" and stall:FindFirstChild("hat sold out") ~= nil)
A.fire("reprice", stranger, 2, 4)
check("a kept row next to a remade one still takes its field", ware("cap") == "cap: 4" and #stall:GetChildren() == 3)
stall:Destroy()

store:RemoveAsync("player_9201")
local p = A.player(9201, "Mina")
A.join(p)
check("a saved struct loads", wait_for(function() return P.saves[p] ~= nil end, 15))
task.wait()
local sent = A.last("Progress", p)
check("its player's client is sent it once it loads", sent ~= nil and sent.coins == 0)
A.fire("earn", p)
A.fire("earn", p)
check("nothing more is sent while the code that changes it runs", A.last("Progress", p) == sent)
task.wait()
sent = A.last("Progress", p)
check("then it is sent once, changed", sent ~= nil and sent.coins == 2 and sent.owned.hat == 2)
local mine
client_part(function(m) mine = m end)
check("a client's copy starts as the defaults", mine.record.coins == 0 and next(mine.record.owned) == nil)
local owned = mine.record.owned
heard.Progress(sent)
check("it takes what the server sends", mine.record.coins == 2 and mine.record.owned.hat == 2)
check("into the same tables, so a name held for them stays good", mine.record.owned == owned)
heard.Progress({ coins = 3, owned = { cap = 1 } })
check("an entry the server no longer has goes", owned.hat == nil and owned.cap == 1 and mine.record.coins == 3)
heard.Progress({ coins = "lots", owned = {} })
check("a value that does not fit is left as it was", mine.record.coins == 3)
A.leave(p)
wait_for(function()
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local _, info = store:GetAsync("player_9201", options)
	return info == nil or info:GetMetadata().rivet_lock == nil
end, 20)
sign:Destroy()
print(if failed == 0 then "all passed" else `{failed} failed`)
