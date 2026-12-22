-- Game 5, the garden, played by a test player on real Roblox: plant, buy,
-- harvest, leave, and come back to the same garden. tests/roblox/run.py
-- builds and runs it.
local real = game
local store = real:GetService("DataStoreService"):GetDataStore("Garden")

{{SERVERS}}

local function program(game, Instance, expose)
{{PROGRAM}}
end

local A = server()
local G
program(A.game, A.Instance, function(g) G = g end)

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
local function unlocked()
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local _, info = store:GetAsync("player_9101", options)
	return info == nil or info:GetMetadata().anvil_lock == nil
end

store:RemoveAsync("player_9101")
local p = A.player(9101, "Dee")
A.join(p)
check("a new garden loads", wait_for(function() return G.saves[p] ~= nil end, 15))
local g = G.saves[p]
check("it starts with 10 coins and 5 carrot seeds", g.coins == 10 and g.seeds[0] == 5)
local ground = workspace:FindFirstChild("Dee's garden")
check("a plot is made", ground ~= nil)
local center = ground.Position
-- A part's Color is kept in 8 bits a channel, cut down: 0.3956 is kept as
-- 100/255, 0.3922.
local function same(a, b)
	return math.abs(a.R - b.R) < 0.004 and math.abs(a.G - b.G) < 0.004 and math.abs(a.B - b.B) < 0.004
end
local function said()
	return A.last("tell", p) or ""
end
-- A press of one of the player's controls, as their client sends it: an
-- `Aim`'s with where they aimed, a button's with nothing.
local function press(action, ...)
	A.fire_raw("input Gardening." .. action, p, ...)
end

press("tap", center + Vector3.new(4, 0.5, 4))
check("a click plants a carrot", #g.plants == 1 and g.seeds[0] == 4 and #ground:GetChildren() == 1)
press("tap", center + Vector3.new(6, 0.5, 6))
check("not too close to another", #g.plants == 1 and said() == "Too close to another plant")
press("tap", center + Vector3.new(4.2, 0.5, 3.9))
check("an unripe plant says when it is ripe", string.find(said(), "ripe in", 1, true) ~= nil)
press("tap", center + Vector3.new(100, 0.5, 0))
check("only on your own plot", said() == "Click on your own plot")
press("pumpkin")
press("buy")
check("buys a pumpkin seed for 8 coins", g.coins == 2 and g.seeds[1] == 1)
press("tap", center + Vector3.new(-8, 0.5, 0))
check("and plants it", #g.plants == 2 and g.plants[2].seed == 1)
press("buy")
check("can't buy without the coins", g.coins == 2 and string.find(said(), "costs 8", 1, true) ~= nil)
press("tap", "here")
press("tap", Vector3.new(0 / 0, 0.5, 0))
check("a click whose point isn't one is dropped", #g.plants == 2 and string.find(said(), "costs 8", 1, true) ~= nil)
press("paint")
check("paints the plot", same(ground.Color, g.color) and not same(g.color, Color3.fromRGB(110, 75, 45)))

task.wait(21)
press("tap", center + Vector3.new(4, 0.5, 4))
check("a ripe carrot sells for 5", g.coins == 7 and g.harvested == 1 and #g.plants == 1)
check("the leaderboard counts it", p.root.leaderstats.Harvested.Value == 1)

A.leave(p)
check("the save is let go on leave", wait_for(unlocked, 20))
check("the plot goes", workspace:FindFirstChild("Dee's garden") == nil)
local back = A.player(9101, "Dee")
A.join(back)
check("comes back", wait_for(function() return G.saves[back] ~= nil end, 15))
g = G.saves[back]
local plant = g.plants[1]
check("with the pumpkin where it was", #g.plants == 1 and plant.seed == 1 and plant.spot == Vector3.new(-8, 0, 0))
check("its coins, and the color it was painted", g.coins == 7 and g.harvested == 1 and same(workspace["Dee's garden"].Color, g.color) and not same(g.color, Color3.fromRGB(110, 75, 45)))
check("and the pumpkin shown, still growing", #workspace["Dee's garden"]:GetChildren() == 1 and plant.planted <= os.time())
A.leave(back)
wait_for(unlocked, 20)
print(if failed == 0 then "all passed" else `{failed} failed`)
