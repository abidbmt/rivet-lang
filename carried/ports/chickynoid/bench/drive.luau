
-- The bench's drive: the play's world, and COUNT characters stepped together for FRAMES steps, each with its own
-- commands from one seeded generator; the time of the whole loop, in microseconds a character a step. Before it,
-- bench.py writes NEW and STEP as run.py does. Prints the time and a sum of where the characters end, which every
-- form must print the same.
local COUNT, FRAMES = 200, 600
for _, b in {
    { lo = vector.create(-500, -50, -500), hi = vector.create(500, 0, 500) },
    { lo = vector.create(10, -1, -5), hi = vector.create(20, 1.5, 5) },
    { lo = vector.create(30, -1, -50), hi = vector.create(32, 20, 50) },
    { lo = vector.create(-20, -1, -50), hi = vector.create(-10, 4, 50) },
} do
    table.insert(CollisionModule.boxes, b)
end
local seed = 99
local function nextRandom()
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed / 2147483648
end
local sims, cmds = {}, {}
for i = 1, COUNT do
    sims[i] = NEW(i)
    cmds[i] = { x = 0, y = 0, z = 0, deltaTime = 1 / 60, shiftLock = 0, fa = nil }
end
-- the commands of every frame made before the clock starts, so only the step is timed
local plan = {}
for frame = 1, FRAMES do
    local row = {}
    for i = 1, COUNT do
        local r = nextRandom()
        row[i] = { x = if r < 0.3 then -1 elseif r < 0.6 then 0 else 1, y = if nextRandom() < 0.05 then 1 else 0,
            z = math.floor(nextRandom() * 3) - 1, deltaTime = 1 / 60,
            shiftLock = if frame > 300 then 1 else 0, fa = if frame > 300 then vector.create(0, 0, 0) else nil }
    end
    plan[frame] = row
end
local t0 = measure.clock()
for frame = 1, FRAMES do
    local row = plan[frame]
    for i = 1, COUNT do
        STEP(sims[i], row[i])
    end
end
local t1 = measure.clock()
local sum = vector.create(0, 0, 0)
for i = 1, COUNT do sum += sims[i].state.pos end
print(string.format("%.4f us a step  %s  ends %.6f %.6f %.6f", (t1 - t0) * 1e6 / (COUNT * FRAMES), SIDE, sum.x, sum.y, sum.z))
