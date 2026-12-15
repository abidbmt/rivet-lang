-- ddavness's Trello client's HTTP layer: `RequestInsist(url, method, body, pedantic)`, which tries
-- again every half second on an error not caused by the caller, waits out a 429's `Retry-After`,
-- and gives up after 30 tries.
return function(Packages, web)
	local TrelloHttp = require(Packages.TrelloHttp)
	return {
		get = function(url: string, key: any): any
			local result = TrelloHttp.RequestInsist(url, TrelloHttp.HttpMethod.GET, nil, true)
			return if type(result.Body) == "table" then result.Body.coins else result.Body
		end,
	}
end
