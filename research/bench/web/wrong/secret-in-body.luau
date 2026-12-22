--!strict
local HttpService = game:GetService("HttpService")
local key = HttpService:GetSecret("bank_key")
return HttpService:RequestAsync({ Url = "https://bank.example/coins", Method = "POST", Body = key })
