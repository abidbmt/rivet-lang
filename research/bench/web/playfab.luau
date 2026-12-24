-- grilme99's PlayFab SDK: every generated call goes through `PlayFabInternal.MakeApiCall(path,
-- request, authKey, authValue)`, which posts and gives the answer's `data`. The stand-in answers
-- its post as it answers a GET of the same path, in the envelope PlayFab's servers write.
return function(Packages, web)
	local PlayFabInternal = require(Packages.PlayFabInternal)
	PlayFabInternal.SetSettings({ titleId = "BENCH", secretKey = "", productionUrl = ".svc.test", verticalName = nil })
	return {
		get = function(url: string, key: any): any
			local path = string.match(url, "^%a+://[^/]+(/.*)$")
			local data = PlayFabInternal.MakeApiCall(path, {}, "X-SecretKey", key)
			return data.coins
		end,
	}
end
