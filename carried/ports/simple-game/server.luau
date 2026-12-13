--!optimize 2
local DataStoreService = game:GetService("DataStoreService")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

-- `x as T`: the value is not an instance of the class.
local function _rivet_as_stop(v, class: string, what: string, at: string)
    local a = if string.find(class, "^[AEIOU]") then "an " else "a "
    if v == nil then do local _rivet_m = `{what} is nil, not {a}{class} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end end
    local c = v.ClassName
    local b = if string.find(c, "^[AEIOU]") then "an " else "a "
    do local _rivet_m = `{v:GetFullName()} is {b}{c}, not {a}{class} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end
-- A shape's field read: the child is missing, or of another class.
local function _rivet_child_stop(parent, c, name: string, class: string, shape: string, at: string)
    local a = if string.find(shape, "^[AEIOU]") then "an " else "a "
    if c == nil then do local _rivet_m = `{parent:GetFullName()}, as {a}{shape}, has no {name} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end end
    local k = c.ClassName
    local b = if string.find(k, "^[AEIOU]") then "an " else "a "
    local d = if string.find(class, "^[AEIOU]") then "an " else "a "
    do local _rivet_m = `{c:GetFullName()} is {b}{k}, not {d}{class} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end
-- D9 A and D30 C: a read's type, tested in line.
local _rivet_type = type
-- D7 A with D8 B: an int step past ±2^52 stops.
local function _rivet_int_stop(r: number, what: string, at: string, ...)
    do local _rivet_m = `past the int's range: {what} gives {r} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end
-- D9 A: a value becomes an int only if it is a whole number within ±2^52.
local function _rivet_toint_stop(v: any, what: string, at: string, ...)
    if type(v) ~= "number" then do local _rivet_m = `not an int: {what} is a {typeof(v)} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end end
    if v // 1 ~= v then do local _rivet_m = `not an int: {what} is {v} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end end
    do local _rivet_m = `not an int: {what} is {v}, past the int's range ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end
-- D10 B: an engine place the API lists as int64 reads as an int, checked at the read.
local function _rivet_i64_stop(v: number, what: string, at: string, ...)
    do local _rivet_m = `past the int's range: {what} is {v} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end
-- D11 C: text is a number only as a finite decimal: no words, no hex, nothing too large.
local function _rivet_tonumber(s: string): number?
    local n = tonumber(s)
    if n == nil or n ~= n or n == math.huge or n == -math.huge then return nil end
    local b1, b2, b3 = string.byte(s, 1, 3)
    if ((b2 == 120 or b2 == 88) and b1 == 48) or ((b3 == 120 or b3 == 88) and b2 == 48 and (b1 == 45 or b1 == 43))
        or ((b1 == 32 or (b1 >= 9 and b1 <= 13)) and string.find(s, "^%s*[-+]?0[xX]")) then return nil end
    return n
end
-- D12 D: text is an int when its written digits are whole and within ±2^52.
local function _rivet_toint(s: string): number?
    if string.find(s, "^%s*[-+]?%d+%s*$") then
        local n = tonumber(s) :: number
        if n > 4503599627370496 or n < -4503599627370496 then return nil end
        return n
    end
    local n = _rivet_tonumber(s)
    if n == nil or n // 1 ~= n or n > 4503599627370496 or n < -4503599627370496 then return nil end
    local int, frac, exp = string.match(s, "^%s*[-+]?(%d*)%.?(%d*)[eE]?([-+]?%d*)")
    if int == nil then return n end
    local digits, point = int .. frac, #int + (tonumber(exp) or 0)
    if point < #digits and string.find(digits, "[1-9]", math.max(point, 0) + 1) then return nil end
    return n
end


local SAVE_EVERY = 60
local BOARD_EVERY = 60
local FOREVER = 1000000000
local STUD = 1

