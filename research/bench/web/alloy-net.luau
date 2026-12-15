-- Alloy's Net (its standard library, `@alloy/std/net`), as Alloy's own code calls it: a request
-- built with `header`, `retries(3)` and sent with `send_json`, a Future of a Result; `Net._service`
-- is where its own tests put a stand-in HttpService.
return function(Packages, web)
	local core = require(Packages.AlloyStd.core)
	local Net = require(Packages.AlloyStd.net).Net
	Net._service = web.HttpService
	return {
		get = function(url: string, key: any): any
			local result = core.await(Net.get(url):header("x-api-key", key):retries(3):send_json())
			if result.tag == "Err" then
				error(tostring(result._1), 0)
			end
			return result._1.coins
		end,
		check = function(body: string): any
			local result = Net.from_json(body)
			return if result.tag == "Ok" and type(result._1) == "table" then result._1.coins else nil
		end,
	}
end
