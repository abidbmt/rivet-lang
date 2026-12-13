--!optimize 2
-- The jecs port's hand form (tests/ports/jecs/bench/): the compiler's Luau of query.rivet, with each check a careful
-- writer proves never fires taken out, as marked by the README beside it. The checks that can fire are kept, word for word.
-- D7 A with D8 B: an int step past ±2^52 stops.
local function _rivet_int_stop(r: number, what: string, at: string, ...)
    do local _rivet_m = `past the int's range: {what} gives {r} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end
-- D29 B: a step whose result is NaN stops.
local function _rivet_nan_stop(what: string, at: string, ...)
    do local _rivet_m = `made a NaN: {what} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end
-- Errors, R: a map read stops when the key is missing.
local function _rivet_no_key(k: any, what: string, at: string, ...)
    do local _rivet_m = `no such key: {what} has no {if type(k) == "string" then string.format("%q", k) else tostring(k)} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end
-- Errors, R: a list read stops past the end.
local function _rivet_past_end(list: any, i: any, what: string, at: string, ...)
    do local _rivet_m = `past the end: {what} reads place {i} of {#list} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end

local ENTITY_MASK = 16777216
local HI_COMPONENT_ID = 256

local function entityId(e: number)
    return e % ENTITY_MASK
end

local function hash(ids)
    return table.concat(ids, "_")
end

local function newId(world)
    local next = world.aliveCount + 1; if next > 4503599627370496 or next < -4503599627370496 then _rivet_int_stop(next, "world.aliveCount + 1", "query.rivet:80") end
    local id = world.maxId + 1; if id > 4503599627370496 or id < -4503599627370496 then _rivet_int_stop(id, "world.maxId + 1", "query.rivet:81") end
    world.maxId = id
    world.aliveCount = next
    world.denseArray[next] = id
    world.sparseArray[id] = { archetype = world.root, row = 0, dense = next }
    return id
end

local function tryGetAny(world, entity: number)
    local r = world.sparseArray[entity % ENTITY_MASK]
    if r == nil then return nil end
    if r.dense == 0 then return nil end
    return r
end

local function idRecordEnsure(world, id: number)
    local idr = world.componentIndex[id]
    if idr ~= nil then return idr end
    local idr = { records = {}, counts = {}, size = 0, cache = {} }
    world.componentIndex[id] = idr
    return idr
end

local function appendToRecords(idr, archetypeId: number, columnsMap, id: number, index: number, column)
    local count = idr.counts[archetypeId]
    if count ~= nil then
        do local _v6 = idr.counts; local _v5 = count + 1; if _v5 > 4503599627370496 or _v5 < -4503599627370496 then _rivet_int_stop(_v5, "count + 1", "query.rivet:105") end; _v6[archetypeId] = _v5 end
        return
    end
    do local _v7 = idr.size + 1; if _v7 > 4503599627370496 or _v7 < -4503599627370496 then _rivet_int_stop(_v7, "idr.size + 1", "query.rivet:108") end; idr.size = _v7 end
    idr.records[archetypeId] = index
    idr.counts[archetypeId] = 1
    columnsMap[id] = column
    table.insert(idr.cache, archetypeId)
end

local function archetypeCreate(world, ids, key)
    local archetypeId = world.maxArchetypeId + 1; if archetypeId > 4503599627370496 or archetypeId < -4503599627370496 then _rivet_int_stop(archetypeId, "world.maxArchetypeId + 1", "query.rivet:116") end
    world.maxArchetypeId = archetypeId
    local columns = {}
    local columnsMap = {}
    local archetype = { id = archetypeId, types = ids, key = key, entities = {}, columns = columns, columnsMap = columnsMap }
    for i, componentId in ids do
        local idr = idRecordEnsure(world, componentId)
        local column = {}
        table.insert(columns, column)
        appendToRecords(idr, archetypeId, columnsMap, componentId, i, column)
    end
    world.archetypeIndex[key] = archetype
    world.archetypes[archetypeId] = archetype
    world.edges[archetypeId] = {}
    return archetype
end

local function archetypeEnsure(world, ids)
    if #ids < 1 then return world.root end
    local key = hash(ids)
    local archetype = world.archetypeIndex[key]
    if archetype ~= nil then return archetype end
    return archetypeCreate(world, ids, key)
end

local function findInsert(ids, toAdd: number)
    for i, id in ids do
        if id == toAdd then return -1 end
        if id > toAdd then return i end
    end
    return #ids + 1
end

local function findArchetypeWith(world, id: number, from)
    local dst = table.clone(from.types)
    local at = findInsert(from.types, id)
    table.insert(dst, at, id)
    return archetypeEnsure(world, dst)
end

local function traverseAdd(world, id: number, from)
    if (from.columnsMap[id] ~= nil) then return from end
    local edge; do local _v9 = from.id; edge = world.edges[_v9]; if edge == nil then _rivet_no_key(_v9, "world.edges[from.id]", "query.rivet:158") end end
    local to = edge[id]
    if to ~= nil then return to end
    local to = findArchetypeWith(world, id, from)
    edge[id] = to
    do local _v11 = to.id; local _v12 = world.edges[_v11]; if _v12 == nil then _rivet_no_key(_v11, "world.edges[to.id]", "query.rivet:162") end; _v12[id] = from end
    return to
end

local function archetypeAppend(entity: number, archetype)
    table.insert(archetype.entities, entity)
    return #archetype.entities
end

local function archetypeMove(world, to, from, srcRow: number)
    local srcEntities = from.entities
    local last = #srcEntities
    for i, column in from.columns do
        local dstColumn; do local _v15 = to.columnsMap; local _v13 = from.types; local _v14 = _v13[i]; if _v14 == nil then _rivet_past_end(_v13, i, "from.types[i]", "query.rivet:176") end; dstColumn = _v15[_v14] end
        if dstColumn ~= nil then
            do local _v16 = column[srcRow]; if _v16 == nil then _rivet_past_end(column, srcRow, "column[srcRow]", "query.rivet:177") end; table.insert(dstColumn, _v16) end
        end
        local last2 = #column
        column[srcRow] = column[last2]
        column[last2] = nil
    end
    if srcRow ~= last then
        local e2 = srcEntities[last]; if e2 == nil then _rivet_past_end(srcEntities, last, "srcEntities[last]", "query.rivet:182") end
        do local _v19 = world.sparseArray; local _v18; if type(e2) == "number" then _v18 = e2 % ENTITY_MASK else _v18 = entityId(e2) end; local _v20 = _v19[_v18]; if _v20 == nil then _rivet_no_key(_v18, "world.sparseArray[entityId(e2)]", "query.rivet:183") end; _v20.row = srcRow end
    end
    local last2 = #srcEntities
    srcEntities[srcRow] = srcEntities[last2]
    srcEntities[last2] = nil
end

local function entityMove(world, entity: number, record, to)
    local srcRow = record.row
    local from = record.archetype
    local dstRow = archetypeAppend(entity, to)
    archetypeMove(world, to, from, srcRow)
    record.archetype = to
    record.row = dstRow
end

local function newEntity(entity: number, record, archetype)
    record.row = archetypeAppend(entity, archetype)
    record.archetype = archetype
end

local function set(world, entity: number, id: number, data)
    local record = tryGetAny(world, entity)
    if record == nil then return end
    local src = record.archetype
    local column = src.columnsMap[id]
    if column ~= nil then
        column[record.row] = data
        return
    end
    local _ = idRecordEnsure(world, id)
    local to = traverseAdd(world, id, src)
    if src == world.root then
        newEntity(entity, record, to)
    else
        entityMove(world, entity, record, to)
    end
    do local _v21 = to.columnsMap[id]; if _v21 == nil then _rivet_no_key(id, "to.columnsMap[id]", "query.rivet:216") end; table.insert(_v21, data) end
end

local function get(world, entity: number, id: number)
    local record = tryGetAny(world, entity)
    if record == nil then return nil end
    local column = record.archetype.columnsMap[id]
    if column == nil then return nil end
    do local _v22 = record.row; local _v23 = column[_v22]; if _v23 == nil then _rivet_past_end(column, _v22, "column[record.row]", "query.rivet:222") end; return _v23 end
end

local function newComponent(world)
    local id = world.maxComponentId + 1; if id > 4503599627370496 or id < -4503599627370496 then _rivet_int_stop(id, "world.maxComponentId + 1", "query.rivet:226") end
    if id > HI_COMPONENT_ID then
        error("Too many components, consider using world:entity() instead to create components.")
    end
    world.maxComponentId = id
    return id
end

local function entity(world)
    return newId(world)
end

local function newWorld()
    local root = { id = 1, types = {}, key = "", entities = {}, columns = {}, columnsMap = {} }
    local world = { denseArray = {}, sparseArray = {}, aliveCount = 0, maxId = HI_COMPONENT_ID, edges = { [1] = {} }, archetypeIndex = { [""] = root }, archetypes = { [1] = root }, componentIndex = {}, root = root, maxArchetypeId = 1, maxComponentId = 0 }
    return world
end

local function newQuery(world, ids)
    return { world = world, ids = ids, with = ids, without = {}, compatible = {}, matched = false }
end

local function without(q, ids)
    q.without = ids
    return q
end

local function queryArchetypes(q)
    if q.matched then return q.compatible end
    q.matched = true
    local world = q.world
    local idr = nil
    for _, id in q.with do
        local map = world.componentIndex[id]
        if map == nil then continue end
        local best = idr
        if best ~= nil and best.size <= map.size then continue end
        idr = map
    end
    local compatible = {}
    q.compatible = compatible
    local found = idr
    if found == nil then return compatible end
    for _, archetypeId in found.cache do
        local archetype = world.archetypes[archetypeId]
        if archetype == nil then continue end
        local columnsMap = archetype.columnsMap
        local skip = false
        for _, id in q.with do
            if not (columnsMap[id] ~= nil) then
                skip = true
                break
            end
        end
        if skip then continue end
        for _, id in q.without do
            if (columnsMap[id] ~= nil) then
                skip = true
                break
            end
        end
        if skip then continue end
        table.insert(compatible, archetype)
    end
    return compatible
end

local function iter(q)
    local compatible = queryArchetypes(q)
    local ids = q.ids
    local id0, id1, id2 = ids[1], ids[2], ids[3]
    local lastArchetype = 1
    local i = 0
    local entities = {}
    local col0 = {}
    local col1 = {}
    local col2 = {}
    if #compatible > 0 then
        local archetype = compatible[1]; if archetype == nil then _rivet_past_end(compatible, 1, "compatible[1]", "query.rivet:305") end
        entities = archetype.entities
        i = #entities
        if #ids >= 1 then
            local _v28 = archetype.columnsMap[id0]; if _v28 == nil then _rivet_no_key(id0, "archetype.columnsMap[ids[1]]", "query.rivet:309") end; col0 = _v28
        end
        if #ids >= 2 then
            local _v31 = archetype.columnsMap[id1]; if _v31 == nil then _rivet_no_key(id1, "archetype.columnsMap[ids[2]]", "query.rivet:312") end; col1 = _v31
        end
        if #ids >= 3 then
            local _v34 = archetype.columnsMap[id2]; if _v34 == nil then _rivet_no_key(id2, "archetype.columnsMap[ids[3]]", "query.rivet:315") end; col2 = _v34
        end
    end
    if #ids == 1 then
        return function()
            for _ = 1, ENTITY_MASK do
                if i > 0 then break end
                lastArchetype += 1
                if lastArchetype > #compatible then return nil end
                local archetype = compatible[lastArchetype]
                entities = archetype.entities
                i = #entities
                if i == 0 then continue end
                local _v39 = archetype.columnsMap[id0]; if _v39 == nil then _rivet_no_key(id0, "archetype.columnsMap[ids[1]]", "query.rivet:329") end; col0 = _v39
            end
            local row = i
            i -= 1
            do local _v41 = entities[row]; local _v42 = col0[row]; if _v42 == nil then _rivet_past_end(col0, row, "col0[row]", "query.rivet:333") end; return _v41, _v42 end
        end
    elseif #ids == 2 then
        return function()
            for _ = 1, ENTITY_MASK do
                if i > 0 then break end
                lastArchetype += 1
                if lastArchetype > #compatible then return nil end
                local archetype = compatible[lastArchetype]
                entities = archetype.entities
                i = #entities
                if i == 0 then continue end
                local _v47 = archetype.columnsMap[id0]; if _v47 == nil then _rivet_no_key(id0, "archetype.columnsMap[ids[1]]", "query.rivet:345") end; col0 = _v47
                local _v50 = archetype.columnsMap[id1]; if _v50 == nil then _rivet_no_key(id1, "archetype.columnsMap[ids[2]]", "query.rivet:346") end; col1 = _v50
            end
            local row = i
            i -= 1
            do local _v52 = entities[row]; local _v53 = col0[row]; if _v53 == nil then _rivet_past_end(col0, row, "col0[row]", "query.rivet:350") end; local _v54 = col1[row]; if _v54 == nil then _rivet_past_end(col1, row, "col1[row]", "query.rivet:350") end; return _v52, _v53, _v54 end
        end
    end
    return function()
        for _ = 1, ENTITY_MASK do
            if i > 0 then break end
            lastArchetype += 1
            if lastArchetype > #compatible then return nil end
            local archetype = compatible[lastArchetype]
            entities = archetype.entities
            i = #entities
            if i == 0 then continue end
            local _v59 = archetype.columnsMap[id0]; if _v59 == nil then _rivet_no_key(id0, "archetype.columnsMap[ids[1]]", "query.rivet:362") end; col0 = _v59
            local _v62 = archetype.columnsMap[id1]; if _v62 == nil then _rivet_no_key(id1, "archetype.columnsMap[ids[2]]", "query.rivet:363") end; col1 = _v62
            local _v65 = archetype.columnsMap[id2]; if _v65 == nil then _rivet_no_key(id2, "archetype.columnsMap[ids[3]]", "query.rivet:364") end; col2 = _v65
        end
        local row = i
        i -= 1
        do local _v67 = entities[row]; local _v68 = col0[row]; if _v68 == nil then _rivet_past_end(col0, row, "col0[row]", "query.rivet:368") end; local _v69 = col1[row]; if _v69 == nil then _rivet_past_end(col1, row, "col1[row]", "query.rivet:368") end; local _v70 = col2[row]; if _v70 == nil then _rivet_past_end(col2, row, "col2[row]", "query.rivet:368") end; return _v67, _v68, _v69, _v70 end
    end
end

local N = 300
local STEPS = 4
local DT = 0.5

local world = newWorld()
local position = newComponent(world)
local velocity = newComponent(world)
local health = newComponent(world)

for i = 1, N do
    local e = entity(world)
    set(world, e, position, Vector3.new(i, 0, 0))
    if i % 2 == 0 then
        set(world, e, velocity, Vector3.new(0, i % 7, 1))
    end
    if i % 3 == 0 then
        set(world, e, health, 100 + i % 5)
    end
end

for _ = 1, STEPS do
    local next = iter(newQuery(world, { position, velocity }))
    for _ = 1, ENTITY_MASK do
        local e, p, v = next()
        if e == nil then break end
        set(world, e, position, p + v * DT)
    end
    for e, h in iter(without(newQuery(world, { health }), { velocity })) do
        set(world, e, health, h - 1)
    end
end

local count = 0
local sum = 0.0
local digest = 0.0
for _, value in iter(newQuery(world, { position })) do
    local p = value
    local x; do local _v72 = p.X; local _v71 = p.Y * 7; if _v71 ~= _v71 then _rivet_nan_stop("p.Y * 7", "query.rivet:410") end; _v71 = _v72 + _v71; if _v71 ~= _v71 then _rivet_nan_stop("p.X + p.Y * 7", "query.rivet:410") end; x = p.Z * 13; if x ~= x then _rivet_nan_stop("p.Z * 13", "query.rivet:410") end; x = _v71 + x; if x ~= x then _rivet_nan_stop("p.X + p.Y * 7 + p.Z * 13", "query.rivet:410") end end
    do local _v74 = count + 1; if _v74 > 4503599627370496 or _v74 < -4503599627370496 then _rivet_int_stop(_v74, "count + 1", "query.rivet:411") end; count = _v74 end
    do local _v75 = sum + x; if _v75 ~= _v75 then _rivet_nan_stop("sum + x", "query.rivet:412") end; sum = _v75 end
    do local _v76 = digest * 31; if _v76 ~= _v76 then _rivet_nan_stop("digest * 31", "query.rivet:413") end; _v76 = _v76 + x; if _v76 ~= _v76 then _rivet_nan_stop("digest * 31 + x", "query.rivet:413") end; _v76 = (_v76) % 1000003; if _v76 ~= _v76 then _rivet_nan_stop("(digest * 31 + x) % 1000003", "query.rivet:413") end; digest = _v76 end
end
print("positions", count, sum)
print("their walk", digest)
count = 0
sum = 0
digest = 0
for _, h in iter(newQuery(world, { health })) do
    do local _v77 = count + 1; if _v77 > 4503599627370496 or _v77 < -4503599627370496 then _rivet_int_stop(_v77, "count + 1", "query.rivet:421") end; count = _v77 end
    sum += h
    do local _v78 = digest * 31; if _v78 ~= _v78 then _rivet_nan_stop("digest * 31", "query.rivet:423") end; digest = (_v78 + h) % 1000003 end
end
print("health", count, sum)
print("its walk", digest)
