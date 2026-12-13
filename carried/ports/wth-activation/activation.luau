--!optimize 2
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

-- `x as T`: the value is not an instance of the class.
local function _rivet_as_stop(v, class: string, what: string, at: string)
    local a = if string.find(class, "^[AEIOU]") then "an " else "a "
    if v == nil then do local _rivet_m = `{what} is nil, not {a}{class} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end end
    local c = v.ClassName
    local b = if string.find(c, "^[AEIOU]") then "an " else "a "
    do local _rivet_m = `{v:GetFullName()} is {b}{c}, not {a}{class} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end
-- D9 A and D30 C: a read's type, tested in line.
local _rivet_type = type
-- D30 C: a number from outside is finite, or stops at the read.
local function _rivet_tonumber_stop(v: any, what: string, at: string, ...)
    if type(v) ~= "number" then do local _rivet_m = `not a number: {what} is a {typeof(v)} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end end
    do local _rivet_m = `from outside: {what} is {v} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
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
-- Sharing, F: a key's record taken out of its pool, the last record moved into its row, as a list's `swapRemove`.
local function _rivet_pool_remove(p: any, k: any)
    if k._pool ~= p then return end
    local r = k._row
    local last = #p
    local m = p[last]
    p[r] = m
    m._row = r
    p[last] = nil
    k._pool = nil
    k._row = nil
