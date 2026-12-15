local tS = game:GetService("TweenService")
local tI = TweenInfo.new(9, Enum.EasingStyle.Sine)
local part = script.Parent

local goalRed = {}
goalRed.Color = Color3.fromRGB(255,0,0)

local goalOrange = {}
goalOrange.Color = Color3.fromRGB(255,122,0)

local goalYellow = {}
goalYellow.Color = Color3.fromRGB(255,255,0)

local goalGreen = {}
goalGreen.Color = Color3.fromRGB(0,255,0)

local goalBlue = {}
goalBlue.Color = Color3.fromRGB(0,0,255)

local goalPurple = {}
goalPurple.Color = Color3.fromRGB(200,0,255)

local goalPink = {}
goalPink.Color = Color3.fromRGB(255,0,255)

local redT = tS:Create(part, tI, goalRed)

local orangeT = tS:Create(part, tI, goalOrange)

local yellowT = tS:Create(part, tI, goalYellow)

local greenT = tS:Create(part, tI, goalGreen)

local blueT = tS:Create(part, tI, goalBlue)

local purpleT = tS:Create(part, tI, goalPurple)

local pinkT = tS:Create(part, tI, goalPink)

while true do
    redT:Play()
    wait(6)
    orangeT:Play()
    wait(6)
    yellowT:Play()
    wait(6)
    greenT:Play()
    wait(6)
    blueT:Play()
    wait(6)
    purpleT:Play()
    wait(6)
    pinkT:Play()
    wait(6)
end