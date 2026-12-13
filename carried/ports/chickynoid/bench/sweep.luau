
-- The stand-in's sweep alone: one run of drive.luau's first 100 steps with the Rivet's step, every Sweep call
-- recorded, then the recorded calls timed on their own, in microseconds a character a step.
local COUNT, FRAMES = 200, 100
for _, b in {
    { lo = vector.create(-500, -50, -500), hi = vector.create(500, 0, 500) },
    { lo = vector.create(10, -1, -5), hi = vector.create(20, 1.5, 5) },
    { lo = vector.create(30, -1, -50), hi = vector.create(32, 20, 50) },
    { lo = vector.create(-20, -1, -50), hi = vector.create(-10, 4, 50) },
} do
    table.insert(CollisionModule.boxes, b)
end
local real = CollisionModule.Sweep
local calls = {}
CollisionModule.Sweep = function(self, a, b) table.insert(calls, a); table.insert(calls, b); return real(self, a, b) end
local seed = 99
local function nextRandom()
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed / 2147483648
end
local sims = {}
for i = 1, COUNT do sims[i] = NEW(i) end
for frame = 1, FRAMES do
    for i = 1, COUNT do
        local r = nextRandom()
        STEP(sims[i], { x = if r < 0.3 then -1 elseif r < 0.6 then 0 else 1, y = if nextRandom() < 0.05 then 1 else 0,
            z = math.floor(nextRandom() * 3) - 1, deltaTime = 1 / 60, shiftLock = 0, fa = nil })
    end
end
local t0 = measure.clock()
for i = 1, #calls, 2 do real(CollisionModule, calls[i], calls[i + 1]) end
local t1 = measure.clock()
print(string.format("%.4f us a character a step, %.1f sweeps a character a step", (t1 - t0) * 1e6 / (COUNT * FRAMES), #calls / 2 / (COUNT * FRAMES)))
