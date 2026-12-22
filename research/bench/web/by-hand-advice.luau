-- By hand, with each piece of Roblox's advice (cloud-services/http-service.md, "Best practices"):
-- pcall, "wait for two seconds, then four, eights" before trying again after a recoverable
-- error, and "strictly validate" what comes back. What a recoverable error is, is left to the
-- reader: here a stop, a 429 or a 5xx, three tries more.
return function(Packages, web)
	local HttpService = game:GetService("HttpService")
	local function coins(body: string): number?
		local ok, data = pcall(HttpService.JSONDecode, HttpService, body)
		if not ok or type(data) ~= "table" then
			return nil
		end
		local n = data.coins
		return if type(n) == "number" and n % 1 == 0 then n else nil
	end
	return {
		get = function(url: string, key: any): any
			local wait = 2
			for try = 1, 4 do
				local ok, response = pcall(HttpService.RequestAsync, HttpService, {
					Url = url,
					Headers = { ["x-api-key"] = key },
				})
				local again = not ok or response.StatusCode == 429 or response.StatusCode >= 500
				if not again then
					if not response.Success then
						error(`HTTP {response.StatusCode}`, 0)
					end
					return coins(response.Body) or error("no coins in the answer", 0)
				end
				if try == 4 then
					error(if ok then `HTTP {response.StatusCode}` else response, 0)
				end
				task.wait(wait)
				wait *= 2
			end
			return nil
		end,
		check = coins,
	}
end
