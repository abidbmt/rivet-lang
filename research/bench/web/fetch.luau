-- red-blox's Fetch, as its README writes it: `Fetch(url, options):Await()` gives whether it was
-- sent and the response, `response:Json()` whether it decoded and the value.
return function(Packages, web)
	local Fetch = require(Packages.Red.Fetch)
	return {
		get = function(url: string, key: any): any
			local sent, response = Fetch(url, { Headers = { ["x-api-key"] = key } }):Await()
			if not sent then
				error(response, 0)
			end
			if not response.Ok then
				error(`HTTP {response.Status}`, 0)
			end
			local ok, data = response:Json()
			if not ok then
				error(data, 0)
			end
			return data.coins
		end,
	}
end
