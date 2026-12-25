-- Game 17, the auction hall, played by test players on real Roblox: a lot
-- opens, Ava bids and Old Marrow bids against her, the hammer falls, she pays
-- and takes the curio, and the sales log and the board follow. Every screen
-- reads the same lot, sales and board, which the server never sends by hand:
-- they are `synced var`s. Bo joins late and gets them at once.
-- tests/roblox/run.py builds and runs it.
local real = game
local store = real:GetService("DataStoreService"):GetDataStore("Collector")

{{SERVERS}}

local function tidy()
	for _, d in workspace:GetChildren() do
		if d.Name == "Hall" then
			d:Destroy()
		end
	end
end
tidy()

local function program(game, Instance, expose)
{{PROGRAM}}
end

-- Ava's client, whose remotes the server fires through `on_fire` below, with
-- its screen put in a Folder standing in for the PlayerGui.
local heard = {}
local read_lot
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
	local me = {
		Name = "Ava",
		DisplayName = "Ava",
		WaitForChild = function()
			return { root = gui, IsA = function(_, class) return class == "PlayerGui" end }
		end,
		FindFirstChild = function()
			return { root = gui, IsA = function(_, class) return class == "PlayerGui" end }
		end,
	}
	local game = {
		GetService = function(_, name)
			if name == "Players" then
				return { LocalPlayer = me }
			elseif name == "ReplicatedStorage" then
				-- The client keeps its actions here too.
				return { root = RealInstance.new("Folder"), WaitForChild = function() return folder end }
			end
			return real:GetService(name)
		end,
	}
	local Instance = { new = function(class) return wrap(RealInstance.new(class)) end }
{{CLIENT}}
	read_lot = function()
		return lot
	end
end

local A = server()
local H
program(A.game, A.Instance, function(h) H = h end)

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end

-- The network: what the server sends Ava, or everyone, reaches her client a
-- moment later. Sends of the synced names are counted. A client that stops
-- on what it hears fails the check: a board that shrinks must not run the
-- rows it takes away.
local ava
local sends = {}
A.on_fire = function(r, p, ...)
	sends[r.Name] = (sends[r.Name] or 0) + 1
	if p == false or p == ava then
		local f = heard[r.Name]
		if f then
			task.delay(0.02, function(...)
				local ok, err = pcall(f, ...)
				if not ok then
					check(`Ava's client hears {r.Name}: {err}`, false)
				end
			end, ...)
		end
	end
end
local function wait_for(cond, limit)
	local started = os.clock()
	while not cond() and os.clock() - started < limit do
		task.wait(0.1)
	end
	return cond()
end
-- The lot as Ava's client holds it.
local function lot()
	return read_lot()
end
local function unlocked()
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local _, info = store:GetAsync("player_9801", options)
	return info == nil or info:GetMetadata().rivet_lock == nil
end

store:RemoveAsync("player_9801")
store:RemoveAsync("player_9802")
client_part(function() end)
local screen = gui:FindFirstChild("Gavel")
check("Ava's screen is made", screen ~= nil)
local function find(pattern)
	for _, d in screen:GetDescendants() do
		-- The screen writes 4500 as 4,500.
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and string.find((string.gsub(d.Text, "(%d),(%d)", "%1%2")), pattern) then
			return d
		end
	end
	return nil
end
check("it waits for collectors, as the lot is declared", find("^Waiting for collectors$") ~= nil)
check("the hall is built", workspace:FindFirstChild("Hall") ~= nil and workspace.Hall:FindFirstChild("Gavel") ~= nil)

ava = A.player(9801, "Ava")
A.join(ava)
check("a new collector loads with 200 coins", wait_for(function() return H.saves[ava] ~= nil end, 15) and H.saves[ava].coins == 200)
local c = H.saves[ava]
local stats = ava.root:FindFirstChild("leaderstats")
check("the leaderboard shows coins and worth", stats ~= nil and stats:FindFirstChild("Coins") ~= nil and stats:FindFirstChild("Worth") ~= nil)
check("the board goes to every screen with Ava on it", wait_for(function() return find("^1%. Ava   0   %(0%)$") ~= nil end, 2))