end
-- Sharing, F: `pool[key]` stops once the key's record is removed.
local function _rivet_pool_gone(what: string, at: string, ...)
    do local _rivet_m = `removed: {what} reads a record its pool no longer holds ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end


local troves = {}

local function newTrove() return _rivet_pool_insert(troves, { objects = {}, cleaning = false }) end

local function add(trove, held)
    do local _v1 = trove; if _v1._pool ~= troves then _rivet_pool_gone("troves[trove]", "activation.rivet:29") end; if _v1.cleaning then
        error("Cannot call trove.add() while cleaning", 2)
    end end
    do local _v2 = trove; if _v2._pool ~= troves then _rivet_pool_gone("troves[trove]", "activation.rivet:32") end; table.insert(_v2.objects, held) end
end

local function extend(trove)
    local child = newTrove()
    add(trove, { "Child", child = child })
    return child
end

local function clean(trove)
    if not (trove._pool == troves) then
        return
    end
    do local _v3 = trove; if _v3._pool ~= troves then _rivet_pool_gone("troves[trove]", "activation.rivet:45") end; if _v3.cleaning then
        return
    end end
    do local _v4 = trove; if _v4._pool ~= troves then _rivet_pool_gone("troves[trove]", "activation.rivet:48") end; _v4.cleaning = true end
    do local troves = troves; local _v5 = trove; if _v5._pool ~= troves then _rivet_pool_gone("troves[trove]", "activation.rivet:49") end; for i = 1, #_v5.objects do
        local value2; do local _v6 = trove; if _v6._pool ~= troves then _rivet_pool_gone("troves[trove]", "activation.rivet:50") end; local _v7 = _v6.objects; value2 = _v7[i]; if value2 == nil then _rivet_past_end(_v7, i, "troves[trove].objects[i]", "activation.rivet:50") end end
        local case = value2[1]; if case == nil then _rivet_past_end(value2, 1, "troves[trove].objects[i]", "activation.rivet:50") end
        if case == "Thing" then
            local instance = value2.instance
            instance:Destroy()
        elseif case == "Link" then
            local connection = value2.connection
            connection:Disconnect()
        elseif case == "Child" then
            local child = value2.child
            clean(child)
            _rivet_pool_remove(troves, child)
        else
            local run = value2.run
            run()
        end
    end end
    do local _v10 = trove; if _v10._pool ~= troves then _rivet_pool_gone("troves[trove]", "activation.rivet:59") end; table.clear(_v10.objects) end
    do local _v11 = trove; if _v11._pool ~= troves then _rivet_pool_gone("troves[trove]", "activation.rivet:60") end; _v11.cleaning = false end
end

local function activatable(instance) return instance:GetAttribute("Activatable") == true end

local function activationBehavior(instance)
    local value = instance:GetAttribute("ActivationBehavior")
    return if typeof(value) == "string" then value else nil
end

local function maxActivationDistance(instance)
    local value = instance:GetAttribute("MaxActivationDistance")
    if typeof(value) == "number" then
        local distance = value; if _rivet_type(distance) ~= "number" or distance - distance ~= 0 then _rivet_tonumber_stop(distance, "value", "activation.rivet:77") end
        if distance > 0 then
            return distance
        end
    end
    return nil
end

local function activationKeyCode(instance)
    local value = instance:GetAttribute("ActivationKeyCode")
    if typeof(value) == "EnumItem" and value["EnumType"] == Enum.KeyCode then
        return value
    end
    return nil
end

local function supportsCharacter(instance) return instance:GetAttribute("SupportsCharacter") == true end

local function isFromMaybeCharacter(instance)
    local character = Players.LocalPlayer.Character
    return if character ~= nil then character:IsAncestorOf(instance) else false
end

local function isToucherValid(target, toucher)
    do local _v13 = supportsCharacter(target); if _v13 and isFromMaybeCharacter(toucher) then
        return true
    end end

    return false
end

local localPlayer = Players.LocalPlayer

local function createActivationClickDetector(trove, parent)
    local clickDetector = Instance.new("ClickDetector")
    add(trove, { "Thing", instance = clickDetector })
    clickDetector.Name = "ActivationClickDetector"
    clickDetector.MaxActivationDistance = math.huge
    clickDetector.Parent = parent
    return clickDetector
end

local function takeActivationClickDetector(trove, parent)
    local detect = parent:FindFirstChild("ActivationClickDetector")

    if detect == nil then
        return createActivationClickDetector(trove, parent)
    elseif detect.ClassName ~= "ClickDetector" then
        detect.Name ..= "_FAKE"
        return createActivationClickDetector(trove, parent)
    end
    do local _v14 = detect; if _v14 == nil or not _v14:IsA("ClickDetector") then _rivet_as_stop(_v14, "ClickDetector", "detect", "activation.rivet:139") end; return _v14 end
end

local function getActivationClickDetector(trove, parent)
    local detect = takeActivationClickDetector(trove, parent)

    local max = maxActivationDistance(parent)
    if max ~= nil then
        detect.MaxActivationDistance = max
    end

    return detect
end

local function createActivationProximityPrompt(trove, parent)
    local prompt = Instance.new("ProximityPrompt")
    add(trove, { "Thing", instance = prompt })
    prompt.Name = "ActivationProximityPrompt"
    prompt.ActionText = ""
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = math.huge
    prompt.Parent = parent
    return prompt
end

local function takeActivationProximityPrompt(trove, parent)
    local prompt = parent:FindFirstChild("ActivationProximityPrompt")

    if prompt == nil then
        return createActivationProximityPrompt(trove, parent)
    elseif prompt.ClassName ~= "ProximityPrompt" then
        prompt.Name ..= "_FAKE"
        return createActivationProximityPrompt(trove, parent)
    end
    do local _v15 = prompt; if _v15 == nil or not _v15:IsA("ProximityPrompt") then _rivet_as_stop(_v15, "ProximityPrompt", "prompt", "activation.rivet:173") end; return _v15 end
end

local function getActivationProximityPrompt(trove, parent)
    local prompt = takeActivationProximityPrompt(trove, parent)

    local max = maxActivationDistance(parent)
    if max ~= nil then
        prompt.MaxActivationDistance = max
    end

    add(trove, { "Run", run = function()
        prompt.Enabled = false
    end })

    prompt.Enabled = true

    return prompt
end

local function implementTouch(trove, instanceTrove, instance, whenActivated)
    add(trove, { "Link", connection = instance.Touched:Connect(function(toucher)
        if isToucherValid(instance, toucher) then
            whenActivated(instanceTrove, instance)
        end
    end) })
end

local function implementPrompt(trove, instanceTrove, instance, whenActivated)
    local prompt; do local _v16; if instance:IsA("ProximityPrompt") then local _v17 = instance; if _v17 == nil or not _v17:IsA("ProximityPrompt") then _rivet_as_stop(_v17, "ProximityPrompt", "instance", "activation.rivet:204") end; _v16 = _v17 elseif instance:IsA("BasePart") then _v16 = getActivationProximityPrompt(trove, instance) else _v16 = nil end; prompt = _v16 end

    local prompt = prompt
    if prompt ~= nil then
        add(trove, { "Link", connection = prompt.Triggered:Connect(function(player)
            if player == localPlayer then
                whenActivated(instanceTrove, instance)
            end
        end) })
    end
end

local function implementClick(trove, instanceTrove, instance, whenActivated)
    local click; do local _v18; if instance:IsA("ClickDetector") then local _v19 = instance; if _v19 == nil or not _v19:IsA("ClickDetector") then _rivet_as_stop(_v19, "ClickDetector", "instance", "activation.rivet:218") end; _v18 = _v19 elseif instance:IsA("BasePart") then _v18 = getActivationClickDetector(trove, instance) else _v18 = nil end; click = _v18 end

    local click = click
    if click ~= nil then
        add(trove, { "Link", connection = click.MouseClick:Connect(function(player)
            if player == localPlayer then
                whenActivated(instanceTrove, instance)
            end
        end) })
    end
end

local function implementKeyCode(trove, instanceTrove, instance, whenActivated)
    add(trove, { "Link", connection = UserInputService.InputBegan:Connect(function(inputObject, gameProcessed)
        do local _v20 = not gameProcessed; if _v20 then local _v21 = activationKeyCode(instance); _v20 = inputObject == _v21 end; if _v20 then
            whenActivated(instanceTrove, instance)
        end end
    end) })
end

local function implementActivationBehavior(trove, instanceTrove, instance, whenActivated)
    local value2 = activationBehavior(instance)
    if value2 == "Touch" then
        if instance:IsA("BasePart") then
            do local _v22 = instance; if _v22 == nil or not _v22:IsA("BasePart") then _rivet_as_stop(_v22, "BasePart", "instance", "activation.rivet:243") end; implementTouch(trove, instanceTrove, _v22, whenActivated) end
        end
    elseif value2 == "Prompt" then
        implementPrompt(trove, instanceTrove, instance, whenActivated)
    elseif value2 == "Click" then
        implementClick(trove, instanceTrove, instance, whenActivated)
    elseif value2 == "KeyCode" then
        implementKeyCode(trove, instanceTrove, instance, whenActivated)
    elseif value2 == "HumanoidStateChanged" then
        return
    elseif value2 == "Interval" then
        return
    elseif value2 == "Node" then
        return
    else
        return
    end
end

local function onActivated(instanceTrove, instance, whenActivated)
    local trove = extend(instanceTrove)
    local activationTrove = extend(trove)

    if activatable(instance) then
        implementActivationBehavior(activationTrove, trove, instance, whenActivated)
    end

    add(trove, { "Link", connection = instance:GetAttributeChangedSignal("Activatable"):Connect(function()
        local new = activatable(instance)
        clean(activationTrove)
        activationTrove = extend(trove)
        if new then
            implementActivationBehavior(activationTrove, trove, instance, whenActivated)
        end
    end) })
end

local DURATION = 2

local function pressButton(trove, button)
    if button:GetAttribute("ButtonPressed") == true then
        return
    end

    button:SetAttribute("Activatable", false)
    button:SetAttribute("ButtonPressed", true)
    print(`  pressed {button.Name}`)

    local deactivateTrove = extend(trove)
    add(deactivateTrove, { "Run", run = function()
        button:SetAttribute("ButtonPressed", false)
        button:SetAttribute("Activatable", true)
    end })

    task.delay(DURATION, function()
        clean(deactivateTrove)
    end)
end

for _, button in CollectionService:GetTagged("Button") do
    local instanceTrove = newTrove()
    add(instanceTrove, { "Link", connection = button.Destroying:Connect(function()
        clean(instanceTrove)
    end) })
    onActivated(instanceTrove, button, pressButton)
end
