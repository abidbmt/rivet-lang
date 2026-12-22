--!strict
local HttpService = game:GetService("HttpService")
local key = HttpService:GetSecret("bank_key")
return "Bearer " .. key
