-- Nevermore's HttpPromise, as its own doc comment writes it: `HttpPromise.json(request)`, a
-- Promise of the decoded body, waited on with `:Wait()`.
return function(Packages, web)
	local HttpPromise = require(Packages.Nevermore.HttpPromise)
	return {
		get = function(url: string, key: any): any
			return HttpPromise.json({ Url = url, Method = "GET", Headers = { ["x-api-key"] = key } }):Wait().coins
		end,
	}
end
