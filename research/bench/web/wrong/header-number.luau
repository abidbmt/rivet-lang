--!strict
local HttpService = game:GetService("HttpService")
return HttpService:RequestAsync({ Url = "https://bank.example/coins", Headers = { ["x-api-key"] = 12 } })