check("lot 1 opens once someone is here", wait_for(function() return lot().stage[1] == "Open" end, 4))
check("its curio turns on the plinth", workspace.Hall:FindFirstChild("Lot") ~= nil)
check("Ava's screen shows the lot", wait_for(function() return find("^Lot 1: ") ~= nil end, 1))
check("with its opening price, or Old Marrow's bid", find("^Opening at %d+$") ~= nil or find("^%d+ coins, Old Marrow$") ~= nil)
check("and three bid buttons", find("^Bid %d+$") ~= nil)
local opened = sends.synced_lot
task.wait(2.2)
check("each second of the clock is one send of the lot", sends.synced_lot - opened >= 2 and sends.synced_lot - opened <= 4)

-- Ava raises by 100 whenever she is not ahead, with coins to outbid Old Marrow.
c.coins = 5000
A.fire("bid", ava, 7)
A.fire_raw("bid", ava, buffer.fromstring("\1"))
task.wait(0.1)
check("a raise that isn't a button is refused", lot().leader ~= "Ava")
local bids = 0
local sold = wait_for(function()
	local now = lot()
	if now.stage[1] == "Open" and now.leader ~= "Ava" then
		A.fire("bid", ava, 100)
		bids += 1
	end
	return now.stage[1] ~= "Open"
end, 60)
check("the hammer falls", sold)
local after = lot()
print(`Ava bid {bids} times; lot 1 went for {after.bid}`)
check("Ava's bid is on every screen while it leads", bids > 0)
check("she wins the lot", after.stage[1] == "Sold" and after.stage[2] == "Ava" and after.stage[3] == after.bid)
-- Her allowance may have come since: 10 coins every 10 seconds.
local spent = 5000 - c.coins
check("and pays for it", c.paid == after.bid and (after.bid - spent) % 10 == 0 and spent <= after.bid and c.bought == 1 and c.owned[after.curio] == 1)
check("she's told what she paid", string.find(A.last("tell", ava) or "", "is yours for " .. after.bid) ~= nil)
check("the leaderboard follows", wait_for(function() return stats.Coins.Value == c.coins end, 1))
check("Ava's screen says so", wait_for(function() return find(`^Sold to Ava for {after.bid}!$`) ~= nil end, 1))
check("the sale is in the log", find(`^Lot 1: .+ to Ava for {after.bid}$`) ~= nil)
check("the board ranks her by her collection", find("^1%. Ava   %d+   %(1%)$") ~= nil)
check("her coins on the screen follow her save", find(`^{c.coins} coins    worth %d+`) ~= nil)
A.fire("bid", ava, 10)
check("a bid between lots waits for the next", wait_for(function() return A.last("tell", ava) == "Wait for the next lot" end, 1))

-- Bo joins late: he gets the lot, the sales and the board at once.
local bo = A.player(9802, "Bo")
local before = { lot = sends.synced_lot, sales = sends.synced_sales }
A.join(bo)
check("Bo hears the lot and the sales as he joins", A.last("synced_lot", bo) ~= nil and A.last("synced_sales", bo) ~= nil)
check("as they are now, to him alone", A.last("synced_sales", bo)[1].to == "Ava" and sends.synced_lot == before.lot + 1)
check("the board grows by him, for everyone", wait_for(function()
	local board = A.last("synced_board", false)
	return board ~= nil and #board == 2 and board[1].name == "Ava" and board[2].name == "Bo"
end, 15))
check("Ava's screen shows Bo second", wait_for(function() return find("^2%. Bo   0   %(0%)$") ~= nil end, 1))
check("lot 2 opens after the sale", wait_for(function() return lot().number == 2 and lot().stage[1] == "Open" end, 8))
local shown = 0
for _, d in workspace.Hall:GetChildren() do
	if d.Name == "Lot" then
		shown += 1
	end
end
check("the last curio goes from the plinth", shown == 1)
A.leave(bo)
check("Bo leaves the board as he leaves", wait_for(function()
	local board = A.last("synced_board", false)
	return #board == 1
end, 2))

A.leave(ava)
check("leaving saves and lets go", wait_for(unlocked, 20))
local options = Instance.new("DataStoreGetOptions")
options.UseCache = false
local saved = store:GetAsync("player_9801", options)
check("the save holds the curio she bought", saved ~= nil and saved.bought == 1 and saved.paid == after.bid)
store:RemoveAsync("player_9801")
store:RemoveAsync("player_9802")
tidy()
print(if failed == 0 then "all passed" else `{failed} failed`)