local coinStore = DataStoreService:GetDataStore("PlayerCoinsStore")
local leaderboardStore = DataStoreService:GetOrderedDataStore("GlobalCoinLeaderboard")
local modules = ServerScriptService:FindFirstChild("Modules"); if modules == nil or not modules:IsA("Folder") then _rivet_child_stop(ServerScriptService, modules, "Modules", "Folder", "Server", "server.rivet:20") end
local _v4; do local _v3 = require; local _v2 = modules:FindFirstChild("ShopManager"); if _v2 == nil or not _v2:IsA("ModuleScript") then _rivet_child_stop(modules, _v2, "ShopManager", "ModuleScript", "Server's modules", "server.rivet:21") end; _v4 = _v3(_v2) end; local shopManager = _v4
local _v7; do local _v6 = require; local _v5 = modules:FindFirstChild("EnvironmentManager"); if _v5 == nil or not _v5:IsA("ModuleScript") then _rivet_child_stop(modules, _v5, "EnvironmentManager", "ModuleScript", "Server's modules", "server.rivet:22") end; _v7 = _v6(_v5) end; local environmentManager = _v7

local function isRare(randomRoll: number) return randomRoll <= 20 end

local function getCoinStats(rare)
    if rare then
        return { value = 5, diameter = 4, thickness = 0.4, color = BrickColor.new("Really red") }
    end
    return { value = 1, diameter = 2.5, thickness = 0.2, color = BrickColor.new("Bright yellow") }
end

local function createCollectEffect(position: vector, color)
    local attachment = Instance.new("Attachment")
    attachment.Position = position
    attachment.Parent = Workspace.Terrain

    local particle = Instance.new("ParticleEmitter")
    particle.Color = ColorSequence.new(color)
    particle.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
    particle.Speed = NumberRange.new(15, 25)
    particle.Lifetime = NumberRange.new(0.5, 1)
    particle.SpreadAngle = Vector2.new(180, 180)
    particle.Parent = attachment

    particle:Emit(30)
    Debris:AddItem(attachment, 1.5)
end

local handleCoinTouchedRef = function(otherPart, coin, touchConnection, stats) end

local function spawnCoin()
    local randomRoll = math.random(1, 100)
    local rare = isRare(randomRoll)
    local stats = getCoinStats(rare)

    local coin = Instance.new("Part")
    coin.Name = if rare then "RareCoin" else "Coin"
    coin.Shape = Enum.PartType.Cylinder
    coin.Size = Vector3.new(stats.thickness, stats.diameter, stats.diameter)

    local startY = 4
    local finalPos: vector = Vector3.new(0, startY, 0)

    for _ = 1, 15 do
        local testPos: vector = Vector3.new(math.random(-20, 20), startY, math.random(-20, 20))
        local partsInside = Workspace:GetPartBoundsInBox(CFrame.new(testPos), (coin.Size :: vector))
        if #partsInside == 0 then
            finalPos = testPos
            break
        end
    end

    coin.Position = finalPos
    coin.Transparency = 1
    coin.BrickColor = stats.color
    coin.Material = Enum.Material.Neon
    coin.Anchored = true
    coin.CanCollide = false

    CollectionService:AddTag(coin, "AnimatedCoin")

    coin.Parent = Workspace

    local touchConnection = nil
    touchConnection = coin.Touched:Connect(function(otherPart)
        handleCoinTouchedRef(otherPart, coin, touchConnection, stats)
    end)
end

local function handleCoinTouched(otherPart, coin, touchConnection, stats)
    local character = otherPart.Parent
    if character == nil then return end

    local humanoid = character:FindFirstChild("Humanoid")
    if humanoid == nil then return end
    local player = Players:GetPlayerFromCharacter(character)
    if player == nil then return end
    local collectPos: vector = (coin.Position :: vector)
    local collectColor = coin.Color

    local connection = touchConnection
    if connection ~= nil then
        connection:Disconnect()
    end
    if coin.Parent ~= nil then
        coin:Destroy()
    end

    local leaderstats = player:FindFirstChild("leaderstats")
    if leaderstats ~= nil then
        local coins = leaderstats:FindFirstChild("Coins")
        if coins ~= nil and coins:IsA("IntValue") then
            local coins = coins; if coins == nil or not coins:IsA("IntValue") then _rivet_as_stop(coins, "IntValue", "coins", "server.rivet:126") end
            do local _v9 = coins.Value + stats.value; if _v9 > 4503599627370496 or _v9 < -4503599627370496 then _rivet_int_stop(_v9, "coins.Value + stats.value", "server.rivet:127") end; coins.Value = _v9 end
        end
    end

    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://127645268874265"
    sound.Volume = 0.8
    local head = character:FindFirstChild("Head")
    sound.Parent = if head ~= nil then head else Workspace
    sound:Play()
    Debris:AddItem(sound, 2)

    createCollectEffect(collectPos, collectColor)

    task.wait(1)
    spawnCoin()
