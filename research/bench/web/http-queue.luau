-- ddavness's http-queue: a queue made once, with `retryAfter = { header = "Retry-After" }` as its
-- README does, each request an `HttpRequest.new(url, method, body, query, headers)` pushed with
-- `AwaitPush`.
return function(Packages, web)
	local Http = require(Packages.HttpQueue)
	local queue = Http.HttpQueue.new({ retryAfter = { header = "Retry-After" } })
	local HttpService = game:GetService("HttpService")
	return {
		get = function(url: string, key: any): any
			local request = Http.HttpRequest.new(url, "GET", nil, nil, { ["x-api-key"] = key })
			local response = queue:AwaitPush(request)
			if not response.RequestSuccessful then
				error(response.StatusMessage, 0)
			end
			return HttpService:JSONDecode(response.Body).coins
		end,
	}
end
