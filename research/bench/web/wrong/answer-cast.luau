--!strict
local HttpService = game:GetService("HttpService")
local answer = HttpService:RequestAsync({ Url = "https://bank.example/coins" })
local data = HttpService:JSONDecode(answer.Body :: string) :: { coins: number }
return data.coins + 1
