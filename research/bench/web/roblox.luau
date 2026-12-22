-- What Roblox itself does with requests it refuses before sending them, and with JSON, run as a
-- Luau execution task on the test place by web.sh. Every request here is to a Roblox address
-- without a key, or is malformed, so Roblox stops each before it is sent: none reaches a server.
local HttpService = game:GetService("HttpService")
local function show(what: string, ok: boolean, value: any)
	local text = if type(value) == "table" then "a table" else string.sub(tostring(value), 1, 160)
	print(`roblox | {what} | {if ok then "gives" else "stops"} | {text}`)
end
local base = "https://apis.roblox.com/cloud/v2/universes/1"
show("RequestAsync to Open Cloud, no key", pcall(HttpService.RequestAsync, HttpService, { Url = base }))
show("GetAsync to Open Cloud, no key", pcall(HttpService.GetAsync, HttpService, base))
show("RequestAsync to Open Cloud, the key as text", pcall(HttpService.RequestAsync, HttpService, { Url = base, Headers = { ["x-api-key"] = "bank-key-written-in-the-code" } }))
show("RequestAsync, a GET with a body", pcall(HttpService.RequestAsync, HttpService, { Url = base, Method = "GET", Body = "{}" }))
show("RequestAsync, http:// to Roblox", pcall(HttpService.RequestAsync, HttpService, { Url = "http://apis.roblox.com/cloud/v2/universes/1" }))
show("RequestAsync, the whole address UrlEncoded", pcall(HttpService.RequestAsync, HttpService, { Url = HttpService:UrlEncode(base) }))
show("RequestAsync to www.roblox.com", pcall(HttpService.RequestAsync, HttpService, { Url = "https://www.roblox.com/" }))
show("RequestAsync, a header holding a number", pcall(HttpService.RequestAsync, HttpService, { Url = base, Headers = { ["x-api-key"] = 12 } :: any }))
show("JSONDecode of null", pcall(HttpService.JSONDecode, HttpService, "null"))
show("JSONDecode of 12", pcall(HttpService.JSONDecode, HttpService, "12"))
show("JSONDecode of an empty body", pcall(HttpService.JSONDecode, HttpService, ""))
show("JSONDecode of HTML", pcall(HttpService.JSONDecode, HttpService, "<html>busy</html>"))
show('JSONDecode of {"coins":"12"}, the coins', pcall(function()
	return typeof(HttpService:JSONDecode('{"coins":"12"}').coins)
end))
show("UrlEncode", pcall(HttpService.UrlEncode, HttpService, "a b&c/é"))
show("GetSecret of a name the place has none of", pcall(HttpService.GetSecret, HttpService, "anvil_missing"))
show("HttpEnabled", true, HttpService.HttpEnabled)