end
handleCoinTouchedRef = handleCoinTouched

local function savePlayerData(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if leaderstats == nil then return end
    local coins = leaderstats:FindFirstChild("Coins")
    if coins == nil or not coins:IsA("IntValue") then return end
    local coins = coins; if coins == nil or not coins:IsA("IntValue") then _rivet_as_stop(coins, "IntValue", "coins", "server.rivet:155") end

    local _v11 = coins.Value; if _v11 > 4503599627370496 or _v11 < -4503599627370496 then _rivet_i64_stop(_v11, "coins.Value", "server.rivet:159") end; local _v12
    do
        local present = player:GetAttribute("SpeedPurchases")
        _v12 = if present == nil then 0 else present
    end
    local _v13 = _v12; if _rivet_type(_v13) ~= "number" or _v13 // 1 ~= _v13 or _v13 > 4503599627370496 or _v13 < -4503599627370496 then _rivet_toint_stop(_v13, "player.GetAttribute(\"SpeedPurchases\") ?? 0", "server.rivet:160") end; local _v14
    do
        local present = player:GetAttribute("JumpPurchases")
        _v14 = if present == nil then 0 else present
    end
    local _v15 = _v14; if _rivet_type(_v15) ~= "number" or _v15 // 1 ~= _v15 or _v15 > 4503599627370496 or _v15 < -4503599627370496 then _rivet_toint_stop(_v15, "player.GetAttribute(\"JumpPurchases\") ?? 0", "server.rivet:161") end; local dataToSave = { coins = _v11, SpeedPurchases = _v13, JumpPurchases = _v15 }

    do local _v18 = coinStore.SetAsync; local _v17 = tostring; local _v16 = player.UserId; if _v16 > 4503599627370496 or _v16 < -4503599627370496 then _rivet_i64_stop(_v16, "player.UserId", "server.rivet:164") end; pcall(_v18, coinStore, _v17(_v16), dataToSave) end
    do local _v23 = leaderboardStore.SetAsync; local _v20 = tostring; local _v19 = player.UserId; if _v19 > 4503599627370496 or _v19 < -4503599627370496 then _rivet_i64_stop(_v19, "player.UserId", "server.rivet:165") end; local _v22 = _v20(_v19); local _v21 = coins.Value; if _v21 > 4503599627370496 or _v21 < -4503599627370496 then _rivet_i64_stop(_v21, "coins.Value", "server.rivet:165") end; pcall(_v23, leaderboardStore, _v22, _v21) end
end

local function onPlayerAdded(player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local coins = Instance.new("IntValue")
    coins.Name = "Coins"
    coins.Value = 0
    coins.Parent = leaderstats

    local ok, value; do local _v26 = coinStore.GetAsync; local _v25 = tostring; local _v24 = player.UserId; if _v24 > 4503599627370496 or _v24 < -4503599627370496 then _rivet_i64_stop(_v24, "player.UserId", "server.rivet:178") end; ok, value = pcall(_v26, coinStore, _v25(_v24)) end
    if not ok then
    else
        local savedData = value
        local saved = savedData
        if saved ~= nil and type(saved) == "number" then
            do local _v27 = saved; if _rivet_type(_v27) ~= "number" or _v27 // 1 ~= _v27 or _v27 > 4503599627370496 or _v27 < -4503599627370496 then _rivet_toint_stop(_v27, "saved", "server.rivet:183") end; coins.Value = _v27 end
        else
            local saved = savedData
            if saved ~= nil and type(saved) == "table" then
                local _v28
                do
                    local present = saved["coins"]
                    _v28 = if present == nil then 0 else present
                end
                local _v29 = _v28; if _rivet_type(_v29) ~= "number" or _v29 // 1 ~= _v29 or _v29 > 4503599627370496 or _v29 < -4503599627370496 then _rivet_toint_stop(_v29, "saved[\"coins\"] ?? 0", "server.rivet:185") end; coins.Value = _v29
                local _v30
                do
                    local present = saved["SpeedPurchases"]
                    _v30 = if present == nil then 0 else present
                end
                player:SetAttribute("SpeedPurchases", _v30)
                local _v31
                do
                    local present = saved["JumpPurchases"]
                    _v31 = if present == nil then 0 else present
                end
                player:SetAttribute("JumpPurchases", _v31)
            end
        end
    end

    player.CharacterAdded:Connect(function(character)
        shopManager["applyUpgrades"](player, character)
    end)
end

local function init()
    shopManager["init"]()

    local baseplate = Instance.new("Part")
    baseplate.Name = "Baseplate"
    baseplate.Size = Vector3.new(100, 1, 100)
    baseplate.Position = Vector3.new(0, 0, 0)
    baseplate.Anchored = true
    baseplate.BrickColor = BrickColor.new("Dark green")
    baseplate.Parent = Workspace

    local spawnLocation = Instance.new("SpawnLocation")
    spawnLocation.Name = "SpawnLocation"
    spawnLocation.Size = Vector3.new(12, 1, 12)
    spawnLocation.Position = Vector3.new(0, 1, 0)
    spawnLocation.Anchored = true
    spawnLocation.BrickColor = BrickColor.new("Medium stone grey")
    spawnLocation.Parent = Workspace

    task.spawn(function()
        environmentManager["spawnTrees"]()
    end)

    Players.PlayerAdded:Connect(onPlayerAdded)
    Players.PlayerRemoving:Connect(function(player)
        savePlayerData(player)
    end)

    spawnCoin()

    task.spawn(function()
        for _ = 1, FOREVER do
            task.wait(SAVE_EVERY)
            for _, player in Players:GetPlayers() do
                savePlayerData(player)
            end
        end
    end)
end

init()

local glowFrame = Instance.new("Part")
glowFrame.Name = "LeaderboardGlow"
glowFrame.Size = Vector3.new(15.4, 12.4, 0.5)
glowFrame.Position = Vector3.new(0, 6, -20.2)
glowFrame.Anchored = true
glowFrame.BrickColor = BrickColor.new("Deep orange")
glowFrame.Material = Enum.Material.Neon
glowFrame.Parent = Workspace

local board = Instance.new("Part")
board.Name = "LeaderboardBoard"
board.Size = Vector3.new(15, 12, 1)
board.Position = Vector3.new(0, 6, -20)
board.Anchored = true
board.BrickColor = BrickColor.new("Really black")
board.Material = Enum.Material.SmoothPlastic
board.Parent = Workspace

local listFrames = {}

local function createBoardUI(face)
    local surfaceGui = Instance.new("SurfaceGui")
    surfaceGui.Face = face
    surfaceGui.Parent = board

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0.15, 0)
    title.Text = "🏆 TOP 20 COIN COLLECTORS 🏆"
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.TextColor3 = Color3.new(1, 0.8, 0)
    title.BackgroundTransparency = 1
    title.Parent = surfaceGui

    local listFrame = Instance.new("ScrollingFrame")
    listFrame.Size = UDim2.new(1, 0, 0.85, 0)
    listFrame.Position = UDim2.new(0, 0, 0.15, 0)
    listFrame.BackgroundTransparency = 1
    listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    listFrame.Parent = surfaceGui

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.Parent = listFrame

    table.insert(listFrames, listFrame)
end

createBoardUI(Enum.NormalId.Front)
createBoardUI(Enum.NormalId.Back)

local function updateBoard()
    local ok, value = pcall(leaderboardStore.GetSortedAsync, leaderboardStore, false, 20)
    if not ok then
        return
    else
        local found = value
        local pages = found
        for _, frame in listFrames do
            for _, child in frame:GetChildren() do
                if child:IsA("TextLabel") then
                    child:Destroy()
                end
            end
        end

        local topData = pages:GetCurrentPage()
        for rank, data in topData do
            local userId = _rivet_toint(tostring(data["key"]))
            local coins = data["value"]
            local username = "Unknown"
            local ok, value = pcall(Players.GetNameFromUserIdAsync, Players, userId)
            if not ok then
            else
                local name = value
                username = name
            end
            for _, frame in listFrames do
                local entry = Instance.new("TextLabel")
                entry.Size = UDim2.new(1, 0, 0, 45)
                entry.Text = `#{rank + 0}  {username}  -  {coins}`
                entry.TextScaled = true
                entry.Font = Enum.Font.Gotham
                entry.TextColor3 = Color3.new(1, 1, 1)
                entry.BackgroundTransparency = 1
                entry.Parent = frame
            end
        end
    end
end

task.spawn(function()
    for _ = 1, FOREVER do
        updateBoard()
        task.wait(BOARD_EVERY)
    end
end)
