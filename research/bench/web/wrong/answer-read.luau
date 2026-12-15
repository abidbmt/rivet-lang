--!strict
local HttpService = game:GetService("HttpService")
local answer = HttpService:RequestAsync({ Url = "https://bank.example/coins" })
return HttpService:JSONDecode(answer.Body :: string).coinz + 1
