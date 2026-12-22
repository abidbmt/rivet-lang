-- ratplier's http: `http.get(url, options)` gives its own promise; `.await()` waits on it, and
-- `convertJson` decodes the body.
return function(Packages, web)
	local http = require(Packages.RatplierHttp)
	return {
		get = function(url: string, key: any): any
			local response, err = http.get(url, { headers = { ["x-api-key"] = key }, convertJson = true } :: any).await()
			if response == nil then
				error(err, 0)
			end
			return if type(response.body) == "table" then response.body.coins else response.body
		end,
	}
end
