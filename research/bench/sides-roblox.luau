-- Mistake D on a real server: what the server gets when it reads Players.LocalPlayer. Nothing is changed.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

print(`RunService:IsServer() {RunService:IsServer()}, IsClient() {RunService:IsClient()}`)
print(`Players.LocalPlayer {Players.LocalPlayer}`)
local ok, err = pcall(function()
	return (Players.LocalPlayer :: any).Name
end)
print(`Players.LocalPlayer.Name: ok {ok}, {err}`)
