-- The stand-in both sides of the Chickynoid port run on: what Roblox and the rest of Chickynoid give the
-- piece, and nothing more. Run by the measuring host with --vector-members (tools/measure/host.cpp), so a
-- vector has Roblox's Magnitude, Unit and Dot, worked out as Luau's vector library works them out.
--   Vector3, Vector2   Luau's vector; a Vector2 is a vector whose Z is 0 (the step only stores one).
--   RunService         a server: IsClient() is false, so the pushing timer runs.
--   CollisionModule    Chickynoid's sweep, written again small: a point swept against boxes already grown by the
--                      player's hull, each face a plane of its own number, with what Sweep gives and in its shape.
--                      The real one (914 lines, with terrain and a broadphase) is outside the piece.
--   CharacterData      what the step writes for the animation and replication code: kept, not sent.
--   Enums, DeltaTable  the two tables the piece reads.
local Vector3 = { new = function(x, y, z) return vector.create(x, y, z) end, zero = vector.create(0, 0, 0) }
local Vector2 = { new = function(x, y) return vector.create(x, y, 0) end }

local RunService = { IsClient = function(_self) return false end }
local game = { GetService = function(_self, name) assert(name == "RunService"); return RunService end }

local boxes = {}            -- each { lo = vector, hi = vector }, the hull already added

local CollisionModule = {}
CollisionModule.boxes = boxes
local EPSILON = 0.01        -- how far short of a face a sweep stops, in studs

local function inside(p, b)
    return p.x > b.lo.x and p.x < b.hi.x and p.y > b.lo.y and p.y < b.hi.y and p.z > b.lo.z and p.z < b.hi.z
end

function CollisionModule:Sweep(startPos, endPos)
    local data = {}
    data.startPos = startPos
    data.endPos = endPos
    data.fraction = 1
    data.startSolid = false
    data.allSolid = false
    data.planeNum = 0
    data.planeD = 0
    data.normal = Vector3.new(0, 1, 0)
    data.checks = 0
    data.hullRecord = nil
    if (startPos - endPos).magnitude > 1000 then
        return data
    end
    local d = endPos - startPos
    local len = d.magnitude
    for i, b in boxes do
        data.checks += 1
        if inside(startPos, b) then
            data.startSolid = true
            if inside(endPos, b) then
                data.allSolid = true
                data.fraction = 0
                data.endPos = startPos
                return data
            end
        else
            -- the slab test: where the segment enters the box, and through which face
            local enter, exit, face, normal = -math.huge, math.huge, 0, nil
            local miss = false
            for axis = 1, 3 do
                local s = if axis == 1 then startPos.x elseif axis == 2 then startPos.y else startPos.z
                local v = if axis == 1 then d.x elseif axis == 2 then d.y else d.z
                local lo = if axis == 1 then b.lo.x elseif axis == 2 then b.lo.y else b.lo.z
                local hi = if axis == 1 then b.hi.x elseif axis == 2 then b.hi.y else b.hi.z
                if v == 0 then
                    if s <= lo or s >= hi then
                        miss = true
                        break
                    end
                else
                    local t0, t1 = (lo - s) / v, (hi - s) / v
                    local f, n = axis * 2 - 1, -1
                    if t0 > t1 then
                        t0, t1 = t1, t0
                        f, n = axis * 2, 1
                    end
                    if t0 > enter then
                        enter, face = t0, f
                        normal = Vector3.new(if axis == 1 then n else 0, if axis == 2 then n else 0, if axis == 3 then n else 0)
                    end
                    if t1 < exit then
                        exit = t1
                    end
                end
            end
            if not miss and enter < exit and enter >= 0 and enter < 1 then
                local back = if len > 0 then EPSILON / len else 0
                local fraction = math.max(0, enter - back)
                if fraction < data.fraction then
                    data.fraction = fraction
                    data.normal = normal
                    data.planeNum = i * 6 + face
                    data.endPos = startPos + d * fraction
                end
            end
        end
    end
    return data
end

local CharacterData = {}
CharacterData.__index = CharacterData
function CharacterData.new()
    return setmetatable({ pos = Vector3.zero, angle = 0, stepUp = 0, flatSpeed = 0, anim = "Idle", plays = 0 }, CharacterData)
end
function CharacterData:SetTargetPosition(pos, _teleport) self.pos = pos end
function CharacterData:SetAngle(angle, _teleport) self.angle = angle end
function CharacterData:SetStepUp(amount) self.stepUp = amount end
function CharacterData:SetFlatSpeed(num) self.flatSpeed = num end
function CharacterData:PlayAnimation(name, _channel, forceRestart, _exclusiveTime)
    if name ~= self.anim or forceRestart then
        self.anim = name
        self.plays += 1
    end
end

local Enums = {
    Crashland = { STOP = 0, FULL_BHOP = 1, FULL_BHOP_FORWARD = 2, CAPPED_BHOP = 3, CAPPED_BHOP_FORWARD = 4 },
    AnimChannel = { Channel0 = 0, Channel1 = 1, Channel2 = 2, Channel3 = 3 },
}

local DeltaTable = {}
function DeltaTable:DeepCopy(t)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k, v in t do copy[k] = self:DeepCopy(v) end
    return copy
end

local script = { Parent = { CollisionModule = CollisionModule, CharacterData = CharacterData,
    Parent = { Enums = Enums, Vendor = { DeltaTable = DeltaTable } } } }
local function require(m) return m end
