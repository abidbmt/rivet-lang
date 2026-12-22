
-- The Chickynoid port's drive: one character walked through a small world for 900 steps of 1/60 s, the same
-- commands for the original and the Anvil. Before it, the runner (run.py) writes five names for the side it
-- plays: NEW(userId), STEP(sim, cmd), SAVE(sim), LOAD(sim, saved), and SIDE, the side's name.
local floor = { lo = vector.create(-500, -50, -500), hi = vector.create(500, 0, 500) }
local stepBox = { lo = vector.create(10, -1, -5), hi = vector.create(20, 1.5, 5) }       -- low enough to step up
local wall = { lo = vector.create(30, -1, -50), hi = vector.create(32, 20, 50) }
local platform = { lo = vector.create(-20, -1, -50), hi = vector.create(-10, 4, 50) }     -- a jump up
for _, b in { floor, stepBox, wall, platform } do
    table.insert(CollisionModule.boxes, b)
end

local DT = 1 / 60
local seed = 12345
local function nextRandom()
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed / 2147483648
end

local held = { x = 0, y = 0, z = 0, shiftLock = 0, fa = nil }
local function command(frame)
    local x, y, z, shiftLock, fa = 0, 0, 0, 0, nil
    if frame <= 60 then
        -- stand: fall to the floor and stop
    elseif frame <= 240 then
        x = 1                                   -- walk +x over the step and into the wall
    elseif frame <= 300 then
        x, z = 1, 1                             -- slide along the wall
    elseif frame <= 330 then
        x, y = -1, 1                            -- jump while turning back
    elseif frame <= 480 then
        x = -1                                  -- walk back, and jump up onto the platform
        if frame >= 436 and frame <= 440 then y = 1 end
    elseif frame <= 600 then
        z, shiftLock, fa = -1, 1, vector.create(50, 0, 50)   -- strafe, facing a point
    elseif frame <= 700 then
        x = -1                                  -- walk off the platform's edge and land
    else
        if frame % 15 == 1 then
            local r = nextRandom()
            held.x = if r < 0.33 then -1 elseif r < 0.66 then 0 else 1
            held.z = math.floor(nextRandom() * 3) - 1
            held.y = if nextRandom() < 0.2 then 1 else 0
        end
        x, y, z = held.x, held.y, held.z
    end
    return { x = x, y = y, z = z, deltaTime = DT, shiftLock = shiftLock, fa = fa }
end

local function f(n) return string.format("%.4f", n) end
local function v(p) return `{f(p.x)} {f(p.y)} {f(p.z)}` end

local sim = NEW(1)
local saved, savedSeed, savedHeld
for frame = 1, 900 do
    if frame == 150 then sim.state.pushing = 1 end      -- the server's push flag, set from outside the step
    STEP(sim, command(frame))
    if frame == 430 then
        saved, savedSeed = SAVE(sim), seed
    end
    if frame == 460 then
        -- the client's replay: back to the saved state, and the same 30 commands again, through the jump
        local pos, vel = sim.state.pos, sim.state.vel
        LOAD(sim, saved)
        seed = savedSeed
        for again = 431, 460 do
            STEP(sim, command(again))
        end
        print(`replayed 431 to 460: {if sim.state.pos == pos and sim.state.vel == vel then "same" else "differs"}`)
    end
    if frame % 10 == 0 then
        local s, cd = sim.state, sim.characterData
        print(`{frame} pos {v(s.pos)} vel {v(s.vel)} angle {f(s.angle)} up {f(s.stepUp)} air {f(s.inAir)} {cd.anim} {cd.plays}`)
    end
end
local s = sim.state
print(string.format("end %.17g %.17g %.17g %.17g", s.pos.x, s.pos.y, s.pos.z, s.angle))
