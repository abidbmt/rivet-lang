-- requestly: `requestly:request(options, validation)`, its answer checked against a GreenTea type
-- made from a sample value, `{ coins = 0 }`, as its README makes one from `jsonObj`.
return function(Packages, web)
	local requestly = require(Packages.Requestly)
	local shape = requestly.GreenTea.struct({ coins = requestly.GreenTea.number() })
	return {
		get = function(url: string, key: any): any
			local response = requestly:request({ url = url, headers = { ["x-api-key"] = key }, jsonDecode = true }, shape)
			if not response.success then
				error(`HTTP {response.status.code}, success false`, 0)
			end
			return response.body.coins
		end,
		check = function(body: string): any
			return requestly.decodeJson(body, shape).coins
		end,
	}
end
