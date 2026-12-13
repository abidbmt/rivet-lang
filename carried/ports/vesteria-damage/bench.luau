-- The bench: three hits, repeated, through the same handlers the play fires, called directly so that no
-- signal's queue is timed. Read after roblox.luau, world.luau and the program, in place of play.luau, with
-- `print` made silent before them (bench.py). Each round: Ann's sword on the goblin, Cy's fireball on Bo
-- (player against player, an ability) and the goblin's slash on Ann (a monster's hit). Every target's
-- health is set high, so that nothing dies. Prints the nanoseconds a round takes.
local net = ReplicatedStorage.network
local onClient = net.playerRequest_damageEntity.OnServerEvent.handlers[1]
local onServer = net.playerRequest_damageEntity_server.Event.handlers[1]
local ann, bo, cy = Players.Ann, Players.Bo, Players.Cy
local goblin = workspace.entityManifestCollection.Goblin
local boBox = bo.Character.PrimaryPart
clock = 10
resume_deferred()
for _, box in { goblin, boBox, ann.Character.PrimaryPart } do
	box.health.Value = 1e12
	box.maxHealth.Value = 1e12
end
local function round()
	onClient(ann, goblin, goblin.Position, "equipment", nil, nil, nil)
	onClient(cy, boBox, boBox.Position, "ability", 9, "fireball", "cy-fire-1")
	onServer(ann, goblin, goblin.Position, "monster", "slash")
end
local ROUNDS = tonumber(BENCH_ROUNDS) or 20000
for _ = 1, 2000 do round() end
local t0 = REAL_CLOCK()
for _ = 1, ROUNDS do round() end
local t1 = REAL_CLOCK()
REAL_PRINT(string.format("%.1f", (t1 - t0) / ROUNDS * 1e9))
