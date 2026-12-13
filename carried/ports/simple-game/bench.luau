-- The timed play (bench.py): the play's four players join, then 3,000 coins are touched, one every 1.5 s of the
-- stand-in's clock, with a save of every player and a redraw of the board each minute. Nothing is printed but
-- the time the loop took, in seconds, read with os.clock.
local instances = world.instances
local function character(player)
	local model = world.make("Model", player.Name)
	world.make("Humanoid", "Humanoid").Parent = model
	local head = world.make("Part", "Head")
	head.Position = Vector3.new(60, 60, 60)
	head.Parent = model
	model.Parent = world.Workspace
	instances[player].Character = model
	instances[player].CharacterAdded:Fire(model)
	return head
end
world.stores.PlayerCoinsStore["2"] = { coins = 12, SpeedPurchases = 1, JumpPurchases = 2 }
for id = 1, 20 do world.stores.GlobalCoinLeaderboard[tostring(100 + id)] = id * 7 end
local heads = {}
for id, name in { "Ana", "Bo", "Cy", "Di" } do
	world.names[id] = name
	local p = world.make("Player", name)
	instances[p].UserId = id
	instances[p].CharacterAdded = world.make("Folder").Touched
	p.Parent = world.Players
	instances[world.Players].PlayerAdded:Fire(p)
	world.advance_to(world.now())
	heads[id] = character(p)
end
local started = os.clock()
for i = 1, 3000 do
	for _, k in world.Workspace:GetChildren() do
		local name = instances[k].Name
		if name == "Coin" or name == "RareCoin" then
			instances[k].Touched:Fire(heads[i % 4 + 1])
			break
		end
	end
	world.advance_to(world.now() + 1.5)
end
print(os.clock() - started)
