--!optimize 2
-- The jecs port's hand form in pool-key's meaning (tests/ports/jecs/bench/): written by hand.py from the compiler's
-- Luau of query.rivet, each check a careful writer proves never fires taken out; the others are kept word for word.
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
-- Sharing, F: a record moved into its pool; its key is the record, marked with the pool and its row.
local function _rivet_pool_insert(p: any, v: any): any
    local r = #p + 1
    p[r] = v
    v._pool = p
    v._row = r
    return v
end
-- Sharing, F: `pool[key]` stops once the key's record is removed.
local function _rivet_pool_gone(what: string, at: string, ...)
    do local _rivet_m = `removed: {what} reads a record its pool no longer holds ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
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
    local next = world.aliveCount + 1; if next > 4503599627370496 or next < -4503599627370496 then _rivet_int_stop(next, "world.aliveCount + 1", "query.rivet:88") end
    local id = world.maxId + 1; if id > 4503599627370496 or id < -4503599627370496 then _rivet_int_stop(id, "world.maxId + 1", "query.rivet:89") end
    world.maxId = id
    world.aliveCount = next
    world.denseArray[next] = id
    world.sparseArray[id] = { archetype = world.root, row = 0, dense = next }
    return id
end

local function alive(world, entity: number)
    local r; do local _v4 = world.sparseArray; local _v3; _v3 = entity % ENTITY_MASK; r = _v4[_v3] end
    if r == nil then return false end
    return r.dense ~= 0
end

local function idRecordEnsure(world, id: number)
    if (world.componentIndex[id] ~= nil) then return end
    world.componentIndex[id] = { records = {}, counts = {}, size = 0, cache = {} }
end

local function appendToRecords(idr, archetypeId: number, columnsMap, id: number, index: number)
    local count = idr.counts[archetypeId]
    if count ~= nil then
        do local _v6 = idr.counts; local _v5 = count + 1; if _v5 > 4503599627370496 or _v5 < -4503599627370496 then _rivet_int_stop(_v5, "count + 1", "query.rivet:112") end; _v6[archetypeId] = _v5 end
        return
    end
    do local _v7 = idr.size + 1; if _v7 > 4503599627370496 or _v7 < -4503599627370496 then _rivet_int_stop(_v7, "idr.size + 1", "query.rivet:115") end; idr.size = _v7 end
    idr.records[archetypeId] = index
    idr.counts[archetypeId] = 1
    columnsMap[id] = index
    table.insert(idr.cache, archetypeId)
end

local function archetypeCreate(world, ids, key)
    local archetypeId = world.maxArchetypeId + 1; if archetypeId > 4503599627370496 or archetypeId < -4503599627370496 then _rivet_int_stop(archetypeId, "world.maxArchetypeId + 1", "query.rivet:123") end
    world.maxArchetypeId = archetypeId
    local columns = {}
    local columnsMap = {}
    for i, componentId in ids do
        idRecordEnsure(world, componentId)
        table.insert(columns, {})
        do local _v9 = world.componentIndex[componentId]; if _v9 == nil then _rivet_no_key(componentId, "world.componentIndex[componentId]", "query.rivet:130") end; appendToRecords(_v9, archetypeId, columnsMap, componentId, i) end
    end
    local archetype = _rivet_pool_insert(world.pool, { id = archetypeId, types = table.clone(ids), key = key, entities = {}, columns = columns, columnsMap = columnsMap })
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
    local dst; do local _v10 = from; dst = table.clone(_v10.types) end
    local at; do local _v11 = from; at = findInsert(_v11.types, id) end
    table.insert(dst, at, id)
    return archetypeEnsure(world, dst)
end

local function traverseAdd(world, id: number, from)
    do local _v12 = from; if (_v12.columnsMap[id] ~= nil) then return from end end
    local fromId; do local _v13 = from; fromId = _v13.id end
    local to; do local _v14 = world.edges[fromId]; if _v14 == nil then _rivet_no_key(fromId, "world.edges[fromId]", "query.rivet:166") end; to = _v14[id] end
    if to ~= nil then return to end
    local to = findArchetypeWith(world, id, from)
    do local _v15 = world.edges[fromId]; if _v15 == nil then _rivet_no_key(fromId, "world.edges[fromId]", "query.rivet:168") end; _v15[id] = to end
    do local _v17 = world.edges; local _v16 = to; local _v18 = _v16.id; local _v19 = _v17[_v18]; if _v19 == nil then _rivet_no_key(_v18, "world.edges[world.pool[to].id]", "query.rivet:169") end; _v19[id] = from end
    return to
end

local function archetypeAppend(entity: number, archetype)
    table.insert(archetype.entities, entity)
    return #archetype.entities
end

local function archetypeMove(world, to, from, srcRow: number)
    local last; do local _v20 = from; last = #_v20.entities end
    do local _v21 = from; for i = 1, #_v21.columns do
        local dst; do local _v22 = to; local _v26 = _v22.columnsMap; local _v23 = from; local _v24 = _v23.types; local _v25 = _v24[i]; if _v25 == nil then _rivet_past_end(_v24, i, "world.pool[from].types[i]", "query.rivet:184") end; dst = _v26[_v25] end
        if dst ~= nil then
            local value; do local _v27 = from; local _v28 = _v27.columns; local _v29 = _v28[i]; if _v29 == nil then _rivet_past_end(_v28, i, "world.pool[from].columns[i]", "query.rivet:185") end; value = _v29[srcRow]; if value == nil then _rivet_past_end(_v29, srcRow, "world.pool[from].columns[i][srcRow]", "query.rivet:185") end end
            do local _v31 = to; local _v32 = _v31.columns; local _v33 = _v32[dst]; if _v33 == nil then _rivet_past_end(_v32, dst, "world.pool[to].columns[dst]", "query.rivet:186") end; table.insert(_v33, value) end
        end
        local last2; do local _v34 = from; local _v35 = _v34.columns; local _v36 = _v35[i]; if _v36 == nil then _rivet_past_end(_v35, i, "world.pool[from].columns[i]", "query.rivet:188") end; last2 = #_v36 end
        do local _v37 = from; local _v38 = _v37.columns; local _v39 = _v38[i]; if _v39 == nil then _rivet_past_end(_v38, i, "world.pool[from].columns[i]", "query.rivet:188") end; local _v40 = from; local _v41 = _v40.columns; local _v42 = _v41[i]; if _v42 == nil then _rivet_past_end(_v41, i, "world.pool[from].columns[i]", "query.rivet:188") end; _v39[srcRow] = _v42[last2] end
        do local _v43 = from; local _v44 = _v43.columns; local _v45 = _v44[i]; if _v45 == nil then _rivet_past_end(_v44, i, "world.pool[from].columns[i]", "query.rivet:188") end; _v45[last2] = nil end
    end end
    if srcRow ~= last then
        local e2; do local _v46 = from; local _v47 = _v46.entities; e2 = _v47[last]; if e2 == nil then _rivet_past_end(_v47, last, "world.pool[from].entities[last]", "query.rivet:191") end end
        do local _v50 = world.sparseArray; local _v49; if type(e2) == "number" then _v49 = e2 % ENTITY_MASK else _v49 = entityId(e2) end; local _v51 = _v50[_v49]; if _v51 == nil then _rivet_no_key(_v49, "world.sparseArray[entityId(e2)]", "query.rivet:192") end; _v51.row = srcRow end
    end
    local last2; do local _v52 = from; last2 = #_v52.entities end
    do local _v53 = from; local _v55 = _v53.entities; local _v54 = from; _v55[srcRow] = _v54.entities[last2] end
    do local _v56 = from; _v56.entities[last2] = nil end
end

local function entityMove(world, entity: number, to)
    local e; do local _v57; _v57 = entity % ENTITY_MASK; e = _v57 end
    local srcRow; do local _v58 = world.sparseArray[e]; if _v58 == nil then _rivet_no_key(e, "world.sparseArray[e]", "query.rivet:199") end; srcRow = _v58.row end
    local from; do local _v59 = world.sparseArray[e]; if _v59 == nil then _rivet_no_key(e, "world.sparseArray[e]", "query.rivet:200") end; from = _v59.archetype end
    local dstRow; do local _v60 = to; dstRow = archetypeAppend(entity, _v60) end
    archetypeMove(world, to, from, srcRow)
    do local _v61 = world.sparseArray[e]; if _v61 == nil then _rivet_no_key(e, "world.sparseArray[e]", "query.rivet:203") end; _v61.archetype = to end
    do local _v62 = world.sparseArray[e]; if _v62 == nil then _rivet_no_key(e, "world.sparseArray[e]", "query.rivet:204") end; _v62.row = dstRow end
end

local function newEntity(world, entity: number, archetype)
    local e; do local _v63; _v63 = entity % ENTITY_MASK; e = _v63 end
    do local _v64 = world.sparseArray[e]; if _v64 == nil then _rivet_no_key(e, "world.sparseArray[e]", "query.rivet:209") end; local _v65 = archetype; _v64.row = archetypeAppend(entity, _v65) end
    do local _v66 = world.sparseArray[e]; if _v66 == nil then _rivet_no_key(e, "world.sparseArray[e]", "query.rivet:210") end; _v66.archetype = archetype end
end

local function set(world, entity: number, id: number, data)
    do local _v67 = alive(world, entity); if not _v67 then return end end
    local e; do local _v68; _v68 = entity % ENTITY_MASK; e = _v68 end
    local src; do local _v69 = world.sparseArray[e]; if _v69 == nil then _rivet_no_key(e, "world.sparseArray[e]", "query.rivet:216") end; src = _v69.archetype end
    local column; do local _v70 = src; column = _v70.columnsMap[id] end
    if column ~= nil then
        do local _v71 = src; local _v72 = _v71.columns; local _v73 = _v72[column]; if _v73 == nil then _rivet_past_end(_v72, column, "world.pool[src].columns[column]", "query.rivet:218") end; local _v74 = world.sparseArray[e]; if _v74 == nil then _rivet_no_key(e, "world.sparseArray[e]", "query.rivet:218") end; _v73[_v74.row] = data end
        return
    end
    idRecordEnsure(world, id)
    local to = traverseAdd(world, id, src)
    if src == world.root then
        newEntity(world, entity, to)
    else
        entityMove(world, entity, to)
    end
    local column; do local _v75 = to; column = _v75.columnsMap[id]; if column == nil then _rivet_no_key(id, "world.pool[to].columnsMap[id]", "query.rivet:228") end end
    do local _v77 = to; local _v78 = _v77.columns; local _v79 = _v78[column]; if _v79 == nil then _rivet_past_end(_v78, column, "world.pool[to].columns[column]", "query.rivet:229") end; table.insert(_v79, data) end
end

local function get(world, entity: number, id: number)
    do local _v80 = alive(world, entity); if not _v80 then return nil end end
    local record; do local _v82 = world.sparseArray; local _v81; _v81 = entity % ENTITY_MASK; record = _v82[_v81]; if record == nil then _rivet_no_key(_v81, "world.sparseArray[entityId(entity)]", "query.rivet:234") end end
    local archetype = record.archetype
    local column = archetype.columnsMap[id]
    if column == nil then return nil end
    do local _v85 = archetype.columns; local _v86 = _v85[column]; if _v86 == nil then _rivet_past_end(_v85, column, "archetype.columns[column]", "query.rivet:237") end; local _v87 = record.row; local _v88 = _v86[_v87]; if _v88 == nil then _rivet_past_end(_v86, _v87, "archetype.columns[column][record.row]", "query.rivet:237") end; return _v88 end
end

local function newComponent(world)
    local id = world.maxComponentId + 1; if id > 4503599627370496 or id < -4503599627370496 then _rivet_int_stop(id, "world.maxComponentId + 1", "query.rivet:241") end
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
    local pool = {}
    local root = _rivet_pool_insert(pool, { id = 1, types = {}, key = "", entities = {}, columns = {}, columnsMap = {} })
    local world = { denseArray = {}, sparseArray = {}, aliveCount = 0, maxId = HI_COMPONENT_ID, edges = { [1] = {} }, archetypeIndex = { [""] = root }, archetypes = { [1] = root }, pool = pool, componentIndex = {}, root = root, maxArchetypeId = 1, maxComponentId = 0 }
    return world
end

local function newQuery(ids)
    return { ids = table.clone(ids), with = table.clone(ids), without = {}, compatible = {}, matched = false }
end

local function without(q, ids)
    q.without = table.clone(ids)
end

local function queryArchetypes(world, q)
    if q.matched then return end
    q.matched = true
    local best = nil
    local bestSize = 0
    for _, id in q.with do
        local map = world.componentIndex[id]
        if map == nil then continue end
        if best ~= nil and bestSize <= map.size then continue end
        best = id
        bestSize = map.size
    end
    local found = best
    if found == nil then return end
    do local _v90 = world.componentIndex[found]; if _v90 == nil then _rivet_no_key(found, "world.componentIndex[found]", "query.rivet:285") end; for _, archetypeId in _v90.cache do
        local key = world.archetypes[archetypeId]
        if key == nil then continue end
        local _v92; do local _v91 = key; _v92 = _v91.columnsMap end; local columnsMap = _v92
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
        table.insert(q.compatible, key)
    end end
end

local function iter(world, q)
    queryArchetypes(world, q)
    local compatible = table.clone(q.compatible)
    local ids = table.clone(q.ids)
    local lastArchetype = 1
    local i = 0
    local col0 = 0
    local col1 = 0
    local col2 = 0
    if #compatible > 0 then
        local archetype; do local _v94 = world.pool; local _v93 = compatible[1]; if _v93 == nil then _rivet_past_end(compatible, 1, "compatible[1]", "query.rivet:321") end; archetype = _v93 end
        i = #archetype.entities
        if #ids >= 1 then
            do local _v97 = archetype.columnsMap; local _v96 = ids[1]; local _v98 = _v97[_v96]; if _v98 == nil then _rivet_no_key(_v96, "archetype.columnsMap[ids[1]]", "query.rivet:324") end; col0 = _v98 end
        end
        if #ids >= 2 then
            do local _v100 = archetype.columnsMap; local _v99 = ids[2]; local _v101 = _v100[_v99]; if _v101 == nil then _rivet_no_key(_v99, "archetype.columnsMap[ids[2]]", "query.rivet:327") end; col1 = _v101 end
        end
        if #ids >= 3 then
            do local _v103 = archetype.columnsMap; local _v102 = ids[3]; local _v104 = _v103[_v102]; if _v104 == nil then _rivet_no_key(_v102, "archetype.columnsMap[ids[3]]", "query.rivet:330") end; col2 = _v104 end
        end
    end
    if #ids == 1 then
        return function(w)
            for _ = 1, ENTITY_MASK do
                if i > 0 then break end
                lastArchetype += 1
                if lastArchetype > #compatible then return nil end
                local archetype; do local _v107 = w.pool; local _v106 = compatible[lastArchetype]; archetype = _v106 end
                i = #archetype.entities
                if i == 0 then continue end
                do local _v110 = archetype.columnsMap; local _v109 = ids[1]; local _v111 = _v110[_v109]; if _v111 == nil then _rivet_no_key(_v109, "archetype.columnsMap[ids[1]]", "query.rivet:343") end; col0 = _v111 end
            end
            local archetype; do local _v113 = w.pool; local _v112 = compatible[lastArchetype]; archetype = _v112 end
            local row = i
            i -= 1
            do local _v116 = archetype.entities; local _v117 = _v116[row]; local _v118 = archetype.columns; local _v119 = _v118[col0]; if _v119 == nil then _rivet_past_end(_v118, col0, "archetype.columns[col0]", "query.rivet:348") end; local _v120 = _v119[row]; if _v120 == nil then _rivet_past_end(_v119, row, "archetype.columns[col0][row]", "query.rivet:348") end; return _v117, _v120 end
        end
    elseif #ids == 2 then
        return function(w)
            for _ = 1, ENTITY_MASK do
                if i > 0 then break end
                lastArchetype += 1
                if lastArchetype > #compatible then return nil end
                local archetype; do local _v123 = w.pool; local _v122 = compatible[lastArchetype]; archetype = _v122 end
                i = #archetype.entities
                if i == 0 then continue end
                do local _v126 = archetype.columnsMap; local _v125 = ids[1]; local _v127 = _v126[_v125]; if _v127 == nil then _rivet_no_key(_v125, "archetype.columnsMap[ids[1]]", "query.rivet:359") end; col0 = _v127 end
                do local _v129 = archetype.columnsMap; local _v128 = ids[2]; local _v130 = _v129[_v128]; if _v130 == nil then _rivet_no_key(_v128, "archetype.columnsMap[ids[2]]", "query.rivet:360") end; col1 = _v130 end
            end
            local archetype; do local _v132 = w.pool; local _v131 = compatible[lastArchetype]; archetype = _v131 end
            local row = i
            i -= 1
            do local _v135 = archetype.entities; local _v136 = _v135[row]; local _v137 = archetype.columns; local _v138 = _v137[col0]; if _v138 == nil then _rivet_past_end(_v137, col0, "archetype.columns[col0]", "query.rivet:365") end; local _v139 = _v138[row]; if _v139 == nil then _rivet_past_end(_v138, row, "archetype.columns[col0][row]", "query.rivet:365") end; local _v140 = archetype.columns; local _v141 = _v140[col1]; if _v141 == nil then _rivet_past_end(_v140, col1, "archetype.columns[col1]", "query.rivet:365") end; local _v142 = _v141[row]; if _v142 == nil then _rivet_past_end(_v141, row, "archetype.columns[col1][row]", "query.rivet:365") end; return _v136, _v139, _v142 end
        end
    end
    return function(w)
        for _ = 1, ENTITY_MASK do
            if i > 0 then break end
            lastArchetype += 1
            if lastArchetype > #compatible then return nil end
            local archetype; do local _v145 = w.pool; local _v144 = compatible[lastArchetype]; archetype = _v144 end
            i = #archetype.entities
            if i == 0 then continue end
            do local _v148 = archetype.columnsMap; local _v147 = ids[1]; local _v149 = _v148[_v147]; if _v149 == nil then _rivet_no_key(_v147, "archetype.columnsMap[ids[1]]", "query.rivet:376") end; col0 = _v149 end
            do local _v151 = archetype.columnsMap; local _v150 = ids[2]; local _v152 = _v151[_v150]; if _v152 == nil then _rivet_no_key(_v150, "archetype.columnsMap[ids[2]]", "query.rivet:377") end; col1 = _v152 end
            do local _v154 = archetype.columnsMap; local _v153 = ids[3]; local _v155 = _v154[_v153]; if _v155 == nil then _rivet_no_key(_v153, "archetype.columnsMap[ids[3]]", "query.rivet:378") end; col2 = _v155 end
        end
        local archetype; do local _v157 = w.pool; local _v156 = compatible[lastArchetype]; archetype = _v156 end
        local row = i
        i -= 1
        do local _v160 = archetype.entities; local _v161 = _v160[row]; local _v162 = archetype.columns; local _v163 = _v162[col0]; if _v163 == nil then _rivet_past_end(_v162, col0, "archetype.columns[col0]", "query.rivet:383") end; local _v164 = _v163[row]; if _v164 == nil then _rivet_past_end(_v163, row, "archetype.columns[col0][row]", "query.rivet:383") end; local _v165 = archetype.columns; local _v166 = _v165[col1]; if _v166 == nil then _rivet_past_end(_v165, col1, "archetype.columns[col1]", "query.rivet:383") end; local _v167 = _v166[row]; if _v167 == nil then _rivet_past_end(_v166, row, "archetype.columns[col1][row]", "query.rivet:383") end; local _v168 = archetype.columns; local _v169 = _v168[col2]; if _v169 == nil then _rivet_past_end(_v168, col2, "archetype.columns[col2]", "query.rivet:384") end; local _v170 = _v169[row]; if _v170 == nil then _rivet_past_end(_v169, row, "archetype.columns[col2][row]", "query.rivet:384") end; return _v161, _v164, _v167, _v170 end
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
    local moving = newQuery({ position, velocity })
    local next = iter(world, moving)
    for _ = 1, ENTITY_MASK do
        local e, p, v = next(world)
        if e == nil then break end
        set(world, e, position, p + v * DT)
    end
    local worn = newQuery({ health })
    without(worn, { velocity })
    local wear = iter(world, worn)
    for _ = 1, ENTITY_MASK do
        local e, h = wear(world)
        if e == nil then break end
        set(world, e, health, h - 1)
    end
end

local count = 0
local sum = 0.0
local digest = 0.0
local placed = newQuery({ position })
local places = iter(world, placed)
for _ = 1, ENTITY_MASK do
    local e, value = places(world)
    if e == nil then break end
    local p = value
    local x; do local _v172 = p.X; local _v171 = p.Y * 7; if _v171 ~= _v171 then _rivet_nan_stop("p.Y * 7", "query.rivet:437") end; _v171 = _v172 + _v171; if _v171 ~= _v171 then _rivet_nan_stop("p.X + p.Y * 7", "query.rivet:437") end; x = p.Z * 13; if x ~= x then _rivet_nan_stop("p.Z * 13", "query.rivet:437") end; x = _v171 + x; if x ~= x then _rivet_nan_stop("p.X + p.Y * 7 + p.Z * 13", "query.rivet:437") end end
    do local _v174 = count + 1; if _v174 > 4503599627370496 or _v174 < -4503599627370496 then _rivet_int_stop(_v174, "count + 1", "query.rivet:438") end; count = _v174 end
    do local _v175 = sum + x; if _v175 ~= _v175 then _rivet_nan_stop("sum + x", "query.rivet:439") end; sum = _v175 end
    do local _v176 = digest * 31; if _v176 ~= _v176 then _rivet_nan_stop("digest * 31", "query.rivet:440") end; _v176 = _v176 + x; if _v176 ~= _v176 then _rivet_nan_stop("digest * 31 + x", "query.rivet:440") end; _v176 = (_v176) % 1000003; if _v176 ~= _v176 then _rivet_nan_stop("(digest * 31 + x) % 1000003", "query.rivet:440") end; digest = _v176 end
end
print("positions", count, sum)
print("their walk", digest)
count = 0
sum = 0
digest = 0
local healthy = newQuery({ health })
local healths = iter(world, healthy)
for _ = 1, ENTITY_MASK do
    local e, h = healths(world)
    if e == nil then break end
    do local _v177 = count + 1; if _v177 > 4503599627370496 or _v177 < -4503599627370496 then _rivet_int_stop(_v177, "count + 1", "query.rivet:452") end; count = _v177 end
    sum += h
    do local _v178 = digest * 31; if _v178 ~= _v178 then _rivet_nan_stop("digest * 31", "query.rivet:454") end; digest = (_v178 + h) % 1000003 end
end
print("health", count, sum)
print("its walk", digest)
