-- By hand, as Roblox's own sample writes a request (cloud-services/http-service.md): RequestAsync
-- in pcall, the key from GetSecret in a header, `Success` read, the body decoded.
return function(Packages, web)
	local HttpService = game:GetService("HttpService")
	return {
		get = function(url: string, key: any): any
			local ok, response = pcall(HttpService.RequestAsync, HttpService, {
				Url = url,
				Headers = { ["x-api-key"] = key },
			})
			if not ok then
				error(response, 0)
			end
			if not response.Success then
				error(`HTTP {response.StatusCode}`, 0)
			end
			return HttpService:JSONDecode(response.Body).coins
		end,
		check = function(body: string): any
			return HttpService:JSONDecode(body).coins
		end,
	}
end
